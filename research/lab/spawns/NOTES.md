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
