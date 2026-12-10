"""fp32 reference check of a captured varlen (prefill) attention launch: rel L2 of the capture's own output (after.pt)
and of saved replay outputs (replay_any.py --save) against fp32 causal attention for sampled query rows.
    python3 ref_check.py CAPTURE_DIR [name=saved.pt ...] [--rows 256]
The capture comes from capture_any.py --workload varlen (one sequence: lq queries at the end of ctx keys)."""
import json, sys
import torch

DEV = "cuda" if torch.cuda.is_available() else "cpu"


def main():
    d = sys.argv[1]
    rows_n = 256
    saved = []
    for x in sys.argv[2:]:
        if x.startswith("--rows="):
            rows_n = int(x.split("=")[1])
        else:
            n, _, p = x.partition("=")
            saved.append((n, p))
    meta = json.load(open(f"{d}/meta.json"))
    before = torch.load(f"{d}/before.pt")
    after = torch.load(f"{d}/after.pt")
    ctx, lq = meta["capture"]["ctx"], meta["capture"]["lq"]
    T = meta["tensors"]
    def find(pred):
        idx = [i for i, t in enumerate(T) if pred(t)]
        assert len(idx) == 1, (idx, [T[i] for i in idx])
        return idx[0]
    iq = find(lambda t: t["dtype"] == "torch.bfloat16" and t["shape"][-1] == 192)
    wo = set(meta.get("write_only", []))
    io = [i for i in after if i not in wo and T[i]["dtype"] == "torch.bfloat16" and T[i]["shape"][-1] == 128 and len(T[i]["shape"]) == 3]
    assert len(io) == 1, io
    io = io[0]
    ik = find(lambda t: len(t["shape"]) == 4 and t["shape"][-1] == 192)
    iv = find(lambda t: len(t["shape"]) == 4 and t["shape"][-1] == 128)
    ib = find(lambda t: t["dtype"] == "torch.int32" and len(t["shape"]) == 2 and t["shape"][0] == 1)
    q = before[iq].float().to(DEV)
    kc, vc, bt = before[ik].to(DEV), before[iv].to(DEV), before[ib][0].long().to(DEV)
    f8 = torch.float8_e4m3fn
    kc = kc.view(f8) if kc.dtype != f8 else kc
    vc = vc.view(f8) if vc.dtype != f8 else vc
    page = kc.shape[1]
    tok = torch.arange(ctx, device=DEV)
    k = kc[bt[tok // page], tok % page, 0].float()
    v = vc[bt[tok // page], tok % page, 0].float()
    # Only rows this launch writes: split (tail) blocks are finished by a separate reduce kernel, so their rows in
    # `out` still hold the buffer's previous contents after this launch.
    written = (after[io].view(lq, -1) != before[io].view(lq, -1)).any(1).nonzero().flatten()
    print(f"rows written by this launch: {written.numel()} of {lq}", flush=True)
    rows = written[torch.linspace(0, written.numel() - 1, rows_n).long()].to(DEV)
    qs = q[rows]                                              # [R, 16, 192]
    sc = torch.einsum("rhd,kd->rhk", qs, k) * (192 ** -0.5)
    pos = ctx - lq + rows
    sc = sc.masked_fill((tok[None, :] > pos[:, None])[:, None, :], float("-inf"))
    ref = torch.einsum("rhk,kd->rhd", torch.softmax(sc, -1), v)
    outs = [("flydsl (capture)", after[io])] + [(n, torch.load(p)[io]) for n, p in saved]
    for a_ in range(len(outs)):
        for b_ in range(a_ + 1, len(outs)):
            if torch.equal(outs[a_][1].view(torch.uint8), outs[b_][1].view(torch.uint8)):
                print(f"{outs[a_][0]} == {outs[b_][0]} (bit-identical)", flush=True)
    for n, o in outs:
        o = o.float().to(DEV)[rows]
        print(f"{n:22s} rel L2 vs fp32 {((o - ref).norm() / ref.norm()).item():.4f}  max abs {(o - ref).abs().max().item():.3e}"
              f"  (max |ref| {ref.abs().max().item():.3e}, {rows_n} rows x 16 heads)", flush=True)


if __name__ == "__main__":
    main()
