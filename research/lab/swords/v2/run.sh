#!/bin/bash
# usage: run.sh script.lua [env]
S=$(readlink -f "$1"); N=$(basename "$1" .lua); E=${2:-}
D=$(dirname "$S")
cd /home/user/eggnogg
if [ -n "$E" ]; then OUTN="$N@$E"; ENV=$E XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh "$S" 1 400 > $D/last_run.log 2>&1
else OUTN="$N"; XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh "$S" 1 400 > $D/last_run.log 2>&1; fi
echo "exit $?"; grep -E "ERROR|timeout|DONE" $D/last_run.log | head -3
grep -A12 "## ERROR" .game/inst/1/out/$OUTN.txt | head -14
cp .game/inst/1/out/$OUTN.txt $D/out_$OUTN.txt
