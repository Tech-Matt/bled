#!/bin/sh
# Installs Bled, or brings it up to date, on Linux and macOS:
#
#     curl -fsSL https://raw.githubusercontent.com/Tech-Matt/blood-text-editor/main/install.sh | sh
#
# Everything goes into your home folder, so it never asks for a password. `sh install.sh --remove` takes it
# away again and leaves your settings. The updates inside Bled run this same file, so there's only one way
# to get a new version in place.
#
# Everything is in functions and the last line starts it. If the connection drops halfway, sh has read a few
# functions and done nothing.
set -eu

URL="${BLED_URL:-https://github.com/Tech-Matt/blood-text-editor/releases}"

say() { printf '%s\n' "$*"; }
die() { printf 'bled: %s\n' "$*" >&2; exit 1; }

# get URL FILE. Only https, also after a redirect. A folder on this computer is for trying out a release.
get() {
    case "$1" in
        https://*)
            if command -v curl >/dev/null 2>&1; then curl -fsSL --proto '=https' --retry 2 --connect-timeout 15 -o "$2" "$1"
            elif command -v wget >/dev/null 2>&1; then wget -q --https-only -O "$2" "$1"
            else die "this needs curl or wget"; fi ;;
        /*) cp "$1" "$2" ;;
        *) die "$1 isn't an https address" ;;
    esac
}

sum() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d ' ' -f 1; }

# Which build fits this computer, and where things go.
look() {
    os=$(uname -s); cpu=$(uname -m)
    # In a translated terminal, a new Mac says it's an old one.
    if [ "$os" = Darwin ] && [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || echo 0)" = 1 ]; then cpu=arm64; fi
    case "$os-$cpu" in
        Linux-x86_64|Linux-amd64) kind=linux-x64 ;;
        Darwin-arm64) kind=macos-arm64 ;;
        Darwin-x86_64) kind=macos-x64 ;;
        *) die "there's no build for $os on $cpu yet. You can build it yourself, see docs/PLATFORMS.md" ;;
    esac
    # Without these instructions it would start and die at once, with nothing to say why.
    if [ "$kind" = linux-x64 ] && [ -r /proc/cpuinfo ] && ! grep -qw avx2 /proc/cpuinfo; then
        die "this processor doesn't know AVX2, and Bled needs that. Most since 2013 do"
    fi
    if [ "$os" = Darwin ]; then
        data="${XDG_DATA_HOME:+$XDG_DATA_HOME/bled}"; data="${data:-$HOME/Library/Application Support/Bled/data}/app"
    else
        data="${XDG_DATA_HOME:-$HOME/.local/share}/bled/app"
    fi
    bin="$HOME/.local/bin"
    app="$HOME/Applications/Bled.app"
    menu="${XDG_DATA_HOME:-$HOME/.local/share}"
}

remove() {
    look
    for v in "$data"/[0-9]*; do [ -d "$v" ] && rm -rf "$v"; done
    rm -f "$data/installed"
    # Only if it's ours. Somebody else's program could be called bled too.
    if [ -L "$bin/bled" ]; then case "$(readlink "$bin/bled")" in "$data"/*|"$app"/*) rm -f "$bin/bled" ;; esac; fi
    if [ "$os" = Darwin ]; then rm -rf "$app"
    else rm -f "$menu/applications/bled.desktop" "$menu/icons/hicolor/scalable/apps/bled.svg"; fi
    say "Bled is gone. Your settings are still in ${XDG_CONFIG_HOME:-$HOME/.config}/bled"
}

install() {
    look
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    trap 'exit 1' HUP INT TERM

    get "$URL/latest/download/latest.txt" "$tmp/latest.txt" || die "couldn't reach $URL"
    version=$(sed -n '1s/^version //p' "$tmp/latest.txt")
    # It becomes the name of a folder, so it had better be a version and nothing else.
    printf '%s\n' "$version" | grep -Eqx '[0-9]+\.[0-9]+\.[0-9]+' || die "the list of versions looks broken"
    want=$(sed -n "s/^$kind //p" "$tmp/latest.txt")
    [ -n "$want" ] || die "version $version has no build for this computer"

    if [ "$(sed -n 1p "$data/installed" 2>/dev/null || true)" = "$version" ] && [ -x "$bin/bled" ]; then
        say "Bled $version is already here"
        return
    fi
    say "Downloading Bled $version"
    get "$URL/download/v$version/bled-$kind.tar.gz" "$tmp/bled.tar.gz" || die "the download didn't work"
    [ "$(sum "$tmp/bled.tar.gz")" = "$want" ] || die "the download was damaged on the way. Try again"
    mkdir "$tmp/new"
    tar -xzf "$tmp/bled.tar.gz" -C "$tmp/new"

    # Better to find out now than after the old version is gone.
    if [ "$os" = Darwin ]; then exe="$tmp/new/Bled.app/Contents/MacOS/bled"; else exe="$tmp/new/bled"; fi
    if ! "$exe" --version >/dev/null 2>"$tmp/why"; then
        [ "$os" = Linux ] && ldd "$exe" 2>/dev/null | sed -n 's/^[[:space:]]*\(.*\) => not found/  missing: \1/p' >&2
        sed 's/^/  /' "$tmp/why" >&2
        die "it doesn't start on this computer, so nothing was changed"
    fi

    mkdir -p "$data" "$bin"
    old=$(sed -n 1p "$data/installed" 2>/dev/null || true)
    if [ "$os" = Darwin ]; then
        mkdir -p "$HOME/Applications"
        rm -rf "$app.new" "$app.old"
        mv "$tmp/new/Bled.app" "$app.new"
        [ -d "$app" ] && mv "$app" "$app.old"
        mv "$app.new" "$app"
        rm -rf "$app.old"
        exe="$app/Contents/MacOS/bled"; script="$app/Contents/Resources/install.sh"
    else
        rm -rf "$data/$version" "$data/.$version"
        mv "$tmp/new" "$data/.$version"
        mv "$data/.$version" "$data/$version"
        exe="$data/$version/bled"; script="$data/$version/install.sh"
        mkdir -p "$menu/applications" "$menu/icons/hicolor/scalable/apps"
        cp "$data/$version/bled.svg" "$menu/icons/hicolor/scalable/apps/bled.svg"
        # A path with a space or a % in it means something else in this file, unless it's written like this.
        sed "s|^Exec=.*|Exec=\"$(printf '%s' "$exe" | sed 's/%/%%/g; s/[\\&|]/\\&/g')\" %f|" "$data/$version/bled.desktop" > "$menu/applications/bled.desktop"
    fi
    if [ -e "$bin/bled" ] && [ ! -L "$bin/bled" ]; then
        say "There's already another $bin/bled, so I left that alone. Bled itself is $exe"
    else
        # A new link takes the place of the old one in one step, so there's never a moment without any.
        ln -sf "$exe" "$bin/.bled.$$"
        mv -f "$bin/.bled.$$" "$bin/bled"
    fi
    printf '%s\n%s\n' "$version" "$script" > "$tmp/installed"
    mv "$tmp/installed" "$data/installed"
    # The version before this one may still be running, so it stays until the next time.
    for v in "$data"/[0-9]*; do
        [ -d "$v" ] || continue
        case "${v##*/}" in "$version"|"$old") ;; *) rm -rf "$v" ;; esac
    done

    say "Bled $version is ready"
    case ":$PATH:" in
        *":$bin:"*) say "Start it with: bled" ;;
        *) say "Start it with: $bin/bled"
           say "For just 'bled', put this into your shell's settings: export PATH=\"\$HOME/.local/bin:\$PATH\"" ;;
    esac
}

case "${1:-}" in
    "") install ;;
    --remove) remove ;;
    *) die "I only know --remove" ;;
esac
