#!/bin/bash
# Runs every hazard demo on its map (instance 9). Usage: run_all.sh [instance]
I=${1:-9}
H=$(cd "$(dirname "$0")/.." && pwd)
cd /home/user/eggnogg || exit 1
for pair in t01_mine_high_jump:hzD t02_mine_wall5:hzD t03_water4:hzD t04_pit4_coyote:hzD t05_fifth_beep:hzD t06_spikes:hzG t07_hanging:hzE t08_blast_on_spikes:hzG t09_chase:hzD t10_push_water:hzD t11_geyser:hzF; do
  s=${pair%%:*}; m=${pair##*:}
  MAP=$H/maps/$m XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh $H/tech/$s.lua $I 200 >/dev/null 2>&1
  grep -h "WORKS\|FAILS" .game/inst/$I/out/$s.txt || echo "$s: no result"
done
