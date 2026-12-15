# Walls and vertical movement: verified (PARTIAL, session stopped early)

Agent: walls, instance 10. Scripts: `<scratch>/lab/walls/` (helpers in `common.lua`; `tech/` is still empty).
Outputs: `/home/user/eggnogg/.game/inst/10/out/<script>.txt`.
Maps: `<scratch>/lab/walls/maps/blankarmed` (33x24 variable_cells room, floor top y = 352). Walls
and other shapes are drawn while the script runs, by writing tile ids at the pointer returned by
`map_coord_tile` 0x434b30 (solid id 1, empty id 20, outer border 2, ceiling 4). `lab.reset()` puts
the original map back (checked). `maps/tall` has fixed 14-tile walls and 1/2/3-wide shafts.
`<scratch>/lab/walls/maps/mk.py` generates both maps.

## 1. Summary table

| Technique | Effect | Input | Window | Diff | Use (fight/speed) | Status |
|---|---|---|---|---|---|---|
| Wall jump | vx 2.00 away from the wall, vy -2.60 / -2.05 / -1.68 | jump in the air with a wall tile within 6 px of the feet | from 5 ticks after the ground jump until landing; a buffered press from t3 fires at t6 | 1 | 3/4 | confirmed |
| Wall jump with no contact | same launch, never touching the wall | as above, 1-6 px from the face | 6 px range on both sides | 2 | 2/3 | confirmed (on a flat wall face; the ledge-corner version is not tested yet) |
| Flat wall kick | vy 0.15, vx 2.00, only ~15 px of travel | hold down on the jump press tick | the down must be held on the press tick itself; down from the next tick on gives a normal wall jump | 2 | 1/1 | confirmed |
| Wall cling (hang) | hangs with no time limit at 0 px/tick | hold toward the wall while falling into it | starts on the first falling tick with contact | 1 | 3/2 | confirmed (wall-jump count 0) |
| Wall slide after wall jumps | 0.43 px/tick after 1 wall jump | cling again after a wall jump | - | 1 | 2/1 | confirmed for 1 wall jump; 2 and 3 are code only |
| Apex wall-jump climb | 72.3 px of feet height with 3 wall jumps on one wall | press at each apex (18, 18, 14 ticks) while holding toward the wall | not swept | 3 | 2/4 | confirmed (one wall) |
| Sword hitting a wall stops a run | 3-tick freeze of that player, vx x -0.25 | armed run with the thrust flag into a wall | - | - | - | code only (explains the 3-tick `frz` that was seen) |

## 2. Techniques

### Wall jump
- **Conditions (measured, wj1.lua on maps/tall).** In the jump state, outside the 6-tick coyote
  window, there must be a solid tile at feet height within 6 px of the feet point. A wall to the
  right counts when face - x <= 6; a wall to the left counts when x - face <= 6. The distance
  sweep ran from -1 to 9 px on both sides. Contact is not needed, and neither the held direction
  (none, toward, away, up) nor having a sword changes anything.
- **Timing.** Ground jump pressed on t1: the earliest wall jump is on t6, because vy before
  gravity must be >= -2.0625. A press on t3, t4 or t5 stays in the 10-tick buffer and fires on t6
  (a press on t2 is not a new press, since jump was still held from t1). The latest wall jump is on
  any tick while in range and airborne. Holding toward keeps the player clinging, so a press works
  for as long as they hang.
- **Numbers.** vx = 2.00 away from the wall exactly. vy after the tick = -2.60, -2.05, -1.68 for the
  1st, 2nd and 3rd wall jump. After the 3rd, a cling shows the counter at 4 ("exhausted" slide,
  sprite 61) and no more wall jumps are possible.
- **Flat kick (climb.lua A).** Down held on the press tick gives vy 0.15 and vx 2.00. Down held
  3 ticks before still works, provided it is still held on the press tick. Landing comes 12-18
  ticks later, only 15-17 px from the wall, because air drag (x0.89 per tick) quickly eats vx.
- **How a mod can tell it was done:** vx jumps to exactly +-2.0 and vy to about -2.6 while
  airborne; the wall-jump count goes up by one.
- **Evidence:** wj1.txt (tables B and C), climb.txt A. **Caveat:** in wj1, the cells for "side L,
  armed, away" are invalid. Player 1 was parked at x = 1040, and the armed player 0 stabbed and
  killed them, which froze the game for 6 ticks (`_freeze += 6` on a death). Player 1 is now parked
  unarmed at x = 560.

### Climb heights (feet height above the floor; heights1.lua, climb.lua B)
| wall jumps | single wall, best timing | presses (ticks after the previous jump) | mashing jump |
|---|---|---|---|
| 0 | 23.85 | - | - |
| 1 | 46.93 | 18 | - |
| 2 | 61.98 | 18, 18 | - |
| 3 | 72.28 | 18, 18, 14 | 57.0 |

Rule: wall jump at the apex of each arc, holding toward the wall. The search covered k1 6..50 for
one wall jump, a full grid for two, and a step-2 grid then a local refine for three.
Shafts (heights2.lua, measured; hold toward the wall you are about to hit, start against the left
wall; grids searched in steps of 2 and 3, then refined locally):
| shaft width | 1 wall jump | 2 | 3 | presses |
|---|---|---|---|---|
| 1 tile | 44.28 | 59.33 | 69.63 | 18, 16, 14 |
| 2 tiles | 44.28 | 59.33 | 69.63 | 18, 16, 14 |
| 3 tiles | 44.28 | 55.03 | 62.78 | 18, 15/16, 13 |
| 4 tiles | 44.28 | 44.28 (crossing 64 px takes too long: a 2nd wall jump only happens while falling) | 44.28 | - |
Switching walls in a shaft is never higher than staying on one wall (72.28 px). Shafts 1 and 2
tiles wide are equal; at 4 tiles wide, alternating walls gains nothing.
Older mashed-jump runs: Partial evidence from
the mashed-jump runs: in a 1-wide shaft, 48.3 px holding toward one wall and 39.8 px holding toward
the next wall; 2-wide 57 px; 3-wide 63.5 px (second cycle). In a 1-wide shaft the middle 4 px are
out of range of both walls.

### Wall cling and slide (probe1)
- Start: hold toward the wall while falling (vy >= 0) and in contact. The hang settles at 0 px/tick
  and lasted 120+ ticks (sprite 40; facing turns away from the wall).
- After 1 wall jump, re-clinging slides down at 0.429 px/tick.
- Everything else is not tested yet (script `cling.lua` is written but has not run): pressing away
  or down, leaving the wall, attacking from the cling, run-up arrival, both wall sides, armed play.

### The 3-tick `frz`
Code: `try_wall_sword_collide` (E:22144). It applies when the player is armed and the thrust flag
(0x80 & 2) is set: if the sword-tip tile is solid and the player moves toward their facing, the
player's freeze counter 0x0D becomes at least 3, vx = -0.25 x |v|, the recoil field 0x99 is set to
-15, and an opponent's blade press is halved. Not measured yet.

## 3. Constants (measured)
Wall-jump range 6 px; vy gate -2.0625 (earliest wall jump 5 ticks after the ground jump); launch
vx 2.00, vy -2.60 / -2.05 / -1.68; hang 0 px/tick; slide 0.429 px/tick after 1 wall jump; plain
jump apex 23.85 px at tick 17.

## 4. Myths and negatives
- The held direction does not change the wall jump: it is always 2.0 away from the wall.
- The flat (down) kick is not a dash: it covers about 15 px.
- Holding down from tick 1 blocks the ground jump itself.

## 5. Challenge ideas (draft)
- "Apex climb": a 4-tile wall (64 px) that can only be topped with 3 wall jumps timed at the apexes
  (best height 72 px, so the margin is small).
- "Three-kick tower": reach a coin 70 px up a single wall.
- "Ghost kick": wall jump off a wall without ever touching it (stay more than 0 and at most 6 px
  away).

## 6. Not tested yet / open
Everything else in the assignment: cling exits and attacks (`cling.lua` written), counter resets
and attack-reset climbing (`resets.lua` written), ledges, coyote, holes and stairs (`ledges.lua`
written), ceilings and head bumps, falls (terminal speed, held direction, landing), the ledge-corner
wall jump, walls of every height (on top or not), reachability grids, player 1 and the other player
as a wall, and the shaft height results (heights2).
Lab notes: runtime tile drawing works and is cheap. Brute-force searches cost about 35 ms per trial
(one config took 6 minutes), so keep the grids coarse.
