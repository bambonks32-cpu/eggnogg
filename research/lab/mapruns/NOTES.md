# Map runs (any% speedruns), instance 9 — running log

Run: `cd /home/user/eggnogg && XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh <scratch>/lab/mapruns/<script>.lua 9 [timeout]`
Outputs: `/home/user/eggnogg/.game/inst/9/out/<script>.txt`. Report: `<scratch>/research/verified_mapruns.md`.
Private room dumps (never publish): `private/map<sel>.grid`, viewer `python3 private/show.py <sel> <room>...`.

## Tools (this folder)
- `common.lua`: C.start (reset, countdown poked to 1 so tick 1 = first live tick; seed; cpu flag 0x55A184),
  C.play (runs a policy, records room crossings `st.cross`, deaths `st.d0/d1`, end tick `st.t_end` = end countdown 0->600),
  C.teleport (terrain probes), C.rules (map name and rules: name ptr 0x54A368, roomdef count 0x54A360).
- `bot.lua`: B.park (keeps P1 dead and out of the way, for terrain-only runs).
- `planner.lua`: plan = groups of presses over base "right"; P.build (greedy insertion at the first stall/death,
  candidates every tick in a 60-tick window x action list, value = x reached at a 150-tick horizon), P.refine
  (single shift, suffix shift, delete; keeps what lowers the end tick), P.windows, P.A = action library.
- `plan_common.lua`: build+refine for a map/opponent/opening.

## Facts established
- Map selectors: 0 CLASSIC (11 rooms, centre 5), 1 COMBAT CAVERNS (karate, 7 rooms, centre 3), 2 THE BIG STINKY
  (9 rooms, centre 4), 3 BUBBLE BATTLEFIELD (11 rooms, centre 5, NO score target), 4 SWORDSKETBRAWL (1 room,
  score target 7, round_end_any 1, armed limit 2). Basketsword not reachable by selector (m00_scan*).
- CPU: poking 0x55A184 = 1 makes P1 the built-in CPU in the lab (cmd bits 0x20/0x30 appear; m00_scan0).
- Tick alignment: right held from tick 1 changes state on tick 1, x from tick 2 (m00).
- Map 0 terrain only (armed, jumps only, greedy): 1314 ticks, splits r6@162 r7@412 r8@722 r9@972 r10@1266 (m04).
- Openings map 0 (m05_open0): idle: fleche up/down tap k8-11 -> kill 25; neutral running throw from k2 -> 29 (k2..18: 29..37);
  CPU: only down-aimed throw k22-24 -> 40.

- RNG/frame effect: frames drawn between ticks consume gameplay RNG (0x496DA0); C.play restores it before every tick
  (m07b/m07c). Set C.no_rng_guard = true to see the raw effect.
- Map 0 terrain unarmed 1196 (r6@142 r7@351 r8@650 r9@859 r10@1152); vs idle armed 1476-1477 (m06, m11).
- m11: unarmed-after-throw route vs idle gets stuck behind the pillar in room 7 (respawned P1 in exit). Planner bug
  found: it re-inserted the same action at the same tick (progress measured from a ring state with a fresh stall
  counter); fixed by skipping duplicates (name, tick).
- Encounter table on flat (m10_enc_flat, ENV=flat): slide-cancel at gap 20-28 armed / 20-32 unarmed costs only 4-7 ticks.

## Queue (queue.sh, sequential on instance 9; log queue.log, per-script run_<name>.log)
m12_m1_terrU, m13_score_explore (map 4), m12_m1_idle, m12_m1_cpu, m12_m2_terrA/idle/cpu, m12_m3_terrA/idle/cpu,
m12_m0_cpu, m12_m2_terrU, m12_m3_terrU.
## Next
- map 4 score route; seed sweep of best routes; windows +-1/2/5; tech/ demos + run_all.sh; For-the-mod section.

## Session 2 findings (20:00-20:45)
- Queue now `queue2.sh <waitpid>` reading `queue.txt` line by line (edit the file to reorder); log queue.log.
- Room edge is a wall for the non-leader: on maps 1-3 the opponent must die before player 0 can leave the centre
  room (map 1 idle planner stuck at x 2104 with no kill).
- Map 1 openings (m17): holding right pushes the unarmed opponent off the rock into water by ~108 (both opponents);
  punch at 24-25 -> 74 (idle); slide on tick 1 -> 79 (CPU).
- Map 4: point = loose sword entering pool '1' (x 480-512, top y 80, a shaft open from the left at y 48-80).
  Dunk (die in own pool armed) scores 20 ticks after death (m18). Standing throws never leave the hand; jump
  throws do (m20 shot map). Parked P1 at player 0's x put player 0 in fencing stance -> B.park now puts P1 at x 20.
- m22 parked: point 1 at T 96 (right, jump +6, throw press +10 aim U2). Search extended with re-arm phase and a
  kill-first fallback.
- Map 2 room 5 dip (m23): from x 2700 at full speed, jump at +62..64 and again 20-30 later -> on the y 96 floor at
  x 2900 at +116 (free run would be ~95).
- Planner fixes: duplicates skipped; progress judged on the full replay; min_t option (no presses before a kill).
- 21:00-21:15: map 3 openings = map 0 families (fleche k8 -> 25 idle, throwd k22 -> 40 CPU, m05_open3); map 2: fleche
  with height switch (fswnd k8 j2) -> 25 idle, throwd3 k18 -> 38 CPU (m08_opencpu2). Map 1 centre exit (terrain)
  jumps 48/76/100 -> 163 (m28). Map 3 terrain armed 1618 (m12_m3_terrA). Map 4 vs idle 7 points, end 2006 (m22/m25).

## Final round (23:50-00:10)
- Queue had died during m12_m2_idle (usage stop). Not rerun: map 2 idle/CPU, map 3 opponents, terrain reruns.
- m12_m0_idle (fleche, block_limit 30): 1483. m12_m0_cpu (down-throw, min_t 41): 1395 (faster than idle!).
- Seeds: m0 idle 1477 1/30, m0 cpu 1395 1/30, m0 fleche 0/30, m1 idle 16/30 (920-930), m1 cpu 30/30.
- Demos tech/t01-t10: all WORKS at least once; t09 (map 3 1618) and t10 (map 4 2006) not every run -> residual
  nondeterminism beyond the RNG guard.
- Report reordered and finished (sections 1-7, Coverage, Open questions).
