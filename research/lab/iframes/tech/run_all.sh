#!/bin/bash
# Runs every demo d*.lua in this folder on instance 7 with the map named on its "-- MAP:" line; prints WORKS / FAILS.
T=/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/iframes/tech
M=/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/iframes/maps
mkdir -p $T/gen $T/out
for f in ${ONLY:-$T/d*.lua}; do
  n=$(basename $f .lua); map=$(grep -m1 -- '-- MAP:' $f | awk '{print $3}')
  g=$T/gen/$n.lua; { cat $T/_h.lua | sed 's/^return H$//'; cat $f; } > $g
  (cd /home/user/eggnogg && MAP=$M/$map XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh $g 7 300 > $T/out/$n.log 2>&1)
  cp /home/user/eggnogg/.game/inst/7/out/$n.txt $T/out/$n.txt 2>/dev/null
  r=$(grep -m1 "RESULT" $T/out/$n.txt 2>/dev/null | sed 's/^# RESULT //')
  [ -z "$r" ] && r="FAILS (no result; $(grep -m1 ERROR $T/out/$n.txt 2>/dev/null))"
  echo "$n: $r"
done
