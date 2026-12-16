#!/usr/bin/env bash
# Run every pickup demo on game instance 9 and print a tally.
T="$(cd "$(dirname "$0")" && pwd)"
cd /home/user/eggnogg || exit 1; M="$T/../maps"; O=.game/inst/9/out
export XDG_RUNTIME_DIR=/run/user/0
pass=0; fail=0
run() { # name, env-or-map
  sleep 2; rm -f "$O/$n.txt" "$O/$n@$how.txt"
  local n=$1 how=$2 out
  if [ "${how#MAP=}" != "$how" ]; then MAP="$M/${how#MAP=}" tools/lab/run.sh "$T/$n.lua" 9 200 >"$T/last_$n.log" 2>&1; out="$O/$n.txt"
  else ENV=$how tools/lab/run.sh "$T/$n.lua" 9 200 >"$T/last_$n.log" 2>&1; out="$O/$n@$how.txt"; fi
  local line; line=$(grep -h -E '^# (WORKS|FAILS)' "$out" 2>/dev/null | head -1)
  [ -z "$line" ] && line="# FAILS $n: no result"
  echo "$line"
  case "$line" in *WORKS*) pass=$((pass+1));; *) fail=$((fail+1));; esac
}
run t01_duck_pickup flat
run t02_slide_throw flat
run t03_volley flat
run t04_slide_catch flat
run t05_boomerang_rethrow MAP=box9
run t06_hitstop_duck flat
run t07_landing_duck flat
run t08_api_move_sword MAP=rooms9
run t09_fuse_d3 MAP=fuse4
run t10_disarm_steal flat
run t11_room_refill MAP=rooms9
echo "TALLY: $pass WORKS, $fail FAILS"
