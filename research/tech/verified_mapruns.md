# Verified: full-map speedruns (any%) on the built-in maps, and the match-flow tech behind them

Status: **finished for this round** (instance 9; routes are greedy-planner results, not proven optima). Every number comes from a script run in the real game through the lab unless it is
marked **code only**. Scripts: `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/mapruns/`
(running log `NOTES.md` there), outputs `/home/user/eggnogg/.game/inst/9/out/<script>.txt`.

Words used here:
- **tick 1**: the first tick on which inputs count (the start countdown goes 1 -> 0 on it; the lab's base state is poked back
  to countdown 1 so that the first lab tick is exactly that tick). A button held from tick 1 acts on tick 1.
- **end tick**: the tick on which the end countdown (0x542044) goes 0 -> 600 (player 0's centre touches the eggnogg pool).
- **run time** = end tick (ticks from tick 1). 60 ticks = 1 s.
- **split**: the tick on which the active room changes (player 0 crosses into the next room).
- **opponent A (idle)**: player 1 with no input at all. **Opponent B (CPU)**: player 1 driven by the game's own AI (the lab
  sets the CPU flag 0x55A184 = 1; the game then calls `ai_input` for player 1).
- **terrain run**: player 1 is killed at tick 0 by the lab and kept dead and out of the way every tick, so only the map counts.

## Summary table (end ticks, seed R; ok n/30 = how many of 30 other seeds the same inputs still finish)

| Map (selector) | Rooms passed | Terrain only | vs A idle: best | vs B CPU: best |
|---|---|---|---|---|
| 0 CLASSIC | 5 + end room | 1314 armed / **1196** unarmed | **1477** (ok 1/30) | **1395** (ok 1/30) |
| 1 COMBAT CAVERNS (karate) | 2.5 + end room | centre room only: out at 163 | **920** (ok 16/30, 920-930) | **946** (ok 30/30) |
| 2 THE BIG STINKY | 4.5 + end room | not finished (best attempt reached room 7) | not done (opening kill 25 found) | not done (opening kill 38 found) |
| 3 BUBBLE BATTLEFIELD | 5 + end room | **1618** armed | not finished (opening kill 25 found) | not finished (opening kill 40 found) |
| 4 SWORDSKETBRAWL (score 7) | 1 room | - | **2006** (ok 0/20; same inputs reproduce in about half of repeated runs) | not found |

Biggest surprises: the lab's frame drawing changes respawn randomness (section "Lab problem"); a player cannot leave
the centre room until the opponent has died once, so every map needs an opening kill; on map 1 a plain run pushes the
unarmed opponent into the water; on map 0 the CPU route (down-throw kill on 40, then unarmed) beats the idle route;
standing throws do not exist (a throw needs a run or a jump).

## Lab problem found first: frames drawn between ticks change the random numbers

The lab yields to the game's frame loop on a wall-clock budget, and a frame drawn between two ticks draws random numbers
from the gameplay generator (0x496DA0). A respawn place (64-96 px, chosen from that generator) then depends on how fast the
machine was. Measured (m07b/m07c, map 0): the same inputs with one extra `lab.save()` at tick 5, 15, 81, 103, 114, 126, 137,
170, 191 or 223 (each slows that tick enough to draw a frame) made player 1 reappear elsewhere and player 0 die at tick 237
instead of 364. With the generator put back before every tick (`common.lua`, C.play) the outcome is identical for every
save tick 1..236. All results in this report use that guard. **Other agents' respawn-position results may be affected by the
same effect** when their scripts are slow between ticks (it does not change anything that uses no randomness).
In the real game, frames are drawn between ticks too, so respawn places in real play also depend on frame timing.

## 1. Map atlas (words and numbers; x in world pixels, y = top of the surface you stand on, smaller y = higher)

General (m00_scan*): rooms are 528 px wide and 192 px high (12 rows of 16 px); room k spans x 528k..528k+528. Player 0
always runs right from the centre room to the last room; the last room holds the eggnogg pool. Map name and rules were read
from the game (name pointer 0x54A368, roomdef count 0x54A360, rule words 0x55A2F8..0x55A310).

| Selector | Name | Mode | Rooms | Centre room | Rooms player 0 passes | Rules |
|---|---|---|---|---|---|---|
| 0 | CLASSIC | swords | 11 | 5 (x 2640-3168) | 5 (half), 6, 7, 8, 9, end room 10 | armed respawn limit 4 |
| 1 | COMBAT CAVERNS | karate (both start unarmed) | 7 | 3 (x 1584-2112) | 3 (half), 4, 5, end room 6 | 2 sword pickups in the centre room |
| 2 | THE BIG STINKY | swords | 9 | 4 (x 2112-2640) | 4 (half), 5, 6, 7, end room 8 | players start under an overhead block |
| 3 | BUBBLE BATTLEFIELD | swords | 11 | 5 (x 2640-3168) | 5 (half), 6, 7, 8, 9, end room 10 | no score target in this build |
| 4 | SWORDSKETBRAWL | swords, score | 1 | 0 | - | score target 7, round_end_any 1, armed respawn limit 2 |

The selector the lab passes as 4 starts SWORDSKETBRAWL (the hidden map in the code), not "basketsword"; the score targets
the decompile attributes to bubblebattle/basketsword are not set on selector 3 in this build (target 0, normal end rooms).

### Map 0, CLASSIC
- **Start**: P0 at x 2872, P1 at x 2936 (64 px apart), both armed, floor y 112.
- **Centre room 5** (2640-3168): a sunken floor y 112 from x 2736 to 3072 with one-tile (16 px) steps up at both ends;
  floor y 96 beyond x 3072. Exit at 3168 on floor y 96. **One jump** (the step at 3072).
- **Room 6** (3168-3696): flat floor y 96. A block hangs above the floor from x 3296 to 3408 (bottom at y 80, top y 32-48):
  a **one-tile-high tunnel** 112 px long. Running through it costs nothing; jumping inside it bonks. No jump needed.
- **Room 7** (3696-4224): floor y 96 with **four one-tile (16 px) holes** at x 3792, 3840, 3888 and 3952 (48 px apart; spikes
  48 px down at the bottom of each), then a **pillar 2 tiles wide and 2 tiles high** (x 3968-4000, top y 64) directly after
  the fourth hole, then a fifth one-tile hole at x 4000-4016 (no spikes; a dead-end pocket under the pillar). One-tile
  tunnels (16 px high) at the entrance (x 3696-3728) and at the exit (x 4192-4224). A running player who does not jump falls
  into the first hole and hangs on its wall (m02).
- **Room 8** (4224-4752): flat floor y 96 with **three mines** in the floor at x 4352, 4480 and 4608 (128 px apart).
  One-tile tunnels at the entrance and exit. No jump needed (a runner is far away when a mine blows).
- **Room 9** (4752-5280): entry floor y 96 (x 4752-4832), a **one-tile hole** to deep water at x 4832-4848, a **raised
  platform y 80** (x 4848-4992), a **3-tile pit** (48 px) to water at x 4992-5040, floor y 96 (x 5040-5104), a step up to
  **y 80** (x 5104-5184), a **one-tile hole** to water at x 5184-5200, and a **step up to y 64** (x 5200-5280) at the exit.
  Under everything a cave whose floor is water (y 176): any fall is death. One-tile tunnel at the entrance.
- **End room 10** (5280-5808): floor y 96 from 5280 to 5376, then the eggnogg pool (surface y 96) from x 5376 to the end.
  Coming from y 64 you drop 32 px. The run ends on the tick P0's centre reaches the pool (x 5376, m04).

### Map 1, COMBAT CAVERNS (karate: both players start unarmed)
Read from the tile scan; heights are tops of surfaces. "Deadly" below means the game's deadly tile flag (water, spikes).
- **Start**: P0 x 1816, P1 x 1880 (64 px apart), both on top of a central rock (top y 112, x 1792-1904). Two sword
  pickups lie on the outer ledges of the centre room (x 1624 behind P0, x 2072 ahead of P0, on the exit ledge).
- **Centre room 3** (1584-2112): an open cavern over deadly water (y 176). Small floating ledges step up to the right:
  2-tile ledges at y 112 (x 1936-1968) and y 96 (x 2000-2032), then the exit ledge y 80 (x 2048-2112). Hanging spikes
  (stalactite tiles) under most ledges and along the ceiling. Every gap is a fall into water: **2 or 3 jumps**.
- **Room 4** (2112-2640): a causeway at y 80 over deadly water: a 2-tile gap (x 2192-2224), a raised slab y 64
  (x 2224-2304), floor y 80 with **two floor-spike tiles** (x 2352 and 2384) around a one-tile pit, floor y 80, a second
  raised slab y 64 (x 2448-2512), a 2-tile gap (x 2512-2544), a short block y 80, then the exit floor y 96.
- **Room 5** (2640-3168): floor y 96 / y 112 alternating with **four 2-tile pits** (x 2752, 2816, 2912, 2976) that each
  have a mine at the bottom (y 144); exit step up to y 80 near x 3120.
- **End room 6** (3168-3696): entry floor y 80 to x 3280, then a drop into the eggnogg pool (surface y 128) which spans
  x 3232-3440 below the entry ledge's overhang. Shortest map (2.5 rooms to cross).

### Map 2, THE BIG STINKY
- **Start** (screenshot m26_shot2): P0 x 2344 and P1 x 2408, both armed, 64 px apart on the central floor (y 96)
  under an overhead block (block bottom y 80, so a one-tile-high space like CLASSIC's tunnels).
- **Centre room 4** (2112-2640): floor y 96 with a shallow survivable 3-tile dip (x 2416-2464, bottom y 128) right of the
  block and a **deadly 2-tile pit** to water (x 2480-2512); exit floor y 96 from x 2512.
- **Room 5** (2640-3168): floor y 96, then a dip to y 128 (x 2736-2864) under a low overhang (a 32 px tunnel), floor y 96,
  a **5-tile deadly water pit** (x 2976-3056) with a one-tile stepping stone in its middle (x 3008, y 96), exit floor y 96.
- **Room 6** (3168-3696): flat floor y 96 with **two one-tile holes** (x 3344 and x 3520) that hold spike-ball spawners
  and mines at the bottom, each under a low overhead block (bottom y 64): the jump over each hole is capped at 32 px.
- **Room 7** (3696-4224): two levels. An upper path over blocks (y 64-80) and a lower corridor (y 112) with **three deadly
  2-tile holes** (x 3744-3776, 3904-3936, 4064-4096); the exit is a step up to y 64 in a one-tile tunnel.
- **End room 8** (4224-4752): entry floor y 80 to x 4336, then the pool (surface y 128) from x 4336 to the end.

### Map 3, BUBBLE BATTLEFIELD
- **Start** (screenshot m26_shot3): P0 x 2872 on the central platform (top y 112, x 2864-2944), P1 x 2936 one level
  lower (y 144) at the platform's right end, in the bowl.
- **Centre room 5** (2640-3168): a bowl. From the central block the right side climbs in steps: y 96 at x 2992, y 80 at
  x 3040, y 64 at x 3136 (exit). **2-3 jumps.**
- **Room 6** (3168-3696): a surface at y 80 broken by a 1-tile hole (x 3232), two 3-tile holes (x 3280-3328 and
  3392-3440) and a 1-tile hole (x 3520) that drop into a cave with hanging spikes and spike/mine pits; exit step up to
  y 64 at x 3600.
- **Room 7** (3696-4224): a maze of ledges at y 64-96 around a trough (floor y 112-128, a mine at its bottom); exit y 64.
- **Room 8** (4224-4752): descending ledges to y 112, a deep pit to deadly water (about x 4304-4480) with stepping blocks
  at y 128, then floor y 112 under floating blocks, and a two-step climb (y 80 at x 4720, y 64 at x 4736) to the exit.
- **Room 9** (5280 exit): entry y 64, a drop to floor y 112 with mines (one in the floor at x 4800, one on a floating
  ledge, one in a small pit at x 5040), and **two floor-spike tiles (x 5136-5168) inside a one-tile-high tunnel**; exit
  floor y 112.
- **End room 10** (5280-5808): a staircase up (y 96 at x 5312, y 80 at x 5328, y 64 at x 5376), then the pool from x 5456
  (surface y 64).

### Map 4, SWORDSKETBRAWL (score map)
- One room 528 px wide. P0 x 232 y 96, P1 x 296 y 128. Score pools: **P0's pool ('1') x 480-512, y 80-96** in an alcove at
  the right wall; P1's pool ('2') x 16-48 at the left wall. Several mines in the floor. No sword spawners.
- Rules: score target 7, round ends on any point (roundany 1), armed respawn limit 2.

## 2. Match-flow rules re-checked where they decide a route

### 2.1 Opening kill (m05_open0, map 0, players 64 px apart; kill tick = first tick player 1 is dead)
| Family (inputs from tick 1) | vs A idle | vs B CPU |
|---|---|---|
| Fleche high: hold right+up, tap attack at k | **k 8-11 -> kill 25**; k 7 -> 27; k 12-14 -> 26; up to k 24 -> 32 | never (the CPU raises its guard) |
| Fleche low: hold right+down, tap attack at k | k 8-9 -> 25; k 23-24 -> 31-32 (k 10-22 blocked) | never |
| Fleche mid (right only) | never (blocked) | never |
| Running throw, neutral: right from 1, attack held 18 ticks from k | **k 2 -> 29** (k 2-18: 29..37, +1 tick per 2 ticks of delay) | never (blocked) |
| Running throw, aimed down (down during the whole hold) | k 22-24 -> 40-41 | **k 22-24 -> 40-41** (only working family) |
| Forced run + low fleche (right+down+jump on tick 1, tap attack k) | k 8-9 -> 25 | never |
| Glide stab, standing stab after a walk | never within 90 ticks at this distance | never |
Nothing kills a passive mid guard before tick 25. The neutral throw (kill 29) is 4 ticks later but leaves player 0
unarmed, which is 20 % faster for the rest of the run.

### 2.1b Opening kill on map 1, karate (m17_m1_open; both unarmed on the central rock, 64 px apart, water below)
Kill tick of player 1 (first tick in state 8) for one press at tick k while holding right:

| Family | vs A idle | vs B CPU |
|---|---|---|
| punch (right+attack on tick k; up/down/held variants give the same numbers) | **k 24-25 -> 74**; k 19-23 -> 75-82; k 1-18 -> 103-111 | k 28 -> 88; k 19-27 -> 89-97; k 1-18 -> 103-111 |
| slide on tick 1 (right+down+jump) | 90 | **79** |
| jump on tick 1 (attack later) | 96 at best | 95 |
| jump at k, attack 6 ticks later | 118-128, and player 0 dies for k 18-30 | 88-128 |
Every family kills player 1 by about tick 111 even when the press comes too early to hit: player 0 running into the
unarmed opponent shoves it off the central rock into the water (a push kill; not yet confirmed with a no-press run).
The CPU does not escape the push either.

### 2.1c Opening kill on maps 2 and 3 (m21_open*, m27_openb*)
Map 2: plain forward fleches and throws do not kill (m21, and every map 0 family in m05_open2): both players stand in the one-tile space under the centre block (no fleche
hop, throws turn into stance stabs). The working opening there is to run past, turn and throw back (right until t1, left for L ticks, then left+attack held 15 ticks with
the aim on the last ticks):

| Map | vs A idle | vs B CPU |
|---|---|---|
| 2 | throw-back kill 113. **Better (m08_opencpu2): fleche with a height switch: right 1-7, attack tap on 8, right+down from 10 -> kill 25** (n->u, u->d etc. also 25) | **running throw with down on the last 6 wind-up ticks: right from 1, attack 18-35, down 30-35 -> kill 38** (up-aimed k20 also 38) |
| 3 | throw-back: kill 61 (right to tick 41, left 42-45, throw from 46 aimed D5). **But the map 0 families work better (m05_open3): fleche high or low, attack tap on tick 8 -> kill 25**; running throw from tick 2 -> 29 | throw-back: kill 62 (right to tick 45, throw back from 46 aimed D2). **Down-aimed running throw k22 (as on map 0) -> 40**; low fleche k12 -> 55 |
Until that kill player 0 cannot leave the centre room (it is not the leader).

### 2.2 Encounter table: one action against a standing armed opponent on flat ground (m10_enc_flat, ENV=flat)
Player 0 runs right at full speed from x 580, the opponent stands at x 780 facing it. One action when the gap first drops to s
(rows). Cell: tick at which player 0 reaches x 900 alive (K = opponent killed on the way), D = player 0 died, B = blocked
(still behind x 900 at tick 200). Free run 580 -> 900: **154 ticks armed, 129 unarmed**.

| Runner / opponent | Cheapest pass | Kill | Notes |
|---|---|---|---|
| armed vs idle | **slide-cancel at gap 20-28: 158-161 (+4..+7)**; slide 20-28: 160-163 | **fleche high at gap 44-84: 166 K (+12)**, low 44-52 and 80-84; throw at 52-120: 173-178 K | jump at 12-60 passes without a kill: 165-176; gap 32-40 slides are blocked, 44-52 die |
| unarmed vs idle | **slide-cancel at gap 20-32: 135-136 (+6..+7)**; slide 20-32: 137-139 | - | jump at 24-44: 145 (+16), 48-60: 152-158; below 20 every action dies |
| armed vs CPU | slide-cancel 20-28: 158-160; slide 20-28: 160-162 | none of the fleches or throws works (the CPU matches the blade height) | jump at 12-20 and 28-52: 165-173 |
| unarmed vs CPU | slide-cancel 20-32: 135-137 | - | jump 28-52: 151-156 |
The slide under a mid guard is the cheapest answer in every case and works the same against the CPU (it does not lower its
guard in time). A pass leaves the opponent alive behind you; see 2.3 for what that costs.

## 3. Routes and times

Method (planner.lua, plan_common.lua): a route is "hold right" plus a list of timed actions (jump, slide, slide-cancel,
fleche, throw, double jump `jjN` = jump then jump again N ticks later, `wait`). The planner plays the route; where player 0
first stalls (no new best x for 40 ticks), dies, or is pushed back in a fencing walk for more than 12 ticks, it tries every
action at every tick of the 60 ticks before that point (from save states) and keeps the one that gets furthest in 150
ticks; dead ends are undone and banned. Near a living opponent it switches to a combat action set. Then it refines the end
tick by shifting each action (alone and with every later one) by up to 5 ticks and by deleting actions. All with the RNG
guard, seed = the game's own after the lab's reset (named **seed R** below).

### 3.0 Map 0 CLASSIC
| Run | End tick | Splits (tick player 0 enters room 6/7/8/9/10) | Opponent deaths | Actions |
|---|---|---|---|---|
| Terrain, armed | 1314 | 162 / 412 / 722 / 972 / 1266 | - | jumps at 100, 441, 494, 543, 570, 982, 986, 1086, 1147, 1196 |
| Terrain, unarmed | 1196 | 142 / 351 / 650 / 859 / 1152 | - | jumps at 84, 391, 446, 515, 524, 542, 874, 902, 985, 1049, 1098 |
| vs A idle, armed (fleche opening replaced by a slide-cancel at tick 2) | **1476-1477** | 200 / 461 / 815 / 1097 / 1429 | 54, 762, 1198 | slidec 2, jump 138, 406, 491, slidec 503, 605, 742, 885, jump 1022, slidec 1137, 1148, jump 1253, 1314, 1361 |
| vs A idle, fleche opening (kill 25), m12_m0_idle | 1483 | 184 / 445 / 790 / 1099 / 1434 | 25, 753 | open_fleche@1 jump@116 jump@391 jj22@501 jj18@610 flecheu@740 jj26@894 jump@1032 jj18@1140 jump@1242 jj22@1296 slidec@1376 |
| **vs B CPU, down-throw opening (kill 40), m12_m0_cpu** | **1395** | 182 / 425 / 755 / 1003 / 1351 | 40 | open_throwd@1 jump@124 jump@354 jj18@479 jj18@575 jump@812 jump@962 throwd@1021 slidec@1052 jj22@1060 throwd@1061 slide@1094 slidec@1134 jj22@1223 jj6@1278 |
| vs A idle, unarmed after the opening throw (kill 29) | not finished | 178 / 412 | 29 | stuck in room 7 behind the pillar (x about 4016) where the respawned opponent blocks the exit |
The opponent costs about 160 ticks on this map against an idle player (1476 vs 1314 terrain). The planner kept the opponent
mostly alive and slid under it (slide-cancel) rather than killing with fleches; which action caused each of the three
opponent deaths was not traced (open question).

Openings used: `open_fleche` = right+up ticks 1-30 with attack added on tick 8; `open_throwd` = right+down from tick 1,
attack added on ticks 22-39. Action names are defined in planner.lua (P.A); "throwd" there = right+attack 13 ticks
then right+down+attack 5. Reproduce: `m16_m0_check.lua` (terrain + idle 1477, windows), `m16d_m0cpu_check.lua`
(CPU 1395 and fleche 1483, seeds), demos `tech/t06_m0_routes.lua`.

**Robustness (m16, m16d).** Seeds: the idle route 1477 finishes with 1 of 30 other seeds (most die at 815-818 in room 8
or stall at x 4864); the CPU route 1395 with 1 of 30 (deaths at 241, 723, 854); the fleche route 1483 with 0 of 30.
Against an opponent these are seed-R routes, not general recipes. Timing windows (each press shifted alone by
-2..+2 ticks, everything else fixed): terrain armed 1314 has 3 frame-exact presses (494, 570, 982) and 5 that fail on
one side (100, 441, 543 late; 1086, 1196 early); terrain unarmed 1196 has 1 frame-exact press (446) and 391 needs 0..+1;
idle 1477 has 7 frame-exact presses (138, 491, 605, 742, 885, 1022, 1137). Relaxed / good / best: best = the route as given; a 1-tick
error on any frame-exact press is a death or a stall (see "x"/"D" in the m16 output), so there is no measured
"relaxed" version of these routes yet.

### 3.1 Map 1 COMBAT CAVERNS (karate)
- The greedy planner fails here (m12_m1_*): the centre room's ledges need three exactly timed jumps and the
  opponent must die before the exit opens, so a dedicated search was used.
- Terrain only (m28, opponent parked): the fastest way out of the centre room (x 2112) from the start is three jumps
  on ticks 48, 76 and 100 while holding right: **out at tick 163** (next best 168: 44/82/102; 169: 42/80/114). Only 3
  of about 9000 jump-timing combinations get out at all within the search's pruning.
- After the punch opening (kill 74) no 1-3 jump combination from tick 75 left the room within 300 ticks (player 0 is
  then at x 1925, past the rock's edge). See m29 below for combined opening + jumps.
- With the opponent (m29, punch on tick k or none, then 1-3 jumps; objective = cross x 2112):
  - **vs A idle: out at 185**: punch on tick 25 (kill 74), jumps on 58, 96 and 130. Punch 24/23/21/19 -> 186/187/189/191;
    no punch (push kill at 90) -> 197.
  - **vs B CPU: out at 183**: no punch at all (the CPU is pushed into the water at 79), jumps on 56, 94 and 128. It is
    the only combination found.
  - The same three-jump rhythm (+38, +34) as the terrain route, shifted 8-10 ticks later because of the push.
- Reproduce: `m16b_m1_check.lua`, demo `tech/t08_m1_routes.lua` (both WORKS 920 / 946).
  Openings: `open_m1idle` = right throughout, attack added on tick 25, jump added on 58, 96, 130; `open_m1cpu` (placed
  at tick 3) = jump added on 58, 96, 130.
- Seeds (m16b): idle route finishes with 16 of 30 seeds (920-930; the others die at 850 or 876); **CPU route 946 with
  30 of 30** (the CPU behaves the same whatever the seed here). Windows (+-2 ticks per press): idle has 4 frame-exact
  presses (the opening group, jj22@210, slidec@281, fleche@437); CPU route: the opening group tolerates -2..0 (+3 ticks),
  jj22@206 and jj26@403 are frame-exact, jump@481 and the last three presses tolerate +-2 for 0-3 ticks of loss.
- **Full route vs A idle (m12_m1_route): end 920** (built 922). Splits: room 4 at 186, room 5 at 509, end room 6 at 843.
  Opponent deaths 74 (punch), 590. Plan: punch 25, jumps 58/96/130 (centre room), then jj22@210 slidec@281 jj26@347
  fleche@437 jj18@567 jj22@672 jj26@758 (jjN = jump, and jump again N ticks later; all while holding right).
  Room times: centre 186, room 4 323, room 5 334, end room 77.
- **Full route vs B CPU (m12_m1_cpu3): end 946** (built 955). Splits: room 4 at 184, room 5 at 568, end room at 877.
  CPU deaths 79 (pushed into the water), 407, 730. Plan: no punch; jumps 58/96/130 (the refine moved the centre-room
  jumps 2 ticks later, still out at 184), jj22@206, throw@315 (unarmed: a punch held 18 ticks), jj26@403, jump@481,
  jj22@616, jj26@716, jj22@793. Room times: centre 184, room 4 384, room 5 309, end room 69.

### 3.2 Map 2 THE BIG STINKY
- No finished route. Terrain planner runs (m12_m2_terrA, two versions) reached room 6 at 514 and room 7 at 802 and then
  failed in room 7's two-level section; the room 5 dip needs a double jump (m23: from x 2700 at full speed, jump at
  +62..64 and again 20-30 ticks later, on the high floor at +116; 995 working combinations).
- Openings are known (section 2.1c): fleche with a height switch kills the idle opponent on 25, a down-aimed running
  throw kills the CPU on 38. Planner runs with them were queued but not run in this round.

### 3.3 Map 3 BUBBLE BATTLEFIELD, terrain only (m12_m3_terrA, armed, player 1 parked)
End **1618** (built 1664, refined 1618). Splits: room 6 at 225, 7 at 561, 8 at 881, 9 at 1217, end room at 1499.
Room times (ticks): centre half-room 225, room 6 336, room 7 320, room 8 336, room 9 282, end room 119 (a flat 528 px
room takes 250 armed, so each room costs 30-90 ticks of climbing). Plan (presses, all right+jump; jjN = second jump N
ticks later): jj26@39 jj26@86 jj22@155 jump@242 jj22@265 jj6@379 jj26@461 jj14@713 jj6@786 jj22@846 jump@928
jump@1009 jj18@1139 jj18@1168 jj22@1307 jump@1370 jj26@1506 jj26@1523.
Reproduce: `m16c_m3_check.lua`, demo `tech/t09_m3_terrain.lua` (WORKS 1618 in 2 of 3 runs; the failing run printed
no end, so there is residual run-to-run variation the RNG guard does not remove). Windows: 2 presses frame-exact (jj6@379,
jj26@461); jj26@39 and jump@242 fail when early, jj22@265 and jj14@713 tolerate only 1 tick. Against opponents: the fleche opening (kill 25) and the
down-throw (kill 40) work on this map, but the planner then stalled in the bowl under the centre platform (m12_m3_idle,
m12_m3_idle2, m12_m3_cpu: no finish).

### 3.4 Map 4 SWORDSKETBRAWL (score map): what wins
- A point for player 0 = a **loose sword** (thing type 2) entering pool `1` (x 480-512, top y 80). The pool sits in a
  2-tile notch in the right wall, open only from above. The pool is deadly to players.
- m18 (trace): player 0 placed above the pool, armed, falling in: **dies in the pool on tick 22, its sword drops
  as a loose thing and scores on tick 42** (score 0 -> 1). This "dunk" (die in your own pool while armed) is a
  point. After a point the round goes on (round_end_any); the 7th point sets the end countdown (599).
- m13/m15 (sweeps of running and standing throws with every aim from the start, walking 0-40 ticks first): **no
  throw scored**. With the opponent parked by the lab (dead, held at the runner's x) no throw left the hand at all:
  player 0 went into the fencing stance (state 1) instead of the wind-up. With the idle opponent a few throws did
  leave the hand (walk 2-6 ticks, neutral or U1/U2; walk 18 U5; walk 38-40 D5) and killed player 1 (ticks 29-40,
  108-111) instead of reaching the pool, which is behind player 1 from the start. Running right from the start
  also walks into the floor mines next to the pool (a fuse chain lights at x 408-488 from tick 95) and dies on
  tick 177.

#### Map 4 route found (m22_score_idle greedy search, replayed by m25_score_check)
Greedy: from the current state, try every "run right/left + jump at j (+ second jump) + jump-throw press at j+e with
aim N/U1-5/D1-5" (about 9000 candidates) and keep the earliest point; when unarmed, try every "run/jump + duck/slide"
and keep the earliest moment of being alive and armed again (in practice: walk into the floor mines, die, respawn
armed at the start spot). **vs A idle: 7 points, end tick 2006** (points at 96, 433, 736, 1055, 1365, 1676, 2005;
player 0 dies on purpose at 175, 493, 826, 1138, 1455, 1784).
- Point 1 recipe: hold right from tick 1, jump on tick 6, press attack on tick 10 and hold it to tick 24 with up
  added on ticks 23-24 (aim U2). The sword flies over player 1 into the shaft: point on tick 96.
- Each later point: re-arm by dying in the floor mines next to the pool (about 205-235 ticks including the respawn
  wait), then a jump-throw U1/U2 from the start platform (about 95-135 ticks).
- Reproduce: `m25_score_check.lua`, demo `tech/t10_m4_score_idle.lua` (WORKS 2006 in 2 of 4 runs, the other runs
  stop after 1 point: the same inputs and seed do not always give the same respawn/mine timing on this map).
- **Fragile**: the same inputs with 20 other seeds give only the first point (the respawn and the mine timing move);
  vs the CPU the replay stops after 2 points. Not optimised beyond greedy; the cycle (one death per point) is forced
  by the armed-respawn limit of 2 (a scored sword is freed, so the next sword comes from a respawn).
- Open: a "dunk" (die in the pool while armed, point 20 ticks later, m18) would merge the death and the point, but
  the greedy search found no way into the shaft within 220 ticks; picking up player 1's sword was not found faster.

## 4. Skips, map tech and fake skips (measured)

| Trick | Where | Gain / cost (measured) | Script |
|---|---|---|---|
| **Slide-cancel under a standing guard** (right+down+jump, right+down 14 ticks, right+jump) at gap 20-28 px (armed) / 20-32 (unarmed) | any encounter with a standing opponent | costs only 4-7 ticks against 11-22 for a jump over and 12-24 for a kill; works against the CPU too | m10_enc_flat, tech/t07 |
| Fleche high (right+up, tap attack) at gap 44-84 | encounters vs idle | kills for +12 ticks; never kills the CPU | m10_enc_flat |
| **Push kill** on map 1 | centre rock, karate | just running into the unarmed opponent pushes it into the water (kill by ~103-111 for any early press); a punch on tick 24-25 gives 74 | m17_m1_open, tech/t04 |
| Run under CLASSIC room 6's overhead block | map 0 room 6 | the room-entry respawn lands on top of the block, so the runner passes under it with no encounter | m09 trace |
| Double jump out of the map 2 room 5 dip | map 2 x 2830 | jump at the step and again 20-30 ticks later: on the high floor 116 ticks after x 2700 (no single jump works) | m23_m2_dip |
| Throw-back opening (run past, turn, throw) | maps 2 and 3 | the only opening that kills there (61-113) | m27_openb* |
| Unarmed running | everywhere | 2.52 vs 2.10 px/tick: map 0 terrain 1196 unarmed vs 1314 armed (-118) | m04/m06b |

**Fake skips (tested, do not work):**
- Forward fleches and throws at the start of maps 2 and 3 (m21): never kill (stance under the block / height gap).
- Standing throws on map 4 (m15/m20): a press from standing is a stab, not a throw; only running or jumping throws fly.
- Glide stab and standing stab openings on map 0 at 64 px (m05): never kill.
- Jumping through CLASSIC room 6's tunnel: bonks; running through costs nothing.
- Running over CLASSIC room 7's one-tile holes without jumping: the runner drops into the first hole (m02).

## 5. Other categories (only what was cheap)

- Unarmed from the start: only terrain-only on map 0 (1196, unarmed from tick 1). With an opponent, the throw opening
  (kill 29, then unarmed) was tried on map 0 and map 3 and got stuck (m11, m12_m3_idle2); the CPU route on map 0 is
  effectively "unarmed after tick 22" and is the fastest map 0 route (1395).
- No kill after the opening: map 0 idle 1477 kills twice more (762, 1198) and the planner did not test a no-kill
  constraint; map 1 CPU 946 has CPU deaths 407 and 730 from its own falls/punch. Not measured as a category.
- All rooms without jumping: impossible on maps 0, 1 and 3 (room 7 holes on map 0 swallow a non-jumper, m02; map 1's
  centre room needs three jumps, m28).

## 6. For the mod (official Yule API only, no FFI)

Sources for the API: research/tech/yule_for_trainer.md (sections 3, 6, 10) and docs/yule-api.md. Everything below
uses only calls listed there.

**Timing a run.**
- Start: the first `on_tick` in which `snapshot().start_countdown` is 0 after being non-zero = tick 1 of this report
  (inputs count from that tick).
- Split: `snapshot().player.room_index` (struct 0x9B) of player 0 changes. Player 0 can only leave a room while it is
  the leader, so a split is also "player 0 crossed with the GO".
- Deaths: `player.state_id` becomes 8 (8 or 9 = dying/dead); `combat_ledger().deaths0/deaths1` count them.
- End: `snapshot().end_countdown` goes from 0 to non-zero. It is 600 when someone touches the eggnogg pool and 599 when a
  score target is reached (map 4). The run time is that tick minus the start tick + 1.
- Score map: `native_state().score_p0 / score_p1` (0x55A314 / 0x55A318); a point is a loose sword entering the pool.

**Running the opponent.**
- Idle (opponent A): `set_input(1, 0, 1, true)` every tick from `on_tick` (and `block_raw_input` if a second keyboard
  player must not interfere).
- CPU (opponent B): the game's own AI, `arm_ai_match(1, false)` as the ai_opponent mod does; the lab used the CPU flag
  0x55A184 directly, which is the same switch the menu's HUMAN/CPU button sets.
- "CPU-like" without the AI: not needed; the built-in CPU is available.

**Fairness / repeatability.** Respawn places use the gameplay random generator, and frames drawn between ticks also
draw from it (section "Lab problem"). A trainer that wants the same respawns every attempt has to start each attempt
from one saved full-state blob and accept that frame timing can still change the generator; medal times below are
therefore given for seed R and with the spread over 30 seeds where measured.

**Single-room time trials.** Start player 0 at the room's left edge with `apply_snapshot` (x, y, prev_x, prev_y, vx = run
speed, room_index) and the leader set to player 0 (`leader_index = 0`, or it cannot leave the room); stop when its
room_index changes. Room times from the routes are in section 3 (split differences).

**Medal numbers (ticks, seed R).** Gold = the measured route; silver/bronze are suggestions (+5 % / +15 %), not
measured routes.

| Map / opponent | Gold | Silver | Bronze |
|---|---|---|---|
| 0 terrain unarmed | 1196 | 1256 | 1375 |
| 0 terrain armed | 1314 | 1380 | 1511 |
| 0 vs idle | 1477 | 1551 | 1699 |
| 0 vs CPU | 1395 | 1465 | 1604 |
| 1 vs idle | 920 | 966 | 1058 |
| 1 vs CPU | 946 | 993 | 1088 |
| 3 terrain armed | 1618 | 1699 | 1861 |
| 4 vs idle (7 points) | 2006 | 2106 | 2307 |

**Drills** (start = after the lab's reset at tick 1 unless said; success test; measured time; script):
1. Map 0 opening fleche: hold right+up, tap attack on 8. Success: opponent dead by 25 (window: tap 8-11). t01.
2. Map 0 running throw: right, attack held 18 ticks from tick 2. Success: kill by 29 (k 2-18 -> 29-37). t02.
3. Map 0 vs CPU down-throw: right+down from 1, attack ticks 22-39. Success: CPU dead by 40 (k 22-24). t03.
4. Map 1 punch: hold right, punch on 24-25. Success: kill by 74. t04.
5. Map 1 vs CPU push: slide on tick 1, hold right. Success: CPU in the water by 79. t05.
6. Slide-cancel pass (flat room, ENV=flat): runner from x 580 at full speed, armed opponent standing at 780.
   Success: alive past x 900 by tick 161 (gap 20-28 px). Measured 159. t07.
7. Map 1 centre-room exit (terrain): jumps on 48, 76, 100 holding right. Success: x >= 2112 by 163. m28.
8. Map 1 centre-room exit with the opponent: punch 25, jumps 58, 96, 130. Success: out by 185 (CPU: no punch,
   jumps 56/94/128 -> 183). m29.
9. Map 2 room 5 dip: start at x 2700 at full speed (terrain), jump about 62 ticks later and again 20-30 ticks after.
   Success: on the y 96 floor at x 2900 within 116 ticks (no single jump works). m23.
10. Map 4 first point: right, jump on 6, attack 10-24 with up on 23-24. Success: score 1 on tick 96. t10 (first point).
11. Map 0 room 7 holes (terrain, unarmed): room time 299 ticks from entry (351 -> 650 in the 1196 route). m16.

## 7. What a mod room can use

| Map | Terrain only (proven) | vs idle | vs CPU | Reproducibility | Fragile? |
|---|---|---|---|---|---|
| 0 CLASSIC | 1196 unarmed / 1314 armed | 1477 | 1395 | terrain: deterministic, but 1-4 frame-exact presses; vs opponent: 1/30 seeds | vs-opponent routes are seed-R only |
| 1 COMBAT CAVERNS | centre room 163 (full map not run) | 920 | 946 | idle 16/30 seeds (920-930); CPU 30/30 | CPU route robust; idle half the seeds |
| 2 THE BIG STINKY | none | none | none | - | openings only (25 idle, 38 CPU) |
| 3 BUBBLE BATTLEFIELD | 1618 armed | none | none | repeated runs: 2 of 3 reproduced | yes (residual run-to-run variation) |
| 4 SWORDSKETBRAWL | - | 2006 (7 points) | none | 0/20 seeds; same seed 2 of 4 runs | very |

A mod room that wants a fair, repeatable target should use terrain-only times (opponent removed), or map 1 vs CPU
(946, identical on all 30 seeds). Against an opponent, publish the time as "best found with this start state"
and expect players' respawns to differ.

## Coverage

- Maps: all five built-in selectors scanned and described; screenshots `/home/user/eggnogg/.game/inst/9/shots/map<N>_start.png`
  and `map<N>_t60.png` (m26_shot*).
- Openings: map 0 (m05_open0), map 1 (m17), maps 2-3 (m05_open2/3, m08_opencpu2/3, m21, m27) vs idle and CPU.
- Routes: map 0 terrain x2, idle, CPU; map 1 idle, CPU, centre-room terrain; map 3 terrain; map 4 vs idle.
- Checks: seeds (30) for every opponent route except map 4 (20); +-2 tick windows for map 0, 1, 3 routes.
- Demos: `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/mapruns/tech/run_all.sh`
  (t01-t10). Last runs: t01-t08 WORKS with their numbers; t09 WORKS 1618 in 2 of 3 runs; t10 WORKS 2006 in 2 of 4 runs.
- Not done: map 2 any full route; map 3 vs opponents; map 1 full terrain route; relaxed/good variants of routes;
  "no kill" category; opponent reappearance cost per room as a separate sweep (only observed in traces).

## Open questions

1. Residual nondeterminism: identical scripts gave different results on maps 3 and 4 between runs even with the RNG
   restored before every tick. Something else (wall-clock-driven state, e.g. the score-map crowd sounds that use
   `_mad_ticks`, decomp_flow_ai.md) still leaks into gameplay.
2. Why the map 0 vs-opponent routes break on most seeds at 815-818 (room 8 entry respawn on the mines?) - not traced.
3. Map 2 room 7 and map 3's bowl under the centre platform defeat the greedy planner; a dedicated search like m28/m23 is
   the next step.
4. Map 4: whether a dunk or a pickup of the opponent's sword beats the "die in the mines, respawn, throw" cycle
   (about 310 ticks per point).
5. Which actions caused the opponent deaths at 762 and 1198 in the map 0 idle route.
