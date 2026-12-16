#!/bin/bash
# usage: go.sh script.lua [ENV]
S=$(readlink -f "$1"); N=$(basename "$1" .lua)
cd /home/user/eggnogg
if [ -n "$2" ]; then export ENV=$2; OUT=$N@$2; else OUT=$N; fi
XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh "$S" 9 ${TMO:-300} > /tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/cancels/last_$OUT.log 2>&1
echo "exit $?"
grep -A15 "## ERROR" .game/inst/9/out/$OUT.txt | head -20
cp .game/inst/9/out/$OUT.txt /tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/cancels/out_$OUT.txt
