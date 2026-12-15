# spawns running log (instance 5) - stopped by shutdown

Report: research/verified_spawns.md (partial, says what is measured and what is not).

Done (script -> result):
- s01_basic, s02_dist (predecessor): basic trace, leader x sweep (every 4 px), 600-seed histogram. rng.py on s02_S.txt: spawn d = 3rd mrand of the respawn tick (60/60).
- s03_rule: kill-method timing (120 scripted / 126 real), which moment counts (leader x on the respawn tick), leader air/facing/vx, 1000-seed distributions, kill tick 0..119, victim inputs, behind threshold both edges.
- s04_geo: per-ENV spawn placement. Finished: walls, shafts, ceilings. ledges/pits/hazards were running in background loop when stopped (check out/s04_geo@{ledges,pits,hazards}.txt; rerun if missing):
  for e in ledges pits hazards; do ENV=$e XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh <scratch>/lab/spawns/s04_geo.lua 5 800; done

Written, NOT run yet (next steps, in this order):
1. s05_prim.lua (arena): attack reach vs armed guard, aim; stab during victim inv. Needed to tune s06.
2. s06_camp.lua (arena): camping table; SEEDS=60 for tuning, then set 300. Tune D / policies with s05 results.
3. s07_room.lua with MAP=<scratch>/lab/spawns/maps/rooms : room entry (check whether the victim appears 160 ahead or near the entrance - code uses victim's OLD room for the edge check), warp threshold, double deaths, end room.
4. s08_armed.lua (arena): armed respawn limit.
5. Still to write: round start (poke 0x542048=90, hold inputs), speedrun clears (arena + map 0), hazards ENV camping (spawn over pit/spikes/mine), spawn markers/opponent_spawn maps, demo scripts in tech/.

Key code facts (Ghidra L20161 find_good_spot, L22446 player_respawn): x clamped to columns 1..31 of active room; rnd5050 picks top-down/bottom-up column scan; accepts tile type 2 with non-solid tile above; skips columns within +-1 of the opponent; steps column by -self.goal (unconfirmed); fallbacks at base +- d/2. vy=2.0 set when no analog input. Armed limit: count type-2 things + armed type-1 things (incl. respawner) > limit and respawner in active room -> unarmed.

## Session 2 (successor)
- set_rng_seed writes 0x496DA0 (= C.setseed / E.setseed): same generator as the spawn draw (Yule lua_manager.c L10987).
- camp.lua: engine (E.trial with cached base state, mrand in Lua, E.spot/E.seeds_for to force spots, victim behaviours E.V).
- s05_prim RAN: stab vs armed: kills gap 28-42 only when aim != guard (gap 10-26 = bind, nothing); vs unarmed gap 10-40 (kill tick 2-9).
  Fleche (running vx2.5, tap 1/4) up/down aim kills d40-60; tap 8-20 longer reach (to ~110). Throw mid kills armed passive mid guard at d60-110,160-170,210-250.
  Stab during victim inv: press while inv<=8 (gap 20) / <=10 (gap 30) still kills when inv ends (blade active 16 ticks).
- s06b in ARENA: seed forcing 6/6 OK. BEHIND setup in arena is on the 1-tile step (x>=960 is a step!) -> camper 16 px higher; stabs miss. Rerunning in ENV=flat (FAM=all).
- s09_seed.lua written (seed formula, both leaders, mod-style per-tick seeding, active leader) - not run yet.
- s06b@flat DONE (fixed-timing families, 17 victim behaviours). s06c@flat, s06d@flat DONE (bot camper smart2 K/SD, 24 behaviours, P1 mirror, human recipes).
  Key: BEHIND (L=992 tile boundary -> spot 952, gap 40) up/down stab any k 0..24 kills passive; victim counters (attack on landing r7) kill a camper standing at 40.
  Bot (K=4,SD=48: back off to 48 during inv, stab at inv<=4 with aim opposite guard) kills 15/24 behaviours; survivors: hold away/run away/hop away, mirror-guard; holding attack (throw) kills the bot.
  Unarmed victim: bot kills 24/24 ahead, 20/24 behind (runners escape).
- s09 DONE: draw 3 model 100% both leaders; P0 leader x after own move, P1 leader x before its move (P0 updates first). Mod-style: seed set before tick D+126 (D = first dead tick) decides 12/12. 4th draw: r4 odd -> top surface, even -> bottom (800/800, s09b). 17 draws/tick in arena.
- s07 DONE: room entry spawn fixed x = colcentre(L+160) = 1752 (rel +164) 100/100 seeds, frozen 29 after crossing tick, inv 15 after, lands ~+36, vulnerable +44. Leader heals +25 HP on entry. Warp threshold gap 184. Double death: both back at 120 at start spots (centre +-32), no leader. End room: as code.
- s08 DONE: armed iff loose swords + armed players (incl. respawner) <= 4. Armed camper: 3rd kill comes back unarmed; unarmed camper: 4th.
- s10 DONE: inputs ignored while countdown>0; first live tick = tick where countdown hits 0; taps during countdown lost; HELD jump/attack fire on the first live tick. Mirrored stabs/fleches: nobody dies; mirrored throws: parity-dependent.
- running: s07b (room run-through), s06e per ENV.
- s07b/s07c DONE (room run-through: empty room 250; throw-on-entry + jump at +182..196 -> 263). s06e per ENV DONE. s06f funnel (pits) DONE: throws over the pit never kill; victim self-kills by stepping/stabbing into the pit.
- Demos tech/t01..t12 all WORKS (tech_flat@flat, tech_rooms, tech_pits@pits, tech_hazards@hazards).
- REPORT FINISHED (research/verified_spawns.md, PARTIAL removed). Open: game_w warp sweep, mines near spawns, built-in maps, real mod-callback seed timing.
