#!/bin/bash
cd /tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/cancels
# wait for the running flat batch
while pgrep -f "go.sh m0[12]" > /dev/null; do sleep 3; done
./go.sh f01_attacks.lua flat
./go.sh m04_situations.lua flat
./go.sh m05_walls.lua walls
./go.sh m06_ceil.lua ceilings
./go.sh m07_ledges.lua ledges
./go.sh m08_pits.lua pits
echo QUEUE DONE
