#!/usr/bin/env bash
# Install a map and the test driver into the test game, run a scripted match and
# collect evidence.
#   tools/cloud/test_map.sh <map_dir> <scenario.lua> <run_seconds> [sed-expr for map.lua]
# Screenshots go to .game/shots/run_NN.png (about two per second) and the relevant log
# lines are printed. The optional sed expression lets a test shorten timers or
# force positions in the installed copy without touching the real script.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="${EGGNOGG_GAME_DIR:-$ROOT/.game}"
G="$OUT/yule"
map_dir="$1"; scenario="$2"; seconds="$3"; tweak="${4:-}"
name="$(basename "$map_dir")"
rm -rf "$G/maps/$name" "$G/mods/ak_testdriver" "$OUT/shots"/run_*.png
cp -r "$map_dir" "$G/maps/$name"
cp -r "$ROOT/tools/testdriver" "$G/mods/ak_testdriver"
cp "$scenario" "$G/mods/ak_testdriver/scenario.lua"
[ -z "$tweak" ] || sed -i -E "$tweak" "$G/maps/$name/map.lua"
: > "$G/mods/modframework.log"
"$ROOT/tools/cloud/run_game.sh" 3 "$OUT/shots/run_00.png" >/dev/null
for i in $(seq 1 "$((seconds * 2))"); do
  sleep 0.35
  DISPLAY="${DISPLAY:-:99}" import -window root "$OUT/shots/$(printf 'run_%02d.png' "$i")"
done
"$ROOT/tools/cloud/run_game.sh" stop
grep -n -i -E 'error|fault|reject|invalid|disabled|\[maps\]|map script|entit|t=[0-9]+ ' "$G/mods/modframework.log" | cut -c1-260
