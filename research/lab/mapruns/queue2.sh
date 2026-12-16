#!/bin/bash
# usage: queue2.sh waitpid ; pops script names (one per line, optional "ENV=x " prefix) from queue.txt
S=$(dirname "$0"); w=$1
while kill -0 $w 2>/dev/null; do sleep 5; done
cd /home/user/eggnogg
while true; do
  line=$(head -1 $S/queue.txt); [ -z "$line" ] && { sleep 5; [ -f $S/queue.stop ] && exit 0; continue; }
  sed -i 1d $S/queue.txt
  set -- $line; envv=""; if [[ $1 == ENV=* ]]; then envv=${1#ENV=}; shift; fi; s=$1
  echo "START $line $(date +%T)" >> $S/queue.log
  ENV=$envv XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh $S/$s 9 1500 > $S/run_${s%.lua}${envv:+@$envv}.log 2>&1
  echo "DONE $line $(date +%T)" >> $S/queue.log
done
