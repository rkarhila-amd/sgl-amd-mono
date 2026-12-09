"""Multi-key needle-in-a-haystack (RULER-style niah_multikey) at long context and several concurrencies, for checking
attention numerics (the decode / verify kernels) on a running server.

Each haystack is --ctx tokens of real text (the Gutenberg corpus, bench/corpus.py) with --needles needles
"The special magic number for <key> is <7 digits>." at evenly spaced depths. A request asks for one key; all requests
of a haystack share the whole haystack as prefix (radix cache: one prefill per haystack) and differ only in the
question. The answer format makes the model restate the key first, so the number is produced in decode steps (DFLASH
verify), not by the prefill. Every (haystack, key) is asked at each concurrency in --conc (a pool of c requests in
flight). Greedy.

    python3 niah.py --port 8018 --model-path <snapshot> --corpus /data/gutenberg --ctx 1000000 \
        --haystacks 2 --needles 32 --conc 1,4,16 --out /results/niah.json
Prints one line a concurrency ("niah c16: 63/64 ..."); exit status 0 (scores are data, not a gate).
"""

import argparse
import concurrent.futures as cf
import json
import random
import re
import sys
import time
import urllib.request
from pathlib import Path

HEAD = ("Some special magic numbers are hidden inside the following text. Make sure to memorize them. I will quiz "
        "you about the numbers afterwards.\n\n")
QUESTION = ("\n\nQuestion: What is the special magic number for {key} mentioned in the text above? Answer with one "
            "sentence of the form 'The special magic number for {key} is NUMBER.'\nAnswer:")
NEEDLE = "\nThe special magic number for {key} is {num}.\n"
ADJ = ("amber brisk calm dusty eager faint gentle hollow icy jolly keen lucky mellow noble odd pale quiet rapid "
       "silent tidy urban vivid wild young zesty bold crisp dense early fuzzy grand humble").split()
NOUN = ("anchor badger cactus dolphin ember falcon glacier harbor island jungle kettle lantern meadow nickel orchard "
        "pepper quartz river saddle tunnel umbrella violin walnut yacht zebra beacon canyon drum feather goblet").split()


def post(port, payload, timeout):
    req = urllib.request.Request(f"http://127.0.0.1:{port}/generate", data=json.dumps(payload).encode(),
                                 headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read())


def corpus_stream(tok, corpus, need):
    books = json.loads((Path(corpus) / "manifest.json").read_text())["books"]
    sep = tok.encode("\n\n", add_special_tokens=False)
    stream = []
    for b in books:
        stream += tok.encode((Path(corpus) / f"pg{b['id']}.txt").read_text(), add_special_tokens=False) + sep
        if len(stream) >= need:
            return stream
    sys.exit(f"corpus too small: {len(stream):,} tokens, need {need:,}")


def build(tok, stream, h, ctx, n_needles, rng):
    """Haystack h: (prefix ids, [(key, num, depth)]), prefix + the longest question = ctx tokens."""
    keys = rng.sample([f"{a}-{n}" for a in ADJ for n in NOUN], n_needles)
    nums = [str(rng.randrange(1_000_000, 9_999_999)) for _ in keys]
    head = tok.encode(HEAD, add_special_tokens=False)
    needles = [tok.encode(NEEDLE.format(key=k, num=v), add_special_tokens=False) for k, v in zip(keys, nums)]
    q_max = max(len(tok.encode(QUESTION.format(key=k), add_special_tokens=False)) for k in keys)
    body_len = ctx - len(head) - sum(map(len, needles)) - q_max
    body = stream[h * body_len:(h + 1) * body_len]
    assert len(body) == body_len, "corpus too small"
    ids, at, meta = list(head), 0, []
    for i, nd in enumerate(needles):
        cut = int(body_len * (i + 0.5) / n_needles)
        ids += body[at:cut]
        meta.append((keys[i], nums[i], round((len(ids)) / ctx, 4)))
        ids += nd
        at = cut
    ids += body[at:]
    return ids, meta


def ask(port, prefix, tok, key, max_new, timeout):
    ids = prefix + tok.encode(QUESTION.format(key=key), add_special_tokens=False)
    t0 = time.time()
    out = post(port, {"input_ids": ids, "sampling_params": {"temperature": 0, "max_new_tokens": max_new}}, timeout)
    return out["text"], time.time() - t0, out.get("meta_info", {})


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--port", type=int, default=8018)
    ap.add_argument("--model-path", required=True)
    ap.add_argument("--corpus", required=True)
    ap.add_argument("--ctx", type=int, default=1_000_000)
    ap.add_argument("--haystacks", type=int, default=2)
    ap.add_argument("--needles", type=int, default=32)
    ap.add_argument("--conc", default="1,4,16")
    ap.add_argument("--max-new", type=int, default=40)
    ap.add_argument("--timeout", type=int, default=3600)
    ap.add_argument("--seed", type=int, default=20261209)
    ap.add_argument("--out", required=True)
    a = ap.parse_args()
    from transformers import AutoTokenizer

    tok = AutoTokenizer.from_pretrained(a.model_path, trust_remote_code=True)
    rng = random.Random(a.seed)
    t0 = time.time()
    stream = corpus_stream(tok, a.corpus, a.haystacks * a.ctx)
    hay = [build(tok, stream, h, a.ctx, a.needles, rng) for h in range(a.haystacks)]
    print(f"built {a.haystacks} haystacks x {a.ctx:,} tokens, {a.needles} needles each, in {time.time() - t0:.0f} s",
          flush=True)
    res = {"args": vars(a), "haystacks": [m for _, m in hay], "runs": {}}
    for h, (prefix, meta) in enumerate(hay):  # prefill each haystack once (the first key), timed
        text, dt, mi = ask(a.port, prefix, tok, meta[0][0], a.max_new, a.timeout)
        print(f"prefill haystack {h}: {dt:.1f} s, prompt_tokens {mi.get('prompt_tokens')}, cached "
              f"{mi.get('cached_tokens')}; first answer {text.strip()[:80]!r}", flush=True)
    jobs = [(h, k, v, d) for h, (_, meta) in enumerate(hay) for k, v, d in meta]
    for c in [int(x) for x in a.conc.split(",") if x]:
        t0 = time.time()
        with cf.ThreadPoolExecutor(c) as ex:
            futs = [ex.submit(ask, a.port, hay[h][0], tok, k, a.max_new, a.timeout) for h, k, _, _ in jobs]
            outs = [f.result() for f in futs]
        rows, ok = [], 0
        for (h, k, v, d), (text, dt, mi) in zip(jobs, outs):
            nums = re.findall(r"\d{7}", text.replace(",", ""))
            good = v in nums
            ok += good
            rows.append({"haystack": h, "key": k, "num": v, "depth": d, "ok": good, "text": text,
                         "s": round(dt, 2), "cached": mi.get("cached_tokens"), "out_tokens": mi.get("completion_tokens")})
        res["runs"][str(c)] = rows
        bad = [r for r in rows if not r["ok"]]
        print(f"niah c{c}: {ok}/{len(rows)} ({100 * ok / len(rows):.1f} %) in {time.time() - t0:.0f} s; misses: "
              + ", ".join(f"h{r['haystack']}@{r['depth']:.2f} {r['num']}->{r['text'].strip()[:60]!r}" for r in bad[:8]),
              flush=True)
        Path(a.out).write_text(json.dumps(res, indent=1))
    print("niah done", flush=True)


if __name__ == "__main__":
    main()
