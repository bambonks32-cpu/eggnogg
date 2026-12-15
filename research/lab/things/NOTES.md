# Thrown swords agent (instance 4) running log

Scripts in v2/: tl.lua (helpers, lab.include("tl") INSIDE the function), run.sh (./run.sh script.lua <ENV | /abs/map/dir> [timeout]);
outputs copied to v2/out/<script>[@env].notes. Maps in maps/: sky (no ceiling, left wall), box (closed room), surf (all surfaces), flat, open, haz, pick.

## Done (results in research/verified_things.md)
- b1..b4 (previous session), b5_bounce (box) RUN: wall self-kill table, coarse self-catch; W3 invalid (front/back detection bug); W5 standing invalid (p1 at 560 = fencing range).
- c1_surf (surf map): wall/floor/ceiling/corner/pillar/platform/water/spikes/mine/corpse rules. H1-H3 spoiled (p1 at 800, floating block in path).
  Contact point = (x, y-6). Mine fountain. Sword-sword swap+halve.

## Next (session 2 plan)
- c2: sword vs sword clean, flyer into lying sword, fine self-catch windows, W3 redo (bank into guard back), room borders (ENV flat), respawn invuln.
- c3: trajectory table (sky map) for states x 11 aims; c4 lanes map (ceilings 1/2/3 tiles).
- c5: opponent responses (stab vs sword, guard x aim x distance -> check b4 coverage), throw exchange, buffers out of actions, re-arm loops.
- tech/ demos + reference shots.
