# Walls and vertical movement: verified (work in progress)

Agent: walls, instance 10. Scripts: `<scratch>/lab/walls/` (helpers in `common.lua`, demos in `tech/`).
Outputs: `/home/user/eggnogg/.game/inst/10/out/<script>.txt`.
Maps: `<scratch>/lab/walls/maps/blankarmed` (33x24 variable_cells room, floor top y = 352;
geometry is drawn at run time by writing tile ids through `map_coord_tile` 0x434b30: solid id 1,
empty id 20; `lab.reset()` restores the map, verified) and `maps/tall`.

Status: partial. Sections are filled as batches finish.

## Measured so far

### Wall jump (wj1.lua on maps/tall, climb.lua and heights1.lua on blankarmed)
- Condition: in the air (jump state, not in the 6-tick coyote window), a solid tile at feet height
  within 6 px of the feet point (wall to the right: face - x <= 6; to the left: x - face <= 6;
  distance sweep -1..9 px, both sides). Contact is not needed.
- Earliest: 5 ticks after the ground-jump press (press t1, wall jump t6) because vy must be
  >= -2.0625 before gravity. A press on t3..t5 is buffered and fires on t6. Latest: any tick while in
  range and airborne. Held direction (none/toward/away/up) does not matter; armed = unarmed.
- Launch: vx = 2.00 away from the wall exactly; vy = -2.60, -2.05, -1.68 for the 1st, 2nd, 3rd.
  A 4th press does nothing (counter shows 4 after the "exhausted" cling).
- Down held ON the press tick (only that tick matters) -> vy 0.15 "flat kick", vx 2.00; the
  player covers only ~15-17 px before landing because air drag x0.89 eats vx.
- Single-wall best feet heights (hold toward the wall, press at each apex): 0 wall jumps 23.85 px,
  1: 46.93 px (press 18 ticks after the jump), 2: 61.98 px (+18), 3: 72.28 px (+14).
  Mashing jump instead (wall jump the first possible tick): 57.0 px.
