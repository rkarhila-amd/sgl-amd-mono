// LD_PRELOAD shim: dump the explicit kernel arguments of one HIP module launch (any FlyDSL / module kernel) for
// replay_any.py. Intercepts hipModuleLaunchKernel and hipExtModuleLaunchKernel; a launch matches when its kernel name
// (hipKernelNameRef) contains $SHIM_MATCH; the $SHIM_NTH-th match (0-based, default 0) is dumped to $SHIM_OUT/launch.txt:
//   name <kernel name>
//   grid gx gy gz        (work-groups)
//   block bx by bz
//   shmem <dynamic LDS bytes>
//   params <n>  then one line per param: <size> <hex bytes>     (sizes from $SHIM_SIZES, comma-separated)
//   or extra <size> <hex bytes>                                  (a launch with a packed kernarg buffer)
// Without $SHIM_SIZES nothing is dumped (pass 1 of capture_any.py: compile only). Every launch's name is appended
// to $SHIM_OUT/names.txt when $SHIM_LOG_NAMES=1.
//   gcc -shared -fPIC -O1 -o launch_shim.so launch_shim.c -ldl
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef int hipError_t;
typedef void *hipFunction_t;
typedef void *hipStream_t;
typedef void *hipEvent_t;

static int g_seen = 0;

static const char *kname(hipFunction_t f) {
  static const char *(*ref)(hipFunction_t) = 0;
  static int tried = 0;
  if (!tried) {
    ref = (const char *(*)(hipFunction_t))dlsym(RTLD_DEFAULT, "hipKernelNameRef");
    tried = 1;
  }
  const char *n = ref ? ref(f) : 0;
  return n ? n : "";
}

static void hexline(FILE *o, const unsigned char *p, size_t n) {
  for (size_t i = 0; i < n; i++) fprintf(o, "%02x", p[i]);
  fputc('\n', o);
}

static void maybe_dump(hipFunction_t f, unsigned gx, unsigned gy, unsigned gz, unsigned bx, unsigned by, unsigned bz,
                       unsigned shmem, void **params, void **extra) {
  const char *out = getenv("SHIM_OUT");
  if (!out) return;
  const char *name = kname(f);
  char path[4096];
  if (getenv("SHIM_LOG_NAMES") && atoi(getenv("SHIM_LOG_NAMES"))) {
    snprintf(path, sizeof path, "%s/names.txt", out);
    FILE *o = fopen(path, "a");
    if (o) { fprintf(o, "%s grid %u %u %u block %u %u %u\n", name, gx, gy, gz, bx, by, bz); fclose(o); }
  }
  const char *match = getenv("SHIM_MATCH");
  const char *sizes = getenv("SHIM_SIZES");
  if (!match || !sizes || !strstr(name, match)) return;
  int nth = getenv("SHIM_NTH") ? atoi(getenv("SHIM_NTH")) : 0;
  if (g_seen++ != nth) return;
  snprintf(path, sizeof path, "%s/launch.txt", out);
  FILE *o = fopen(path, "w");
  if (!o) return;
  fprintf(o, "name %s\ngrid %u %u %u\nblock %u %u %u\nshmem %u\n", name, gx, gy, gz, bx, by, bz, shmem);
  if (params) {
    int n = 0;
    size_t sz[1024];
    const char *s = sizes;
    while (*s && n < 1024) {
      sz[n++] = strtoul(s, (char **)&s, 10);
      if (*s == ',') s++;
    }
    fprintf(o, "params %d\n", n);
    for (int i = 0; i < n; i++) {
      fprintf(o, "%zu ", sz[i]);
      hexline(o, (const unsigned char *)params[i], sz[i]);
    }
  } else if (extra) {
    void *buf = 0;
    size_t size = 0;
    for (int i = 0; extra[i] != (void *)3 && i < 16; i += 2) {
      if (extra[i] == (void *)1) buf = extra[i + 1];
      if (extra[i] == (void *)2) size = *(size_t *)extra[i + 1];
    }
    fprintf(o, "extra %zu ", size);
    hexline(o, (const unsigned char *)buf, size);
  }
  fclose(o);
}

// $SHIM_DUMP_CO=1: every code object loaded with hipModuleLoadData(Ex) is written to $SHIM_OUT/co-<n>.hsaco (size
// from the ELF header: section headers are last in an AMDGPU code object).
static void dump_co(const void *image) {
  const char *out = getenv("SHIM_OUT");
  if (!out || !getenv("SHIM_DUMP_CO") || !atoi(getenv("SHIM_DUMP_CO")) || !image) return;
  const unsigned char *p = (const unsigned char *)image;
  if (memcmp(p, "__CLANG_OFFLOAD_BUNDLE__", 24) == 0) {  // a bundle: dump its amdgcn entries
    uint64_t ne = *(const uint64_t *)(p + 24);
    const unsigned char *q = p + 32;
    for (uint64_t i = 0; i < ne && i < 64; i++) {
      uint64_t off = *(const uint64_t *)q, tl = *(const uint64_t *)(q + 16);
      if (tl < 4096 && memmem(q + 24, tl, "amdgcn", 6)) dump_co(p + off);
      q += 24 + tl;
    }
    return;
  }
  if (memcmp(p, "\x7f" "ELF", 4) != 0) return;
  uint64_t shoff = *(const uint64_t *)(p + 40);
  uint16_t shentsize = *(const uint16_t *)(p + 58), shnum = *(const uint16_t *)(p + 60);
  size_t size = shoff + (size_t)shentsize * shnum;
  static int n = 0;
  char path[4096];
  snprintf(path, sizeof path, "%s/co-%03d.hsaco", out, n++);
  FILE *o = fopen(path, "wb");
  if (o) { fwrite(p, 1, size, o); fclose(o); }
}

hipError_t hipModuleLoadData(void **module, const void *image) {
  static hipError_t (*real)(void **, const void *) = 0;
  if (!real) real = dlsym(RTLD_NEXT, "hipModuleLoadData");
  dump_co(image);
  return real(module, image);
}

hipError_t hipModuleLoadDataEx(void **module, const void *image, unsigned n, void *opts, void **vals) {
  static hipError_t (*real)(void **, const void *, unsigned, void *, void **) = 0;
  if (!real) real = dlsym(RTLD_NEXT, "hipModuleLoadDataEx");
  dump_co(image);
  return real(module, image, n, opts, vals);
}

hipError_t hipModuleLaunchKernel(hipFunction_t f, unsigned gx, unsigned gy, unsigned gz, unsigned bx, unsigned by,
                                 unsigned bz, unsigned shmem, hipStream_t st, void **params, void **extra) {
  static hipError_t (*real)(hipFunction_t, unsigned, unsigned, unsigned, unsigned, unsigned, unsigned, unsigned,
                            hipStream_t, void **, void **) = 0;
  if (!real) real = dlsym(RTLD_NEXT, "hipModuleLaunchKernel");
  maybe_dump(f, gx, gy, gz, bx, by, bz, shmem, params, extra);
  return real(f, gx, gy, gz, bx, by, bz, shmem, st, params, extra);
}

hipError_t hipExtModuleLaunchKernel(hipFunction_t f, unsigned wx, unsigned wy, unsigned wz, unsigned bx, unsigned by,
                                    unsigned bz, size_t shmem, hipStream_t st, void **params, void **extra,
                                    hipEvent_t e0, hipEvent_t e1, unsigned flags) {
  static hipError_t (*real)(hipFunction_t, unsigned, unsigned, unsigned, unsigned, unsigned, unsigned, size_t,
                            hipStream_t, void **, void **, hipEvent_t, hipEvent_t, unsigned) = 0;
  if (!real) real = dlsym(RTLD_NEXT, "hipExtModuleLaunchKernel");
  maybe_dump(f, bx ? wx / bx : wx, by ? wy / by : wy, bz ? wz / bz : wz, bx, by, bz, (unsigned)shmem, params, extra);
  return real(f, wx, wy, wz, bx, by, bz, shmem, st, params, extra, e0, e1, flags);
}
