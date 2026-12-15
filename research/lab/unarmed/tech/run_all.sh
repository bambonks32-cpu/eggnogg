#!/usr/bin/env bash
# run every demo on its map (instance 2). Usage: tech/run_all.sh
T=$(cd "$(dirname "$0")" && pwd); U=$(dirname "$T")
mkdir -p $T/build
cd /home/user/eggnogg
run() { f=$1; shift; cat $T/_pre.lua $T/$f.lua > $T/build/$f.lua
  env "$@" XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh $T/build/$f.lua 2 300 >/dev/null 2>&1
  out=$f; for a in "$@"; do case $a in ENV=*) out=$f@${a#ENV=};; esac; done
  grep -h 'WORKS\|FAILED\|ERROR' .game/inst/2/out/$out.txt | head -3; }
K=MAP=tools/cloud/test_arena
run t01_pit_kick ENV=pits
run t02_push_off ENV=pits
run t03_hop_chain $K
run t04_jumpover_hop $K
run t05_stun_exit_jump $K
run t06_spikepit_kick MAP=$U/maps/uhzA
run t07_mine_kick MAP=$U/maps/uhzB
run t08_airkick_disarm ENV=flat
run t09_corpse_slide $K
run t10_hoplock_vs_upguard $K
