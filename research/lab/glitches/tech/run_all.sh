#!/bin/bash
# Runs every glitch demo on lab instance 12 and prints WORKS / FAILS per demo.
D="$(cd "$(dirname "$0")" && pwd)"
ROOMS="$D/../../spawns/maps/rooms"
cd /home/user/eggnogg || exit 1
run() { # name env map
  local s="$1" env="$2" map="$3" out
  ( export XDG_RUNTIME_DIR=/run/user/0; [ -n "$env" ] && export ENV="$env"; [ -n "$map" ] && export MAP="$map"
    timeout 300 tools/lab/run.sh "$D/$s.lua" 12 280 >/dev/null 2>&1 )
  out=".game/inst/12/out/$s${env:+@$env}.txt"
  local r; r=$(grep -o "RESULT [A-Z]*" "$out" 2>/dev/null | tail -1)
  grep -q "SOFTLOCK (works)" "$out" 2>/dev/null && r="RESULT WORKS"
  case "$r" in "RESULT WORKS") echo "WORKS  $s";; *) echo "FAILS  $s (${r:-no result}; $out)";; esac
}
run endroom_softlock "" ""
run g2_border_revive "" "$ROOMS"
run g4_throw_border "" "$ROOMS"
run g7_spawnfail_loop "" ""
run g8_pushoff_arena "" ""
run g8_pushoff_karate "" ""
run g9_roof_sink "" ""
run g10_pointblank_throw "" ""
run g11_pool_recycle flat ""
