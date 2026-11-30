-- Shared selfie wall for the Annual Planning Forum 2026 invitation.
-- Run once in a NEW Supabase project: Dashboard > SQL Editor > New query > paste > Run.
-- Safe to run again; it updates what is already there.
--
-- What it allows with the public (anon / publishable) key that ships in the page:
--   * anyone can upload a JPEG (max 2 MB) into the "selfies" bucket, named <date>/<uuid>.jpg
--   * anyone can add one row per photo and read the rows that are not hidden
--   * nobody can edit or delete through the API, except removing their own post with the
--     secret token their browser kept (remove_selfie)
--   * at most 30 posts a minute and 3000 posts in total, so the wall can't be flooded
-- Organisers hide a post in Table Editor > selfies > tick "hidden".

create extension if not exists pgcrypto with schema extensions;

-- Posts ------------------------------------------------------------------------------
create table if not exists public.selfies (
  id          uuid primary key,
  path        text not null unique check (path ~ '^\d{4}-\d{2}-\d{2}/[0-9a-f-]{36}\.jpg$'),
  thumb_path  text not null unique check (thumb_path ~ '^\d{4}-\d{2}-\d{2}/[0-9a-f-]{36}_t\.jpg$'),
  caption     text not null default '' check (char_length(caption) <= 100),
  owner_hash  text not null check (owner_hash ~ '^[0-9a-f]{64}$'),
  hidden      boolean not null default false,
  created_at  timestamptz not null default now()
);
comment on table public.selfies is 'Selfie wall posts. Tick "hidden" to take a post off the wall.';

alter table public.selfies enable row level security;

drop policy if exists "Anyone can see posts that are not hidden" on public.selfies;
create policy "Anyone can see posts that are not hidden" on public.selfies
  for select to anon, authenticated using (hidden = false);

drop policy if exists "Anyone can add a post" on public.selfies;
create policy "Anyone can add a post" on public.selfies
  for insert to anon, authenticated with check (hidden = false);

-- Column rights: the public key never reads owner_hash or sets hidden/created_at.
revoke all on public.selfies from anon, authenticated;
grant select (id, path, thumb_path, caption, created_at) on public.selfies to anon, authenticated;
grant insert (id, path, thumb_path, caption, owner_hash) on public.selfies to anon, authenticated;

-- Flood protection ---------------------------------------------------------------------
create or replace function public.selfies_limit() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from public.selfies where created_at > now() - interval '1 minute') >= 30 then
    raise exception 'Too many posts right now. Please try again in a minute.';
  end if;
  if (select count(*) from public.selfies) >= 3000 then
    raise exception 'The selfie wall is full.';
  end if;
  return new;
end $$;
revoke all on function public.selfies_limit() from public, anon, authenticated;

drop trigger if exists selfies_limit on public.selfies;
create trigger selfies_limit before insert on public.selfies
  for each row execute function public.selfies_limit();

-- Remove your own post (hides it) with the token your browser kept ------------------------
create or replace function public.remove_selfie(p_id uuid, p_token text) returns boolean
language sql security definer set search_path = public, extensions as $$
  with done as (
    update public.selfies set hidden = true
    where id = p_id and owner_hash = encode(digest(p_token, 'sha256'), 'hex')
    returning 1
  )
  select exists (select 1 from done);
$$;
revoke all on function public.remove_selfie(uuid, text) from public;
grant execute on function public.remove_selfie(uuid, text) to anon, authenticated;

-- Photo storage --------------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('selfies', 'selfies', true, 2097152, array['image/jpeg'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Anyone can upload a selfie photo" on storage.objects;
create policy "Anyone can upload a selfie photo" on storage.objects
  for insert to anon, authenticated
  with check (
    bucket_id = 'selfies'
    and name ~ '^\d{4}-\d{2}-\d{2}/[0-9a-f-]{36}(_t)?\.jpg$'
  );
