#!/bin/bash
D=$(cd "$(dirname "$0")" && pwd); cd /home/user/eggnogg
for n in "$@"; do XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh "$D/$n.lua" 9 600 > /dev/null 2>&1; grep -h -E "WORKS|FAILS" .game/inst/9/out/$n.txt | sed 's/^# //'; done
echo EXIT
