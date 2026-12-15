# movement agent running log (instance 3)

v2/ = current scripts (lab.include("common")). Run: cd /home/user/eggnogg && ENV=flat XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh <v2/script> 3 595
Old e01..e07 + go.sh + build/ = predecessor; their opponent parking was broken (p1 ended at x~532), shaft results unreliable.

Parking (common.lua setup): opponent inside the solid ceiling at y=12, frozen with 0x0D=120 each tick. Tile edits: C.box (id 1 solid, 20 empty).

Script -> results (outputs in /home/user/eggnogg/.game/inst/3/out/<name>@flat.txt):
- m01_flat: run accel/top/time-to-distance (p0,p1), jumps, no jump cut, landing buffer, bhop, slide entry/distance/cancel, glide, turnaround, L+R, fencing vs forced run.
- m02_attacks: kick/stab/fleche distances, air attacks in jumps, 500 px strategy comparison. (Section A there was run before the parking fix.)
- m03_wall: plain jump onto 1/2-tile walls, wall jump chain, cling hang/slide, down wall kick, cling attack launch, T20. (Section B invalid: press hit coyote; redone in m04 A.)
- m04_climb: wall-jump range (<6.0 px), mid-air coyote, random climb search.
- m05_grid: exhaustive single wall h3/h4 (41/64 ticks) and shafts H3-5 x w1-4 exits.

Was about to do (next steps, in order):
1. m06 pits/ledges/descent: tile-edit pits 2..7 wide, sweep jump distance J and coyote d; fall/terminal (with air attack); 6-tile descent strategies; walk-off vx decay; slide off ledge + coyote; waveland (down+jump before landing); wall-kick into slide; T6 ledge kick.
2. m07 ceilings (ENV=ceilings and tile edits): run/slide/crawl in 1-3 tile tunnels, bonk vx halving, T23.
3. m08 opponent: head bounce, slide-through, push, room border clamp leader/non-leader, respawn invuln, P1 repeats.
4. Run key scripts under ENV=walls/shafts/ledges/pits; demo scripts in tech/; fill report sections D (leniency), E (cross-system), coverage.
Keep scripts light: m05 took 8 min on a busy machine.
