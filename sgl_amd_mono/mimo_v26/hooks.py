"""Feature hooks: one flag + one internals check + HookRegistry registrations per feature (template pattern).

SGL_MIMO_UA_FP8_HS=1: AITER unified_attention's head-split Q.K dot (128 + 64 columns for a 192-wide head, AITER#7027)
also with an fp8 KV cache. The kernel casts K to the query dtype right after loading it, so the split is the same
math with either cache dtype; AITER enables it for bf16/fp16 caches only ("only where it has been measured") and the
tuned rows key on DT_bf16_bf16. The hooks lift the dtype gate (head 192, no sliding window, unshuffled cache, as
AITER's own gate) and look such calls' configs up as bf16 KV. Measured first in attn/verify_bench.py (fp8hs).
"""

import logging
import os

logger = logging.getLogger("sgl_amd_mono.mimo_v26")

UA = "aiter.ops.triton.attention.unified_attention"
UU = "aiter.ops.triton.utils.unified_attention_utils"


def _fp8_hs_applies(params) -> bool:
    import torch

    return (params.head_size == 192 and params.sliding_window <= 0 and not params.shuffled_kv_cache
            and params.q_dtype in (torch.bfloat16, torch.float16)
            and params.kv_cache_dtype == torch.float8_e4m3fn
            and getattr(params, "v_cache_dtype", params.kv_cache_dtype) == torch.float8_e4m3fn)


def _check_ua_fp8_hs():
    try:
        import importlib
        import inspect

        ua, uu = importlib.import_module(UA), importlib.import_module(UU)
        need = {"head_size", "sliding_window", "shuffled_kv_cache", "q_dtype", "kv_cache_dtype", "v_cache_dtype"}
        missing = need - set(ua._UAParams._fields)
        if missing:
            return f"_UAParams lacks {sorted(missing)}"
        if list(inspect.signature(uu.head_split).parameters)[:2] != ["params", "arch"]:
            return "head_split signature changed"
        if list(inspect.signature(uu.get_unified_attention_config).parameters)[:2] != ["op", "params"]:
            return "get_unified_attention_config signature changed"
    except Exception as e:  # noqa: BLE001
        return f"{type(e).__name__}: {e}"
    return None


def _register_ua_fp8_hs():
    import torch
    from sglang.srt.plugins.hook_registry import HookRegistry, HookType

    def head_split(original, params, arch=None):
        if _fp8_hs_applies(params):
            return 128, 64
        return original(params, arch)

    def get_config(original, op, params, *args, **kwargs):
        if _fp8_hs_applies(params):
            params = params._replace(kv_cache_dtype=torch.bfloat16, v_cache_dtype=torch.bfloat16)
        return original(op, params, *args, **kwargs)

    # Hook the defining module: HookRegistry propagates the patch to modules holding a `from ... import` binding
    # (unified_attention imports both names); hooking those too would wrap twice.
    HookRegistry.register(f"{UU}.head_split", head_split, HookType.AROUND)
    HookRegistry.register(f"{UU}.get_unified_attention_config", get_config, HookType.AROUND)


# ---------------------------------------------------------------------------------------------------------------
# SGL_MIMO_STEPTIME=1: per-step timing without a profiler (diagnostics). GPU events on the forward stream around
# DFlashWorkerV2.forward_batch_generation (the GPU idle at a step boundary = previous end -> this start), host time of
# the scheduler path before it (run_batch start -> worker call) and of the calls seen blocking in profiles
# (Stream.wait_stream, FutureMap._resolve_spec_extras, FutureMap.resolve_seq_lens_cpu). One CSV a rank under
# $SGL_MIMO_STEPTIME_DIR (default /results/steptime), written every 64 steps from events that have completed.
DW = "sglang.srt.speculative.dflash_worker_v2.DFlashWorkerV2"
FM = "sglang.srt.managers.overlap_utils.FutureMap"
SCHED = "sglang.srt.managers.scheduler.Scheduler"


def _check_steptime():
    try:
        import importlib

        dw = importlib.import_module(DW.rsplit(".", 1)[0]).DFlashWorkerV2
        fm = importlib.import_module(FM.rsplit(".", 1)[0]).FutureMap
        sc = importlib.import_module(SCHED.rsplit(".", 1)[0]).Scheduler
        for cls, names in ((dw, ["forward_batch_generation"]), (fm, ["_resolve_spec_extras", "resolve_seq_lens_cpu"]),
                           (sc, ["run_batch"])):
            for n in names:
                if not callable(getattr(cls, n, None)):
                    return f"{cls.__name__}.{n} missing"
    except Exception as e:  # noqa: BLE001
        return f"{type(e).__name__}: {e}"
    return None


class _StepTimer:
    COLS = ["step", "mode", "bs", "gpu_fwd_ms", "gpu_gap_ms", "host_prep_us", "wait_stream_us", "resolve_extras_us",
            "resolve_seqlens_us", "host_fwd_us"]

    def __init__(self):
        import time

        import torch

        self.torch, self.time = torch, time
        self.recs, self.pending, self.n = [], {}, 0
        self.prev_end = None
        self.rb_t0 = None
        self.f = None

    def _file(self):
        if self.f is None:
            d = os.environ.get("SGL_MIMO_STEPTIME_DIR", "/results/steptime")
            os.makedirs(d, exist_ok=True)
            dev = self.torch.cuda.current_device()
            self.f = open(os.path.join(d, f"rank-dev{dev}-pid{os.getpid()}.csv"), "a", buffering=1)
            self.f.write(",".join(self.COLS) + "\n")
        return self.f

    def add(self, key, us):
        self.pending[key] = self.pending.get(key, 0.0) + us

    def flush(self, final=False):
        keep = 0 if final else 8
        done, self.recs = self.recs[:-keep or None], self.recs[-keep:] if keep else []
        f = self._file()
        for r in done:
            try:
                r["e_end"].synchronize()
                fwd = r["e_start"].elapsed_time(r["e_end"])
                gap = r["prev_end"].elapsed_time(r["e_start"]) if r["prev_end"] is not None else float("nan")
            except Exception:  # noqa: BLE001
                fwd = gap = float("nan")
            f.write(",".join(str(x) for x in (r["step"], r["mode"], r["bs"], f"{fwd:.4f}", f"{gap:.4f}",
                                               f"{r.get('host_prep_us', float('nan')):.1f}",
                                               f"{r.get('wait_stream_us', 0.0):.1f}",
                                               f"{r.get('resolve_extras_us', 0.0):.1f}",
                                               f"{r.get('resolve_seqlens_us', 0.0):.1f}",
                                               f"{r['host_fwd_us']:.1f}")) + "\n")


_ST = []


def _timer():
    if not _ST:
        _ST.append(_StepTimer())
    return _ST[0]


def _register_steptime():
    import time

    import torch
    from sglang.srt.plugins.hook_registry import HookRegistry, HookType

    def timed(key):
        def around(original, *args, **kwargs):
            t0 = time.perf_counter()
            try:
                return original(*args, **kwargs)
            finally:
                _timer().add(key, (time.perf_counter() - t0) * 1e6)
        return around

    def run_batch(original, self, *args, **kwargs):
        _timer().rb_t0 = time.perf_counter()
        return original(self, *args, **kwargs)

    def fwd(original, self, batch, *args, **kwargs):
        if torch.cuda.is_current_stream_capturing():
            return original(self, batch, *args, **kwargs)
        st = _timer()
        t0 = time.perf_counter()
        e0 = torch.cuda.Event(enable_timing=True)
        e1 = torch.cuda.Event(enable_timing=True)
        e0.record()
        try:
            return original(self, batch, *args, **kwargs)
        finally:
            e1.record()
            t1 = time.perf_counter()
            rec = dict(st.pending)
            st.pending = {}
            rec.update(step=st.n, mode=str(getattr(batch, "forward_mode", "?")).split(".")[-1],
                       bs=(batch.batch_size() if hasattr(batch, "batch_size") else -1), e_start=e0, e_end=e1,
                       prev_end=st.prev_end, host_fwd_us=(t1 - t0) * 1e6,
                       host_prep_us=((t0 - st.rb_t0) * 1e6) if st.rb_t0 else float("nan"))
            st.prev_end, st.rb_t0 = e1, None
            st.recs.append(rec)
            st.n += 1
            if len(st.recs) >= 64:
                st.flush()

    # Stream.wait_stream: a plain method of torch.cuda.Stream (not an sglang path): wrap directly
    orig_ws = torch.cuda.Stream.wait_stream

    def wait_stream(self, stream):
        t0 = time.perf_counter()
        try:
            return orig_ws(self, stream)
        finally:
            if _ST:
                _ST[0].add("wait_stream_us", (time.perf_counter() - t0) * 1e6)

    torch.cuda.Stream.wait_stream = wait_stream
    HookRegistry.register(f"{SCHED}.run_batch", run_batch, HookType.AROUND)
    HookRegistry.register(f"{DW}.forward_batch_generation", fwd, HookType.AROUND)
    HookRegistry.register(f"{FM}._resolve_spec_extras", timed("resolve_extras_us"), HookType.AROUND)
    HookRegistry.register(f"{FM}.resolve_seq_lens_cpu", timed("resolve_seqlens_us"), HookType.AROUND)
    import atexit

    atexit.register(lambda: _ST and _ST[0].flush(final=True))


# ---------------------------------------------------------------------------------------------------------------
# SGL_MIMO_FUSED_FRONT_FP8=1 (with SGLANG_ROCM_MIMO_FUSED_FRONT=1): MiMo's fused RoPE + V scale + K/V cache insert
# (sglang#44272, mimo_fused_rope_cache) also for an fp8 (e4m3fn) KV cache. Its Triton kernel already divides K and V by
# the cache scales; the store into an fp8 cache converts. The stock launcher accepts bf16 caches only; this launcher is
# the same with the cache dtype gate widened (q / k / v stay bf16). Saves the separate RoPE, V-scale and cache-write
# kernels per layer (decode / DFLASH verify, M <= 128).
MFR = "sglang.kernels.ops.attention.mimo_fused_rope_cache"


def _check_front_fp8():
    try:
        import importlib
        import inspect

        m = importlib.import_module(MFR)
        if not hasattr(m, "_mimo_fused_rope_cache_kernel"):
            return "_mimo_fused_rope_cache_kernel missing"
        params = list(inspect.signature(m.try_mimo_fused_rope_cache).parameters)
        if params != ["q", "k", "v", "positions", "rotary_emb", "v_scale", "fused_args"]:
            return f"try_mimo_fused_rope_cache signature changed: {params}"
    except Exception as e:  # noqa: BLE001
        return f"{type(e).__name__}: {e}"
    return None


def fused_front_fp8(q, k, v, positions, rotary_emb, v_scale, fused_args):
    """try_mimo_fused_rope_cache for an fp8 e4m3fn K/V cache (same checks otherwise). True if it ran."""
    import importlib

    import torch

    m = importlib.import_module(MFR)
    if not m.mimo_fused_front_enabled():
        return False
    if q.shape[0] == 0 or q.shape[0] > 128 or not rotary_emb.is_neox_style:
        return False
    ks, vs = fused_args["k_scale"], fused_args["v_scale"]
    if ks is None or vs is None or ks.numel() != 1 or vs.numel() != 1:
        return False
    q = q.view(q.shape[0], -1, rotary_emb.head_size)
    k = k.view(k.shape[0], -1, rotary_emb.head_size)
    v = v.view(v.shape[0], -1, v.shape[-1])
    key_cache, value_cache = fused_args["key_cache"], fused_args["value_cache"]
    if q.shape[1:] != (16, 192) or k.shape[1:] != (1, 192) or v.shape[1:] != (1, 128):
        return False
    if key_cache.ndim == value_cache.ndim == 5:
        if key_cache.shape[1] != 1 or key_cache.shape[2] * key_cache.shape[4] != 192:
            return False
        if value_cache.shape[1] != 1 or value_cache.shape[2] * value_cache.shape[4] != 128:
            return False
        if key_cache.shape[3] != value_cache.shape[3]:
            return False
        shuffle, page_size, key_x, value_x = True, key_cache.shape[3], key_cache.shape[4], value_cache.shape[4]
        kcs, vcs = key_cache.stride(), value_cache.stride()
    elif key_cache.ndim == value_cache.ndim == 4:
        if key_cache.shape[2:] != (1, 192) or value_cache.shape[2:] != (1, 128):
            return False
        if key_cache.shape[1] != value_cache.shape[1]:
            return False
        shuffle, page_size, key_x, value_x = False, key_cache.shape[1], 1, 1
        kcs, vcs = (*key_cache.stride(), 0), (*value_cache.stride(), 0)
    else:
        return False
    if not (q.dtype == k.dtype == v.dtype == torch.bfloat16):
        return False
    if key_cache.dtype != torch.float8_e4m3fn or value_cache.dtype != torch.float8_e4m3fn:
        return False
    if rotary_emb.rotary_dim != 64:
        return False
    slot_mapping, swa_map = fused_args["slot_mapping"], fused_args["swa_slot_mapping"]
    if slot_mapping.numel() < q.shape[0]:
        return False
    cos_sin = rotary_emb.cos_sin_cache
    if cos_sin.device != q.device or cos_sin.shape[-1] != 64:
        return False
    if not _FF8:
        _FF8.append(1)
        logger.info("mimo_v26: fused front fp8 dispatched (cache %dd, page %d)", key_cache.ndim, page_size)
    m._mimo_fused_rope_cache_kernel[(q.shape[0] * q.shape[1],)](
        q, k, v, cos_sin, positions, slot_mapping, swa_map if swa_map is not None else slot_mapping,
        key_cache, value_cache, *q.stride(), *k.stride(), *v.stride(), *cos_sin.stride(), *kcs, *vcs,
        v_scale, ks, vs, QH=16, QK_D=192, V_D=128, ROTARY_D=64, PAGE_SIZE=page_size, SHUFFLE_CACHE=shuffle,
        HAS_SWA_MAP=swa_map is not None, KEY_X=key_x, VALUE_X=value_x, BLOCK_QK=256, BLOCK_V=128, num_warps=4)
    return True


_FF8 = []


def _register_front_fp8():
    import torch
    from sglang.srt.plugins.hook_registry import HookRegistry, HookType

    def around(original, q, k, v, positions, rotary_emb, v_scale, fused_args):
        kc = fused_args.get("key_cache") if isinstance(fused_args, dict) else None
        if kc is not None and kc.dtype == torch.float8_e4m3fn:
            return fused_front_fp8(q, k, v, positions, rotary_emb, v_scale, fused_args)
        return original(q, k, v, positions, rotary_emb, v_scale, fused_args)

    HookRegistry.register(f"{MFR}.try_mimo_fused_rope_cache", around, HookType.AROUND)


FEATURES = {
    "SGL_MIMO_FUSED_FRONT_FP8": (_check_front_fp8, _register_front_fp8),
    "SGL_MIMO_STEPTIME": (_check_steptime, _register_steptime),
    "SGL_MIMO_UA_FP8_HS": (_check_ua_fp8_hs, _register_ua_fp8_hs),
}


def register_all():
    installed = []
    for flag, (check, reg) in FEATURES.items():
        if os.environ.get(flag, "0") in ("", "0"):
            continue
        err = check()
        if err:
            logger.error("mimo_v26: %s not installed: internals changed: %s", flag, err)
            continue
        reg()
        installed.append(flag)
    return installed
