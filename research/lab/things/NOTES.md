# Thrown swords agent (instance 4) running log -- STOPPED by shutdown

Scripts in v2/: tl.lua (helpers, lab.include("tl") INSIDE the function), run.sh (./run.sh script.lua <ENV | /abs/map/dir> [timeout]);
outputs copied to v2/out/<script>[@env].notes. Maps in maps/: sky (no ceiling, left wall), box (closed room), flat, open, haz, pick.

## Done (results in research/verified_things.md)
- b1_rule.lua @flat: throw rule (hold, re-press, stance lead, fencing range, air, facing) -> out/b1_rule@flat.notes
- b2_launch.lua on maps/sky: launch vectors, 75 performer states x 11 aims, flight physics -> out/b2_launch.notes
- b3_hit.lua @flat: kill box / block windows per target state -> out/b3_hit@flat.notes
- b4_matrix.lua @flat: real throws vs 8 target states x 12 distances (+ p1 mirror) -> out/b4_matrix@flat.notes
- Predecessor t2..t5 (build/*.notes) still valid.

## In progress
- b5_bounce.lua (map box): wall self-ricochet table, self-catch of the rebound, ricochets into a guard's back, ceiling bounces.
  Written, NEVER RUN. Run: ./run.sh b5_bounce.lua /tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/things/maps/box 400

## Next steps
1. Run b5 and fix it; add the results to the report.
2. Room borders (ENV=flat: open sides; throw from the border), sword vs sword / spike ball / mine (ENV=hazards).
3. Real respawn invulnerability vs throw (kill the target, throw at the respawn); reflect-kill sweep; p0/p1 vy asymmetry for every aim.
4. Target-practice table: trajectories on sky + kill box (dy -9..+6, x +-6); spot-check with a floating target.
5. ENV runs: walls, ceilings, shafts, ledges, pits; natural walk-off throw (ENV=ledges).
6. tech/ demo scripts (none written yet).
