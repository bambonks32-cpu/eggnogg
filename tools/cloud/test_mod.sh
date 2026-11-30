#!/usr/bin/env bash
# Run a scripted match against a mod in the test game and collect evidence.
#   tools/cloud/test_mod.sh <mod_dir> <scenario.lua> <seconds> [frames_per_second]
# The scenario is installed as the mod's dev_scenario.lua (see mods/ak47/main.lua).
# Screenshots go to .game/shots/run_NN.png; the mod's log lines are printed.
# A bare-fisted test arena is installed as the first custom map (selector 5);
# MAP=<map_dir> installs another one there instead (e.g. maps/ak_proving_ground).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="${EGGNOGG_GAME_DIR:-$ROOT/.game}"
G="$OUT/yule"
mod_dir="$1"; scenario="$2"; seconds="$3"; fps="${4:-2}"
id="$(basename "$mod_dir")"
rm -rf "$G/mods/$id" "$G/mods"/ak_* "$G/maps"/* "$OUT/shots"/run_*.png
cp -r "$mod_dir" "$G/mods/$id"
cp "$scenario" "$G/mods/$id/dev_scenario.lua"
map_dir="${MAP:-$ROOT/tools/cloud/test_arena}"
cp -r "$map_dir" "$G/maps/$(basename "$map_dir")"
: > "$G/mods/modframework.log"
"$ROOT/tools/cloud/run_game.sh" 3 "$OUT/shots/run_00.png" >/dev/null
count=$(( seconds * fps ))
pause=$(awk "BEGIN { p = 1 / $fps - 0.15; print (p > 0.02) ? p : 0.02 }")
for i in $(seq 1 "$count"); do
  sleep "$pause"
  DISPLAY="${DISPLAY:-:99}" import -window root "$OUT/shots/$(printf 'run_%02d.png' "$i")"
done
"$ROOT/tools/cloud/run_game.sh" stop
grep -n -i -E "error|fault|\[mod:$id\]" "$G/mods/modframework.log" | cut -c1-260
