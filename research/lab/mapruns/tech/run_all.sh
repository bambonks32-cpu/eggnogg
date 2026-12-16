#!/bin/bash
# Runs every tech demo on lab instance N (default 9) and prints the WORKS/FAILS lines.
# Usage: run_all.sh [instance]. Needs the lab (tools/lab/run.sh) of the eggnogg repo.
D=$(cd "$(dirname "$0")" && pwd); I=${1:-9}
cp "$D"/../common.lua "$D"/../bot.lua "$D"/../planner.lua "$D"/../openings.lua "$D"/../replay.lua "$D"/../score_replay.lua "$D"/ 2>/dev/null
cd /home/user/eggnogg
for s in "$D"/t[0-9]*.lua; do
  n=$(basename "$s" .lua); envv=$(sed -n 's/^-- ENV=\([a-z0-9_]*\).*/\1/p' "$s" | head -1)
  ENV=$envv XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh "$s" "$I" 600 > /dev/null 2>&1
  grep -h -E "WORKS|FAILS" ".game/inst/$I/out/$n${envv:+@$envv}.txt" 2>/dev/null | sed 's/^# //' || echo "FAILS $n no output"
done
