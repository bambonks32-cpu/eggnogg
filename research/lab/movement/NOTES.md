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

## Session 2 (2026-12-16)
s2 scripts live in v2/ (s2_*.lua, common.lua got vx/vy in setup + land/leave/run_to helpers). Machine idle at start.
Pitfall: lab.place(x) with a solid row across the whole room puts the player ON that row: give y = C.FLOOR.
- s2_a_ceil: bonk = vy set 0, y snapped to underside+0.15, vx x0.5 (on top of air drag: 0.445 total with no dir). 1-tile clearance jump: rise 15.70, 23 air ticks; dist stand+dir 24.4, full run 34.6. Ceiling hop chain 79 t/100px (open hops 65, run 40). 1-tile tunnel: run/slide/crawl/duck unchanged. Entry mouth: full-run jump 16..40 px before the mouth -> clings on the roof face (stuck, y~121); >=44 px before: lands outside; <=12 px before: bonks inside (24 t). Exit: jump >=16 px before exit bonks.
- s2_b_fall: drop from rest: 16 t (1 tile), 22 (2), then +5/tile to 62 (10 tiles). Terminal vy 3.15 from 2 tiles. Unarmed air kick = fast fall (no cap, +0.15/t): 10 tiles in 47 t vs 62; 4 tiles 30 vs 32. Armed air tap: stab vy up to 4.35, 10 tiles 60. No landing lag at any height (run state on the landing tick, +16 px after 14 t vs 15 from rest). Run off a drop costs 5/8/12/18 t for 1/2/3/5 tiles vs flat. Drift tables in output B1.
- s2_c_edge: B4 open air: jump buffer L-9..L; down+jump (with or without dir) pressed L-1..L-4 or after = duck/slide on landing, L-5..L-12 = NOTHING (down held kills the buffered jump). Coyote: run/armed run/glide/back-walk/walk 6 ticks (leave+0..5), slide-off 5 (leave+1..5), stab lunge and fleche off a ledge: none, kick: leave+0..1 only. Slow glide k>=6 -> ledge-face wall jump. C4: run-off is fastest way down (jump costs ~14 t, slide-off 2..7 t more).
- s2_d_pit/s2_d2: holding toward a wall while falling in a 1-2 wide pit = auto cling (depth stops at 13-18). Deepest start (placed falling, random policy search, unarmed): w1 56 px, w2 56, w3 32, w4 32; 64 never. Wide pits: w5 (80 px) CAN be crossed by kicking up the far wall (run off holding right + mash jump; 26/300 random policies), w6/w7 0/700. 1-tile floating platform: recover by coyote jump back (left+jump at leave+0..4 holding left 4..12 t), face hang never happens.
- s2_e_steps: 1-tile step X16-48 (+14 t); 2-tile best +28, 3-tile +46; stairs 3-deep +50 (X16-42); pit5 E5 all mash timings work; chimney from a fall any depth; tunnel exit jump <=12 px before exit = full jump.
- s2_f_body: push 0.70 px/t (stance); corpse not solid; jump over body X8-40 clear, 48-60 head bounce (lands 90-105 px in 62 t), 64+ push; slider passes all but low guard.
- s2_g_h: slide needs down held on the jump tick (jump first = jump). Pivots: none (jump keeps old facing, vx 0.93; slide goes old way; attacks old facing). Air facing follows vx sign. Edge cancel: ground kick off a drop ends at landing (jump +14 vs +21); stab/fleche no. Cling re-grab after down: yes (3-7 t), count stays 0. Stutter: 1-tick neutral costs a lot, 1-tick reverse costs less. Air attack doesn't shorten a jump. Push body off ledge: yes (t21); release 3-16 t after contact keeps you on top.
- s2_i_inv: FLECHE LEAP: fleche 12 px before a drop carries 3.2 px/t in the air: 62 px out from 1 tile (run-off 29), 107 from 8 tiles; only for lower landings (bottomless pits: no). Running kick at the edge = fast fall, shorter.
- s2_rooms/rooms2: R1..R9 measured; tech/ 16 demos all WORKS (run_all.sh, 112 s).
- Session 2 finished: report rewritten complete (sections 1-11), 16 demos WORKS.
