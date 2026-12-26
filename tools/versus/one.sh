#!/bin/bash
# Runs one editor inside the hidden window that run.sh opened: start it, type, leave it alone, take a picture.
#     one.sh OUT COUNT CMD...      with FIRST as the keys to press before the letters
O=$1; count=$2; shift 2
tree() { echo "$1"; for c in $(pgrep -P "$1"); do tree "$c"; done; }
ticks() { for p in $(tree "$P"); do awk '{print $14 + $15}' "/proc/$p/stat" 2>/dev/null; done | awk '{s += $1} END {print s}'; }
date +%s%6N > "$O.start"
env -u ENABLE_GAMESCOPE_WSI -u DISPLAY DISABLE_GAMESCOPE_WSI=1 WAYLAND_DEBUG=client "$@" > "$O.log" 2>&1 & P=$!
# Typing comes first: gamescope forgets to give the keyboard to a window that hasn't moved for ten seconds.
sleep 3
LIBEI_SOCKET=${LIBEI_SOCKET:-gamescope-0-ei} "$KEYS" "$count" $FIRST > "$O.keys" 2> "$O.err"
# Bled needs eight seconds until everything is dry.
sleep 10
date +%s%6N > "$O.idle"
a=$(ticks); sleep 5; b=$(ticks)
date +%s%6N >> "$O.idle"
echo $(( (b - a) * 1000 / $(getconf CLK_TCK) / 5 )) >> "$O.idle"
for p in $(tree "$P"); do awk '/^Pss:/ {print $2}' "/proc/$p/smaps_rollup" 2>/dev/null; done | awk '{s += $1} END {print int(s / 1024)}' >> "$O.idle"
sleep 0.3
timeout 3 gamescopectl screenshot "$O.png"; sleep 1
kill "$P"; sleep 0.3; kill -9 "$P" 2>/dev/null
true
