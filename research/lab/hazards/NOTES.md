# hazards agent notes (instance 9)
- h01: tile table: solid kinds = tile ids 1..6 (0x0f solid flag), liquids 0x0e W, 0x0f w, 0x1e goal. Chandelier 08, spinny 0b, tentacle 13, waterfall 10: neither solid nor liquid -> decorative.
- lab.place(x) without y drops from y=0: under hanging spikes it puts you ON TOP of them. use from_y.
- h02: fuse: trigger tick T (feet x enters mine tile while grounded), fuse thing spawns T, blast on T+44. pip when fuse%8==0 (T+4,12,20,28,36) and blast T+44.
- h03: blast centre = (tile cx, tile cy+1) ; kill d<24 ; push d<=32 ; push speed 3072/(d^2+512). standing: kill |dx|<=22, push 22.5..30.5 (vx~2-2.6, vy -0.45..-0.86). invuln 15 => no kill, push only (5.2 at centre).
- mine jump: apex up to 51 px vs 23.85 plain (dx +-6..9, jump 9-12 ticks before blast). Landing back on the mine re-triggers it (re-armed) -> later death. hazards env right side has spikes -> use hzA.
- built-in maps dumped: builtin_maps_ascii.txt

## State at shutdown
Report written (partial) to research/verified_hazards.md.
Scripts -> results: h01 tile table+first look; h02 fuse timeline+standing blast; h03 blast field, mine jump grid;
h04 mine triggers; h05 close looks (crawl, sword sink artifact); h06 spikes; h07 water/pit/decor (MAP=maps/hzB);
h08 spike ball; h09 head height, credit, respawn vs spikes/ball/water; h10/h11 room cycle (h11 final works);
h12 hzA platform/wall shielding, blast-launched swords; h13 hzA mine-jump recipes + wall climb;
dump/mapdumpN.lua + builtin_maps_ascii.txt. Maps: maps/mk.py builds hzA hzB hzC.
Next steps: run h14_throwmine.lua (MAP=maps/hzA) for the throw->mine table; write hzC tests (spike tunnel, balls on
ledges/over spikes); push-opponent-into-hazard tests; read spawner args in built-in maps (mod.game.room_tile coords
seem 1-based); demo scripts in tech/ (none written yet); real respawn vs blast mystery (h10 C2).

## Session 2 (continuing agent, instance 9)
- New maps (maps/mk2.py): hzD flat floor, mines cols 20/22/24 (cx 856/888/920; erase with C.set(c,9,C.SOLID));
  hzE hanging spikes at 1/2/3/4-tile clearance (cols 1-5 r7, 7-11 r6, 21-25 r5, 27-31 r4); hzG floor spikes cols 7-12, 21-26;
  hzF = copy of built-in map 2 room 2 (balls fall through 1-wide holes onto mines: ball/mine "geyser").
- common.lua: C.set/C.box (runtime set_tile 0x434B00, centre-room coords), C.sn (real state name), C.park.
- h20: runtime set_tile water id 0x0f/0x0e KILLS like glyph water; pits by empty tiles work; reset restores tiles;
  setting a mine tile to 1 erases the mine. C.trigger -> fuse 45, blast on run tick 45.
- h22/h23: full 2D tables (dx 0..34 x k 0..40 x policy). Max apex 52 (dx 0..8 on the mine, k 11, no dir).
  Farthest landing +91 from centre (dx 24-28, k 2-4, hold right). Runner through push band: +2.2 vx but becomes
  airborne (jump state) -> at most 1 tick gained (193 -> 192). Blast slide (hold down): vx 4.1-4.9 kept in slide,
  but no faster than running over 1000 px. Mine-boosted running jumps: always slower than running (203-222 vs 193).
  Postures: stand = duck, armed = unarmed (identical numbers): kill dx<=22, band 24-30 pushed 15-20 px.
- h24 (running): mine + wall jumps on walls 4-7 tiles, shafts.
- h24 done: mine+3 wall jumps -> 100 px; 5-tile wall ~100 combos/k, 6-tile 1 combo, 7 never; control max 72.
- h25 done: water 3 run / 4 mine; pit 4 coyote / 5 mine+coyote (3 combos); no coyote over water; two mines no gain;
  head bounce vy -1.85.
- h26 T1 done (stand/jump throws light the mine only in bands; run variant scripted wrong). T2/T3 cut off.
- REPORT REWRITTEN with all of the above (session-1 copy in verified_hazards_session1.md).
- NEXT: h27 spikes (hzG), h28 hanging (hzE), h26b throws (fixed run, dummy, launcher), then gaps-dummy cheap, then
  level-design + For the mod sections with measured room times.
- h27 done (floor spike arrival table in report 5.1); run-off/slide-off ledge cells invalid -> redo in h28b
- h28/h28b done: hanging-spike table in report 5.3. Found lab artifact (park + run left past x812 = death). Next: h27b ledge runoff fix, then h26b throws
- h27b done (ledge run/slide/jump off onto spikes: all die; landing distances in 5.2)
- h26b done: run-throw bands + dummy table (report 4, 4.1). T3 launcher hangs the game (spawn_sword+dummy?) -> dropped. Next: h30 rooms (hzD R1-R5)
- h30/h31 rooms (start x760 standing unarmed, hzD): R1 platform 48px via mine: best 110 (w42 run ticks, J31), good ~117 (w41-44 J34-36), relaxed ~126-130 (w39); window w39-44 x J32-36.
  R2 5-tile wall (hold toward, mine at wall foot): best 137 (J34 th -1,-2,-2); per-J successes J32 38/125 .. J33-34 75/125; worst ok 165. 
  R3 water 4: best 131 (w44 J34), good 133-135, relaxed 147-149 (w39). R4 pit 4 coyote from 760: j55-57 -> 91-92 (3-tick window); from 700: 114-116.
  R5 pit 5, start 540, map lights mine at tick 103/104: jump 142-144 -> 183-184 (3 combos only).
- h32/h33/h34/h35 done -> report 8.1-8.3. R6 carpet run 123 (stop 20 at edge: 147; 40: 167). R7 hurdle col 9 under 32px ceiling from x820 going left: takeoff x 690-710 -> goal x<=630 at 101-111; under 16px: impossible.
- NEXT: hzF ball machine (cheap), then write Level-design tables + For the mod sections.
- h36 done: ball geyser cycle 89 ticks, column only, 22 px up (report 8b). NEXT: write Level-design + For the mod, demos
- Level-design (12) and For the mod (13, 11 rooms) written. NEXT: demos tech/ + run_all.sh, final coverage/open
- DONE: demos t01-t11 all WORKS; report finalized (coverage, open).
