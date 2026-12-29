#!/bin/sh
# Checks out QEMU at the commit this repository pins, and applies patches/ to
# it as commits on the branch gametiger. Run it again after pulling changes.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

git submodule update --init qemu
BASE=$(git ls-files -s qemu | awk '{print $2}')

cd qemu
if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
    echo "qemu has changes that are not committed: commit or stash them first." >&2
    exit 1
fi
if git rev-parse -q --verify refs/heads/gametiger >/dev/null; then
    git branch -f gametiger-previous gametiger
    echo "The earlier branch gametiger is kept as gametiger-previous."
fi
git checkout -q -B gametiger "$BASE"

# git am needs a committer, which a fresh machine may not have
if ! git config user.email >/dev/null; then
    set -- -c user.name=GameTiger -c user.email=gametiger@localhost
else
    set --
fi
git "$@" am -q --committer-date-is-author-date "$ROOT"/patches/*.patch
echo "Applied $(git rev-list --count "$BASE..gametiger") patches on $(git rev-parse --short "$BASE")."
