#!/bin/bash
# usage: s2_run.sh script.lua [env] [timeout]   -- runs on instance 3 only, copies output next to the script
S=$(readlink -f "$1"); N=$(basename "$1" .lua); E=${2:-}; TO=${3:-600}
D=$(dirname "$S")
cd /home/user/eggnogg
if [ -n "$E" ] && [ "$E" != "-" ]; then OUTN="$N@$E"; ENV=$E XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh "$S" 3 $TO > $D/last_run.log 2>&1
else OUTN="$N"; XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh "$S" 3 $TO > $D/last_run.log 2>&1; fi
echo "exit $?"; grep -E "ERROR|timeout|DONE" $D/last_run.log | head -3
grep -A12 "## ERROR" .game/inst/3/out/$OUTN.txt | head -14
mkdir -p $D/out; cp .game/inst/3/out/$OUTN.txt $D/out/$OUTN.txt
