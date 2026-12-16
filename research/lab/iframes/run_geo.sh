#!/bin/bash
# usage: run_geo.sh <script.lua> <geo> [lua header] [timeout]
# makes a copy of the script with GEO=<geo> set, runs it on maps/geo_<geo> (instance 7), copies the output to out/
D=/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/iframes
s=$(basename "$1" .lua); geo=$2; hdr=${3:-}; to=${4:-600}
map=$geo; case $geo in t1|t2|t3|up1|up2|wall|flat|stairs) ;; esac
g=$D/g_${s}_${geo}.lua
{ echo "GEO='$geo'"; echo "$hdr"; cat "$D/$s.lua"; } > "$g"
cd /home/user/eggnogg && MAP=$D/maps/geo_$map XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh "$g" 7 "$to" > "$D/out/run_${s}_${geo}.log" 2>&1
cp /home/user/eggnogg/.game/inst/7/out/g_${s}_${geo}.txt "$D/out/${s}@${geo}.txt"
rm -f "$g"
tail -2 "$D/out/run_${s}_${geo}.log"
