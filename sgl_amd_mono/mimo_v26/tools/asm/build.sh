#!/usr/bin/env bash
# Assemble a gfx950 kernel source (FlyDSL's final ISA dump or a hand-edited copy) into a loadable code object:
#   build.sh in.s out.hsaco
# Uses the LLVM in the image (pip ROCm SDK) or /opt/rocm/llvm.
set -e
LLVM=$(dirname "$(ls /opt/venv/lib/python3*/site-packages/_rocm_sdk_devel/lib/llvm/bin/clang /opt/rocm/llvm/bin/clang 2>/dev/null | head -1)")
o=$(mktemp --suffix .o)
"$LLVM/clang" -x assembler -target amdgcn-amd-amdhsa-unknown -mcpu=gfx950 -c "$1" -o "$o"
"$LLVM/ld.lld" -shared "$o" -o "$2"
rm -f "$o"
echo "built $2 ($(stat -c %s "$2") bytes) from $1"
