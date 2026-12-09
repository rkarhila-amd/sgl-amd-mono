"""Build a plain-text corpus of public-domain books (Project Gutenberg) for the 1M-token decode bench: real text,
so DFLASH's acceptance is realistic (random-token prompts accept ~7.9 of 8). Run once on the workstation; the output
dir is copied to Crusoe (/home/<user>/akd-data/gutenberg) and never committed.

    python3 corpus.py --out ~/dev/agentic-kernel-dev/data/gutenberg --min-chars 90000000

Books: the English ones from Gutenberg's top-downloads lists (and the fixed seed list below), Gutenberg headers and
licence text stripped, in a fixed order (manifest.json: id, title, chars, sha256). 16 prompts x 1M tokens need ~16M
distinct tokens, i.e. ~70M characters; --min-chars leaves margin.
"""

import argparse
import hashlib
import json
import re
import sys
import time
import urllib.request
from pathlib import Path

SEED = [2600, 135, 1184, 2701, 1399, 2554, 1260, 1400, 145, 84, 98, 345, 1342, 766, 4300, 996, 1727, 6130, 2591,
        28054, 36, 120, 158, 161, 768, 1023, 1661, 2542, 2814, 3207, 5200, 74, 76, 1080, 244, 46, 1952, 174, 219, 64317]
UA = {"User-Agent": "akd-corpus/0.1 (research benchmark; contact via AMD)"}


def get(url, timeout=120):
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read().decode("utf-8", errors="replace")


def top_ids():
    ids = []
    for page in ("https://www.gutenberg.org/browse/scores/top", "https://www.gutenberg.org/browse/scores/top1000"):
        try:
            ids += [int(x) for x in re.findall(r'href="/ebooks/(\d+)"', get(page))]
        except Exception as e:  # the 1000 list may not exist; the seed list still works
            print(f"  {page}: {e}", file=sys.stderr)
    return ids


def clean(text):
    start = re.search(r"\*\*\* ?START OF (THE|THIS) PROJECT GUTENBERG EBOOK[^\n]*\n", text)
    if start:
        text = text[start.end():]
    end = re.search(r"\*\*\* ?END OF (THE|THIS) PROJECT GUTENBERG EBOOK", text)
    if end:
        text = text[: end.start()]
    return text.strip()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", required=True)
    ap.add_argument("--min-chars", type=int, default=90_000_000)
    a = ap.parse_args()
    out = Path(a.out).expanduser()
    out.mkdir(parents=True, exist_ok=True)
    order = list(dict.fromkeys(SEED + top_ids()))
    books, total = [], 0
    for bid in order:
        if total >= a.min_chars:
            break
        f = out / f"pg{bid}.txt"
        try:
            if f.exists():
                text = f.read_text()
                title = "?"
            else:
                raw = get(f"https://www.gutenberg.org/cache/epub/{bid}/pg{bid}.txt")
                if not re.search(r"^Language: English", raw, re.M):
                    continue
                m = re.search(r"^Title: (.*)$", raw, re.M)
                title = m.group(1).strip() if m else "?"
                text = clean(raw)
                if len(text) < 100_000:  # short works: little text per request header
                    continue
                f.write_text(text)
                time.sleep(1.0)  # polite
        except Exception as e:
            print(f"  pg{bid}: {e}", file=sys.stderr)
            continue
        books.append({"id": bid, "title": title, "chars": len(text),
                      "sha256": hashlib.sha256(text.encode()).hexdigest()[:16]})
        total += len(text)
        print(f"{len(books):4d} pg{bid:<6d} {len(text):>9,d} chars  total {total:>12,d}  {title[:50]}", flush=True)
    (out / "manifest.json").write_text(json.dumps({"books": books, "chars": total}, indent=1))
    print(f"{len(books)} books, {total:,} chars -> {out}")
    sys.exit(0 if total >= a.min_chars else 1)


if __name__ == "__main__":
    main()
