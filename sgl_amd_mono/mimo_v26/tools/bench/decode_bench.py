"""Decode-only benchmark at long context for a running SGLang server (MiMo phase 0, STATUS.md §5).

1. Build P distinct prompts of exactly --isl tokens from a plain-text corpus (corpus.py): non-overlapping slices of
   the tokenized books, so no two prompts share a prefix; a short instruction at the end.
2. Prefill each prompt once with max_new_tokens=1, one at a time: its KV stays in the radix cache.
3. For each concurrency c in --plan ("c:repeats,..."): send prompts 0..c-1 at once with --osl output tokens
   (greedy, ignore_eos), streaming. The prefix is cached, so every request starts decoding right away and the
   measurement holds decode only. Repeats measure timing noise (greedy outputs repeat).
4. One extra run per concurrency with the torch profiler on for --profile-steps decode steps
   (/start_profile num_steps; traces under --trace-dir/c<c>), not counted in the timings.

Per request: TTFT, decode time (first to last chunk), TPOT = decode time / (tokens - 1), DFLASH accept length
(spec_accept_length), verify steps, step time = decode time / verify steps, cached tokens. Per run: output tok/s over
the window where all c requests are decoding. Writes --out (JSON) and prints a summary.

    python3 decode_bench.py --port 8018 --model-path <snapshot> --corpus /data/gutenberg --out /results/bench.json \
        --isl 1000000 --osl 1024 --prompts 16 --plan 1:3,4:3,16:2 --profile-steps 20 --trace-dir /results/traces
"""

import argparse
import json
import statistics
import sys
import threading
import time
import urllib.request
from pathlib import Path

HEAD = "Below are long excerpts from several books, one after another.\n\n"
TAIL = ("\n\nWrite a detailed essay that compares the themes, the main characters and the writing style of the "
        "books excerpted above, quoting short passages where useful.")


def post(port, path, payload, timeout=7200):
    import os

    headers = {"Content-Type": "application/json"}
    key = os.environ.get("SGLANG_ADMIN_API_KEY")
    if key and path in ("/start_profile", "/stop_profile", "/flush_cache"):  # admin-only endpoints
        headers["Authorization"] = f"Bearer {key}"
    req = urllib.request.Request(f"http://127.0.0.1:{port}{path}", data=json.dumps(payload).encode(),
                                 headers=headers)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read()


def build_prompts(tok, corpus, n, isl):
    books = json.loads((Path(corpus) / "manifest.json").read_text())["books"]
    head = tok.encode(HEAD, add_special_tokens=False)
    tail = tok.encode(TAIL, add_special_tokens=False)
    body_len = isl - len(head) - len(tail)
    sep = tok.encode("\n\n", add_special_tokens=False)
    stream, need = [], n * body_len
    t0 = time.time()
    for b in books:
        stream += tok.encode((Path(corpus) / f"pg{b['id']}.txt").read_text(), add_special_tokens=False) + sep
        if len(stream) >= need:
            break
    if len(stream) < need:
        sys.exit(f"corpus too small: {len(stream):,} tokens, need {need:,}")
    print(f"tokenized {len(stream):,} tokens in {time.time() - t0:.0f} s", flush=True)
    return [head + stream[i * body_len:(i + 1) * body_len] + tail for i in range(n)]


def stream_generate(port, ids, osl, rec):
    payload = {"input_ids": ids, "stream": True,
               "sampling_params": {"temperature": 0, "max_new_tokens": osl, "ignore_eos": True}}
    rec["t_send"] = time.time()
    rec["chunks"] = []  # (time, completion_tokens)
    req = urllib.request.Request(f"http://127.0.0.1:{port}/generate", data=json.dumps(payload).encode(),
                                 headers={"Content-Type": "application/json"})
    last = None
    with urllib.request.urlopen(req, timeout=7200) as r:
        for raw in r:
            line = raw.decode().strip()
            if not line.startswith("data:"):
                continue
            body = line[5:].strip()
            if body == "[DONE]":
                break
            msg = json.loads(body)
            meta = msg.get("meta_info", {})
            rec["chunks"].append((time.time(), meta.get("completion_tokens", 0)))
            last = meta
    rec["meta"] = {k: last.get(k) for k in ("prompt_tokens", "completion_tokens", "cached_tokens", "spec_accept_length",
                                            "spec_verify_ct", "spec_accept_rate", "e2e_latency")} if last else {}


def run(port, prompts, c, osl, on_decoding=None):
    """on_decoding(): called once every request has streamed its first chunk (all of them are decoding)."""
    recs = [dict() for _ in range(c)]
    th = [threading.Thread(target=stream_generate, args=(port, prompts[i], osl, recs[i])) for i in range(c)]
    for t in th:
        t.start()
    if on_decoding:
        while not all(r.get("chunks") for r in recs) and any(t.is_alive() for t in th):
            time.sleep(0.05)
        on_decoding()
    for t in th:
        t.join()
    reqs = []
    for r in recs:
        ch = r["chunks"]
        n = ch[-1][1]
        dec = ch[-1][0] - ch[0][0]
        vct = r["meta"].get("spec_verify_ct") or 0
        reqs.append({"ttft_s": ch[0][0] - r["t_send"], "decode_s": dec, "tokens": n,
                     "tpot_ms": 1e3 * dec / max(n - 1, 1), "step_ms": 1e3 * dec / vct if vct else None, **r["meta"]})
    # window where all requests decode: tokens produced inside it (cumulative counts at the edges)
    w0 = max(r["chunks"][0][0] for r in recs)
    w1 = min(r["chunks"][-1][0] for r in recs)

    def count_at(ch, t):
        return max([k for (s, k) in ch if s <= t] or [0])

    win = w1 - w0
    toks = sum(count_at(r["chunks"], w1) - count_at(r["chunks"], w0) for r in recs)
    return {"c": c, "window_s": win, "window_out_tok_s": toks / win if win > 0 else None, "requests": reqs}


def summary(res):
    rq = res["requests"]
    med = lambda k: statistics.median([x[k] for x in rq if x.get(k) is not None]) if any(
        x.get(k) is not None for x in rq) else float("nan")
    cached = min((x.get("cached_tokens") or 0) for x in rq)
    return (f"c{res['c']:<3d} TPOT {med('tpot_ms'):7.2f} ms  step {med('step_ms'):7.2f} ms  accept "
            f"{med('spec_accept_length'):.2f}  out {res['window_out_tok_s'] or float('nan'):8.1f} tok/s "
            f"(window {res['window_s']:.1f} s)  TTFT {med('ttft_s'):.2f} s  min cached {cached:,}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--port", type=int, default=8018)
    ap.add_argument("--model-path", required=True)
    ap.add_argument("--corpus", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--isl", type=int, default=1_000_000)
    ap.add_argument("--osl", type=int, default=1024)
    ap.add_argument("--prompts", type=int, default=16)
    ap.add_argument("--plan", default="1:3,4:3,16:2")
    ap.add_argument("--profile-steps", type=int, default=20)
    ap.add_argument("--profile-modes", default="full",
                    help="comma list of profiled runs per concurrency: full (CPU+GPU, server-default stacks), "
                         "gpu (GPU only), nostack (CPU+GPU, with_stack=False, record_shapes=False)")
    ap.add_argument("--trace-dir", default="/results/traces")
    a = ap.parse_args()
    plan = [tuple(int(v) for v in x.split(":")) for x in a.plan.split(",")]
    assert max(c for c, _ in plan) <= a.prompts
    from transformers import AutoTokenizer

    tok = AutoTokenizer.from_pretrained(a.model_path, trust_remote_code=True)
    prompts = build_prompts(tok, a.corpus, a.prompts, a.isl)
    out = {"args": vars(a), "prefill": [], "runs": [], "profiled": []}

    def save():
        Path(a.out).write_text(json.dumps(out, indent=1))

    for i, p in enumerate(prompts):  # 2. prefill, one at a time, KV stays cached
        t0 = time.time()
        meta = json.loads(post(a.port, "/generate", {"input_ids": p, "sampling_params": {
            "temperature": 0, "max_new_tokens": 1}}))["meta_info"]
        out["prefill"].append({"i": i, "s": time.time() - t0, "prompt_tokens": meta.get("prompt_tokens"),
                               "cached_tokens": meta.get("cached_tokens")})
        print(f"prefill {i}: {out['prefill'][-1]['s']:.1f} s, {meta.get('prompt_tokens'):,} tokens", flush=True)
        save()
    for c, reps in plan:  # 3. decode runs
        for k in range(reps):
            res = run(a.port, prompts, c, a.osl)
            res["rep"] = k
            out["runs"].append(res)
            print(summary(res), flush=True)
            save()
        for mode in (a.profile_modes.split(",") if a.profile_steps else []):  # 4. profiled runs
            req = {"num_steps": a.profile_steps, "activities": ["CPU", "GPU"]}
            if mode == "gpu":
                req["activities"] = ["GPU"]
            elif mode == "nostack":
                req.update(with_stack=False, record_shapes=False)
            sub = f"c{c}" if mode == "full" else f"c{c}-{mode}"
            req.update(output_dir=f"{a.trace_dir}/{sub}", profile_prefix=sub)
            prof = run(a.port, prompts, c, a.osl, on_decoding=lambda req=req: post(a.port, "/start_profile", req))
            prof["profile_mode"] = mode
            out["profiled"].append(prof)
            print(f"profiled ({mode}) " + summary(prof), flush=True)
            save()
    print("done", flush=True)


if __name__ == "__main__":
    main()
