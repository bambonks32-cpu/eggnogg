# Thrown swords agent (instance 4) running log

Scripts in v2/: tl.lua (helpers, lab.include("tl") INSIDE the function), run.sh (./run.sh script.lua <ENV | /abs/map/dir> [timeout]);
outputs copied to v2/out/<script>[@env].notes. Maps in maps/: sky (open, left wall), box (closed room), surf (all surfaces), lanes (1/2/3 tile ceilings).

## Done (all in research/verified_things.md)
- b1..b4 (session 1), b5_bounce (box): wall self-kill table.
- c1_surf: surfaces (contact point x,y-6; wall vx*-0.5; floor/ceiling vy*-0.5 vx*0.75; water frees; mine fountain; corpse passes).
- c2_box: sword vs sword table, fine self-catch of wall rebound, bank-shot tables, real respawn invuln (immune +2..+13).
- c3_traj (sky): trajectories h@16px per state x 11 aims -> out/c3_tables.md (in report 2.9).
- c4_kill (flat, sky, lanes): kill ranges incl. ledges +16/32/48 and ceilings 1/2/3 tiles; time-to-kill table -> out/kill_tables.md (in report 2.9).

## Next
- c5 (box), c6 (flat), c7 (flat) DONE: responses, exchange, blocked sword, stab->throw, re-arm loops, border, cling -> report 2.10-2.14.
- tech demos DONE (14 PASS), c8_window DONE, report finalized (sections 1-8).
