#!/bin/bash
# usage: queue.sh waitpid script...
S=$(dirname "$0"); w=$1; shift
while kill -0 $w 2>/dev/null; do sleep 5; done
cd /home/user/eggnogg
for s in "$@"; do echo "START $s $(date +%T)" >> $S/queue.log
 XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh $S/$s 9 1500 > $S/run_${s%.lua}.log 2>&1
 echo "DONE $s $(date +%T)" >> $S/queue.log; done
