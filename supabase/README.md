# Shared selfie wall (Supabase)

The public website stores selfies in a small Supabase project, separate from any other app.
Until `supabaseUrl` and `supabaseKey` are filled in, the site still works: guests frame a
selfie and save or share it from their phone, but nothing is posted.

## Set it up (about 10 minutes, free plan, no card)

1. Sign in at https://supabase.com and create a **new project**, for example `apf-2026-selfies`.
   Choose the Singapore region (closest to Bhutan). Keep the database password somewhere safe;
   the site never needs it.
2. Open **SQL Editor → New query**, paste all of [`setup.sql`](setup.sql), and click **Run**.
   It should finish with "Success. No rows returned".
3. Open **Project Settings → API** (or **API Keys**) and copy:
   - the **Project URL**, like `https://abcdefghijklmnop.supabase.co`
   - the **publishable** key (`sb_publishable_…`), or on older projects the **anon public** key.
   Never use the `service_role` or secret key: it would give anyone full control.
4. Put both values in `EVENT.supabaseUrl` and `EVENT.supabaseKey` in `src/invitation.html` and
   open a pull request. Both are public by design: the page needs them, and the rules in
   `setup.sql` limit what they can do.

## Looking after the wall

- **Hide a post:** Table Editor → `selfies` → tick `hidden` on that row. It disappears from the
  wall within a minute. To delete the photo file as well, find its `path` under Storage → `selfies`.
- **People can remove their own post** from the same phone or computer they posted from.
- **Limits:** 30 posts a minute, 3000 in total, JPEG only, 2 MB per file. Each post is about
  200 KB (a photo plus a small preview), well inside the free plan's 1 GB of storage.
- **Keeping it awake:** free projects pause after a week with no visits. The
  `Keep the selfie wall awake` workflow in `.github/workflows/keepalive.yml` visits it once a day.
- **After the Forum:** download what you want to keep, then pause or delete the project.

## Feedback

The same project holds the Forum feedback (`feedback.sql`, first run on 2026-12-01 and updated on
2026-12-02, when the organisers made replies visible to everyone). The form is the third page of
the site, after the Agenda, and is open until the end of December (Bhutan time). Replies are anonymous and appear on
the site for everyone, newest first.

- **Take a reply off the site:** Table Editor → `feedback` → tick `hidden` on that row.
- **Download all replies:** Table Editor → `feedback` → Export → CSV.
- **What a reply holds** (OCASC's questions, 2026-12-02): `overall` (1–5), `ai_rating` (1–5) and
  `ai_apply` (one thing they plan to apply), `sessions_rating` (1–5, all other sessions) and
  `best_session`, `improve`, and `comment` (additional comments). Any one answer is enough; a
  completely empty reply is refused. `day1`–`day3` and `next_topics` are from the first form.
  Run `feedback.sql` again after pulling this change: the page reads the new columns.
- **What the public key can do:** add a reply and read the replies that are not hidden. It can't
  change or delete replies, or read the `device` column (a random id per browser, used only to
  spot the same phone sending twice).
- **Limits:** 60 replies a minute, 2000 in total; the database stops accepting replies after
  31 December 2026 (Bhutan time).

## Moderator (the owner only)

`moderate.sql` lets the owner take any photo off the selfie wall from their phone: they open the site
with `?moderator` at the end of the address, enter the moderator code once, and Remove appears on
every photo. Only the code's fingerprint is stored (table `moderators`); the code itself is kept by
the owner, outside this repository. (It was first added on 2026-12-02, removed on 2026-12-04 and
brought back for selfies on 2026-12-08.)

- **Set, change or withdraw the code:** the owner adds it in the SQL editor as shown at the top of
  `moderate.sql`; delete its row in `moderators` to stop it working, also on phones that were signed in.
- **Bring a removed photo back:** tap Undo right after removing; later, untick `hidden` in Table
  Editor → `selfies`. Feedback replies are taken off by ticking `hidden` in Table Editor → `feedback`.

## Own posts

`own-edits.sql` (run on 2026-12-04) lets each participant change or remove their own feedback reply
and change the photo or caption on their own selfie, from the browser they posted from. Nobody else
can change them (the owner can still remove any photo, or hide anything in the dashboard). A changed photo leaves its old files in
Storage → `selfies`, no longer shown; delete them there if you want the space back.
