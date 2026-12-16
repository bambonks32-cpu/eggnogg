# Verified glitches and collision oddities (EGGNOGG+, lab instance 12)

Status: session 2 FINISHED (2026-12-16). Session 1 (predecessor) found G1-G6; session 2 adds G7-G12, corrects G2 and G4,
and lists the negative results N1-N10. Everything is measured in the real game through the lab unless
marked **code only**.

- Scripts: `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/glitches/`
  (session 2: `b1_*.lua` ... `b12b_trade.lua`; helpers `common.lua`, `pushlib.lua`; demos in `tech/`, run `tech/run_all.sh`), outputs in
  `/home/user/eggnogg/.game/inst/12/out/<script>[@ENV].txt`. Running log: `NOTES.md` in the same folder.
- Built-in map tile dumps: `ids/ids0..4.lua` (outputs `ids0..4.txt`) and the spawn model `ids/fail.py`.
- Words: **leader** = the player with the GO arrow; **victim** = the other player; **appearance** = first tick the victim
  is alive again after a death (r = 0); **tile 2** = the tile id the game gives an `@` top surface (an `@` with nothing solid
  above it); a buried `@` is tile 1.

## 1. Summary table

| # | Glitch | Effect | Recipe / input | Natural? | Use (fight / speedrun) | Status |
|---|---|---|---|---|---|---|
| G1 | End-room death softlock | Leader dies in an end room before touching the pool: both dead forever, no leader, match never ends | leader enters end room, dies there | natural on maps with an end-room hazard (lab arena); none on built-in maps 0-3 (no hazards before the pool) | map-maker bug | confirmed (s1) |
| G2 | Border-kill quick revive **[corrected s2]** | The leader killed on the tick its body is already past a room border (any border, not only the end room): the other player becomes leader, the room changes, and the dead leader is revived **7 ticks** after death (at new leader x -160, frozen 30, invulnerable 15) instead of 120 | rooms map: P0 at x 1550 running right, P1 20 px behind running and armed, P1 presses attack on tick 10: P0 dies at 1586 on t18, back on t25. Window about 1 tick per start x (cells x1550/at10, x1553/at8, x1568/at1) | natural (any chase over a border) | fight: the killed runner loses only 7 ticks, but loses the GO | confirmed (s1 end room; s2 b10/b10b any border; demo `tech/g2_border_revive.lua`) |
| G3 | Room-edge wall lock | Feet inside a solid whose nearest free tile is across the room border: held forever | forced (placement) | forced only | none | confirmed (s1) |
| G4 | Swords deleted at the room border **[extended s2]** | A loose or flying sword crossing the active room border vanishes; also every loose sword left in the old room is deleted on the tick the leader crosses | real throws toward the exit vanish at x 1579.9-1583.5 (rooms map), toward the back border at about 1059 | natural | a throw at a runner who is about to cross is wasted; dropping swords behind you removes them | confirmed (s1 spawned swords; s2 b10b real throws; demo `tech/g4_throw_border.lua`) |
| G5 | Edge-pinned momentum | Non-leader holding into the room edge keeps vx 2.07/2.48; on becoming leader he crosses 5 ticks after the kill instead of 11-12 | hold toward the exit at the edge | natural | speedrun ~6 ticks per room | confirmed (s1) |
| G6 | Shallow wall push | body pushes put the opponent at most 6 px into a wall, never through | - | - | negative (myth "push clip") | confirmed negative (s1) |
| **G7** | **Spawn-fail kill loop** | When no tile-2 floor exists from 32-48 px behind the leader to the room end (leader's own column +-1 excluded), the respawn search fails and the victim is put in mid-air at y=80 over the last tried column. Over a pit it falls and dies, the leader keeps the GO, and it repeats every 120 ticks forever. Over a wall it is ejected sideways. | leader stands on a 3-tile floor island with pits/water/non-`@` floors to the room end | **forced only** (custom maps). No leader position on built-in maps 0-3 triggers it outside end rooms (model over every column, d = 64..96) | map-maker bug; a custom "kill loop" trap | **confirmed (b1; demo `tech/g7_spawnfail_loop.lua`)** |
| **G8** | **Spawn push-off (ledge spawn kill)** | The respawn may put the victim on a floor tile next to a drop into a pit/water. A single stab, punch, kick, slide or walk-in during its 15 invulnerable ticks pushes the body 3-14 px; from 8 px off the edge it falls and dies (invulnerability does not protect from pits and water). | leader positions itself so the spawn lands 8 px from an edge, then one push action toward the drop | **natural on built-in map 1 (karate) start room**: leader P0 at x 1800-1832 (victim appears at 1896) or P1 at 1864-1896 (victim at 1800), drop into water 4 tiles down; the model lists ~90 such spawn/leader pairs on maps 0-3 (water, spikes, mines) | fight: a kill without beating the guard; speedrun: no | **confirmed (b3, b5, b6_map1; demos `tech/g8_pushoff_arena.lua`, `tech/g8_pushoff_karate.lua`)** |
| **G9** | **Roof sink** | A player whose feet come down onto row 0 from above (y < 0) is snapped to y = 15.85 (inside the 2-tile roof) and the ejector pushes him down into the room: nobody can stand or walk on top of a room | climb above the top (armed chimney climb in a 1-tile shaft reaches y -14.9) then drift over a roof | forced in tests; no built-in room lets a player above row 0 (see 4) | kills every "walk over the roof" route skip; a clip into a closed chamber below a roof on custom maps | **confirmed (b8, b8b; demo `tech/g9_roof_sink.lua`)** |
| **G10** | **Point-blank air throw self-kill** | An air throw released with the thrower's feet 1-8 px from a wall face spawns the sword inside the wall; it leaves at vx -0.2 and kills the thrower on the release tick | jump next to a wall facing it, hold attack | natural | trap (0/0) | **confirmed (b9 D; demo `tech/g10_pointblank_throw.lua`)** |
| **G11** | **Thing-pool overflow recycles the oldest sword** | With 13 loose swords (15 of 15 usable slots), every new sword (throw, death drop, mine fuse) deletes the oldest-created loose sword instead of failing. Throws, drops and mines all still work. | 13 swords in the active room | **not reachable on built-in maps** (at most 2 sword pickups per room; armed respawns capped at 4 swords) | none in play; custom maps with >= 11 `*` in a room | **confirmed (b7; demo `tech/g11_pool_recycle.lua`)** |
| **G12** | **Trade erases the lead** | Stabs at different heights pressed within a few ticks of each other kill both players on the same tick. After a double KO nobody has the GO and both come back 132 ticks later (120 + 12 hitstop) at the neutral start spots, whoever led before | P0 mid stab, P1 high (or low) stab, both pressed on the same tick at gap 30 | natural | fight: the trailing player can wipe out the leader's progress in the room by trading on purpose; the leader should match height or back off | **confirmed (b12, b12b)**; the clash and double-KO rules themselves were already in verified_iframes 11 and verified_spawns (s07 E) |

Negative and partial results of session 2 (one line each, evidence in the sections):
- N1 corner clip, bodies: 0 of 4312 cases (5). N2 corner clip, swords: 0 of 256 (5). N3 swords through a 1-tile wall: never (5).
- N4 respawn inside a wall on built-in maps: model finds none; a forced fail spot inside a wall is ejected (2.2).
- N5 pool overflow makes a throw fail: no, the oldest sword is recycled (3). N6 in-flight sword recycled: only if it is the oldest (3).
- N7 walking over the roof (OOB): impossible, roof sink (4).
- N8 spawn kill by pit push with the spawn 24 px or more from the edge: never (2.3).
- N9 running throw point-blank into a wall: never fired; only air throws do it (5).
- N10 late guard-height change beats the CPU (decomp T2): 0 kills in 35 cases (8).

## 2. Spawn glitches (session 2)

### 2.1 How the respawn search really works (code, then measured)
`player_respawn(d)` tries three x positions and calls `find_good_spot` on each (code L22446-22530, L20159-20420):
1. target `T = L + g*d` (L = leader x, g = leader's goal direction, d = 64..96); if T is within 8 px of the room edges the
   whole offset flips to `-d/2` (the "behind rule" of verified_spawns.md);
2. tries are `L+off`, `L+off/2`, `L-off/2`;
3. `find_good_spot` starts at the try's column (clamped to columns 1..31 of the active room) and walks column by column
   **in the leader's goal direction until the room edge** (it never wraps or goes back). In each column it scans rows top-down
   or bottom-up (the coin flip that picks top or bottom surface) and accepts the first tile whose **id is 2** and whose tile
   above is not liquid (ids 14, 15, 30). The leader's column and its two neighbours are skipped.
4. If all three tries fail, the victim is left at the last try's column centre, **y = 80** (row 5), in the air.

Consequences measured in b1 (arena centre room redrawn with tile pokes):
- Only `@` top surfaces count. `!` floors (tile 3), ceilings `_` (4), spikes (5), mines (6), buried `@` (1) are never
  chosen. That is why spawns "skip hazards".
- The third try (L - off/2, 32-48 px behind the leader) is the only one that looks behind, and from there the search walks
  forward again. So floor more than 48 px behind the leader never helps, and floor 32-48 px behind does (b1 S1b: floor
  ending 80 px behind gave normal spawns at 680 / 712, both inside the third try's range; with the island alone, G7).

### 2.2 G7 Spawn-fail kill loop (b1 S1, S4)
- Map: centre room all pit except columns 14-16 (a 3-tile `@` island). Leader P0 stands on column 15 (x 776); P1 killed
  with `lab.kill`.
- Result: P1 appears at **x 728 or 744 (L - 48 / L - 32), y 80** (60 seeds: 27 / 33), falls into the pit and dies; the
  leader keeps the GO; 120 ticks later the same again. **6 deaths in 1000 ticks**, forever.
- Victim inputs: holding toward the island (right) once landed it on the island at x 792 and later took the GO (b1:
  "island15 p1 holds right": 4 deaths, then P1 leader). Holding away: 5 deaths in 1000 ticks.
- Wall instead of pit (b1 S3, fail spot inside a 3-wide wall rows 2-9): the victim is ejected to the side nearer the free
  tile (toward the leader in all 7 positions tried), lands and lives.
- Natural: `ids/fail.py` runs the same search on the tile dumps of maps 0-4 for every leader column, both goal directions,
  d = 64, 72, 80, 88, 96. On maps 0-3 failures appear only in the two end rooms of each map (the respawn is disabled there
  anyway: `player_respawn` returns 0 during a win condition) and in rooms a leader of that direction can never be in. Map 4
  (score map) predicted failures did not happen in the game (b2_map4); its players have other goal directions.
- Mod detection: victim alive with y = 80 exactly on the appearance tick and no floor below (or `find_good_spot` failure:
  appearance y differs from "surface - 16").
- Map-maker rule: every room must have an `@` top surface in every 48-px band in front of any spot a leader can stand.

### 2.3 G8 Spawn push-off (b3, b5, b6)
What happens: a body still invulnerable after a respawn is pushed by the leader's stab, punch, kick, slide or body like any
other body (verified_iframes 16.8). Pits and water ignore invulnerability (verified_iframes 2.4). So a spawn placed near a
drop can be pushed off.

**Arena test (b3, b5; leader P0 at x 1000 near the exit, behind-rule spawn at 968 or 952; pit edge at 960 / 944 / 928):**

| Spawn distance to the edge / leader gap | Leader action (one press, k = 0..16 ticks after the appearance) | Passive victim |
|---|---|---|
| 8 px / 32 px | stab, high stab, low stab | falls (P) for k >= 8, alive for k 0..6 |
| 8 px / 32 px | walk into it | falls for every k |
| 8 px / 32 px | fleche | falls for k >= 10 |
| 8 px / 32 px | slide | never |
| 8 px / 48 px | stab / walk / fleche (approach then press) | falls for every k |
| 24 px / 48 px | every action | never falls (push 3-14 px) |

- Push per action on a fresh spawn: 2.8 px (stab at k = 0, gap 32), up to 13.3 px (stab after a walk-in from 48 px), 23 px
  for a fleche when the victim hops or guards high.
- Victim answers (8 px case): hold **toward** the leader: never falls; **jump at +7**: never; **stab at +7**: kills the
  leader for late k; changing guard (hop, high or low guard, holding attack): the stab kills it by the sword after the
  invulnerability instead (S cells); holding **away**: walks into the pit by itself.
- Unarmed leader (b5): punch and kick push it in for k >= 4 (8 px case); walking in also pushes but the leader then walks
  into the pit too.

**Built-in map 1 (karate), start room (b6_map1):** the spawn lands at x 1896 (leader P0 standing at 1800-1832) or at 1800
(leader P1 at 1864-1896), on the end of the long floor at row 7 with water 4 tiles below. With an unarmed leader that walks
up to 12-24 px and punches or kicks once (k = 0..12), the passive victim **drowns in every seed where it appeared at that
spot** (cells `D`); the leader survives when it stops after the push. A victim holding toward the leader also often walks
off by itself (`Dx`). Spawns at other spots (1864/1880 for P0 at 1792-1816) do not drown.

**Built-in map 2 (b4_map2, b6_map2):** the predicted pillar spawn (x 2472, one-tile pillar next to the water shaft) was not
pushed off; all deaths there were ordinary stab kills after the invulnerability.

`ids/fail.py main2` lists every (map, room, leader x, spawn column) on maps 0-3 where the spawn floor has a drop into water
or onto spikes, or a mine, on the side away from the leader: about 90 pairs (map 0 rooms 1, 2, 3, 7, 8, 9; map 1 rooms 2, 3, 4;
map 2 rooms 1, 3, 4, 5, 7; map 3 rooms 1, 2, 4, 6, 8, 9). Only map 1 room 3 and map 2 room 4 were checked in the game.

- Worth: a guaranteed kill on a passive or slow victim without beating its guard, on several built-in rooms. Counterplay:
  hold toward the leader from the appearance tick, or jump on landing.
- Mod detection: victim death by water/pit (y beyond the map or liquid tile) within 60 ticks of an appearance, after the
  leader's attack or body touched it while `0x7C > 0`.

## 3. Thing-pool overflow (G11, b7, b7h)
- Pool: 16 slots, slot 0 unused, players 1-2 (and a map spike ball takes one). With 13 loose swords all 15 usable slots are
  taken.
- One more sword (spawned, thrown, dropped by a death) **deletes the oldest-created loose sword** (`sword_new` frees the
  next sword slot after `_latest`; b7 S1: the 14th sword took slot 3, the 15th slot 4). The throw itself never fails
  (b7@flat S2 with 13 loose: the throw left normally and killed P1; slot 3 sword vanished).
- A sword in flight is only recycled if it is the oldest-created sword (FIFO). In b7 S5 the thrown sword (newest) kept flying
  when one more sword was spawned. Two throws in flight with 11 loose swords: both fly (S6).
- Mines (b7h, ENV=hazards): with the pool full (12 or 13 swords + spike ball + players) the mine still lights (fuse seen on
  tick 20 like with an empty pool) and one sword vanished each time: the fuse also recycles a sword.
- Natural: built-in maps have 0-2 sword pickups per room (map 1: 1-2, map 2: 2 in two rooms, maps 0/3: none, from the tile
  dumps), and armed respawns stop at 4 swords in play (verified_spawns 5), so the pool never fills. Forced only.

## 4. Out of bounds over the roof (G9, b8, b8b)
- Placed at y = -5, -30 or -100 over the solid roof (rows 0-1) of the arena: the player falls, its feet reach y = 0 on
  tick 20, and on tick 21 it is snapped to **y = 15.85** (the top of row 1, inside the roof). From there the embedding
  ejector moves it down (y 24, 28, 31, ...) into the room. 120 ticks later it stands on the room floor. Same with a 3-tile
  roof (rows 0-2). Placed exactly at y = -0.15 and holding right: sinks the same way.
- Placed at y = -400: still falling at y = -57 after 120 ticks; nothing kills a player above the map (only y > 192 kills).
- Reaching y < 0 in play: the armed endless chimney climb (verified_walls 2.5) in a 1-tile shaft open at the top reaches
  **y = -14.9** (t466 from the floor of a 9-tile shaft); the player then drops back (on the roof: sinks into the room).
- Built-in maps: rooms with an open row 0 are map 0 rooms 0, 1, 3, 7, 9, 10 and map 1 rooms 0, 1, 5, 6. Their highest
  surfaces are rows 3-4 (y 48-64), and none has a 1-tile shaft or a mine below the opening; with 72 px the best single-wall
  climb, no route above y = 0 was found (not tried in the game). Even if reached, the roof sink returns the player to the room.

## 5. Clips and tunnelling (b9)
- **N1 Corner clip, bodies:** two tiles touching only at a corner (A at (col15,row8), B at (col16,row7)); the player placed
  0.5-6.5 px from the corner with vx -1..-5 and vy -1..-6 (1764 cases), the mirror (1764) and a falling version (784):
  **0 passes**. Standing under B and jumping (15 start x, 3 holds): none.
- **N2 Corner clip, swords:** swords from 1-15 px below-right of the same corner at 4 velocities up to (-6,-3) and
  (-3,-6): 0 of 256 pass.
- **N3 Swords vs a 1-tile wall:** speeds 2-7.5 px/tick at three heights: never crossed (they bounce back).
- **G10 Point-blank air throw:** feet 1, 4 or 8 px from the face: the sword appears inside the wall at vx -0.20 and the
  thrower dies on the release tick (t18). From 12 px on the throw leaves normally (vx -3.97).

## 6. Session 1 details kept

### Embedding / ejection (g1_embed)
- The resolver moves the feet toward the nearest free tile edge by half the distance per tick. Vertical integration is skipped
  while embedded. Floor: 1-5 ticks to get out, usually straight up. Ceiling: ejected downward in 0-5 ticks. 1x1 block: out on
  the nearer side. Placed at the block's midpoint (x 610 vs 612), the result flips side.

### Border (g5_border)
- Pinned numbers in table G5. Wrong room: permanent lock (G3). A loose sword crossing the border vanishes (G4).

### End room (g6_endroom, g8_endkill, g8b)
- G1 and G2 as in the table. Writing HP=0 alone does not kill (a real hit sets a pending flag).

## 7. Leader and room exploits (b10, b10b; MAP = `lab/spawns/maps/rooms`, 5 flat rooms, room 2 spans x 1056-1584)
- **G2 generalised [corrected s2]:** table "S1" (P0 leader running right from x 1550-1574, P1 armed 20 px behind presses attack
  on tick 1-14). Three outcomes: `d2` P0 dies inside room 2 (normal: P1 becomes leader, P0 back after 120); `d3` P0 dies on or
  after the crossing tick (active room is already 3; P1 leader, P0 back after 126, normal); **`Q`** (x1550/at10, x1553/at8,
  x1568/at1) P0 dies at the edge on the crossing tick: its dropped sword appears at x 1595.8 (room 3 range) and is then deleted,
  P1 becomes leader, and P0 is revived **7 ticks** after death at P1 x - 160 (1400, 128) frozen 30 and invulnerable 15. Session 1
  saw this only at the end-room border and thought it was an end-room effect; it is the general "room change re-places the
  opponent" rule firing on the death tick. Window: 1 tick per start x.
  - Recipe (training room): chase a runner to a border and time the stab so it lands as its centre crosses. Worth: little
    (the victim loses the GO but not the 113 ticks). Counterplay: none needed. Detection: a player's death tick followed by
    alive again within 10 ticks, `room` change on the same tick.
- **G4 with real throws:** the leader's running throws toward the exit vanish at x 1579.9-1583.5; backward throws at about 1059.
  Loose swords left in the old room are deleted the tick the leader crosses (t106/t90/t68/t55 in four runs).
- Suicide with no leader (S3): P0 walking into a pit before anyone has the GO gives the GO to P1; P0 back after 120 at 1112.
- Partly: running into the frozen armed fresh spawn (room-change re-placement) killed the runner once (1550 keeps running).
- Not done: overtaking one's own throw across the border (the throw-then-slide input never slid in the lab).

## 8. Built-in CPU opponent (b11, b11b; ENV=flat, CPU flag 0x55A184 = 1 as in verified_mapruns)
Agrees with decomp_flow_ai 7 ("defensive stance dummy"): in the game it never walked or attacked (300 idle ticks, and in every test below);
it only raised or lowered its guard (0xA8 went to -1 / +1 against high / low fleches) and its cmd bits accumulated (0x30 seen).

| Attack on the CPU (P0 armed) | Result |
|---|---|
| standing stab, any height, held 0-30 ticks before the press, gaps 20-44 (84 cases) | never kills (guard matched) |
| late height change (high->low, low->high, mid->high, mid->low, high->mid, change 0-10 ticks before) | never (N10, decomp T2 refuted in these cases) |
| running throws neutral / up / down at 80-320 px (aim on last wind-up ticks) | never in this test (verified_mapruns: down-aimed k22-24 does kill) |
| jump attack, mid, attack released 20 ticks after the jump from 40 / 56 px | kills (t34) |
| jump attack up from 40, attack at 14 | P0 dies (t35) |
| cross-up: jump over from 24 / 40 px, turn and attack on landing at 20-26 | kills (t33-34), sometimes P0 dies |
| stab its back from 20 px (it does not turn in time) | kills (t6); 28 / 36 px: no |
| walk or stab into it 8 px from a pit edge | pushed in (t76-79) |
| unarmed low kicks / high punches repeated | disarm it (sword false), no kill |
Worth: the CPU is a guard-matching dummy; training rooms can use it as "beat a perfect height guard" (jump attacks,
cross-ups, back stabs, pushes, disarms). Detection: CPU flag set and its 0xA8 nonzero.

## 9. Same-tick cases (b12, b12b; ENV=flat, both armed facing, P0 presses on t10, P1 on t10+off)
| Heights | gap 30 | gap 38 | gap 46 |
|---|---|---|---|
| same height (mid/mid, up/up, down/down) | nobody dies, off -3..+3 | same | same |
| different heights (mid/up, mid/down, up/down; all identical) | both die off -1..+1; the earlier presser wins: at -3/-2 (P1 pressed first) P0 dies, at +2/+3 P1 dies | both die -2..+2 | both die -3..+3 |
- Double KO with P0 leading, P1 leading or nobody: identical: no leader, both back on t144 (132 ticks after) at 760 / 824 (G12).
- Throw vs throw from standing: never fired (standing throws do not exist, verified_mapruns); not retested running.
- Timers in hitstop, leader-after-death ordering: not tested.

## 10. Coverage (what session 2 tested, with counts)
| Area | Cases | Result |
|---|---|---|
| Respawn search failures | arena redraws 13 layouts x 400-1000 ticks, 60 seeds; model on maps 0-4 all columns x 2 dirs x 5 d | G7; none natural |
| Spawn push-off | arena ~2000 trials (b3/b5), map 1 ~700, map 2 ~400 | G8 natural on map 1 |
| Thing pool | 0-13 loose swords x spawn/throw/drop/mine/pickup | G11 forced only |
| Out of bounds top | 6 placements, chimney climb, 1 open-top survey | G9, N7 |
| Clips | 4312 body + 256 sword corner cases, 1-tile wall speeds 2-7.5, point-blank throws 8 gaps x 2 | G10, N1-N3, N9 |
| Same tick | 6 height pairs x 3 gaps x 7 offsets; 3 leader states | G12 |
| Leader / room | 25 start x x 14 attack ticks; 13 throw runs; suicide | G2 corrected, G4 extended |
| CPU | ~200 cases (b11, b11b) | section 8 |
Not covered: spawns into mines/spikes on maps 0/2/3 (only listed by the model), G5 in other states (jump, slide, stun),
timers during hitstop, overtaking one's own throw, mine explosion (not just fuse) with a full pool.

## 11. Training-room challenge ideas (from these results)
1. **Ledge spawn kill (G8):** karate start room; get the GO, stand at x 1800-1832, kill the victim's respawn with one punch
   into the water during its 15 invulnerable ticks. Defender version: survive the spawn by holding toward the leader.
2. **Trade or be traded (G12):** leader must keep the GO for 600 ticks against a dummy that trades (mismatched-height stab within
   2 ticks). Teaches height matching; mod checks "double KO" events.
3. **Beat the perfect guard (CPU, section 8):** kill the built-in CPU five ways: jump attack, cross-up, back stab, pit push,
   disarm-then-kill; each standing stab is guaranteed to be parried.
(Also possible: G7 kill-loop trap map, G10 "don't throw into the wall" penalty.)

## 12. Open questions
- Which built-in rooms besides map 1 room 3 have a natural G8 spot reachable in play (~90 model pairs unchecked).
- Does the G2 7-tick revive also happen when the runner is killed by a throw or a pit on the crossing tick?
- Overtaking one's own throw across the border (does the leader keep the sword in the new room?).
- Mine explosion with a full pool (does the explosion recycle more swords?).
- Hitstop: do respawn / invulnerability / freeze timers run during the 6/12-tick kill hitstop?
- Why the lab CPU never walks: decomp says ai_input only turns when the threat is behind; confirm it never walks in a real menu match.

## 13. Lab notes and demos
- `lab.include` finds files next to the script only, so `tech/` has its own copies `common2.lua`, `pushlib.lua`
  (the old `tech/common.lua` is kept for `endroom_softlock.lua`).
- Runtime tile pokes copy only the id; glyph hazards (spikes, mines) need map packages or ENV maps.
- Demos (all WORKS on 2026-12-16, `tech/run_all.sh`, about 1 minute): `endroom_softlock` (G1), `g2_border_revive`,
  `g4_throw_border`, `g7_spawnfail_loop`, `g8_pushoff_arena`, `g8_pushoff_karate` (natural, map 1), `g9_roof_sink`,
  `g10_pointblank_throw`, `g11_pool_recycle` (ENV=flat).
