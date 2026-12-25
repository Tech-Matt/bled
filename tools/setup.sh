#!/bin/sh
# Puts the two things Bled is built with under your home folder: the Blood compiler in ~/.blood
# and wgpu-native in ~/.local/wgpu-native. No root, and your shell's startup files stay as they are.
#
# Both versions are pinned. Blood changes its syntax between releases, and wgpu-native its C API, so
# "latest" would stop building within the week. Whatever is already installed gets left alone.
set -eu

blood_version=0.0.23
installer_sum=efcfc001edd1fe2ca77705a0efbed7b780ce7efc7516ed6d64ec13699e1c6fc3
wgpu_version=v29.0.1.1
wgpu_sum=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a
wgpu_dir="${WGPU_NATIVE:-$HOME/.local/wgpu-native}"

if [ "$(uname -s)-$(uname -m)" != Linux-x86_64 ]; then
    echo "setup: only x86-64 Linux works for now" >&2
    exit 1
fi
for tool in curl unzip sha256sum clang; do
    command -v "$tool" >/dev/null || { echo "setup: $tool is missing, install it first" >&2; exit 1; }
done

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# fetch URL FILE SHA256
fetch() {
    curl -fsSL --proto '=https' -o "$2" "$1"
    echo "$3  $2" | sha256sum -c --quiet - || { echo "setup: $1 isn't the file we expected" >&2; exit 1; }
}

if [ -d "$HOME/.blood/toolchains/v$blood_version" ]; then
    echo "Blood $blood_version is already there"
else
    fetch "https://github.com/anomalyco/blood/raw/v$blood_version/tools/install/install.sh" "$tmp/install.sh" "$installer_sum"
    sh "$tmp/install.sh" --version "$blood_version"
fi

if [ -f "$wgpu_dir/include/webgpu/wgpu.h" ]; then
    echo "wgpu-native is already there"
else
    fetch "https://github.com/gfx-rs/wgpu-native/releases/download/$wgpu_version/wgpu-linux-x86_64-release.zip" "$tmp/wgpu.zip" "$wgpu_sum"
    mkdir -p "$wgpu_dir"
    unzip -q "$tmp/wgpu.zip" -d "$wgpu_dir"
fi

# Bled uses a few packages from Blood's own repo. The compiler refuses to build until they're here, and it checks
# them against the sums in package.lock.
(cd "$(dirname "$0")/.." && "$HOME/.blood/bin/blood" pkg fetch)

cat <<EOF

Now build Bled from the repo's folder with:

    export PATH="\$HOME/.blood/bin:\$PATH" BLOOD_CC="\$PWD/tools/wgpu-cc"
    blood build bled.main -o build/bled --release
EOF
