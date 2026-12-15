#!/bin/bash
S=/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/maps
cd /home/user/eggnogg
for v in trainer_test variants/nomarkers variants/denyonly variants/nostart; do
  MAP=$S/$v XDG_RUNTIME_DIR=/run/user/0 timeout 700 tools/lab/run.sh $S/scripts/m05_spawns.lua 6 650
  cp .game/inst/6/out/m05_spawns.txt $S/out_m05_$(basename $v).txt
done
