-- Moderator mode was removed on 2026-12-04 at the owner's request. Instead of a moderator code on
-- the site, the owner asks their Claude to take posts off (or put them back) in the Supabase
-- dashboard: tick or untick "hidden" in Table Editor > selfies or feedback, or the same in SQL.
-- This drops the moderator codes and the two functions that checked them. Run once in the SQL
-- editor; safe to run again. (moderate.sql, which added them, is in the git history.)
drop function if exists public.moderate(text, text, uuid, boolean);
drop function if exists public.is_moderator(text);
drop table if exists public.moderators;
