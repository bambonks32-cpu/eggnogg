#!/bin/bash
# runs every demo (instance 9) and prints the DEMO lines
T=$(cd "$(dirname "$0")" && pwd); cd /home/user/eggnogg
for f in "$T"/t*.lua; do
  n=$(basename "$f" .lua); env=flat; map=""
  case $n in t21_*|t27_*) env=ledges;; t26_*) env=walls;; t20_*) env=""; map="$T/../map_rooms";; esac
  if [ -n "$map" ]; then MAP=$map XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh "$f" 9 120 >/dev/null 2>&1; out=.game/inst/9/out/$n.txt
  else ENV=$env XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh "$f" 9 120 >/dev/null 2>&1; out=.game/inst/9/out/$n@$env.txt; fi
  grep -h "DEMO\|ERROR" "$out" 2>/dev/null | head -2 || echo "$n NO OUTPUT"
done
