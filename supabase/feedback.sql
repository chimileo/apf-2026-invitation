-- Feedback for the Annual Planning Forum 2026 invitation, shown to everyone on the site.
-- Run in the selfie wall's project (apf-2026-selfies): Dashboard > SQL Editor > New query >
-- paste > Run. Safe to run again; it updates what is already there.
--
-- What the public (publishable) key that ships in the page can do:
--   * send a reply: ratings (overall, the AI sessions, the other sessions), one thing they plan to
--     apply from the AI sessions, the most valuable session, improvements and additional comments
--     (a reply cannot be completely empty). day1-day3 and next_topics are from the first version.
--   * read every reply that organisers have not hidden (but never the "device" column)
--   * nothing else: replies cannot be changed or deleted through the API
--   * replies close at the end of 31 December 2026 (Bhutan time); at most 60 a minute and 2000
--     in total, so the table can't be flooded
-- Organisers take a reply off the site in Table Editor > feedback > tick "hidden", and export
-- everything with Export > CSV. "device" is a random id the browser keeps, only to spot the same
-- phone sending twice.

create table if not exists public.feedback (
  id           uuid primary key default gen_random_uuid(),
  device       uuid not null,
  overall      smallint check (overall between 1 and 5),
  day1         smallint check (day1 between 1 and 5),
  day2         smallint check (day2 between 1 and 5),
  day3         smallint check (day3 between 1 and 5),
  best_session text not null default '' check (char_length(best_session) <= 200),
  improve      text not null default '' check (char_length(improve) <= 1000),
  next_topics  text not null default '' check (char_length(next_topics) <= 1000),
  comment      text not null default '' check (char_length(comment) <= 1000),
  ai_rating    smallint check (ai_rating between 1 and 5),
  sessions_rating smallint check (sessions_rating between 1 and 5),
  ai_apply     text not null default '' check (char_length(ai_apply) <= 1000),
  hidden       boolean not null default false,
  created_at   timestamptz not null default now()
);
-- Added on 2026-12-02: "hidden" when the organisers made feedback visible to everyone, then a free
-- comment, with the rating no longer required.
alter table public.feedback add column if not exists hidden boolean not null default false;
alter table public.feedback add column if not exists comment text not null default '' check (char_length(comment) <= 1000);
alter table public.feedback alter column overall drop not null;
-- Added on 2026-12-02 with OCASC's final questions: ratings for the AI sessions and the other sessions,
-- and one thing participants plan to apply.
alter table public.feedback add column if not exists ai_rating smallint check (ai_rating between 1 and 5);
alter table public.feedback add column if not exists sessions_rating smallint check (sessions_rating between 1 and 5);
alter table public.feedback add column if not exists ai_apply text not null default '' check (char_length(ai_apply) <= 1000);
alter table public.feedback drop constraint if exists feedback_not_empty;
alter table public.feedback add constraint feedback_not_empty check (
  overall is not null or ai_rating is not null or sessions_rating is not null
  or char_length(comment) > 0 or char_length(improve) > 0 or char_length(ai_apply) > 0
  or char_length(next_topics) > 0 or char_length(best_session) > 0);
comment on table public.feedback is 'Forum feedback from the invitation site, shown to everyone. Tick "hidden" to take a reply off the site.';

alter table public.feedback enable row level security;

drop policy if exists "Anyone can send feedback until it closes" on public.feedback;
create policy "Anyone can send feedback until it closes" on public.feedback
  for insert to anon, authenticated with check (now() < '2027-01-01T00:00:00+06:00');

drop policy if exists "Anyone can read feedback that is not hidden" on public.feedback;
create policy "Anyone can read feedback that is not hidden" on public.feedback
  for select to anon, authenticated using (hidden = false);

-- Column rights: the public key never reads "device" or sets "hidden"/"created_at".
revoke all on public.feedback from anon, authenticated;
grant insert (device, overall, day1, day2, day3, best_session, improve, next_topics, comment, ai_rating, sessions_rating, ai_apply) on public.feedback to anon, authenticated;
grant select (id, overall, day1, day2, day3, best_session, improve, next_topics, comment, ai_rating, sessions_rating, ai_apply, created_at) on public.feedback to anon, authenticated;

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
