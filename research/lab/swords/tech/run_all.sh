#!/bin/bash
# Runs every session-2 sword demo (tech/s2_*.lua) on game instance 3, one after another, and prints each RESULT line.
# Usage: ./run_all.sh            (from any folder)
D=$(cd "$(dirname "$0")" && pwd)
cd /home/user/eggnogg || exit 1
pass=0; fail=0
for f in "$D"/s2_*.lua; do
  n=$(basename "$f" .lua)
  if grep -q "map = " "$f"; then
    XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh "$f" 3 300 > "$D/last_run.log" 2>&1; out=".game/inst/3/out/$n.txt"
  else
    ENV=flat XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh "$f" 3 300 > "$D/last_run.log" 2>&1; out=".game/inst/3/out/$n@flat.txt"
  fi
  line=$(grep -h "RESULT" "$out" 2>/dev/null | head -1)
  [ -z "$line" ] && line="RESULT $n FAILS (no output; see $D/last_run.log)"
  echo "$line"
  if echo "$line" | grep -q " WORKS"; then pass=$((pass+1)); else fail=$((fail+1)); fi
done
echo "summary: $pass WORKS, $fail FAILS"
