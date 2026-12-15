## 12. Level-design tables

Floor top y = 144 (row 9) unless said; "mine floor" = the floor row the mine is in. All margins measured.

| Technique | Room must have | Possible when | Margin / window | Evidence |
|---|---|---|---|---|
| Mine high jump | a target whose top is 25-48 px above the mine floor, with no wall face the player can wall-jump off (a floating platform 1 tile thick, or a ledge whose face is under a spike ceiling) | target top <= 48 px above the floor; its near edge may start right at the mine tile's edge | apex 52 (4 px over a 48 px top); 6 jump ticks (lighting +32..+37); 6 run-length ticks in R1 | 3.3, R1 |
| Mine long jump / water 4 | mine as the last floor tile before a 4-tile (64 px) water gap | gap <= 4 tiles | lands 72-84 px past the centre; 53 of 264 standing combos | 6, R3 |
| Coyote pit jump | pit of 4 tiles (64 px), no mine, run-up >= 104 px | pit (not water) | takeoff 6-10 px past the edge, 3 ticks | 6, R4 |
| Mine-boosted coyote | pit of 5 tiles (80 px), mine as the last floor tile, mine lit by the map at a fixed time | run-up from x 540 to the edge 864, mine lit 103-104 ticks after the start | 3 combos (frame-perfect) | 6, R5 |
| Mine wall | wall of 5 tiles (80 px) directly beside the mine | 5 tiles: easy (about 100 of 343 timings per jump tick, jump ticks 7-12 before the blast); 6 tiles: 1 timing; 7: never | max feet height 100 px | 3.6, R2 |
| Mine shaft | 1-wide shaft with the mine at the bottom | 5 tiles: ~540 combos; 6 tiles: 11 combos; 7: never | - | 3.6 |
| Hanging spikes | clearance c above the floor | c = 16: no jump of any kind; c = 32: plain jumps (24) only; c = 48: plain jumps, no mine jumps (48-52 die); c = 64: everything except wall-jump chains | plain jump 8 px under c = 32; mine jump 12 px under c = 64 | 5.3 |
| Hurdle under spikes | 1-tile block under a 32 px clearance | jump takeoff 10-30 px before the block | 20 px of takeoff (about 8 ticks at run speed) | R7 |
| Floor spikes | level entry only (walk, run, slide, knock) | any landing kills; ledges above spikes are one-way kills unless the field is shorter than the landing distance (run-off 16 px ledge lands 31 px out, jump-off 62 px) | - | 5.1, 5.2 |
| Blast radius | mine | kill 24 px (30 px on spikes, by the landing); push 24-31 px -> 15-20 px; nothing at 32 | - | 3.2, 8.3 |
| Push into hazard | water or pit edge 40 px past the mine centre | dummy standing 23-30 px from the centre | 8 px band; edge at 56 px is out of reach | 8.2 |
| Mine chase | mine on the route, chaser behind | chaser 90-120 px behind (same speed) or 40-80 px (armed chaser) | 30-40 px band | 8.1 |
| Ball geyser | 1-tile hole, mine 2 tiles below, spike ball above | cycle 89 ticks; danger only in the hole column up to 22 px above the floor | - | 8b |

## 13. For the mod: room and drill designs

Each room: centre room of a 3-room map (33x12 tiles; outer rooms flat floor), rows listed top to bottom for the
rows that differ from a plain room (rows 0-1 solid ceiling, rows 2-8 empty, rows 9-11 solid floor). Start = player
0 standing unarmed facing right at the given x (tick 1 = first input tick after the countdown); the other player
parked out of play. Times are measured goal ticks: **relaxed** = a clean but unhurried run (named inputs),
**good** = typical in-window inputs, **best** = the minimum found by a sweep. Success tests use only per-player
x, y, vx, vy, grounded (contact flag 01), dead flag and things.

1. **Fifth beep** (mine high jump). Row 6: `.....................@@@@@.......` (platform x 864-944, top y 96); row 9:
   `@@@@@@@@@@@@@@@@@@@@m@@@@@@@@@@@@` (mine x 848-864). Start x 760. Goal: grounded with y <= 96.5.
   Recipe: hold right 39-44 ticks, let go (you glide onto the mine, it lights), press jump 32-36 ticks after the
   lighting (5th beep = +36), hold right from the blast. Times: relaxed **126-130** (run 39 ticks), good **117**
   (run 41-44, jump +33..+34), best **110** (run 42, jump +31). Only path: wall jumps are impossible (no wall
   face), a plain jump reaches 24 px.
2. **Wall of fire** (mine + wall jumps). Col 21 rows 4-8 solid (5-tile wall, top y 64, face x 864); row 9 as
   room 1. Start 760. Goal: grounded, y <= 64.5. Recipe: hold right throughout (you run onto the mine and stop
   against the wall), jump 34 ticks after the lighting, wall jump when vy reaches -1, -2, -2 (i.e. early, early,
   early). Times: relaxed **155-165** (slowest successes), good **138-144**, best **137**. 385 of 750 timing combos
   work. Without the mine a 5-tile wall is impossible (max 72 px).
3. **Water four** (mine long jump). Row 9: `@@@@@@@@@@@@@@@@@@@@mwwww@@@@@@@@` (water x 864-928). Start 760. Goal:
   grounded, x > 928. Recipe: hold right 41-45 ticks, let go on the mine, jump 33-37 ticks after the lighting
   holding right. Times: relaxed **147-149** (run 39 ticks, jump +31..+33), good **133-135**, best **131**
   (run 44, jump +34). A running jump cannot cross 4 tiles of water (no coyote time over water).
4. **Coyote pit**. Cols 21-24 empty rows 9-11 (pit x 864-928), no mine. Start 760. Goal: grounded, x > 928.
   Recipe: hold right, jump on tick 55-57 (6-10 px past the edge). Times: **92 / 91 / 91** (the window is only 3
   ticks, so all clears are within 1 tick). From start 700: 116 / 115 / 114 (4 ticks).
5. **Five-tile leap** (frame-perfect, map-lit mine). Cols 21-25 empty rows 9-11 (pit x 864-944), mine at col 20;
   the map lights the mine (`map.trigger_mine_at`) at tick 103 after the start. Start x 540. Goal: grounded,
   x > 944. Recipe: hold right, jump on tick 142 or 143 (L 103) / 144 (L 104). Times **184 / 183 / 183**; only 3
   combos in 17 x 29 tested. Gold-only room.
6. **Spike carpet**. hzG row 9 `@@@@@@@XXXXXX@@@@@@@@XXXXXXm@@@@@` (spikes x 864-960, mine x 960-976). Start 760,
   goal x >= 1040. Teaches that running over spikes is safe and jumping onto them is not; the mine at the end
   punishes stopping (blast 44 ticks after you cross it). Times: relaxed **167** (40-tick hesitation at the edge),
   good **147** (20-tick hesitation), best **123** (straight run).
7. **Low ceiling hurdle**. hzE: row 6 cols 7-11 `v` (clearance 32 over x 640-720), row 8 col 9 solid (hurdle
   x 672-688). Start x 820 facing left, goal grounded x <= 630. Recipe: jump while running when x is 690-710.
   Times: relaxed **111** (takeoff 690), good **108** (takeoff 692-704), best **101** (takeoff 706-710). The same
   course under a 16 px clearance is impossible (any jump dies).
8. **Mine chase drill** (dummy). hzD, mine col 20. You start at x 700, a dummy running after you G px behind.
   Success: dummy dead, you alive. Measured: the dummy dies on tick 114 for G 90-120 (unarmed chaser) or 40-80
   (armed chaser); you are 110 px past the mine at the blast. Medal axis = the widest G: G is set by the drill, so
   the three "times" are the dummy's start gaps that still work: relaxed 105 (centre of the band), good 95 or 115,
   best 90 / 120 (edges). Kill tick is always 114 here (lighting + 44); NOT measured: a dummy that changes speed.
9. **Push into the drink** (dummy). hzD, mine col 20, water row 9 cols 23-26 (x 896-960). Dummy standing at
   x 879-886 (23-30 px right of the centre). You light the mine by stepping on it from the left and back off left
   at least 24 px. Success: dummy drowned. Measured: the dummy drowns 53-58 ticks after the lighting (blast + 8..13).
   Times from the start for you at x 760 running in then reversing: not measured as a whole; the floor is
   lighting tick + 53 (dx 30) .. + 58 (dx 23).
10. **Spike-field blast** (dummy). hzG, dummy on the spike field 22-30 px left of the mine (x 938-946). You start
    at x 1030 facing left, run onto the mine (lit on tick 33) and reverse. Success: dummy dead, you alive.
    Measured: dummy dies on tick 77 (22 px, blast) or 85-89 (24-30 px, landing). You die if you wait 20 ticks
    before reversing; 0-10 ticks is safe. Times: relaxed 89 (dummy at 30 px), good 85-87, best 77 (dummy at 22 px).
11. **Thrown fuse** (dummy next to a mine, you far away). hzD, mine col 20, dummy standing 0-6 px from the mine
    centre (note: a dummy ON the mine lights it itself; place it so it stands on the mine only from the drill's
    start, or beside it). You armed at distance L, standing. Measured blast ticks (from the first input): standing
    neutral throw from 140 px: **93**; run throw (run 11 ticks) neutral from 170 px: **103**; standing neutral from
    190 px: **112**; standing up-lob from 160 px: **120**. Most other distances do not light the mine at all (the
    sword's bounce must land inside the 16 px tile, bands in section 4).

How a mod can tell success (all from the official per-player and per-thing data): goal = position box + grounded
flag (rooms 1-7); death of the dummy = its dead flag (8-11); a mine jump = vertical speed jumping by more than 1.5
px/tick upward in one tick while airborne, or the fuse thing (type 4) vanishing; spike/water/pit death = dead flag
with the feet inside the hazard tile / below y 192. Whether Yule's official API lists mine fuse things (type 4)
is NOT verified here; map scripts can light mines (`map.trigger_mine_at`, map_capabilities.md).
