# maps agent notes (instance 6) — stopped by session shutdown

Report: ../../research/map_capabilities.md (draft 2, sections 1-5 and 8 largely measured; 6, 7, 9 partial).

## Files
- gen_trainer_test.py <out> [variant]: builds the package (data.json, data.map, tiles.png, entities.json, map.lua from trainer_map.lua).
  Variants: main, nostart, nomarkers, denyonly, colors, nolua (variant != main gets id trainer_test_<variant>). Outputs in trainer_test/ and variants/.
- trainer_map.lua: the map script (targets, spring, glass reflector, door entity, exit locks, pulse timer, P2-position command channel: P2 at y<48 in chamber B, cmd = floor((x-528)/16); cmds 1..20 listed in the file). cmd 10 fixed after m06 (tostring fault), not re-run.
- gen_bad.py trainer_test multi: container folder with ~48 one-error packages; log extract in m07_maplog.txt.
- scripts/common.lua: C.state(blob) decodes map.state from full_state_blob; C.cmd(lab, n).
- scripts/m01_probe (API dump), m02_features (target/spring/door/exit), m03_leader_rooms (input bits, leader, exit locks, vertical pit, camera per chamber),
  m04_camera, m05_spawns (respawn histograms; slow: ~0.3 s per seed), m06_mapapi (all map API calls, bridges, fault), m07_registry (selectors, find_tile, runtime install via io), m08_look (NOT RUN: appearance colours, room_tiles, cost, goals).
- run_m05.sh: runs m05 on trainer_test, nomarkers, denyonly, nostart, copies outputs to out_m05_<name>.txt (was running in background at shutdown).

## Established
See report section 1 table. Key: map.lua runs under simulate_ticks; apply_full_state_blob restores script state; no official mod<->map call;
mod->map via apply_snapshot/set_input on players; tile sprite changes invisible to mod; door = entity solid region; exit lock blocks vertical pit but not the GO player's horizontal walk;
non-leader cannot leave a room sideways; leader cannot walk back; respawn = nearest allowed marker, 120 ticks; opponent_spawn never works; CMD_UP=0x10 (lab README names swapped).

## Next steps
1. Read out_m05_*.txt (or rerun run_m05.sh, ~15+ min) and fill report section 6.
2. Run m08 with MAP=variants/colors, then variants/nolua (cost comparison), fill 2.7 appearance + cost + room_tiles + goals.
3. Re-run m06 for cmd 10/11 (health). Investigate horizontal exit lock (try focus "go"/one_way, lock both directions, non-leader with leader elsewhere).
4. Proper 17/18-node limit test (connected chain of tiny rooms).
5. Finish report sections 7 (walk-through), 8, 9.
