# SPDX-License-Identifier: Apache-2.0
"""Compile FlyDSL launches in worker processes, off the serving process's critical path.

A monokernel build compiles one launch for each (width, variant) on its first call,
inside a loop whose launches wait on the peer ranks, so every compile is serial and
the GPU-side work between them is milliseconds. Compiling needs no GPU and no device
state: every launch argument of these launchers is an ``Int64`` address or an
``Int32``, and what a launch compiles to is decided by the arguments of its builder
(``kda_layer(b, cfg, ...)``). So a worker process can build the same launcher from the
same builder arguments, compile it (``flyc.compile(..., compile_only=True)``) and
export it (``export_to_c``); the serving process then loads the object
(``flyc.load_module``, a few ms, no tracing) and hands it to the launcher, which
``_run_compiled`` calls directly from then on.

Workers are plain subprocesses (``python -m sgl_amd_mono.common.prebuild``), not a
multiprocessing pool: a spawned multiprocessing child re-imports the server's main
module, and FlyDSL's tracing is not thread-safe, so threads are no option. Each
worker hides every GPU (``HIP_VISIBLE_DEVICES=``), takes the arch from
``FLYDSL_GPU_ARCH`` / ``SGLANG_AMD_MONO_ARCH`` and runs at a lower priority, so it
competes as little as it can with weight loading.

A job is ``(builder, kwargs)``: ``builder`` is ``"module:function"`` returning the
launcher (or a tuple whose first item is the launcher). Its name is a digest of the
builder, its arguments and the package's sources, so a job the serving process asks
for later under the same arguments finds the object a prediction already built; a
prediction that missed costs only worker time.

Environment:

- ``SGLANG_AMD_MONO_PREBUILD``: ``1`` (default) on, ``0`` off.
- ``SGLANG_AMD_MONO_PREBUILD_WORKERS``: workers per rank (default: 3/4 of the CPUs
  shared by the local ranks, at most what memory allows).
- ``SGLANG_AMD_MONO_PREBUILD_DIR``: where objects go (default: a fresh directory under
  the system temp dir; a persistent directory makes later starts load them).
"""

from __future__ import annotations

import hashlib
import importlib
import logging
import os
import pickle
import struct
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

logger = logging.getLogger(__name__)

ENV = "SGLANG_AMD_MONO_PREBUILD"
WORKERS_ENV = "SGLANG_AMD_MONO_PREBUILD_WORKERS"
DIR_ENV = "SGLANG_AMD_MONO_PREBUILD_DIR"
# measured peak RSS of a worker compiling a wide Kimi-K3.1 launch: about 1.2 GB
WORKER_BYTES = 1_600_000_000
# argument value for every launcher parameter at compile time: any non-zero value
# (all-zero arguments fold into code LLVM cannot select)
DUMMY_ARG = 4096


def enabled() -> bool:
    return os.environ.get(ENV, "1") == "1"


def _say(msg: str) -> None:
    import torch.distributed as dist

    rank = dist.get_rank() if dist.is_available() and dist.is_initialized() else 0
    if rank == 0 or os.environ.get("SGLANG_AMD_MONO_PREBUILD_VERBOSE") == "1":
        print(f"[mono prebuild r{rank} t={time.time():.1f}] {msg}", flush=True)


# ---------------------------------------------------------------- job identity
_SOURCES_DIGEST = None


def _sources_digest() -> str:
    """Digest of this package's Python sources and of FlyDSL's version."""
    global _SOURCES_DIGEST
    if _SOURCES_DIGEST is None:
        import flydsl

        h = hashlib.sha1(usedforsecurity=False)
        h.update(str(getattr(flydsl, "__version__", "?")).encode())
        root = Path(__file__).resolve().parents[1]
        for p in sorted(root.rglob("*.py")):
            h.update(str(p.relative_to(root)).encode())
            h.update(p.read_bytes())
        _SOURCES_DIGEST = h.hexdigest()[:12]
    return _SOURCES_DIGEST


def job_name(builder: str, kwargs: dict) -> str:
    h = hashlib.sha1(usedforsecurity=False)
    h.update(_sources_digest().encode())
    h.update(builder.encode())
    h.update(repr(sorted(kwargs.items())).encode())
    return "mk" + h.hexdigest()[:24]


# ---------------------------------------------------------------- the worker side
def _read_frame(f):
    head = f.read(4)
    if len(head) < 4:
        return None
    (n,) = struct.unpack("<I", head)
    return pickle.loads(f.read(n))


def _write_frame(f, obj) -> None:
    data = pickle.dumps(obj, protocol=pickle.HIGHEST_PROTOCOL)
    f.write(struct.pack("<I", len(data)) + data)
    f.flush()


def _build_one(job: dict, out_dir: str) -> dict:
    import inspect

    import flydsl.compiler as flyc

    t0 = time.time()
    module, _, attr = job["builder"].partition(":")
    fn = importlib.import_module(module)
    for part in attr.split("."):
        fn = getattr(fn, part)
    launch = fn(**job["kwargs"])
    if isinstance(launch, tuple):
        launch = launch[0]
    names = [n for n in inspect.signature(launch.func).parameters if n != "stream"]
    t1 = time.time()
    cf = flyc.compile(launch, *([DUMMY_ARG] * len(names)), compile_only=True)
    t2 = time.time()
    name = job["name"]
    cf.export_to_c(out_dir, name, function_prefix=name)
    t3 = time.time()
    return dict(
        name=name,
        path=os.path.join(out_dir, name + ".o"),
        build_s=t1 - t0,
        compile_s=t2 - t1,
        export_s=t3 - t2,
        done_at=t3,
    )


def _all_cpus() -> set:
    """The CPUs this container may use (its cgroup's cpuset, else every online CPU).
    Not this process's affinity: SGLang pins each rank to a few CPUs, and a worker
    would inherit its rank's pinning."""
    for path in (
        "/sys/fs/cgroup/cpuset.cpus.effective",
        "/sys/fs/cgroup/cpuset/cpuset.effective_cpus",
    ):
        try:
            text = open(path).read().strip()
        except OSError:
            continue
        cpus = set()
        for part in text.split(","):
            if "-" in part:
                lo, hi = part.split("-")
                cpus.update(range(int(lo), int(hi) + 1))
            elif part:
                cpus.add(int(part))
        if cpus:
            return cpus
    return set(range(os.cpu_count() or 1))


def worker_main(job_fd: int, result_fd: int, out_dir: str) -> None:
    """Build jobs read from ``job_fd`` until it closes; one result frame a job."""
    try:
        os.nice(10)
    except OSError:
        pass
    try:
        os.sched_setaffinity(0, _all_cpus())
    except (AttributeError, OSError):
        pass
    jobs = os.fdopen(job_fd, "rb")
    results = os.fdopen(result_fd, "wb")
    _write_frame(results, dict(ready=os.getpid(), at=time.time()))
    while True:
        job = _read_frame(jobs)
        if job is None:
            return
        try:
            res = _build_one(job, out_dir)
        except BaseException as e:  # noqa: BLE001 - report, keep serving
            import traceback

            res = dict(
                name=job["name"],
                error=f"{type(e).__name__}: {e}",
                trace=traceback.format_exc()[-3000:],
            )
        _write_frame(results, res)


# ---------------------------------------------------------------- the serving side
def _default_workers(local_ranks: int) -> int:
    v = os.environ.get(WORKERS_ENV)
    if v:
        return max(1, int(v))
    # not this process's affinity: SGLang pins each rank to a few CPUs, and the
    # workers take every CPU of the host (_all_cpus)
    cpus = len(_all_cpus())
    n = max(1, int(cpus * 0.75) // max(1, local_ranks))
    try:
        with open("/proc/meminfo") as f:
            avail = next(
                int(line.split()[1]) * 1024
                for line in f
                if line.startswith("MemAvailable:")
            )
        # leave half of what is available to the server (pinned staging, page cache)
        n = min(n, max(1, int(avail * 0.5 / WORKER_BYTES) // max(1, local_ranks)))
    except (OSError, StopIteration):
        pass
    return n


class _Worker:
    def __init__(self, pool: Pool, idx: int):
        self.pool, self.idx = pool, idx
        job_r, self._job_w = os.pipe()
        self._res_r, res_w = os.pipe()
        env = dict(os.environ)
        env.update(pool.worker_env)
        log = open(os.path.join(pool.dir, f"worker{idx}.log"), "ab")
        self.proc = subprocess.Popen(
            [
                sys.executable,
                "-m",
                "sgl_amd_mono.common.prebuild",
                str(job_r),
                str(res_w),
                pool.dir,
            ],
            pass_fds=(job_r, res_w),
            stdin=subprocess.DEVNULL,
            stdout=log,
            stderr=subprocess.STDOUT,
            env=env,
            close_fds=True,
        )
        os.close(job_r)
        os.close(res_w)
        log.close()
        self.jobs = os.fdopen(self._job_w, "wb")
        self.results = os.fdopen(self._res_r, "rb")
        self.thread = threading.Thread(
            target=self._run, name=f"mono-prebuild-{idx}", daemon=True
        )
        self.thread.start()

    def _run(self):
        ready = _read_frame(self.results)
        if ready is None:
            self.pool._worker_died(self, "exited before it was ready")
            return
        self.pool._mark_ready(ready)
        while True:
            job = self.pool._next_job()
            if job is None:
                break
            try:
                _write_frame(self.jobs, job)
                res = _read_frame(self.results)
            except (BrokenPipeError, OSError) as e:
                res = None
                err = str(e)
            else:
                err = "exited"
            if res is None:
                self.pool._finish(
                    dict(name=job["name"], error=f"worker {self.idx} {err}")
                )
                self.pool._worker_died(self, err)
                return
            self.pool._finish(res)
        try:
            self.jobs.close()
        except OSError:
            pass


class Pool:
    """Workers building jobs in submission order; results by job name."""

    def __init__(self, workers: int, out_dir: str | None = None, tag: str = ""):
        base = os.environ.get(DIR_ENV)
        if out_dir is None:
            if base:
                out_dir = os.path.join(base, _sources_digest())
                os.makedirs(out_dir, exist_ok=True)
            else:
                out_dir = tempfile.mkdtemp(prefix=f"mono_prebuild_{tag}_")
        self.dir = out_dir
        from sgl_amd_mono.common import arch

        self.worker_env = {
            "HIP_VISIBLE_DEVICES": "",
            "CUDA_VISIBLE_DEVICES": "",
            "FLYDSL_GPU_ARCH": arch.ARCH,
            "SGLANG_AMD_MONO_ARCH": arch.ARCH,
            "SGLANG_AMD_MONO_BLOCKS": str(arch.BLOCKS),
            "SGLANG_AMD_MONO_PREBUILD_WORKER": "1",
            # each worker is one process; no OpenMP / BLAS thread fan-out
            "OMP_NUM_THREADS": "1",
        }
        self._lock = threading.Condition()
        self._queue: list[dict] = []
        self._known: dict[str, dict] = {}  # name -> job
        self._results: dict[str, dict] = {}
        self._cancelled: set[str] = set()
        self._closed = False
        self.started_at = time.time()
        self.first_ready_at = None
        self.n_workers = workers
        self.workers = [_Worker(self, i) for i in range(workers)]

    # -- called by worker threads
    def _mark_ready(self, ready):
        with self._lock:
            if self.first_ready_at is None:
                self.first_ready_at = time.time()

    def _next_job(self):
        with self._lock:
            while True:
                while self._queue:
                    job = self._queue.pop(0)
                    if job["name"] in self._cancelled:
                        self._results[job["name"]] = dict(
                            name=job["name"], error="cancelled"
                        )
                        self._lock.notify_all()
                        continue
                    job["started_at"] = time.time()
                    return job
                if self._closed:
                    return None
                self._lock.wait()

    def _finish(self, res):
        with self._lock:
            job = self._known.get(res["name"])
            if job is not None:
                res["started_at"] = job.get("started_at")
            self._results[res["name"]] = res
            self._lock.notify_all()

    def _worker_died(self, worker, why):
        logger.warning("mono prebuild: worker %d: %s", worker.idx, why)
        with self._lock:
            self.workers = [w for w in self.workers if w is not worker]
            if not self.workers:
                # nobody left to build the queue: every queued job fails over to the JIT path
                for job in self._queue:
                    self._results[job["name"]] = dict(
                        name=job["name"], error="no worker left"
                    )
                self._queue.clear()
            self._lock.notify_all()

    # -- called by the serving process
    def submit(self, builder: str, kwargs: dict, *, front: bool = False) -> str:
        name = job_name(builder, kwargs)
        with self._lock:
            self._cancelled.discard(name)
            if name in self._known:
                res = self._results.get(name)
                if res is not None and res.get("error") == "cancelled":
                    del self._results[name]
                else:
                    return name
            job = dict(
                name=name, builder=builder, kwargs=kwargs, submitted_at=time.time()
            )
            self._known[name] = job
            if os.path.exists(os.path.join(self.dir, name + ".o")):
                self._results[name] = dict(
                    name=name, path=os.path.join(self.dir, name + ".o"), cached=True
                )
                return name
            if not self.workers:
                self._results[name] = dict(name=name, error="no worker left")
                return name
            if front:
                self._queue.insert(0, job)
            else:
                self._queue.append(job)
            self._lock.notify_all()
        return name

    def keep_only(self, names) -> int:
        """Drop queued jobs not in ``names`` (a prediction the exact plan does not
        need); returns how many were dropped."""
        keep = set(names)
        with self._lock:
            drop = [j for j in self._queue if j["name"] not in keep]
            self._queue = [j for j in self._queue if j["name"] in keep]
            for j in drop:
                self._results[j["name"]] = dict(name=j["name"], error="cancelled")
            self._lock.notify_all()
        return len(drop)

    def prioritize(self, names) -> None:
        """Move queued jobs in ``names`` to the front, in that order."""
        order = {n: i for i, n in enumerate(names)}
        with self._lock:
            first = sorted(
                (j for j in self._queue if j["name"] in order),
                key=lambda j: order[j["name"]],
            )
            rest = [j for j in self._queue if j["name"] not in order]
            self._queue = first + rest

    def wait(self, names, timeout: float | None = None) -> dict:
        names = list(names)
        end = None if timeout is None else time.time() + timeout
        with self._lock:
            while any(n not in self._results for n in names):
                left = None if end is None else end - time.time()
                if left is not None and left <= 0:
                    break
                self._lock.wait(timeout=min(left, 30) if left else 30)
            return {n: self._results.get(n) for n in names}

    def result(self, name):
        with self._lock:
            return self._results.get(name)

    def stats(self) -> dict:
        with self._lock:
            res = list(self._results.values())
            return dict(
                submitted=len(self._known),
                done=sum(1 for r in res if "path" in r),
                failed=sum(
                    1 for r in res if "error" in r and r["error"] != "cancelled"
                ),
                cancelled=sum(1 for r in res if r.get("error") == "cancelled"),
                queued=len(self._queue),
                workers=len(self.workers),
            )

    def close(self) -> None:
        with self._lock:
            self._closed = True
            self._queue.clear()
            self._lock.notify_all()
        for w in list(self.workers):
            try:
                w.jobs.close()
            except OSError:
                pass

    def terminate(self) -> None:
        self.close()
        for w in list(self.workers):
            if w.proc.poll() is None:
                w.proc.terminate()


# ---------------------------------------------------------------- one pool a process
# A spec starts it when the weights start loading (a prediction) or at its build; every
# build step of the spec then submits to it, and the last one closes it.
_SHARED: Pool | None = None


def shared_pool(local_ranks: int, tag: str = "") -> Pool | None:
    """This process's pool, started on the first call; None when prebuilding is off."""
    global _SHARED
    if not enabled():
        return None
    if _SHARED is None:
        _SHARED = Pool(_default_workers(local_ranks), tag=tag)
    return _SHARED


def has_shared_pool() -> bool:
    return _SHARED is not None


def close_shared_pool() -> None:
    global _SHARED
    if _SHARED is not None:
        _SHARED.close()
        _SHARED = None


def build_and_attach(pool: Pool, entries) -> dict:
    """Submit ``entries`` (``(builder, kwargs)``), wait for them and hand each launcher
    its object. Returns counts and the time waited; a failed build stays on the JIT
    path (its launcher compiles at its first call, as without prebuilding)."""
    t0 = time.time()
    names = [pool.submit(builder, kw) for builder, kw in entries]
    pool.prioritize(names)
    res = pool.wait(names)
    waited = time.time() - t0
    attached = failed = 0
    for (builder, kw), name in zip(entries, names):
        r = res.get(name) or {}
        if "path" not in r:
            failed += 1
            logger.warning(
                "mono prebuild: %s(%s): %s; compiling it here",
                builder,
                kw,
                r.get("error", "no result"),
            )
            if r.get("trace"):
                logger.warning("%s", r["trace"])
            continue
        module, _, attr = builder.partition(":")
        launch = getattr(importlib.import_module(module), attr)(**kw)
        if isinstance(launch, tuple):
            launch = launch[0]
        if getattr(launch, "_cf", None) is None:
            attach(launch, r["path"])
        attached += 1
    return dict(
        attached=attached, failed=failed, waited_s=waited, builds=len(set(names))
    )


def attach(launch, path: str) -> None:
    """Hand ``launch`` the object at ``path``: ``_run_compiled`` then calls it directly
    (no trace, no compile). Loads the GPU code on the current device."""
    import flydsl.compiler as flyc

    launch._cf = flyc.load_module(path)


if __name__ == "__main__":
    worker_main(int(sys.argv[1]), int(sys.argv[2]), sys.argv[3])
