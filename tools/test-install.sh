#!/bin/bash
# Installs two trial releases into an empty home folder, one after the other, and takes them away again.
#
#     tools/release.sh 0.1.0 a linux-x64 && tools/release.sh 0.1.0 a list      the same with 0.1.1 and b
#     tools/test-install.sh a b
#
# Nothing here touches your real home, and nothing goes over the network.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd); a=$(cd "$1" && pwd); b=$(cd "$2" && pwd)
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
# Names people really have.
export HOME="$t/ho me & 100%"; mkdir -p "$HOME"
unset XDG_DATA_HOME XDG_CONFIG_HOME XDG_STATE_HOME
export BLED_URL="$t/www" PATH="$HOME/.local/bin:$PATH"
bad() { echo "FAILED: $*" >&2; exit 1; }
publish() { v=$(sed -n '1s/^version //p' "$1/latest.txt"); mkdir -p "$t/www/latest/download" "$t/www/download/v$v"; cp "$1/latest.txt" "$t/www/latest/download/"; cp "$1"/bled-* "$t/www/download/v$v/"; echo "$v"; }

one=$(publish "$a")
sh < "$here/install.sh" | tee "$t/log"
[ "$(bled --version)" = "Bled $one" ] || bad "it isn't $one"
grep -q "Start it with: bled" "$t/log" || bad "it didn't say how to start"
if [ "$(uname)" = Linux ]; then
    app="$HOME/.local/share/bled/app"
    if command -v desktop-file-validate >/dev/null; then desktop-file-validate "$HOME/.local/share/applications/bled.desktop"; fi
    [ -f "$HOME/.local/share/icons/hicolor/scalable/apps/bled.svg" ] || bad "no icon"
fi
sh "$here/install.sh" | grep -q "already here" || bad "it installed the same version twice"

# A damaged download, a broken list and a program that doesn't start: each time the old version stays.
two=$(publish "$b")
script=$(sed -n 2p "$(dirname "$(readlink "$HOME/.local/bin/bled")")/../installed" 2>/dev/null || echo "$here/install.sh")
[ -f "$script" ] || bad "the installer isn't where it says"
for f in "$t/www/download/v$two"/*.tar.gz; do cp "$f" "$t/keep-$(basename "$f")"; echo x >> "$f"; done
! sh "$script" 2>"$t/err" || bad "it took a damaged download"
grep -q damaged "$t/err"
cp "$t/www/latest/download/latest.txt" "$t/list"
for l in "version ../../x" "<html>" "version 9.9.9"; do echo "$l" > "$t/www/latest/download/latest.txt"; ! sh "$script" 2>/dev/null || bad "it believed $l"; done
mkdir "$t/fake"; printf '#!/bin/sh\necho boom >&2; exit 1\n' > "$t/fake/bled"; chmod +x "$t/fake/bled"
if [ "$(uname)" = Linux ]; then
    tar -C "$t/fake" -czf "$t/www/download/v$two/bled-linux-x64.tar.gz" .
    printf 'version %s\nlinux-x64 %s\n' "$two" "$(sha256sum "$t/www/download/v$two/bled-linux-x64.tar.gz" | cut -d ' ' -f 1)" > "$t/www/latest/download/latest.txt"
    ! sh "$script" 2>"$t/err" || bad "it took a program that doesn't start"
    grep -q boom "$t/err" || bad "it didn't say why"
fi
[ "$(bled --version)" = "Bled $one" ] || bad "the old version is gone"

cp "$t/list" "$t/www/latest/download/latest.txt"
for f in "$t"/keep-*; do cp "$f" "$t/www/download/v$two/$(basename "$f" | sed 's/^keep-//')"; done
sh "$script"
[ "$(bled --version)" = "Bled $two" ] || bad "it isn't $two"
if [ "$(uname)" = Linux ]; then [ -x "$app/$one/bled" ] || bad "the version that may still be running is gone"; fi

sh "$here/install.sh" --remove
[ ! -e "$HOME/.local/bin/bled" ] || bad "it's still there"
left=$(find "$HOME" -type f | head -3); [ -z "$left" ] || bad "it left $left"
echo "All good"
