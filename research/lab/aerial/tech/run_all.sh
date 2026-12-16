#!/bin/bash
# Runs all aerial demos (instance 9 by default): blank24 for most, hzpit and hzmine for the two hazard demos.
# usage: tech/run_all.sh [instance]
T=$(cd "$(dirname "$0")" && pwd); I=${1:-9}; M=$T/../maps
cd /home/user/eggnogg
for m in blank24 hzpit hzmine; do
  XDG_RUNTIME_DIR=/run/user/0 MAP=$M/$m tools/lab/run.sh "$T/run_all.lua" $I 300 > /dev/null 2>&1
  cp .game/inst/$I/out/run_all.txt "$T/out_run_all@$m.txt"
  echo "== $m"; grep -E "^# DEMO|ERROR" "$T/out_run_all@$m.txt" | grep -v SKIPPED
done
