#!/usr/bin/env bash
# Run the Arcade mod in the test game under a scripted test (mods/arcade/lib/dev.lua).
#   tools/arcade/run.sh <dev_script.lua> [instance] [timeout_seconds]
# Output: .game/inst/<instance>/out/arcade_<script name>.txt; screenshots asked for with
# dev.shot("name") in .game/inst/<instance>/shots/<name>.png. dev.keys(...) sends real key
# events through xdotool.
# Environment: KEEP=1 keeps the mod's saved runs (storage.cfg, ghosts/) from the run before;
# AUDIO=<file.wav> records what the game plays.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
script="$(readlink -f "$1")"; inst="${2:-0}"; timeout="${3:-120}"
BASE="$ROOT/.game"; I="$BASE/inst/$inst"; G="$I/yule"
export DISPLAY=":$((100 + inst))" XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/0}"
export WINEPREFIX="$I/wineprefix" WINEDEBUG=-all LIBGL_ALWAYS_SOFTWARE=1 LP_NUM_THREADS=1
[ -f "$BASE/yule/eggnoggplus.exe" ] || { echo "no test install; run tools/cloud/fetch_game.sh" >&2; exit 1; }
mkdir -p "$I/out" "$I/shots" "$XDG_RUNTIME_DIR"
[ -d "$G" ] || cp -r "$BASE/yule" "$G"
[ -d "$WINEPREFIX" ] || cp -a "$BASE/wineprefix" "$WINEPREFIX"
if ! pgrep -x pulseaudio >/dev/null; then
  ( flock 9; pgrep -x pulseaudio >/dev/null || { pulseaudio -D --exit-idle-time=-1 >/dev/null 2>&1; sleep 2;
    pactl load-module module-null-sink sink_name=cap >/dev/null 2>&1; pactl set-default-sink cap >/dev/null 2>&1; } ) 9>"$BASE/.pulse.lock"
fi
pgrep -f "Xvfb $DISPLAY " >/dev/null || { Xvfb "$DISPLAY" -screen 0 1280x720x24 +extension GLX >/dev/null 2>&1 & sleep 1; }
wineserver -k 2>/dev/null || true

python3 "$ROOT/tools/arcade/build_map.py" >/dev/null
saved="$I/saved.keep"; rm -rf "$saved"
if [ -n "${KEEP:-}" ] && [ -f "$G/mods/arcade/storage.cfg" ]; then
  mkdir -p "$saved"; cp "$G/mods/arcade/storage.cfg" "$saved/"; cp -r "$G/mods/arcade/ghosts" "$saved/" 2>/dev/null || true
fi
find "$G/mods" -mindepth 1 -maxdepth 1 -type d ! -name online_reports -exec rm -rf {} +
rm -rf "$G/maps"/* "$G/mods"/crash*
cp -r "$ROOT/mods/arcade" "$G/mods/arcade"
[ -d "$saved" ] && cp -r "$saved/." "$G/mods/arcade/"
cp -r "$ROOT/maps"/arcade_* "$G/maps/"
for m in ${MAPS:-}; do cp -r "$m" "$G/maps/$(basename "$m")"; done
cp "$script" "$G/mods/arcade/dev_script.lua"
: > "$G/mods/modframework.log"

rec=""
if [ -n "${AUDIO:-}" ]; then
  # a sink of this instance's own: other instances' games play into the shared one
  sink="cap$inst"
  pactl list short sinks | grep -q "[[:space:]]$sink[[:space:]]" || pactl load-module module-null-sink sink_name="$sink" >/dev/null
  export PULSE_SINK="$sink"
  parec -d "$sink.monitor" --file-format=wav "$AUDIO" & rec=$!
fi
( cd "$G" && nohup wine eggnoggplus.exe >"$I/wine-run.log" 2>&1 & )
deadline=$((SECONDS + timeout)); status="timeout after ${timeout}s"
while [ "$SECONDS" -lt "$deadline" ]; do
  if [ -f "$G/mods/arcade/shot_request.txt" ]; then
    name="$(head -1 "$G/mods/arcade/shot_request.txt" | tr -cd 'A-Za-z0-9_.-')"
    sleep 0.15
    import -window root -crop 960x640+160+40 +repage "$I/shots/${name:-shot}.png"
    rm -f "$G/mods/arcade/shot_request.txt"
  fi
  if [ -f "$G/mods/arcade/key_request.txt" ]; then
    while IFS= read -r line; do
      line="$(printf '%s' "$line" | tr -cd 'A-Za-z0-9_ ')"
      [ -n "$line" ] && xdotool $line
    done < "$G/mods/arcade/key_request.txt"
    rm -f "$G/mods/arcade/key_request.txt"
  fi
  if [ -f "$G/mods/arcade/dev_done.txt" ]; then status="$(head -1 "$G/mods/arcade/dev_done.txt" | tr -d '\r')"; break; fi
  sleep 0.05
done
wineserver -k 2>/dev/null || true
[ -n "$rec" ] && kill "$rec" 2>/dev/null || true
name="$(basename "$script" .lua)"
cp "$G/mods/arcade/dev_out.txt" "$I/out/arcade_$name.txt" 2>/dev/null || true
echo "$status"
grep -n "arcade\]\|ERROR\|error" "$G/mods/modframework.log" | grep -v "online.reports" | tail -8 || true
[ "$status" = "## DONE" ]
