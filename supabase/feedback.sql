-- Feedback form for the Annual Planning Forum 2026 invitation.
-- Run once in the selfie wall's project (apf-2026-selfies): Dashboard > SQL Editor > New query >
-- paste > Run. Safe to run again.
--
-- What the public (publishable) key that ships in the page can do:
--   * send a reply: an overall rating, optional ratings for each day, the most useful session
--     and two short comments
--   * nothing else: replies cannot be read, changed or deleted through the API. Organisers read
--     them in Table Editor > feedback (Export to CSV).
--   * replies close at the end of 31 December 2026 (Bhutan time); at most 60 a minute and 2000
--     in total, so the table can't be flooded
-- "device" is a random id the browser keeps, only to spot the same phone sending twice.

create table if not exists public.feedback (
  id           uuid primary key default gen_random_uuid(),
  device       uuid not null,
  overall      smallint not null check (overall between 1 and 5),
  day1         smallint check (day1 between 1 and 5),
  day2         smallint check (day2 between 1 and 5),
  day3         smallint check (day3 between 1 and 5),
  best_session text not null default '' check (char_length(best_session) <= 200),
  improve      text not null default '' check (char_length(improve) <= 1000),
  next_topics  text not null default '' check (char_length(next_topics) <= 1000),
  created_at   timestamptz not null default now()
);
comment on table public.feedback is 'Anonymous Forum feedback from the invitation site. Not readable by the public key.';

alter table public.feedback enable row level security;

drop policy if exists "Anyone can send feedback until it closes" on public.feedback;
create policy "Anyone can send feedback until it closes" on public.feedback
  for insert to anon, authenticated with check (now() < '2027-01-01T00:00:00+06:00');

revoke all on public.feedback from anon, authenticated;
grant insert (device, overall, day1, day2, day3, best_session, improve, next_topics) on public.feedback to anon, authenticated;

create or replace function public.feedback_limit() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from public.feedback where created_at > now() - interval '1 minute') >= 60 then
    raise exception 'Too many replies right now. Please try again in a minute.';
  end if;
  if (select count(*) from public.feedback) >= 2000 then
    raise exception 'Feedback is closed.';
  end if;
  return new;
end $$;
revoke all on function public.feedback_limit() from public, anon, authenticated;

drop trigger if exists feedback_limit on public.feedback;
create trigger feedback_limit before insert on public.feedback
  for each row execute function public.feedback_limit();
