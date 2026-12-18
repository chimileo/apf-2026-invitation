# Annual Planning Forum 2026 invitation

Public invitation website for the Annual Planning Forum 2026 for Planning Officers.
Two people work on this repository, each with their own Claude. Neither Claude can
see the other's conversations, so anything the next person needs to know goes in
this file or in the pull request description.

Live site: https://invitation-to-annual-planning-forum.pages.dev/ (Cloudflare Pages builds `main`
with `python3 build.py` into `_site`; security headers come from `public/_headers`). The old address https://chimileo.github.io/apf-2026-invitation/ is a GitHub Pages
forwarding page (`build.py --forward-to`, run by `.github/workflows/pages.yml`) so shared links keep working.

## Confirmed facts (do not change without the organisers)

- Event: Annual Planning Forum 2026, for Planning Officers.
- Dates: Sunday 13 to Tuesday 15 December 2026 (three days). Registration from 09:00 on the 13th,
  close at 17:00 on the 15th (Bhutan time, UTC+6). Changed from 7–11 December on 2026-11-30;
  the closing time moved to 17:30 with the revised agenda of 2026-12-02 and back to 17:00 with
  the agenda of 2026-12-07. Day 1 ends latest (17:15), so the daily calendar entries run to 17:15.
- Theme: “Mid-course Reflections: Repositioning PPDs for the Second Half of the 13th FYP”.
- Venue: Tashi Namgay Grand, Phuentsholing, Chhukha Dzongkhag.
- Host: Office of Cabinet Affairs and Strategic Coordination (OCASC).
- Opening dinner: Sunday 13 December, 6:30 PM at the venue, for all participants (added
  2026-12-02; in `AGENDA` Day 1 and the details list).
- Invitation page (2026-12-08, the owner): no "With warm regards" sign-off. The line above the
  title ("The Office of Cabinet Affairs and Strategic Coordination (OCASC) presents", earlier
  "requests your presence at the") was removed on 2026-12-09 at the owner's request; OCASC
  still shows as Host in the details panel, and `EVENT.hostLong` stays for the calendar file. The owner also removed the dates-and-venue line under the theme (the details
  panel has them), the "to go" under the countdown, the "Give feedback" button and the calendar
  buttons (Google Calendar, Apple / Outlook). `build.py` still writes `apf-2026.ics`, unlinked.
- Dress: "National dress" only. The organisers asked not to mention kabney or rachu.
- Writing style the organisers asked for (2026-11-30): officers don't want explanations.
  Keep labels and messages short, no explanatory paragraphs or how-to boxes; add text only
  when it is essential (dates, venue, agenda, consent, credits).
- Dzongkha greeting: སྐུ་གཟུགས་བཟང་པོ་ལགས། (spelling given by OCASC). Farewell: བཀྲ་ཤིས་བདེ་ལེགས།
  Do not "correct" Dzongkha text; ask a Dzongkha speaker first.
- The agenda in `AGENDA` comes from OCASC's draft agenda (a Google Doc kept by the organisers).
  It is still a draft, so keep the "draft programme" wording until OCASC confirms it.
  Last updated from the doc on 2026-12-07: Day 1 lunch 12:30–14:00 and no "National level"
  session; Day 3 has no Diamond Strategy session, the human capital plan 14:00–14:45, the fishbowl
  14:45–15:00 and 15:15–16:30, way forward 16:30–16:50, closing 16:50–17:00 (the doc's closing lead
  "UNDPDG, OCASC" is shown as OCASC). A session split by a break repeats with "(continued)", which
  the feedback form's session list leaves out.
  Updated again from the doc on 2026-12-09: Day 1 "Where are we right now?" is the state of the nation
  (Sangay Phuntsho, DMDF, MoF, with SPD, OCASC); the Economic Cluster session adds "10X" and no longer
  names MoICE; Day 2 recap by DG, OCASC; guest speakers' titles added; and an untimed Day 2 item,
  "Other ongoing initiatives", after the PPD session.
  Updated again from the doc on 2026-12-12: sessions now list their parts with start times, one per
  line in the detail (`.s-detail` has `white-space: pre-line`, so "\n" in a detail starts a line).
  Day 1 "Where are we right now?" 11:45–13:00 and lunch 13:00–14:00; Day 2 lunch 12:30–14:00, human
  resources 14:00–14:45, discipline of action 14:45–15:30, role of PPDs 15:45–16:00, other ongoing
  initiatives 16:00–16:45 (OCASC); Day 3 "Voices of Planning Officers" led by DG, OCASC, no
  "fishbowl" in the title. The doc's Social Cluster parts are 15:00–15:20 and 15:30–15:45 (shown as
  given).
  Updated again from the doc on 2026-12-15: the Prime Minister's address moved from Day 1 (09:40–10:00)
  to Day 3, 14:00–14:30, and the human capital plan session is now 14:30–14:45. Day 1 now has no item
  between the opening (09:30–09:40) and the keynote (10:00), as in the doc. Guest speakers are shown by name (see Leads below);
  OCASC's own presenters are shown by office, and "TBC" names become the role (e.g. "Guest speaker").
- Look (2026-12-01): OCASC's logo file sets the theme. Colours navy #14264A, gold #D9A62B and cream
  #F8F1E3, type Montserrat, gold cloud scrolls; a little maroon and green from the emblem keep it
  Bhutanese. The logo is the Royal Government emblem (`public/brand/emblem.png`, from that file)
  above ANNUAL / PLANNING / FORUM / 2026, drawn as SVG on the book cover.
- Selfie frame: "ANNUAL PLANNING FORUM 2026", the dates (13–15 December 2026) and the venue
  (Tashi Namgay Grand, Phuentsholing). No Dzongkha line, no "for Planning Officers". The entrance must not say "cordially invited".
- Leads: on 2026-12-08 the owner asked for the guest speakers' names from the doc (Dr. Jeffrey D.
  Sachs, Columbia University; Jagjeet Sareen, Dalberg; Yeshey Lhendup, DMDF, MoF; Adrian Kogl,
  Pelsung; the doc spells Sachs "Jeffery") and for the RCSC session's lead to stay blank (the doc of 2026-12-09 says "Guest Presenter: RCSC";
  still blank until the owner says otherwise). Everyone
  else is shown by office or role (OCASC, DG OCASC, SPD OCASC and so on). Nothing marked TBC;
  leave the lead empty rather than guess.

## Layout

- `src/invitation.html` is the master page: all HTML, CSS and JavaScript in one file.
  Edit this, never `_site/`.
  - Event details live in the `EVENT` object near the top of the `<script>`.
  - The programme is the `AGENDA` array right after it. Each day has `date`, `dow`, `num`,
    `theme` (short, for the tab), `title`, `about` and `items`; each item is
    `[start, end, title, detail, type, lead]`, where type is one of Arrival, Ceremony, Plenary,
    Working session, Field visit, Break, Social. The day tabs and weekday chips are sized for
    three days (`repeat(3, …)` in `.days` and `.weekdays`); change both if the day count changes.
- `src/head.html` is the public `<head>`: page title, favicon, link-preview (Open Graph) tags
  and the robots `noindex` tag. If the site moves to a new address, update `og:url` and
  `og:image` here (the calendar file takes its link from `og:url`).
- `public/fonts/` holds self-hosted copies of the three Google Fonts, Montserrat, Spectral and
  Jomolhari (OFL licences included).
  `build.py` swaps the page's Google Fonts links for `fonts/fonts.css` on the public site;
  claude.ai keeps loading them from Google. Re-run `python tools/fetch_fonts.py` only if the
  font families change.
- `supabase/` has the database setup for the public selfie wall and how to run it. The live
  project is `apf-2026-selfies` (ref `ideatzqzxzvycomnvcgr`, Singapore, free plan) in the
  owner's Supabase organisation; `setup.sql` was run there on 2026-11-30. Only the owner can
  open its dashboard.
- `public/og.jpg` is the link-preview picture: a 1200×630 screenshot of the closed book. Retake it
  when the cover changes (dates, venue), e.g. with
  `msedge --headless=new --window-size=1200,630 --virtual-time-budget=4000 --screenshot=og.png http://localhost:8000/`.
- `public/` is copied to the site as is (link-preview picture, emblem, sound, fonts).
- `build.py` joins head + page into `_site/index.html`, uses the bundled
  fonts, and writes `_site/apf-2026.ics` (one calendar entry per Forum day) from `EVENT`
  (`startUtc`, `dayEndUtc`, `days`, venue, host). It fails the build on mistakes, so run it
  before opening a pull request.
- `.github/workflows/pages.yml` runs the build on every pull request and deploys `main`
  to GitHub Pages about a minute after a merge.

## Preview locally

```
python build.py
python -m http.server 8000 --directory _site
```

Then open http://localhost:8000. Check the book entrance, every section, and a phone
width (375 px) before asking for review.

## How we work together

- Never push straight to `main`. Make a branch, push it, open a pull request, and let the
  other person review it. `main` is protected: it needs one approval and a passing build.
- Keep pull requests small and say in the description what changed and why.
- Pull `main` before starting work so you are not editing an old copy.
- Commit with your GitHub noreply email (Settings > Emails), never a personal or work
  email: this repository and its whole history are public.

## Rules for the page

- Everything committed here is public and stays in the git history even after deletion.
  No personal details (emails, phone numbers, ID numbers), no internal documents.
- Keep the `noindex` robots tag in `src/head.html` (the organisers asked for it; `build.py` enforces it).
- The same `src/invitation.html` is also published to a private claude.ai artifact, so:
  - no `<!doctype>`, `<html>`, `<head>` or `<body>` tags in it (`build.py` enforces this);
  - no new external scripts, stylesheets, images or fetches to other sites. Only Google Fonts
    is loaded from outside. Draw graphics inline (SVG/canvas) or put files in `public/`
    (files the page uses must also be published alongside the claude.ai artifact);
  - no `alert()`, `confirm()` or `prompt()`; build confirmations into the page.
- The page runs in two modes. When `window.claude` exists (claude.ai), the selfie wall uses
  claude.ai storage. On the public site it does not exist:
  - Selfies: guests frame a photo (drag to move, Zoom slider), then share it, save it, or post
    it. Posting goes to the Supabase project in `EVENT.supabaseUrl` / `EVENT.supabaseKey`
    (`PublicWall` in the script); with those empty, posting is hidden and nothing is stored.
    The organisers chose: posts appear immediately, caption only (no names), with a consent
    tick box. Organisers hide posts in the Supabase dashboard; a guest can remove their own
    post from the browser they posted from. Only the publishable/anon key may go in the page,
    never a service_role or secret key.
  - On iPhones, Save shows the picture to press and hold (downloads would land in Files),
    and Share is labelled "Save or share".
  - Every photo on the wall opens in a viewer with Save / Share, so
    guests can keep anyone's photo, not just their own. Since 2026-12-15 (the owner's request) the viewer swipes
    through the whole wall: drag the photo sideways (or use the ‹ › arrows, arrow keys or a two-finger
    trackpad swipe, one photo per swipe) and the next
    one slides in, with a "2 / 60" count (`Lightbox.openGallery`); it stops at the first and last photo.
    Zoom (2026-12-15, the owner's request): pinch with two fingers or double-tap (double-click) to zoom
    in up to 4x and back; while zoomed, one finger or the mouse moves around the photo instead of
    swiping; on laptops a trackpad pinch (Safari's gesture events, or Ctrl + scroll) zooms and two
    fingers move around. A new photo always opens unzoomed.
    Uploads closed (2026-12-18, the owner's request): after `EVENT.selfiesUntil` the site hides Take a
    selfie, Upload a photo, the header camera, the floating Add a selfie button and Change photo, and
    shows "Photo uploads have closed. Thank you." Viewing, saving, Edit caption and Remove still work.
    Site only: the database still accepts photos (the owner chose not to add a rule). Right after posting, the status line
    offers "Undo"; later, "Remove" sits under the guest's own photos (same browser only,
    because the removal token lives in that browser's storage).
  - "Add a selfie" (the camera button in the header, or a floating button on older browsers)
    opens the phone's camera/gallery picker from anywhere.
- The book greets every visit (the organisers chose an entrance on every visit on 2026-11-30, and a
  book instead of the door on 2026-12-01). Every visit starts with the book and opens on the
  Invitation page, even from a link ending in `#agenda` and the like (on 2026-12-08 the owner found
  such a link jumped straight to the Agenda, so section links no longer skip the book; share the
  plain address). (The "See the entrance again" button was on the Farewell page, removed on
  2026-12-04.) One tap on
  the cover opens the invitation, as the owner described it on 2026-12-07: the small book's cover
  turns open in place (`is-opening`), light blooms from the opened page (`.b-light`, with soft rays
  turning behind the book, `.b-rays`), the view zooms into the bright page until the screen is all
  light (`is-zooming`, `.ent-flash`), then the site fades and zooms in out of it (`.site-in`). The
  owner turned down a whole-screen page turn and the cover growing straight into the site. Everyone
  sees the cover turn (2026-12-09: the owner saw it open with no turn on some devices; those had
  animations turned off, which used to skip the turn). The turn is a keyframe animation (`coverOpen`),
  not a transition, so it always plays from shut; with reduced motion only the zoom is left out and
  the light fades in. The opened page is blank: the owner removed the "Welcome to
  the Annual Planning Forum 2026" page on 2026-12-07 (restore it from the commit before "Open the
  invitation with one tap").
  The organisers removed an extra "Invitation" title page on 2026-12-02. A maroon ribbon marker hangs from the book. The organisers
  removed the Dzongkha greeting page on 2026-12-02; always say "Annual Planning Forum", never just
  "Planning Forum". Sound: `public/sound/page-turn.mp3` (the entrance: played as the cover opens),
  synthesised by `tools/page-turn-sound.html` and converted with `tools/wav_to_mp3.py`, played by an
  `<audio>` element so it plays at media volume and with an iPhone's silent switch on. Turning the
  reading book's pages is silent: the organisers said on 2026-12-02 that a sound on every page is
  not needed (there was a `page-flip.mp3` before that). The opening's timing
  is `ZOOM_AT`, `REVEAL_AT` and `FADE` in `Entrance`, with the `is-opening`/`is-zooming` transitions. The cover turns in 1.8 s at an even pace (the owner found 1 s too fast on 2026-12-07). The organisers asked for
  no door sound and no bell. A real lingm (Bhutanese bamboo flute) was wanted earlier but is on
  hold: no openly licensed recording exists (RTB45's Freesound "Thimphu Musical Instrument Market"
  is tagged lingm but is a jaling; Shejun Agency's recordings need their permission).
- The reading book (2026-12-02, the organisers asked for less scrolling and a book feel): on modern
  browsers (`MODERN`) the site is a book of pages inside a navy cover board instead of one long
  scroll. The pages are the children of `#rbPages` with class `page`, in order: Invitation, Agenda,
  Feedback, Venue and Selfie wall (the owner moved Feedback between Agenda and Venue on 2026-12-08). The owner removed the navy "Farewell" back page (the old footer,
  with "See the entrance again") on 2026-12-04; restore it from the commit before "Remove the
  Farewell page" if they want it back. `BookNav` in the
  script turns pages with a page-flip animation (no sound) from the menu tabs, the pager under the
  page, the folded corner, a sideways swipe or the arrow keys; long pages scroll inside. Each page
  has a running head and a page number from its `data-name` and `data-folio`. The address shows
  `#agenda` and so on, except on the first page; any reload starts again with the entrance. The
  header has an "Add a selfie" camera button (the floating selfie button is only used on older
  browsers); the sound on/off button is on the entrance. Older browsers get the plain scrolling page with no book.
  Since 2026-12-04 the book fills the whole window on laptops and phones (the owner saw cream bands
  either side on a laptop): no width cap on `.rb-frame`, a full-width header, page content up to
  1320 px, and `100dvh` height where supported.
- Feedback (added 2026-12-01; made public on 2026-12-02 at the organisers' request): the third
  page and menu item, after Agenda. An anonymous form with OCASC's five sections
  (2026-12-02): Overall forum (stars), AI Capability Building sessions (stars and "one thing you
  plan to apply"), All other sessions (stars and the most valuable session, from `AGENDA` without
  the AI sessions), Improvements, and Additional comments. Any one answer is enough. Open now until
  `EVENT.feedbackUntil` (end of December). Replies go to the Supabase table from
  `supabase/feedback.sql` and are shown to everyone below the form as a sideways row of cards in
  prayer-flag colours, newest first, under a scorecard with the average of each of the three
  ratings and how many gave it; they refresh every minute. The organisers wanted the ratings for an
  overall view once replies come in (CSV export has every answer). Columns `day1`-`day3` and
  `next_topics` are from the first form and are no longer filled. Organisers take a reply off the site in Supabase → Table
  Editor → feedback → tick "hidden", and export all replies as CSV. The public key can read replies
  (never the `device` or `owner_hash` columns) and add them, but not change or delete them directly.
  One reply per browser (`apf26-feedback-sent` in localStorage). The claude.ai copy shows a note
  instead of the form.
- Own posts only (2026-12-04, at the owner's request): a participant can change or remove their own
  feedback reply, and change the photo or caption on (or remove) their own selfie; nobody else can
  on the site. As with selfies from the start, the browser that
  posts keeps a secret token (`apf26-feedback-own` / `apf26-selfie-tokens` in localStorage) and sends
  only its SHA-256 fingerprint (`owner_hash`); `edit_feedback`, `remove_feedback`, `edit_selfie` and
  `replace_selfie` in `supabase/own-edits.sql` (run on 2026-12-04) change a row only with the
  matching token. "Change photo" opens the same composer ("Change your photo", "Replace photo") from
  the hidden `#selfieReplace` input; the new photo is uploaded under new names and the post points
  at it (the old files stay in storage, unshown). So it
  works from the same browser only (clearing site data or another phone loses it), and replies sent
  before 2026-12-04 can't be edited. After sending, the Thank-you box has a "Change your feedback" button
  (2026-12-08, the owner asked for a clear way back; it opens the form with their answers, from a copy
  kept as `apf26-feedback-mine` until the replies load). Their own card says "You", with Edit and Remove; an edited reply
  says "edited". Removing your own reply hides it and opens the form again.
- No moderator mode (removed 2026-12-04 at the owner's request; it had a `?moderator` sign-in and a
  code since 2026-12-02; on 2026-12-08 the owner again chose not to bring it back). The owner asks
  their Claude to take a photo or reply off the site, or put it back: tick or untick `hidden` on that
  row in the Supabase dashboard (Table Editor or SQL editor, signed in by the owner). Hiding is
  reversible; do not delete rows unless the owner asks.
  `supabase/remove-moderator.sql` (run 2026-12-04) dropped the `moderators` table and the
  `is_moderator` / `moderate` functions; the page clears a code saved as `apf26-moderator`.
- Owner Delete on the selfie wall (2026-12-15, the owner: "delete buttons on the wall but others
  shouldn't be able to delete, only me"). The owner opens a private link (`…/#owner=CODE`, kept only
  in a file on the owner's computer, never in this repository or a chat) once per device; the page
  reads `OWNER_LINK`, takes it out of the address, checks it with `is_wall_owner`
  (`supabase/owner-delete.sql`) and keeps it as `apf26-owner`. That device then shows "Owner mode ·
  Sign out" above the wall and Delete under every photo; Delete hides the row for everyone
  (`owner_hide_selfie`), with Undo. Selfies only, not feedback replies. Participants see nothing new.
- Venue facts (checked 2026-12-02): Thimphu to Phuentsholing is about 150 km and around 4 hours by
  road since the Damchu–Chhukha bypass opened in July 2018 (the route map shows Chuzom, Damchu,
  Chhukha, Gedu and Kharbandi). The hotel's own website gives its address as Rinchending,
  Phuentsholing; travel listings put it about 4 km above the town near Kharbandi Goenpa (checked
  2026-12-08). Weather on the Venue page is the forecast for the Forum days (timeanddate.com,
  2026-12-08): 23–24 °C by day, 10–12 °C at night, no rain; update it if the forecast changes. The organisers removed the Arrival, Accommodation and Bring lines on 2026-12-02.
- No photos under Venue: the owner removed the Phuentsholing photos (`POSTCARDS`, `public/postcards/`)
  on 2026-12-08; restore them from the commit before "Invitation wording, Feedback after Agenda".
  Photos from tourism or hotel websites are copyrighted, so use only freely licensed ones, credited.
  Test that changes work in public mode and do not break the claude.ai code paths.
- Older browsers (no container query units or `color-mix`, roughly pre-2022 phones) skip the
  book and open the invitation directly (`MODERN` in the script). Keep plain fallback
  colours before any `color-mix()`.
- Keep it working at 375 px wide with no sideways scrolling, in light and dark themes, and
  with `prefers-reduced-motion`.
- Colours are CSS tokens on `:root` with dark-mode overrides; use the tokens, not literal colours,
  in the site sections. The entrance scene uses fixed colours on purpose.

## claude.ai copy (owner only)

The owner keeps a private copy at https://claude.ai/artifact/RLp2wBCrgVSXzeVFJ1MsM4 with a
signed-in selfie wall. Only the owner's Claude can update it: publish `src/invitation.html`
to that URL after a change is merged. A collaborator does not need to do anything for it.

## Known open items

- Move to an official address (a cabinet.gov.bt subdomain via CNAME, or the government web
  server). Then update `og:url` / `og:image` in `src/head.html`.
- GitHub Pages cannot send security headers; a government server should add CSP,
  `frame-ancestors 'none'`, `Referrer-Policy`, `X-Content-Type-Options` and HSTS.
