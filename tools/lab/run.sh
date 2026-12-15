#!/usr/bin/env bash
# Run a lab script in the test game and collect its output.
#   tools/lab/run.sh <script.lua> [instance] [timeout_seconds]
# Output: .game/inst/<instance>/out/<script name>.txt, screenshots asked for with
# lab.shot("name") in .game/inst/<instance>/shots/<name>.png.
# Instances (any small number) can run at the same time: each has its own copy of the game,
# its own Wine prefix and its own virtual screen (created on first use).
# MAP=<map dir> installs that map as the first custom map (selector 5) instead of
# tools/lab/arena; ENV=<name> is short for MAP=tools/lab/envs/<name> and adds
# "@<name>" to the output file name; MODS="dir dir" installs extra mods next to
# the lab. The script's sibling *.lua files are installed too (lab.include).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
script="$(readlink -f "$1")"; inst="${2:-0}"; timeout="${3:-120}"
BASE="$ROOT/.game"
I="$BASE/inst/$inst"
G="$I/yule"
export DISPLAY=":$((100 + inst))" XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/0}"
export WINEPREFIX="$I/wineprefix" WINEDEBUG=-all LIBGL_ALWAYS_SOFTWARE=1 LP_NUM_THREADS=1
[ -f "$BASE/yule/eggnoggplus.exe" ] || { echo "no test install; run tools/cloud/fetch_game.sh" >&2; exit 1; }
mkdir -p "$I/out" "$I/shots" "$XDG_RUNTIME_DIR"
[ -d "$G" ] || cp -r "$BASE/yule" "$G"
[ -d "$WINEPREFIX" ] || cp -a "$BASE/wineprefix" "$WINEPREFIX"
# Wine needs a sound device or the game dies at startup: a PulseAudio null sink.
if ! pgrep -x pulseaudio >/dev/null; then
  ( flock 9; pgrep -x pulseaudio >/dev/null || { pulseaudio -D --exit-idle-time=-1 >/dev/null 2>&1; sleep 2;
    pactl load-module module-null-sink sink_name=cap >/dev/null 2>&1; pactl set-default-sink cap >/dev/null 2>&1; } ) 9>"$BASE/.pulse.lock"
fi
pgrep -f "Xvfb $DISPLAY " >/dev/null || { Xvfb "$DISPLAY" -screen 0 1280x720x24 +extension GLX >/dev/null 2>&1 & sleep 1; }
wineserver -k 2>/dev/null || true

find "$G/mods" -mindepth 1 -maxdepth 1 -type d ! -name online_reports -exec rm -rf {} +
rm -rf "$G/maps"/* "$G/mods"/crash*
cp -r "$ROOT/tools/lab/mod" "$G/mods/lab"
cp "$script" "$G/mods/lab/lab_script.lua"
mkdir -p "$G/mods/lab/inc"
find "$(dirname "$script")" -maxdepth 1 -name '*.lua' -exec cp {} "$G/mods/lab/inc/" \;
for m in ${MODS:-}; do cp -r "$m" "$G/mods/$(basename "$m")"; done
map_dir="${MAP:-$ROOT/tools/lab/arena}"
[ -n "${ENV:-}" ] && map_dir="$ROOT/tools/lab/envs/$ENV"
[ -f "$map_dir/data.json" ] || { echo "no map package at $map_dir" >&2; exit 1; }
cp -r "$map_dir" "$G/maps/$(basename "$map_dir")"
printf 'return { name = "%s" }\n' "$(basename "$map_dir")" > "$G/mods/lab/lab_env.lua"
[ -f "$map_dir/spots.lua" ] && cp "$map_dir/spots.lua" "$G/mods/lab/lab_spots.lua"
: > "$G/mods/modframework.log"

( cd "$G" && nohup wine eggnoggplus.exe >"$I/wine-run.log" 2>&1 & )
deadline=$((SECONDS + timeout))
status="timeout after ${timeout}s"
while [ "$SECONDS" -lt "$deadline" ]; do
  if [ -f "$G/mods/lab/shot_request.txt" ]; then
    name="$(head -1 "$G/mods/lab/shot_request.txt" | tr -cd 'A-Za-z0-9_.-')"
    sleep 0.15
    import -window root "$I/shots/${name:-shot}.png"
    rm -f "$G/mods/lab/shot_request.txt"
  fi
  if [ -f "$G/mods/lab/lab_done.txt" ]; then status="$(head -1 "$G/mods/lab/lab_done.txt" | tr -d '\r')"; break; fi
  sleep 0.05
done
wineserver -k 2>/dev/null || true
out="$I/out/$(basename "$script" .lua)${ENV:+@$ENV}.txt"
tr -d '\r' < "$G/mods/lab/lab_out.txt" > "$out" 2>/dev/null || : > "$out"
echo "$status"
echo "output: $out ($(wc -l < "$out") lines)"
grep -n -i -E "error|fault|\[mod:lab\]" "$G/mods/modframework.log" | cut -c1-300 | head -20 || true
case "$status" in "## DONE") exit 0 ;; *) exit 1 ;; esac
