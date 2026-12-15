#!/usr/bin/env bash
# go.sh <experiment.lua> [ENV name or "arena"] [timeout]
L=/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/crossgame
name=$(basename "$1" .lua); mkdir -p $L/build
{ cat $L/common.lua; echo; echo "return function(lab) L = lab"; cat "$1"; echo; echo "end"; } > $L/build/$name.lua
cd /home/user/eggnogg
E=${2:-arena}
if [ "${E:0:1}" = / ]; then MAP=$E XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh $L/build/$name.lua 13 ${3:-300}; out=$name.txt
elif [ "$E" = arena ]; then XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh $L/build/$name.lua 13 ${3:-300}; out=$name.txt
else ENV=$E XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh $L/build/$name.lua 13 ${3:-300}; out="$name@$E.txt"; fi
echo "OUT=/home/user/eggnogg/.game/inst/13/out/$out"
