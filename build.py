#!/usr/bin/env python3
"""Build the public website into _site/.

    python build.py

Joins src/head.html (the public <head>: link preview and "don't index" tags)
with src/invitation.html (the master page, also published to claude.ai),
checks public/photos.json, copies public/ alongside, swaps Google Fonts for
the copies in public/fonts/, and writes the calendar file apf-2026.ics from
the EVENT details. GitHub runs this on every pull request and on every change
to main. Standard library only.
"""
from __future__ import annotations

import json
import re
import shutil
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "src" / "invitation.html"
HEAD = ROOT / "src" / "head.html"
PUBLIC = ROOT / "public"
OUT = ROOT / "_site"

# Lines at the top of src/invitation.html that only make sense on claude.ai.
# The public head supplies its own title and description.
ARTIFACT_ONLY = (
    re.compile(r"^<title>.*</title>\s*$"),
    re.compile(r'^<meta name="claude:[^"]*"'),
    re.compile(r'^<meta name="description"'),
)
# claude.ai wraps the page itself, so the master page must not carry its own skeleton.
SKELETON = re.compile(r"<!doctype|<html[\s>]|<head[\s>]|<body[\s>]", re.IGNORECASE)
PHOTO_SRC = re.compile(r"^photos/[A-Za-z0-9_.\-]+$")
# The three Google Fonts <link> lines in src/invitation.html (claude.ai needs them).
GOOGLE_FONT_LINKS = re.compile(
    r'<link rel="preconnect" href="https://fonts\.googleapis\.com">\n'
    r'<link rel="preconnect" href="https://fonts\.gstatic\.com" crossorigin>\n'
    r'<link rel="stylesheet" href="https://fonts\.googleapis\.com/css2\?[^"]+">\n'
)


def fail(msg: str) -> None:
    print(f"build failed: {msg}", file=sys.stderr)
    sys.exit(1)


def read(path: Path) -> str:
    if not path.is_file():
        fail(f"missing {path.relative_to(ROOT)}")
    return path.read_text(encoding="utf-8")


def page_body() -> str:
    lines = read(SRC).splitlines(keepends=True)
    top = [l for l in lines[:10] if not any(p.match(l) for p in ARTIFACT_ONLY)]
    body = "".join(top + lines[10:])
    m = SKELETON.search(body)
    if m:
        fail(f"src/invitation.html must not contain {m.group(0)!r}; claude.ai adds the page skeleton")
    return body


def check_photos() -> int:
    try:
        photos = json.loads(read(PUBLIC / "photos.json"))
    except json.JSONDecodeError as e:
        fail(f"public/photos.json is not valid JSON: {e}")
    if not isinstance(photos, list):
        fail("public/photos.json must be a list, for example []")
    for i, p in enumerate(photos):
        if not isinstance(p, dict) or not isinstance(p.get("src"), str):
            fail(f'public/photos.json entry {i} needs a "src" text value')
        if not PHOTO_SRC.match(p["src"]):
            fail(f"public/photos.json entry {i}: src must look like photos/name.jpg (got {p['src']!r})")
        if not (PUBLIC / p["src"]).is_file():
            fail(f"public/photos.json entry {i}: public/{p['src']} does not exist")
        if "caption" in p and not isinstance(p["caption"], str):
            fail(f"public/photos.json entry {i}: caption must be text")
    return len(photos)


def event_value(body: str, name: str) -> str:
    m = re.search(name + r":\s*(?:'([^']*)'|(\d+))", body)
    if not m:
        fail(f"EVENT.{name} not found in src/invitation.html")
    return m.group(1) if m.group(1) is not None else m.group(2)


def ics_text(value: str) -> str:
    return value.replace("\\", "\\\\").replace(";", "\\;").replace(",", "\\,").replace("\n", "\\n")


def ics_fold(line: str) -> str:
    # Lines over 75 bytes continue on the next line after a space (RFC 5545).
    out, cur = [], b""
    for ch in line:
        b = ch.encode("utf-8")
        if len(cur) + len(b) > (75 if not out else 74):
            out.append(cur.decode("utf-8"))
            cur = b""
        cur += b
    out.append(cur.decode("utf-8"))
    return "\r\n ".join(out)


def calendar(body: str, head: str) -> str:
    """One entry per Forum day: 09:00–17:00 Bhutan time, repeating daily."""
    start, day_end, days = event_value(body, "startUtc"), event_value(body, "dayEndUtc"), event_value(body, "days")
    for v in (start, day_end):
        if not re.fullmatch(r"\d{8}T\d{6}Z", v):
            fail(f"EVENT time {v!r} must look like 20261213T030000Z")
    url = re.search(r'property="og:url" content="([^"]+)"', head).group(1)
    venue = f"{event_value(body, 'venueName')}, {event_value(body, 'venueAddress')}, Bhutan"
    host = re.sub(r"^The ", "the ", event_value(body, "hostLong"))
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    domain = url.split("//", 1)[-1].split("/", 1)[0]
    lines = [
        "BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//OCASC//Annual Planning Forum 2026//EN",
        "CALSCALE:GREGORIAN", "METHOD:PUBLISH",
        "BEGIN:VEVENT",
        f"UID:apf-2026@{domain}",
        f"DTSTAMP:{stamp}", f"DTSTART:{start}", f"DTEND:{day_end}", f"RRULE:FREQ=DAILY;COUNT={days}",
        "SUMMARY:Annual Planning Forum 2026",
        f"LOCATION:{ics_text(venue)}",
        f"DESCRIPTION:{ics_text(f'Annual Planning Forum for Planning Officers, hosted by {host}. Invitation and agenda: {url}')}",
        f"URL:{url}",
        "END:VEVENT", "END:VCALENDAR",
    ]
    return "\r\n".join(ics_fold(l) for l in lines) + "\r\n"


def main() -> None:
    head = read(HEAD)
    if 'name="robots" content="noindex' not in head:
        fail("src/head.html must keep the robots noindex tag")
    body = page_body()
    count = check_photos()
    fonts = (PUBLIC / "fonts" / "fonts.css").is_file()
    if fonts:
        body, n = GOOGLE_FONT_LINKS.subn('<link rel="stylesheet" href="fonts/fonts.css">\n', body, count=1)
        if n != 1:
            fail("could not find the Google Fonts links in src/invitation.html to swap for public/fonts/")
    if OUT.exists():
        shutil.rmtree(OUT)
    shutil.copytree(PUBLIC, OUT, ignore=shutil.ignore_patterns(".gitkeep"))
    with open(OUT / "index.html", "w", encoding="utf-8", newline="\n") as f:
        f.write(head + body + "\n</body>\n</html>\n")
    with open(OUT / "apf-2026.ics", "w", encoding="utf-8", newline="") as f:
        f.write(calendar(body, head))
    print(f"built _site/ with {count} forum photo{'' if count == 1 else 's'}"
          f"{', bundled fonts' if fonts else ''} and apf-2026.ics")


def forward(target: str) -> None:
    """Replace _site/ with a page that sends visitors on to `target`.

    The invitation now lives on Cloudflare Pages; the old GitHub Pages address uses this so
    links that were already shared keep working. Any #section in the link is kept.
    """
    if not re.fullmatch(r"https://[a-z0-9.-]+/", target):
        fail(f"--forward-to must look like https://example.org/ (got {target!r})")
    head = read(HEAD).replace("</head>",
        f'<link rel="canonical" href="{target}">\n'
        f'<meta http-equiv="refresh" content="0; url={target}">\n'
        f"<script>location.replace({json.dumps(target)} + location.hash);</script>\n</head>", 1)
    page = (head + f'<p style="font:16px/1.5 system-ui,sans-serif;margin:40px 20px">'
            f'The invitation has moved to <a href="{target}">{target}</a></p>\n</body>\n</html>\n')
    if OUT.exists():
        shutil.rmtree(OUT)
    OUT.mkdir()
    for name in ("index.html", "404.html"):
        with open(OUT / name, "w", encoding="utf-8", newline="\n") as f:
            f.write(page)
    print(f"built _site/ as a forwarding page to {target}")


if __name__ == "__main__":
    if len(sys.argv) == 3 and sys.argv[1] == "--forward-to":
        forward(sys.argv[2])
    elif len(sys.argv) == 1:
        main()
    else:
        fail("usage: python build.py [--forward-to https://new.address/]")
