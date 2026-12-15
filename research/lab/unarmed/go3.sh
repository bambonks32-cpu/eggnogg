#!/usr/bin/env bash
# go3.sh <exp.lua> [k | s | env:NAME | map:DIR] [timeout]
D=/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/unarmed
name=$(basename "$1" .lua)
mkdir -p $D/build
cat $D/H.lua $D/H2.lua $D/H3.lua "$1" > $D/build/$name.lua
cd /home/user/eggnogg
mode=${2:-k}; out=$name
unset MAP ENV
case $mode in
  k) export MAP=tools/cloud/test_arena;;
  s) ;;
  env:*) export ENV=${mode#env:}; out=$name@${mode#env:};;
  map:*) export MAP=${mode#map:};;
esac
XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh $D/build/$name.lua 2 ${3:-300} > /dev/null 2>&1
echo "exit $?"
cp .game/inst/2/out/$out.txt $D/$out.out 2>/dev/null
grep -n '^# \|^T \|ERROR\|traceback' .game/inst/2/out/$out.txt | grep -v '^[0-9]*:# t[0-9]' | head -${LINES_OUT:-600}
