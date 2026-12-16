#!/bin/bash
# Runs every movement demo on game instance 3 (ENV=flat) and prints its WORKS/FAILS line.
cd /home/user/eggnogg || exit 1
D=$(cd "$(dirname "$0")" && pwd)
for f in "$D"/*.lua; do
  n=$(basename "$f" .lua); [ "$n" = common ] && continue
  ENV=flat XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh "$f" 3 300 >/dev/null 2>&1
  grep -hE "^# (WORKS|FAILS)" ".game/inst/3/out/${n}@flat.txt" 2>/dev/null || echo "# ERROR $n (no verdict)"
done
