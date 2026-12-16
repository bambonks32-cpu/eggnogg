#!/bin/bash
# usage: run9.sh script.lua [env|-] [mapdir]   (instance 9; copies output to out_<name>.txt here)
S=$(readlink -f "$1"); N=$(basename "$1" .lua); E=${2:-}; M=${3:-}
[ "$E" = "-" ] && E=""
D=$(dirname "$S")
cd /home/user/eggnogg
PRE="XDG_RUNTIME_DIR=/run/user/0"
OUTN="$N"
[ -n "$E" ] && PRE="$PRE ENV=$E" && OUTN="$N@$E"
[ -n "$M" ] && PRE="$PRE MAP=$M"
env $PRE tools/lab/run.sh "$S" 9 600 > $D/last_run_$N.log 2>&1
echo "exit $?"; grep -E "ERROR|timeout|DONE" $D/last_run_$N.log | head -3
grep -A12 "## ERROR" .game/inst/9/out/$OUTN.txt | head -14
cp .game/inst/9/out/$OUTN.txt $D/out_$OUTN.txt
