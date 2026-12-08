-- Moderator for the selfie wall (added 2026-12-02 at OCASC's request, removed on 2026-12-04, and
-- brought back on 2026-12-08 for the owner only; the site uses it for selfies). Run in the selfie
-- wall's project (apf-2026-selfies): Dashboard > SQL Editor > New query > paste > Run, after
-- setup.sql and feedback.sql. Safe to run again.
--
-- The owner gets a moderator code. Only its SHA-256 fingerprint is stored here, so
-- the code itself is never in the database or in this repository. With the code, the public key can
-- take any photo or feedback reply off the site (and put it back); without it, nothing changes.
--
-- Add a code (do this in the SQL editor, never in this file; the code is upper-case letters and
-- digits with the dashes removed):
--   insert into public.moderators (code_hash, note)
--   values (encode(extensions.digest('THECODEWITHOUTDASHES', 'sha256'), 'hex'), 'who it is for');
-- Stop a code working: delete its row from public.moderators.

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.moderators (
  code_hash  text primary key check (code_hash ~ '^[0-9a-f]{64}$'),
  note       text not null default '',
  created_at timestamptz not null default now()
);
comment on table public.moderators is 'Fingerprints of moderator codes. Delete a row to stop that code working.';
alter table public.moderators enable row level security;
revoke all on public.moderators from anon, authenticated;

create or replace function public.is_moderator(p_code text) returns boolean
language sql stable security definer set search_path = public, extensions as $$
  select exists (select 1 from public.moderators where code_hash = encode(digest(coalesce(p_code, ''), 'sha256'), 'hex'));
$$;
revoke all on function public.is_moderator(text) from public;
grant execute on function public.is_moderator(text) to anon, authenticated;

-- Hide (p_hidden = true) or bring back (false) one photo or reply. Returns true when it changed a row.
create or replace function public.moderate(p_code text, p_kind text, p_id uuid, p_hidden boolean default true) returns boolean
language plpgsql security definer set search_path = public, extensions as $$
begin
  if not public.is_moderator(p_code) then
    return false;
  end if;
  if p_kind = 'selfie' then
    update public.selfies set hidden = p_hidden where id = p_id;
  elsif p_kind = 'feedback' then
    update public.feedback set hidden = p_hidden where id = p_id;
  else
    return false;
  end if;
  return found;
end $$;
revoke all on function public.moderate(text, text, uuid, boolean) from public;
grant execute on function public.moderate(text, text, uuid, boolean) to anon, authenticated;
