"""Time the fp8 varlen kernel (one sequence, chunk lq at the end of ctx) for a list of env settings, each in its own
process (compile-time switches): VL_CONFIGS="name:ENV=V,ENV2=V2;name2:..." ; VL_SHAPES="32768x262144,32768x1048576".
    python3 vl_time.py            (driver)        python3 vl_time.py --one   (one config, env already set)
"""
import json, os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))


def one():
    sys.path.insert(0, HERE)
    from test_fp8_pingpong import flydsl, time_ms, D, DV, QH
    from test_fp8_varlen import prefill_inputs
    out = {}
    for sh in os.environ.get("VL_SHAPES", "32768x262144,32768x1048576").split(","):
        lq, ctx = map(int, sh.split("x"))
        a = prefill_inputs(ctx, lq)
        t = time_ms(lambda: flydsl(a), reps=5)
        out[sh] = (t, 2 * QH * lq * (ctx - lq / 2) * (D + DV) / t / 1e9)
        del a
    print("RESULT " + json.dumps(out), flush=True)


def driver():
    cfgs = os.environ.get("VL_CONFIGS", "mx:AITER_FLYDSL_FP8_VARLEN_MX=1")
    for item in cfgs.split(";"):
        name, _, envs = item.partition(":")
        env = dict(os.environ)
        for kv in filter(None, envs.split(",")):
            k, _, v = kv.partition("=")
            env[k] = v.replace("+", ",")  # '+' separates ablation tokens inside one value
        r = subprocess.run([sys.executable, __file__, "--one"], env=env, capture_output=True, text=True)
        line = [l for l in r.stdout.splitlines() if l.startswith("RESULT ")]
        if not line:
            print(f"{name:24s} FAILED: {(r.stderr or r.stdout)[-600:]}", flush=True)
            continue
        res = json.loads(line[0][7:])
        print(f"{name:24s} " + "  ".join(f"{k}: {t:7.1f} ms ({tf:5.0f} TF/s)" for k, (t, tf) in res.items()), flush=True)


if __name__ == "__main__":
    one() if "--one" in sys.argv else driver()
