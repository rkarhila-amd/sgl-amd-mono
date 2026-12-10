"""Prefill benchmark for a running MiMo server: distinct real-text prompts of --isl tokens (corpus.py), OSL 1, a pool of
--conc requests in flight; reports per-request TTFT (= E2E with max_new_tokens 1) and input throughput. Optionally one
profiled request (/start_profile, GPU only by default, --profile-steps forward passes = chunked-prefill chunks) into
--trace-dir. The radix cache is flushed before each run, so every prompt is a full prefill.

    python3 prefill_bench.py --port 8018 --model-path <snapshot> --corpus /data/gutenberg --isl 1000000 \
        --prompts 2 --conc 1 [--profile-steps 34 --trace-dir /results/traces/pref] --out /results/prefill.json
"""
import argparse
import concurrent.futures as cf
import json
import os
import sys
import time
import urllib.request
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from decode_bench import HEAD, TAIL  # noqa: E402


def post(port, path, payload, timeout=7200):
    headers = {"Content-Type": "application/json"}
    key = os.environ.get("SGLANG_ADMIN_API_KEY")
    if key and path in ("/start_profile", "/stop_profile", "/flush_cache"):
        headers["Authorization"] = f"Bearer {key}"
    req = urllib.request.Request(f"http://127.0.0.1:{port}{path}", data=json.dumps(payload).encode(), headers=headers)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read()


def prompts_from_corpus(tok, corpus, n, isl, offset):
    books = json.loads((Path(corpus) / "manifest.json").read_text())["books"]
    head = tok.encode(HEAD, add_special_tokens=False)
    tail = tok.encode(TAIL, add_special_tokens=False)
    body = isl - len(head) - len(tail)
    sep = tok.encode("\n\n", add_special_tokens=False)
    stream, need = [], (n + offset) * body
    for b in books:
        stream += tok.encode((Path(corpus) / f"pg{b['id']}.txt").read_text(), add_special_tokens=False) + sep
        if len(stream) >= need:
            break
    return [head + stream[(offset + i) * body:(offset + i + 1) * body] + tail for i in range(n)]


def one(port, ids):
    t0 = time.time()
    out = json.loads(post(port, "/generate", {"input_ids": ids, "sampling_params": {"max_new_tokens": 1,
                                                                                    "temperature": 0}}))
    return time.time() - t0, out.get("meta_info", {})


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--port", type=int, default=8018)
    ap.add_argument("--model-path", required=True)
    ap.add_argument("--corpus", required=True)
    ap.add_argument("--isl", type=int, default=1_000_000)
    ap.add_argument("--prompts", type=int, default=2)
    ap.add_argument("--conc", type=int, default=1)
    ap.add_argument("--offset", type=int, default=0, help="corpus slice offset (distinct prompts across runs)")
    ap.add_argument("--profile-steps", type=int, default=0)
    ap.add_argument("--profile-activities", default="GPU")
    ap.add_argument("--trace-dir", default="/results/traces/prefill")
    ap.add_argument("--out", required=True)
    a = ap.parse_args()
    from transformers import AutoTokenizer

    tok = AutoTokenizer.from_pretrained(a.model_path, trust_remote_code=True)
    n_all = a.prompts + (1 if a.profile_steps else 0)
    ps = prompts_from_corpus(tok, a.corpus, n_all, a.isl, a.offset)
    res = {"args": vars(a), "runs": []}
    post(a.port, "/flush_cache", {})
    t0 = time.time()
    with cf.ThreadPoolExecutor(a.conc) as ex:
        outs = list(ex.map(lambda p: one(a.port, p), ps[:a.prompts]))
    dur = time.time() - t0
    ttft = [o[0] for o in outs]
    res["runs"].append({"ttft_s": ttft, "duration_s": dur, "input_tok_s": a.prompts * a.isl / dur})
    print(f"prefill isl {a.isl:,} x {a.prompts} at c{a.conc}: TTFT " + ", ".join(f"{t:.1f}" for t in ttft)
          + f" s; duration {dur:.1f} s; input throughput {a.prompts * a.isl / dur:,.0f} tok/s", flush=True)
    if a.profile_steps:
        post(a.port, "/flush_cache", {})
        post(a.port, "/start_profile", {"num_steps": a.profile_steps, "activities": a.profile_activities.split(","),
                                        "output_dir": a.trace_dir, "profile_prefix": "pref"})
        t, _ = one(a.port, ps[-1])
        print(f"profiled prefill: TTFT {t:.1f} s (profiler on; traces in {a.trace_dir})", flush=True)
        res["profiled_ttft_s"] = t
        try:  # the step count may exceed the chunks; stop explicitly so the traces are written
            post(a.port, "/stop_profile", {})
        except Exception as ex:  # noqa: BLE001  (already stopped after num_steps)
            print(f"stop_profile: {ex}", flush=True)
        time.sleep(30)
    Path(a.out).write_text(json.dumps(res, indent=1))


if __name__ == "__main__":
    main()
