#!/usr/bin/env bash
# go.sh <exp.lua> [map: k=karate (default) | s=swords] [timeout]
D=/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/unarmed
name=$(basename "$1" .lua)
mkdir -p $D/build
cat $D/H.lua "$1" > $D/build/$name.lua
cd /home/user/eggnogg
if [ "${2:-k}" = k ]; then export MAP=${KMAP:-tools/cloud/test_arena}; else unset MAP; fi
XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh $D/build/$name.lua 2 ${3:-200}
grep -n '^# \|ERROR\|traceback' .game/inst/2/out/$name.txt | head -${LINES_OUT:-400}
