#!/bin/sh
# Moves the patches onto a newer commit of the base: by default the tip of the
# branch in .gitmodules, or the branch, tag or commit given.
#
# If a patch conflicts, resolve it in qemu, run git rebase --continue there,
# then scripts/export-patches.sh. The new base is already staged.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
OLD=$(git ls-files -s qemu | awk '{print $2}')
REF=${1:-$(git config -f .gitmodules submodule.qemu.branch)}

git -C qemu fetch --depth=1 origin "$REF"
NEW=$(git -C qemu rev-parse FETCH_HEAD)
if [ "$NEW" = "$OLD" ]; then
    echo "The base is already $(git -C qemu rev-parse --short "$NEW")."
    exit 0
fi

# Staged before the rebase, so that export-patches.sh uses it after conflicts
git update-index --cacheinfo "160000,$NEW,qemu"
git -C qemu rebase --onto "$NEW" "$OLD" gametiger
scripts/export-patches.sh
echo "Moved the patches onto $(git -C qemu rev-parse --short "$NEW"). Commit with: git add patches && git commit"
