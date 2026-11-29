#!/usr/bin/env bash
# Launch the test install under Wine on a virtual screen and take a screenshot.
#   tools/cloud/run_game.sh [seconds-before-screenshot] [screenshot.png]
# The game keeps running afterwards so more screenshots or key presses can follow:
#   DISPLAY=:99 xdotool key grave          # open the Yule console
#   DISPLAY=:99 import -window root x.png  # another screenshot
#   tools/cloud/run_game.sh stop           # close it
# EGGNOGG_GAME=vanilla runs the untouched copy instead.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="${EGGNOGG_GAME_DIR:-$ROOT/.game}"
export DISPLAY="${DISPLAY:-:99}" XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/0}"
export WINEPREFIX="${WINEPREFIX:-$OUT/wineprefix}" WINEDEBUG="${WINEDEBUG:--all}" LIBGL_ALWAYS_SOFTWARE=1

if [ "${1:-}" = "stop" ]; then
  pkill -f eggnoggplus.exe || true
  exit 0
fi
wait_s="${1:-25}"
shot="${2:-$OUT/shots/latest.png}"
game="$OUT/${EGGNOGG_GAME:-yule}"
[ -f "$game/eggnoggplus.exe" ] || { echo "no test install at $game; run tools/cloud/fetch_game.sh" >&2; exit 1; }

mkdir -p "$XDG_RUNTIME_DIR" "$(dirname "$shot")"
pgrep -f "Xvfb $DISPLAY" >/dev/null || { Xvfb "$DISPLAY" -screen 0 1280x720x24 +extension GLX >/dev/null 2>&1 & sleep 1; }
[ -d "$WINEPREFIX" ] || wine wineboot -i >/dev/null 2>&1
pkill -f eggnoggplus.exe || true
sleep 1
( cd "$game" && nohup wine eggnoggplus.exe >"$OUT/wine-run.log" 2>&1 & )
sleep "$wait_s"
import -window root "$shot"
pgrep -f eggnoggplus.exe >/dev/null && echo "game running; screenshot: $shot" || { echo "game exited; see $OUT/wine-run.log" >&2; exit 1; }
