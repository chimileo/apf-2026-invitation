#!/usr/bin/env python3
"""Download the site's Google Fonts into public/fonts/ so the public website
serves them itself (no request to Google, and Dzongkha always renders).

    python tools/fetch_fonts.py

Run it again only if the font families in src/invitation.html change.
All four families are under the SIL Open Font License 1.1; their licence
files are saved next to the fonts.
"""
from __future__ import annotations

import re
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "public" / "fonts"
CSS_URL = (
    "https://fonts.googleapis.com/css2?family=Hanken+Grotesk:wght@400;500;600;700"
    "&family=Jomolhari&family=Marcellus&family=Spectral:ital,wght@0,400;0,500;1,400;1,500&display=swap"
)
LICENCES = {
    "Hanken Grotesk": "https://raw.githubusercontent.com/google/fonts/main/ofl/hankengrotesk/OFL.txt",
    "Jomolhari": "https://raw.githubusercontent.com/google/fonts/main/ofl/jomolhari/OFL.txt",
    "Marcellus": "https://raw.githubusercontent.com/google/fonts/main/ofl/marcellus/OFL.txt",
    "Spectral": "https://raw.githubusercontent.com/google/fonts/main/ofl/spectral/OFL.txt",
}
# A current browser user agent makes Google serve woff2 files with unicode-range subsets.
UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36"


def get(url: str) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=30) as r:
        return r.read()


def slug(text: str) -> str:
    return re.sub(r"[^a-z0-9]+", "-", text.lower()).strip("-")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for old in OUT.glob("*.woff2"):
        old.unlink()
    css = get(CSS_URL).decode("utf-8")
    out_css, count, total = [], 0, 0
    # Each block is preceded by a /* subset */ comment, e.g. /* latin */.
    for subset, block in re.findall(r"/\*\s*([\w-]+)\s*\*/\s*(@font-face\s*\{.*?\})", css, re.S):
        family = re.search(r"font-family:\s*'([^']+)'", block).group(1)
        style = re.search(r"font-style:\s*(\w+)", block).group(1)
        weight = re.search(r"font-weight:\s*([\d ]+)", block).group(1).strip().replace(" ", "-")
        src = re.search(r"url\((https://fonts\.gstatic\.com/[^)]+\.woff2)\)", block).group(1)
        name = f"{slug(family)}-{style}-{weight}-{subset}.woff2"
        data = get(src)
        (OUT / name).write_bytes(data)
        out_css.append(f"/* {family} {style} {weight}, {subset} */\n" + block.replace(src, name))
        count += 1
        total += len(data)
    (OUT / "fonts.css").write_text(
        "/* Self-hosted copies of the Google Fonts used by the invitation. SIL Open Font License 1.1. */\n"
        + "\n".join(out_css) + "\n",
        encoding="utf-8", newline="\n",
    )
    for family, url in LICENCES.items():
        (OUT / f"OFL-{slug(family)}.txt").write_bytes(get(url))
    print(f"saved {count} font files ({total // 1024} KB) and {len(LICENCES)} licences to public/fonts/")


if __name__ == "__main__":
    main()
