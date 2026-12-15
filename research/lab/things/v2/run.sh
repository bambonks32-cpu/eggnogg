#!/bin/bash
# run.sh <script.lua> [ENV|MAP=dir] [timeout]
D=/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/things/v2
n=$(basename "$1" .lua)
cd /home/user/eggnogg
case "$2" in
  /*) export MAP="$2"; out=$n ;;
  "") out=$n ;;
  *) export ENV="$2"; out="$n@$2" ;;
esac
XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh $D/$1 4 ${3:-300} 2>&1 | grep -v INFO | tail -5
grep -E "^(#|T)" .game/inst/4/out/$out.txt | grep -v "^#cols" > $D/out/$out.notes
wc -l $D/out/$out.notes
