#!/usr/bin/env bash
# go.sh <experiment.lua> <map dir name or "arena"> [timeout]
L=/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/movement
name=$(basename "$1" .lua); mkdir -p $L/build
{ cat $L/common.lua; echo; echo "return function(lab) L = lab"; cat "$1"; echo; echo "end"; } > $L/build/$name.lua
cd /home/user/eggnogg
if [ "$2" = arena ]; then XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh $L/build/$name.lua 3 ${3:-150}
else MAP=$L/maps/$2 XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh $L/build/$name.lua 3 ${3:-150}; fi
grep -c . /home/user/eggnogg/.game/inst/3/out/$name.txt
