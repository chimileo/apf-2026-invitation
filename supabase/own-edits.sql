-- Participants change or remove their own feedback reply, and change the caption or the photo on
-- their own selfie (added 2026-12-04). Run in the selfie wall's project (apf-2026-selfies) after setup.sql,
-- feedback.sql and moderate.sql: Dashboard > SQL Editor > New query > paste > Run. Safe to run again.
--
-- How ownership works (the same as Remove on the selfie wall since the start): when someone sends a
-- reply or posts a photo, their browser makes a secret token, keeps it, and sends only its SHA-256
-- fingerprint ("owner_hash"). The functions below change a row only when given the token that
-- matches. The public key can't read owner_hash or update rows directly, so nobody else can change
-- someone's reply or caption. The moderator (moderate.sql) can still hide or bring back anything.
-- Replies sent before this have no owner_hash, so they can't be changed through the site.

create extension if not exists pgcrypto with schema extensions;

alter table public.feedback add column if not exists owner_hash text check (owner_hash ~ '^[0-9a-f]{64}$');
alter table public.feedback add column if not exists edited_at timestamptz;
-- The browser picks the reply's id (so it knows which reply is its own) and sends the fingerprint.
grant insert (id, owner_hash) on public.feedback to anon, authenticated;
grant select (edited_at) on public.feedback to anon, authenticated;

-- Change your own reply until feedback closes. Returns true when it changed the reply.
create or replace function public.edit_feedback(p_id uuid, p_token text, p_overall int, p_ai_rating int, p_sessions_rating int,
  p_ai_apply text, p_best_session text, p_improve text, p_comment text) returns boolean
language plpgsql security definer set search_path = public, extensions as $$
begin
  if now() >= '2027-01-01T00:00:00+06:00' then
    return false;
  end if;
  update public.feedback set
    overall = p_overall, ai_rating = p_ai_rating, sessions_rating = p_sessions_rating,
    ai_apply = coalesce(p_ai_apply, ''), best_session = coalesce(p_best_session, ''),
    improve = coalesce(p_improve, ''), comment = coalesce(p_comment, ''), edited_at = now()
  where id = p_id and hidden = false and owner_hash = encode(digest(coalesce(p_token, ''), 'sha256'), 'hex');
  return found;
end $$;
revoke all on function public.edit_feedback(uuid, text, int, int, int, text, text, text, text) from public;
grant execute on function public.edit_feedback(uuid, text, int, int, int, text, text, text, text) to anon, authenticated;

-- Take your own reply off the site (it is hidden, as the moderator does).
create or replace function public.remove_feedback(p_id uuid, p_token text) returns boolean
language sql security definer set search_path = public, extensions as $$
  with done as (
    update public.feedback set hidden = true
    where id = p_id and owner_hash = encode(digest(coalesce(p_token, ''), 'sha256'), 'hex')
    returning 1)
  select exists (select 1 from done);
$$;
revoke all on function public.remove_feedback(uuid, text) from public;
grant execute on function public.remove_feedback(uuid, text) to anon, authenticated;

-- Change the caption on your own photo.
create or replace function public.edit_selfie(p_id uuid, p_token text, p_caption text) returns boolean
language sql security definer set search_path = public, extensions as $$
  with done as (
    update public.selfies set caption = left(btrim(regexp_replace(coalesce(p_caption, ''), '[[:cntrl:]]', ' ', 'g')), 100)
    where id = p_id and hidden = false and owner_hash = encode(digest(coalesce(p_token, ''), 'sha256'), 'hex')
    returning 1)
  select exists (select 1 from done);
$$;
revoke all on function public.edit_selfie(uuid, text, text) from public;
grant execute on function public.edit_selfie(uuid, text, text) to anon, authenticated;

-- Change the photo on your own post: the browser uploads the new photo and thumbnail first (new
-- file names), then points the post at them. Only files uploaded in the last 30 minutes count, so
-- a post can't be pointed at an older photo. The old files stay in storage, no longer shown.
create or replace function public.replace_selfie(p_id uuid, p_token text, p_path text, p_thumb_path text, p_caption text) returns boolean
language sql security definer set search_path = public, extensions as $$
  with done as (
    update public.selfies set path = p_path, thumb_path = p_thumb_path,
      caption = left(btrim(regexp_replace(coalesce(p_caption, ''), '[[:cntrl:]]', ' ', 'g')), 100)
    where id = p_id and hidden = false and owner_hash = encode(digest(coalesce(p_token, ''), 'sha256'), 'hex')
      and exists (select 1 from storage.objects o where o.bucket_id = 'selfies' and o.name = p_path and o.created_at > now() - interval '30 minutes')
      and exists (select 1 from storage.objects o where o.bucket_id = 'selfies' and o.name = p_thumb_path and o.created_at > now() - interval '30 minutes')
    returning 1)
  select exists (select 1 from done);
$$;
revoke all on function public.replace_selfie(uuid, text, text, text, text) from public;
grant execute on function public.replace_selfie(uuid, text, text, text, text) to anon, authenticated;
