#!/bin/sh
# Copies the Blood packages we patch into vendor/, straight from an upstream checkout.
#
# We can't use `ui` as a normal dependency: on Linux it doesn't build outside Blood's own
# repository (upstream issue #229), and we carry patches anyway. This writes the untouched
# upstream files, so after an upgrade `git diff vendor/` shows exactly which of our patches
# from vendor/PATCHES.md got lost and need to go back in.
#
# usage: tools/vendor.sh /path/to/blood-checkout
set -eu
src=${1:?usage: tools/vendor.sh /path/to/blood-checkout}
root=$(cd "$(dirname "$0")/.." && pwd)
[ -f "$src/pkg/ui/package.blood" ] || { echo "no pkg/ui in $src" >&2; exit 1; }

mkdir -p "$root/vendor"
for p in abi ui verify; do
    rsync -a --delete \
        --exclude=/android --exclude=/web --exclude=/desktop --exclude=/terminal \
        --exclude=/inbox --exclude=/examples --exclude=/app \
        --exclude='android_*_tests.blood' --exclude='mac_*_tests.blood' --exclude='win_*_tests.blood' \
        "$src/pkg/$p/" "$root/vendor/$p/"
done
cp "$src/LICENSE" "$root/vendor/LICENSE"
cp "$src/THIRD-PARTY-NOTICES.md" "$root/vendor/THIRD-PARTY-NOTICES.md"
cp "$src/UNICODE-LICENSE.txt" "$root/vendor/UNICODE-LICENSE.txt"

# Batch paths in a manifest start at the workspace root, and ours is vendor/, not pkg/.
find "$root/vendor" -name package.blood -exec sed -i 's|"pkg/|"vendor/|g' {} +
# ui's own tests read the C sources by path from the workspace root, so those paths move too.
find "$root/vendor" -name '*_tests.blood' -exec sed -i -E 's#pkg/(ui|abi|verify)/#vendor/\1/#g; s#-Ipkg/ui#-Ivendor/ui#g' {} +
git -C "$src" log -1 --format='anomalyco/blood %H (%cs)' > "$root/vendor/UPSTREAM"
