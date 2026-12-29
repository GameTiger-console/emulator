#!/bin/sh
# Builds build/qemu-system-arm from qemu, once scripts/setup.sh applied the
# patches. Arguments are given to configure, which then runs again.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)

if [ ! -f "$ROOT/qemu/hw/arm/gametiger_v3.c" ]; then
    echo "The patches are not applied: run scripts/setup.sh first." >&2
    exit 1
fi

mkdir -p "$ROOT/build"
cd "$ROOT/build"
NINJA=${NINJA:-ninja}
if [ ! -f build.ninja ] || [ $# -gt 0 ]; then
    ../qemu/configure --target-list=arm-softmmu --disable-docs --disable-werror \
        --ninja="$NINJA" "$@"
fi
"$NINJA" qemu-system-arm
echo "Built $ROOT/build/qemu-system-arm"
