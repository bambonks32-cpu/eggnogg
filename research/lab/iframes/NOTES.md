# iframes agent running notes

Report: research/verified_iframes.md. Session 1 = flat basics. Session 2 (instance 7): batches 1-4 done, report rewritten.

Lab quirks:
- lab.place(x without y) searches floor from y=0 (solid) -> use C.put (c2.lua: scans up from y 143 for the surface).
- 3-room arena: outer rooms are end rooms. Use 5-room maps (map_ifr, maps/geo_*).
- lab.kill gives no hitstop. lab.spawn_sword sets 0x89=15 (harmless); poke 0x89=0 for lethal.
- run.sh does not suffix MAP outputs: use run_geo.sh <script> <geo> [lua header] [timeout] (copies the script with
  GEO='<geo>' prepended, runs on maps/geo_<geo>, copies output to out/<script>@<geo>.txt).
- duck victims: press down+jump >= tick 10 after placement (stance duck lockout otherwise gives a jump).
- A stab into an invulnerable body PUSHES it (bodies collide): first-vulnerable-tick kills need the tip to arrive late.

Session 2 files (all in lab/iframes/):
- c2.lua helpers; maps/build.py -> maps/geo_{flat,up1,up2,stairs,wall,t1,t2,t3}; cmp.py, summ.py (e02 analysis),
  boxrun.py (e04 analysis).
- e02_geo (19 attacks x 7 victims x gaps x configs x slots, 7 geometries) -> out/e02_geo@<geo>.txt
- e03_frames (frame advantage) ; e04_boxscan (hurtbox per tick, 21 animations) ; e05_order (bind slot/side, unlike
  trades, facing away) ; e06_stun@flat/@wall (follow-ups, wake-up matrix) ; e06d_throws (thrown swords, fixed ducks) ;
  e07_bind + e07b_bindx (bind asymmetry rule) ; e08_loops@wall (corner loops, air kick chain, block punish, jump
  counter) ; e09_medals@wall (medal ticks).
- tech/d01..d10 demos + run_all.sh: all 10 WORKS on the final run (2026-12-16).

Key results: see report sections 12-20. Corrections: bind asymmetry rule (not simply "left player"), session-1 item 18
(early stabs push an invulnerable body away), duck vs thrown swords (only short range).

Next steps if resumed: (1) run tech/run_all.sh, (2) open questions in report section 22: tunnel jump height in t1,
wall cling hurtbox over a longer hang, why block-punish fails at gaps 30/40, bind rule in other rooms.

Final: report assembled (725 lines, sections 1-22) from out/report_head.md, report_summary.md, old sections 2-9 + 11 with [corrected s2] notes, out/report_s2a.md (12-16), out/report_s2b.md (17-22). Bind rule refined from e07b: p1 left always wins; p0 left wins at x<=1320, nobody at 1328-1336, p1 (right) from 1344.
