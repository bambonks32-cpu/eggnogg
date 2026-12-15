#!/bin/bash
# usage: run.sh script.lua [map]   (map: flat (default) | arena)
S=$(readlink -f "$1"); N=$(basename "$1" .lua)
M=${2:-flat}
cd /home/user/eggnogg
if [ "$M" = arena ]; then XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh "$S" 1 300 > /tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/swords/last_run.log 2>&1
else MAP=/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/swords/flat XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh "$S" 1 300 > /tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/swords/last_run.log 2>&1; fi
echo "exit $?"; grep -E "ERROR|timeout|DONE" /tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/swords/last_run.log | head -5
grep -A15 "## ERROR" .game/inst/1/out/$N.txt | head -20
cp .game/inst/1/out/$N.txt /tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/swords/out_$N.txt
