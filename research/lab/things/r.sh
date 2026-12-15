#!/bin/bash
# r.sh <body.lua> <map> [timeout]
D=/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/things
n=$(basename "$1" .lua)
cat $D/common.lua "$1" > $D/build/$n.lua
cd /home/user/eggnogg && MAP=$D/maps/$2 XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh $D/build/$n.lua 4 ${3:-120} | grep -v "INFO"
grep "^#" .game/inst/4/out/$n.txt | grep -v "^#cols" > $D/build/$n.notes
