#!/bin/sh
# Writes the commits of the branch gametiger in qemu back to patches/, one
# file for each commit. Commit the result in this repository.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
BASE=$(git -C "$ROOT" ls-files -s qemu | awk '{print $2}')

rm -f "$ROOT"/patches/*.patch
git -C "$ROOT/qemu" format-patch -q --zero-commit --no-signature --no-numbered \
    -o "$ROOT/patches" "$BASE..gametiger"
git -C "$ROOT" status --short patches
