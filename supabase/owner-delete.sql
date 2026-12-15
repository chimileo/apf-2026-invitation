-- Owner-only Delete on the selfie wall (added 2026-12-15 at the owner's request: "delete buttons on
-- the wall but others shouldn't be able to delete, only me").
-- Run in the selfie wall's project (apf-2026-selfies): Dashboard > SQL Editor > New query > Run,
-- after setup.sql. Safe to run again.
--
-- The owner has a private link (…/#owner=CODE), kept only in a file on the owner's computer. Only the
-- code's SHA-256 fingerprint is stored here, so the code is never in the database or this repository.
-- With the code, the public key can take any photo off the wall (and put it back); without it,
-- nothing changes. Delete hides the post (hidden = true), so it can be undone; the photo files stay
-- in storage until the owner asks for them to be deleted for good.
--
-- Add a code (in the SQL editor, never in this file):
--   insert into public.wall_owner (code_hash, note) values ('<sha-256 of the code, hex>', 'owner');
-- Stop a code working: delete its row from public.wall_owner.

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.wall_owner (
  code_hash  text primary key check (code_hash ~ '^[0-9a-f]{64}$'),
  note       text not null default '',
  created_at timestamptz not null default now()
);
comment on table public.wall_owner is 'Fingerprints of owner codes for Delete on the selfie wall. Delete a row to stop that code working.';
alter table public.wall_owner enable row level security;
revoke all on public.wall_owner from anon, authenticated;

create or replace function public.is_wall_owner(p_code text) returns boolean
language sql stable security definer set search_path = public, extensions as $$
  select exists (select 1 from public.wall_owner where code_hash = encode(digest(coalesce(p_code, ''), 'sha256'), 'hex'));
$$;
revoke all on function public.is_wall_owner(text) from public, anon, authenticated;
grant execute on function public.is_wall_owner(text) to anon, authenticated;

-- Hide (p_hidden = true) or bring back (false) one photo. Returns true when it changed a row.
create or replace function public.owner_hide_selfie(p_code text, p_id uuid, p_hidden boolean default true) returns boolean
language plpgsql security definer set search_path = public, extensions as $$
begin
  if not public.is_wall_owner(p_code) then
    return false;
  end if;
  update public.selfies set hidden = p_hidden where id = p_id;
  return found;
end $$;
revoke all on function public.owner_hide_selfie(text, uuid, boolean) from public, anon, authenticated;
grant execute on function public.owner_hide_selfie(text, uuid, boolean) to anon, authenticated;
