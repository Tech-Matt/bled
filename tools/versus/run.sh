#!/bin/bash
# Compares Bled with Zed and with Neovim in Alacritty: starting, typing, memory, and doing nothing.
#
#     tools/versus/run.sh [ROUNDS] [KEYS]      needs gamescope, libei, zed, nvim and alacritty
#
# All three get the same file and window size, an empty profile and no language server. The keys come from outside,
# and so do the times: with WAYLAND_DEBUG, any program logs when it hands a frame to the desktop. It all happens in
# a hidden window, one editor after the other, so nothing appears on your screen.
set -euo pipefail
cd "$(dirname "$0")/../.."
rounds=${1:-3}; count=${2:-200}; here=$PWD/tools/versus; out=${OUT:-$(mktemp -d)}; mkdir -p "$out"
export KEYS="$out/keys"
cc -O2 "$here/keys.c" -o "$KEYS" $(pkg-config --cflags --libs libei-1.0)
cp vendor/ui/linux/wgpu_linux.c "$out/code.c"
zed=${ZED:-$(readlink -f "$(command -v zed)" | sed 's#/bin/zed$#/libexec/zed-editor#')}
# So a mistake in here can't reach the real desktop.
unset NIRI_SOCKET SWAYSOCK HYPRLAND_INSTANCE_SIGNATURE WAYLAND_DISPLAY DISPLAY
# Now and then gamescope doesn't give a new window the keyboard at all. That says nothing about the editor, so it tries again.
hidden() {
    for _ in 1 2 3; do
        timeout 45 gamescope --backend headless -W 1600 -H 1000 -w 1600 -h 1000 -r 165 --expose-wayland -- bash "$here/one.sh" "$@" > "$1.gs" 2>&1 || true
        if [ "$(grep -c 'wl_keyboard.*key(.*, 30, 1)' "$1.log")" -ge "$2" ]; then return; fi
        echo "$(basename "$1"): no keys, once more" >&2
    done
}
for r in $(seq "$rounds"); do
    for who in bled zed nvim; do
        home="$out/$who-home-$r"; mkdir -p "$home/bled" "$home/config"
        printf 'code_help = false\n' > "$home/bled/config.toml"
        echo '{"telemetry":{"diagnostics":false,"metrics":false},"auto_update":false,"enable_language_server":false,"disable_ai":true}' > "$home/config/settings.json"
        export XDG_CONFIG_HOME="$home" XDG_STATE_HOME="$home" XDG_DATA_HOME="$home" ZED_WINDOW_SIZE=1100,720 ZED_WINDOW_POSITION=0,0
        # 23 is the "i" that Vim wants before you can type.
        case $who in
            bled) FIRST=23 hidden "$out/$who-$r" "$count" build/bled "$out/code.c" ;;
            zed) FIRST='' hidden "$out/$who-$r" "$count" "$zed" --user-data-dir "$home" "$out/code.c" ;;
            nvim) FIRST=23 hidden "$out/$who-$r" "$count" alacritty --config-file /dev/null -o window.dimensions.columns=122 -o window.dimensions.lines=40 -e nvim --clean -n "$out/code.c" ;;
        esac
    done
done
python3 "$here/read.py" "$out" bled zed nvim
