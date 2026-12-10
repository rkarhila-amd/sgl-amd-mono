"""Time the FlyDSL fp8 decode verify kernel (full route, 8 query rows a sequence) at ctx 1M for c in DEC_CS (default
1,4,16) for a list of env settings, each in its own process: DEC_CONFIGS="name:K=V,K2=V2;name2:...".
    python3 dec_time.py      (driver)            python3 dec_time.py --one   (one config, env already set)
"""
import json, os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))


def one():
    sys.path.insert(0, HERE)
    from test_fp8_pingpong import flydsl, inputs, time_ms
    ctx = int(os.environ.get("DEC_CTX", "1000000"))
    out = {}
    for c in map(int, os.environ.get("DEC_CS", "1,4,16").split(",")):
        a = inputs(ctx, c)
        out[f"c{c}"] = time_ms(lambda: flydsl(a), reps=20)
        del a
    print("RESULT " + json.dumps(out), flush=True)


def driver():
    for item in os.environ.get("DEC_CONFIGS", "v2e:AITER_FLYDSL_FP8_QK=1,AITER_FLYDSL_FP8_PV=3").split(";"):
        name, _, envs = item.partition(":")
        env = dict(os.environ)
        for kv in filter(None, envs.split(",")):
            k, _, v = kv.partition("=")
            env[k] = v
        r = subprocess.run([sys.executable, __file__, "--one"], env=env, capture_output=True, text=True)
        line = [l for l in r.stdout.splitlines() if l.startswith("RESULT ")]
        if not line:
            print(f"{name:16s} FAILED: {(r.stderr or r.stdout)[-500:]}", flush=True)
            continue
        res = json.loads(line[0][7:])
        print(f"{name:16s} " + "  ".join(f"{k}: {v:.3f} ms" for k, v in res.items()), flush=True)


if __name__ == "__main__":
    one() if "--one" in sys.argv else driver()
