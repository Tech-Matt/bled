#!/bin/bash
# Makes the files of a release, and nothing else: it doesn't tag, upload or publish anything.
#
#     tools/release.sh 0.1.0 dist linux-x64 windows-x64     builds and packs those two
#     tools/release.sh 0.1.0 dist macos-arm64               the same on a Mac
#     tools/release.sh 0.1.0 dist list                      writes latest.txt for everything that's in dist
#
# It works on a copy of the last commit, so what you're in the middle of can't end up in there.
set -euo pipefail
cd "$(dirname "$0")/.."
version=${1:?which version?}; out=${2:?which folder?}; shift 2
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "release: $version isn't a version like 0.1.0" >&2; exit 1; }
mkdir -p "$out"; out=$(cd "$out" && pwd)
sum() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d ' ' -f 1; }

if [ "${1:-}" = list ]; then
    # The installer reads this first, so the version is always in the first line.
    {
        echo "version $version"
        for kind in linux-x64 macos-arm64 macos-x64 windows-x64; do
            for f in "$out/bled-$kind".{tar.gz,zip}; do if [ -f "$f" ]; then echo "$kind $(sum "$f")"; fi; done
        done
    } > "$out/latest.txt"
    cat "$out/latest.txt"
    exit 0
fi

work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
git archive HEAD | tar -x -C "$work"
root=$PWD
cd "$work"
# Only this copy knows that it's a release and which one.
sed -i.bak -e "s/^pub const VERSION: str = .*/pub const VERSION: str = \"$version\"/" -e 's/^pub const RELEASED: bool = .*/pub const RELEASED: bool = true/' bled/brand.blood
grep -q "\"$version\"" bled/brand.blood && grep -q 'RELEASED: bool = true' bled/brand.blood
# The licences of all the code in a download have to come with it, and each system uses different code.
licences() { [ ! -f LICENSE ] || cat LICENSE; cat vendor/LICENSE vendor/THIRD-PARTY-NOTICES.md vendor/UNICODE-LICENSE.txt "$@"; }

# On a computer that has never built Bled, the packages it uses aren't there yet.
blood pkg fetch

for kind in "$@"; do
    p="$work/pack-$kind"; mkdir -p "$p"
    case "$kind" in
        linux-x64)
            BLOOD_CC="$work/tools/linux-cc" blood build bled.main -o "$p/bled" --release
            cp assets/bled.svg assets/bled.desktop install.sh "$p/"
            licences assets/wgpu-native-licence.txt > "$p/licences.txt"
            # The same files always give the same archive, on any computer and at any time.
            tar -C "$p" --sort=name --owner=0 --group=0 --numeric-owner --mtime=@0 -cf - . | gzip -9n > "$out/bled-$kind.tar.gz" ;;
        windows-x64)
            BLOOD_CC="$work/tools/win-cc" blood build bled.main --target windows-x64 -o "$p/bled.exe" --release
            cp install.ps1 "$p/"
            licences assets/mingw-w64-licence.txt > "$p/licences.txt"
            rm -f "$out/bled-$kind.zip"
            (cd "$p" && zip -9qrX "$out/bled-$kind.zip" .) ;;
        macos-arm64|macos-x64)
            app="$p/Bled.app/Contents"; mkdir -p "$app/MacOS" "$app/Resources"
            blood build bled.main --target "$kind" -o "$app/MacOS/bled" --release
            sed "s/@VERSION@/$version/g" assets/Info.plist > "$app/Info.plist"
            cp install.sh "$app/Resources/"
            licences > "$app/Resources/licences.txt"
            cp assets/bled.icns "$app/Resources/bled.icns"
            # Without any signature at all, a new Mac refuses to start it. This one costs nothing and says nothing
            # about who made it.
            codesign --force --sign - "$p/Bled.app"
            tar -C "$p" -czf "$out/bled-$kind.tar.gz" Bled.app ;;
        *) echo "release: I don't know $kind" >&2; exit 1 ;;
    esac
    echo "$kind is done"
done
