# Walls and vertical movement: verified in the game

Agent: walls, instance 10 (pass 2). Scripts: `<scratch>/lab/walls/` (helpers in `common.lua`); demos in `<scratch>/lab/walls/tech/`.
Outputs: `/home/user/eggnogg/.game/inst/10/out/<script>.txt`. `<scratch>` = `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad`.
Maps: `<scratch>/lab/walls/maps/blankarmed` (33x24 room, floor top y = 352, swords mode; `sword=false` for unarmed runs) and
`maps/haz` (walls next to real spike and mine glyphs). Walls, shafts, platforms and ceilings are drawn while the script runs
by writing tile ids through `map_coord_tile` 0x434b30 (solid 1, empty 20); `lab.reset()` restores the map.
Units: px and ticks (60/s); "half tile" = 8 px. Heights are feet heights above the floor (or above the start point) unless
stated. Player 0 performs unless stated; the opponent is parked inside the ceiling with freeze 250 when absent.

Builds on (not remeasured): `verified_movement.md` (run 2.519 / 2.100 px/t, jump vy -2.60, apex 23.85 at t19, landing t37,
coyote 6 ticks, 10-tick buffers, air drag x0.89, 3-tile climb in 41 t, 4-tile in 64 t, 5 tiles impossible on one wall).

## 1. Summary table

| Technique | Effect | Input | Window | Diff | Use (fight/speed) | Status |
|---|---|---|---|---|---|---|
| Wall jump | vx 2.00 away; vy -2.60 / -2.05 / -1.68 (1st/2nd/3rd) | jump in the air with a wall face within 6 px of the feet, at feet height | from ground-jump t6 (presses t3-t5 are buffered) until landing; 4th does nothing | 1 | 3/4 | confirmed |
| Contactless wall jump | same, 1-6 px from the face | as above | 6 px | 2 | 2/3 | confirmed |
| Ledge-face wall jump ("ledge kick") | off a ledge's own side face: vx +2.0 forward, vy -2.6 | jump at leave tick +6 or later while the feet are within 6 px of the edge and below its top | leave +6 onward (earlier = coyote jump) | 3 | 2/3 | confirmed |
| Flat wall kick | vx 2.00, vy 0.15 | down held on the jump press tick | press tick only | 2 | 1/2 | confirmed |
| Wall hang | vy 0 forever at count 0 | hold toward while falling against a wall | the first falling contact tick | 1 | 3/2 | confirmed |
| Sticky hang | once settled, none/away/up keep hanging; only down drops | - | settles in about 6 ticks | 1 | 2/1 | confirmed |
| Hang catch from any fall | grabs at any fall speed, slides at most 3.1 px | hold toward next to a wall | any | 1 | 2/3 | confirmed |
| Wall slide | 0.428 / 0.749 / 1.497 px/t at count 1 / 2 / 3+; down: 1.33 / 1.39 / 1.50 | cling after wall jumps | - | 1 | 2/1 | confirmed |
| Cling attack | unarmed kick vx 2.25 (lands 33 px out); armed throw state vx 3.0, tap = stab (31 px out), hold >= 16 = throw | attack while hanging | - | 2 | 3/2 | confirmed |
| Air attack resets the count | wall-jump count -> 0 on the attack press | attack in the air | any | 1 | 1/3 | confirmed |
| **Endless chimney climb** (armed, 1-tile shaft) | climbs forever: 8 tiles (128 px) from the floor in 437 ticks | face the left wall (never hang), wj off it, next tick attack, buffered jump at the right wall, wj at the left wall when touching | attack 1-2 ticks after the left wall jump; left wall jump at <= 1 px | 5 | 1/3 | **confirmed (new)** |
| Stab recoil off a wall | 3-tick freeze, vx = -0.25 x v, stab 35 t instead of 23 | stab with the tip in a wall while moving toward your facing | - | - | 1/1 | confirmed |
| Air-attack turn only toward the opponent | during an air attack, holding the direction of the opponent turns you to face him; you can never turn away. A wall jump keeps your facing; a hang turns you away from the wall | - | - | - | 2/2 | confirmed (p0 and p1) |
| Wall-throw self-kill | throwing back into the wall you just left kills you | wj, then attack held 20 from t10 with toward held | seen at k = 10 | - | 0/0 | confirmed (trap) |
| Hang dodges low throws | a hanging player is hit only by swords 9-27 px above the feet; on the floor -27..+3 | hang | - | 1 | 3/0 | confirmed |
| Hang is safe from standing stabs | no ground stab (any aim, 8-48 px) reaches a hang at 24 px; an air stab from 8-24 px does | hang | - | 1 | 3/0 | confirmed |
| Wall jump over a guard | wj + hold toward passes over an armed guard 24-64 px from the wall, every guard height | from a hang | 24-64 px | 2 | 4/0 | confirmed |
| Wall-jump air stab | armed: wj + attack 3 ticks later kills a high or low guard 64-80 px away; mid blocks | from a hang | see 2.12 | 3 | 4/0 | confirmed |
| Pit recovery | from a fall past a ledge face, wall jumps bring you back on top | hold toward, jump | first wall jump up to 38 px below the top (fall k <= 22) | 2 | 3/3 | confirmed |
| Low-ceiling bonk | only a 1-tile (16 px) clearance touches the feet point: vy -> 0, landing t25 | jump | - | 1 | 1/2 | confirmed |
| Overhang block | a 1-tile lip on a 3-tile wall top stops every climb tried (0 of 1548) | - | - | - | - | confirmed (negative) |
| No corner snap | a ledge is made only if the feet rise to its top while over it | - | - | - | - | confirmed (negative) |
| Coyote off a ledge | jump on leave +0..+5, halves vx | jump | 6 ticks | 2 | 2/3 | confirmed |

## 2. Techniques

### 2.1 Wall jump (wj1, climb, cling E, env2 B/G)
- **Conditions.** In the jump state, outside the 6-tick coyote window, a solid tile at feet height within 6 px of the feet
  point (right wall: face - x <= 6; left: x - face <= 6). No contact needed; held direction and sword do not matter.
- **What counts as a wall (env A/B, haz):** any solid tile id (wall, floor, platform, ceiling, spike, mine tiles: all have
  solid mask 0x0f in the tile table at 0x55AB44; no tile is one-way). The side of a one-tile-thick platform or a floating
  1x1 block counts while the feet are within that tile's 16 px of height: a platform at heights 16-32 is wall-jumpable from a
  standing jump on ticks 9-28; one at 32-48 never is. The arena's room border (x 536 / 1048, no leader) is **not** a wall:
  no wall jump there (border.lua). Mine tiles in a wall face never trigger from hanging or wall jumps (hazwall B).
- **Timing.** Ground jump on t1: first wall jump t6 (vy before gravity must be >= -2.0625); presses t3-t5 are buffered and
  fire on t6. From a hang: fires on the press tick. While falling past a ledge face: presses on leave +0..+5 are coyote
  ground jumps (vx -0.19, count 0); from leave +6 they are wall jumps off the ledge face (vx +2.0, count 1) (env2 G).
- **Numbers.** vx = 2.00 away exactly; vy -2.60 / -2.05 / -1.68 for the 1st / 2nd / 3rd. A wall jump keeps the current
  facing (a hang has already turned the player away from the wall; climbing from the floor while facing the wall keeps facing it). After the 3rd, the next contact sets the count to 4 (sprite 61, slide 1.497 px/t). The wall jump sets vy
  regardless of the fall speed (from vy 3.14 terminal: -2.60).
- **Player 1** is identical (3-jump climb 72.28 px, cross F); invulnerability (0x7C = 60) changes nothing (cross E).
- **Mod detection:** on an airborne tick vx becomes exactly +-2.0 and vy -2.6/-2.05/-1.68; byte 0x90 +1.

### 2.2 Ledge-face wall jump (ledges A, env2 G)
A ledge's side face is a wall for anyone falling past it. Walking or gliding slowly off an edge and pressing jump on leave
+6 or later (while still within 6 px of the face and below the top) gives a wall jump **forward** (vx +2.0, vy -2.6). Armed
glide (0.92 px/t at the edge) is slow enough (+6 and +7 work); an unarmed glide (1.26) is already more than 6 px out by +6.
Use: a second jump after walking off a ledge; gap crossing (see reach table W, launched about 6-12 px below the edge).

### 2.3 Wall hang, catch, slide and exits (cling A-E, env F)
- **Start.** A standing jump into a wall from 2-34 px always touches it (contact tick 6-29). With toward held on the first
  falling contact tick, vy halves each tick (0.10, 0.05, 0.025 ...) and the hang settles at 0: hang height 23.7 px when
  jumping from 2-18 px away, 22.0 from 22 px, 20.2 from 26, 16.3 from 30, 12.9 from 34.
- **Catch from a fall.** Falling along a face at any speed (up to the 3.14 terminal), holding toward catches within one tick
  and slides at most 3.1 px before hanging (falls of 10-40 ticks).
- **Run-up arrival (unarmed full run):** jump 4 px before the face: rises to a hang at 23.7; 12-36 px: 21.5-22.8; 44: 16.3;
  52: 5.2; 60+: lands on the floor first. Armed: 4-28 px: 23.7; 36: 21.0; 44: 16.1; 52: 6.6.
- **Releasing.** Released on the contact tick or right after: falls. Settled (after about 6 ticks): none, away, up, left+right
  keep hanging for 600+ ticks; only down (alone, with toward, up+down) drops (floor in 26 ticks from 23.7 px).
- **Slide by count:** 0: hang; 1: 0.428 px/t (down 1.332); 2: 0.749 (1.389); 3 -> 4: 1.497 with or without down.
- **Exits from a hang at 31 px** (both sides, armed and unarmed identical except the attack):

| exit | tick 1 | result |
|---|---|---|
| jump | wj vx 2.00 vy -2.60 | apex +21.7 (45.4), lands 16.5 px out at t43 |
| jump, hold away | wj | lands about 71 px out (cross/env2 D) |
| jump, hold toward | wj | re-hangs at count 1 and slides |
| down + jump | flat kick vx 2.00 vy 0.15 | lands 16 px out at t19 |
| attack, unarmed | kick vx 2.25 vy 0.15 | lands 32.9 px out at t19; count stays 0; kick until landing |
| attack tap, armed | throw state vx 3.00 -> stab at t7 | lands 30.8 px out at t19, keeps the sword |
| attack held 20, armed | throw | sword released, lands 23.9 px out |
| away 30 ticks / down 1 tick | nothing | still hanging |

### 2.4 What resets the wall-jump count (resets A/C, probe4, cross G)
- Landing resets it to 0. An air attack resets it to 0 on the press tick (unarmed kick state; armed throw state 4).
- Unarmed: the air kick lasts until landing (34 ticks from t3), so the reset is useless in the air.
- Armed: air tap = throw state 6 ticks + stab 23 ticks, then the jump state in the air with count 0 (29 ticks). Held attack
  lengthens the charge (hold 10: stab at charge t11; 14: t15; >= 16: throws). During the stab byte 0x90 reads 3 (reused).
- On a single wall the stab drifts 16-25 px from the face (out of range): best in 900 ticks of reactive loops 72 px, no gain.
- Hanging, sliding, invulnerability, a stun: no reset seen (cling keeps the count; after a stun from a hang the player had
  already landed). Shafts 2+ tiles wide: no endless climb found (shaftloop: best 68 px).

### 2.5 Endless chimney climb (armed, 1-tile shaft) — new (shaftloop2, facing, facing2, inf, probe_chim; demos `tech/endless_climb.lua`, `tech/ref_chimney.lua`)
Each stab resets the count, so every left-wall jump is a 1st or 2nd wall jump; in a 1-tile shaft (16 px between faces) the
stab's drift ends at the other wall, where the buffered jump fires at once. The stab must face BACK (toward the wall just
left) while moving away from it, or the stab recoil (2.7) costs the cycle.
- **Recipe A (from the floor, any opponent position; `ref_chimney`)**: in the shaft (faces x 784 / 800) hold left and jump:
  the player faces left and never settles into a hang. Then repeat: wall jump off the left wall (vx +2, facing stays left);
  next tick attack (stab faces left, no recoil because moving right); tap jump every other tick: the stab ends at the right
  wall (x ~799.6) and the buffered wall jump off it fires 1-2 ticks later (vy -2.6, count 1); fly left holding left and
  press jump only when touching the left wall (x - 784 <= 1); that wall jump is the 2nd (vy -2.05); attack next tick; ...
- **Recipe B (from a hang)**: a hang turns the player to face away from the wall (right). The attack must then turn him
  left, which works only when the opponent is on the left (2.6): `endless_climb` passes with the opponent parked left
  (320 px in 1200 ticks) and fails with him on the right (45 px).
- **Numbers.** One cycle 46 ticks (wall jump at t48, t90, t136, t182 ...), +11.2 px per cycle (0.24 px/t, a tile per ~66
  ticks). 8-tile chimney from the floor: standing on top at t437. 0 frozen ticks. Player 0 and player 1 identical.
- **Window.** Attack 1 or 2 ticks after the left wall jump (3: recoil, fails at 56 px). Left wall jump at x - face <= 0.5 or 1:
  full climb; <= 2: 292 px; 3-6: fails within 4 cycles.
- **Contradiction:** `verified_crossgame.md` lists XG-WAL-4 (infinite climb) as not found (single wall, mashing). It exists,
  only in a 1-tile shaft, armed, with the backward stab.
- **Mod detection:** repeating states jump -> throw (4) -> stab -> jump with count 0, x alternating 784 / 800, y rising per cycle.

### 2.6 Air attacks turn only toward the opponent (facing, facing2)
Table facing2 (opponent left or right, on the floor or parked in the ceiling; wall on either side; hold left/right/none;
armed and unarmed): during the air attack right after a wall jump, holding the direction of the opponent turns the player
to face him; holding the other direction never turns him away. (First seen as a left/right asymmetry in facing.lua, where
the opponent happened to be parked on the left.) A wall jump itself never changes facing; settling into a hang faces the
player away from the wall.

### 2.7 Stab recoil off walls (probe5; code `try_wall_sword_collide`, decompile line 22144)
Measured in a 1-tile shaft: a forward stab after a wall jump: freeze 3, vx -2.338, sprite 48, stab state 35 ticks (0x89 counts
32 -> 1) instead of 23. Code: armed only, thrust ticks only (0x80 & 2), tip tile solid, facing x vx >= -0.1 and the summed
velocity points to the facing; also halves the opponent's blade-press values.

### 2.8 Wall-throw self-kill (resets A, probe4, cross A)
- After 3 wall jumps against the wall, attack held 25 ticks 9 ticks later: the sword left at t16 and the thrower died that tick.
- After a wall jump from a hang, attack held 20 ticks from tick k with **toward the wall** held: k = 10: the sword is released
  at vx -0.20 into the wall and kills the thrower. k = 1, 3, 6 with toward held, and every k with none/away/up/down: normal throw.
- Throw vectors after a wall jump (release 16 ticks after the press): none/away/toward 4.0-4.3 forward, vy -1.2..+0.2
  (later = flatter); up 3.2-3.4, vy -5.3..-3.9; down 2.4-2.6, vy -3.8 then -2.6.

### 2.9 Hanging versus throws and stabs (XG-WAL-1; cross B/C)
- A sword flying at 4 px/t toward a hanging unarmed player kills only between 9 and 27 px above the feet (dy -27..-9); at feet
  level it misses and bounces off the wall. The same player standing on the floor next to the wall is killed from -27 to +3.
  Armed (hanging or standing, facing the sword) blocks at -18..-12 and at -6..+6 when hanging.
- A standing armed opponent below never reaches a player hanging at 24 px with a stab (aim up/mid/low, 8-48 px from the wall).
  A jump + air stab 10 ticks later kills from 8-24 px, not from 32+.
- The hang has no time limit (600+ ticks), so it is a real stall spot against ground attacks.

### 2.10 Getting past an armed guard from a hang (cross D)
Opponent armed 24-80 px from the wall, facing it, holding high/mid/low guard (cells high/mid/low: P passed unharmed,
K opponent killed, D performer died, B both, - nothing):

| D px | wj+toward | wj (no hold) | flat kick | cling attack | wj+attack@3 | wj+attack@8 | wj+attack@12+down |
|---|---|---|---|---|---|---|---|
| unarmed 24 | PPP | --- | D-- | PPP | PPP | PPP | PPP |
| unarmed 40 | PPP | --- | --- | --- | PPP | PPP | PPP |
| unarmed 56 | PPP | --- | --- | -D- | DDD | DDD | DDD |
| unarmed 80 | DD- | --- | --- | --- | DDD | DDD | DDD |
| armed 24 | PPP | --- | DKK | PPP | PPP | PPP | PPP |
| armed 32 | PPP | --- | -KK | DKK | PPP | PPP | PPP |
| armed 48 | PPP | --- | --- | -KK | -BK | DBK | --- |
| armed 64 | PPP | --- | --- | --- | K-K | K-K | --K |
| armed 80 | DKK | --- | --- | --- | K-K | K-K | K-K |
Readings: wall jump + hold toward always passes over the guard from 24 to 64 px. Armed, the cling attack (throw-stab) and the
flat kick kill a mid or low guard at 24-48 px. Armed wj + air stab 3-8 ticks later kills high and low guards at 64-80 px; mid
guard survives. Unarmed air kicks after a wall jump die to the blade from 48 px on.

### 2.11 Wall tech after a hit (XG-WAL-3; cross G)
An unarmed opponent's jump kick stuns a player hanging at 24 px (stun 27 ticks); with jump pressed every other tick during the
stun, no wall jump ever came out: the stunned player lands before the stun ends. Not tested: higher hangs, knockback over pits.

### 2.12 Ledges, corners, coyote, holes, steps (ledges, env C)
- **No corner snap.** Placed 2 px from a 2-tile wall's face with vx +1 and hold toward, the player lands on top only when the
  feet rise to the top while over it (vy 0: feet 0-3 px above the top; vy -1: up to 3 px below; vy -0.5: 1 px below; vy -2:
  any depth to 14 px); otherwise they hang. The lowest feet point from which a ledge is still made = the top minus the rest of
  the rise (vy^2 / 0.3).
- A plain standing or running jump mounts a 1-tile wall from 4-32 px away (landing t30); from 40+ px it hangs; 2 tiles never.
- Coyote: leave tick +0..+5 (runs from 4/12/40/100 px, glides, armed and unarmed). A coyote jump halves vx (2.42 -> 1.28).
- Standing: stays on a ledge while feet x < edge (831.99), falls at x >= edge: the feet point is the only support point.
- Running over holes of 1, 2 or 3 tiles: falls in every time (run, slide, armed). A 1-tile step cannot be walked up.
- Stairs of four 1-tile steps: 145 ticks with jump mashed while holding right; holding right alone never climbs.

### 2.13 Ceilings and overhangs (env2 D/E)
- Collision with ceilings uses the feet point only: a ceiling 2 or more tiles above the floor is never touched by a jump
  (apex 23.85 < 32). With a 1-tile clearance (16 px) the feet touch it at 15.7: vy -> 0 at t9, landing t25 (instead of 37);
  a full-run jump under it lands after 24 ticks and 32.1 px (instead of 36 ticks and 57.5 px), vx 0.86 after the bonk.
  Ceiling tile id 4 and wall id 1 behave the same.
- Wall jump from a hang (23.7 px) under a 2-tile ceiling: apex 31.7 (bonk), lands at t27, 11 px out (38 px holding away)
  instead of t43 / 17 px (71 px). Under 3+ tiles: no change.
- A 1-tile lip sticking out at the top of a 3-tile wall: 0 of 1548 climbs (1-3 wall jumps, timings 6-26, hold-away 0-20 ticks)
  ended on top; without the lip 196 did. Under the lip the feet hit its underside at 32 px and the lip's own face is out of
  reach. Overhangs are hard barriers.

### 2.14 Falls and pit recovery (env F/F2, XG-WAL-2)
- Free fall: vy +0.15 per tick to 3.14 at t22, then constant. 16 px in 16 ticks, 32 in 22, 64 in 32, 96 in 42, 128 in 52.
- Air control from rest: vx 0.75 at t5, 1.17 at t10, 1.42 at t20 (1.15 at t40), 44.7 px in 40 ticks.
- Recovery: after leaving a ledge top next to its face, falling k ticks with nothing held, then holding toward and wall
  jumping: back on top for k <= 22 (first wall jump 38 px below the top), lands on top at t37-t83; k >= 24 (44+ px) fails.
  Pressing at the first chance works best; waiting for the hang first fails from k = 20.
- The cross-game agent confirmed the same with mashing (must start by leave +18 for a run-off).

### 2.15 Walls next to hazards (map haz: hazwall, haz2)
- Spikes on a wall top (3-tile wall + spike row = a 4-tile climb): the 4-tile climb reaches the top and dies on the landing
  tick (t64/t67). Hanging below the spike row and wall jumping beside it is safe.
- Hanging spikes over the floor beside a wall (heights 64-80): a 3-wall-jump climb dies when the feet reach 63.7 px (t53);
  1-2 wall jumps (apex 49.5) are safe.
- Floor spikes at the foot of a wall: dropping from a hang (down) kills on landing; the flat kick (lands 16 px out) kills
  when the spikes are 2 tiles wide; a wall jump away and the unarmed cling kick (33 px) clear them.
- Mine tiles set in a wall face: hanging on them or wall jumping off them never lights them.

### 2.16 Is any wall technique faster than the plain way?
- **Horizontal, in the air:** yes, briefly. Air control from rest tops out at 1.42 px/t (terminal ~1.7 when moving); a wall
  jump starts at 2.00, the unarmed cling kick at 2.25 and the armed cling throw at 3.00 (all decay x0.89-0.975). Over 40 ticks
  a wall jump holding away covers ~71 px vs 44.7 from rest. None beats the ground run (2.52 / 2.10) over more than ~20 ticks.
- **Vertical, up:** one wall gives 1.20 px/t up to 72 px; a 1-tile shaft reaches 64 px 5 ticks sooner (t42 vs t47) because
  both walls are in range. The endless chimney is slower (0.24 px/t) but unlimited.
- **Vertical, down:** nothing beats free fall (no fast fall; the flat kick has vy 0.15). Running off a ledge is the fastest
  way to any lower spot within 7 half tiles (reach table R, "o" cells).

## 3. Reach tables for level design (reach.lua, shafts3.lua)
Method: trajectories recorded in the game for every input variant (hold forward for r = 0..40, 44, 48, 54, 60 ticks or
always, then neutral or reverse; walk/run off; flat kick K; cling attack A); each descending crossing of a level is binned
into 8 px cells. Cell = earliest landing tick, "." = unreachable. A cell means a ledge whose top is at dy and that the feet
point crosses inside that cell; ledge undersides that would block the rise are not modelled, so treat border cells as
optimistic by one cell. dy + = up (half tiles), dx = half tiles from the edge or face; mirror for the other direction.
Armed and unarmed air physics are identical; only run-ups differ (R table armed: within 1 tick except dy +2 reaches dx 5).

**S: standing at a ledge edge, jump.** Easiest input per column: jump + hold forward r ticks, then let go, with r = 0, 4,
10, 14, 18-20, 24-28, 32, 40, 50, always for dx 0..9. The fast diagonal (13, 18, 21, 24 ...) is walking off without a jump.
```
  dy |  0  1  2  3  4  5  6  7  8  9 10 11 12
   2 | 30 30 30 30 30  .  .  .  .  .  .  .  .
   1 | 34 34 34 34 34 34  .  .  .  .  .  .  .
   0 | 37 37 37 37 37 37 37  .  .  .  .  .  .
  -2 | 42 42 18 42 42 42 42 43  .  .  .  .  .
  -4 | 48 48 48 24 48 48 48 48 48  .  .  .  .
  -6 | 53 53 53 53 29 53 53 53 53 54  .  .  .
  -8 | 58 58 58 58 58 35 58 58 58 59  .  .  .
 -10 | 63 63 63 63 63 63 41 63 64 64 65  .  .
 -12 | 68 68 68 68 68 68 68 46 69 69 70 71  .
 -14 | 73 73 73 73 73 73 73 51 74 74 75  . 76
```
**R: full-speed unarmed run, takeoff on the last ground tick at the edge** (ticks from takeoff). Running off without a jump
is the fast way down for dx 1-7 (e.g. dy -4 in 21 ticks).
```
  dy |  0  1  2  3  4  5  6  7  8  9 10 11 12 13
   2 | 29 29 29 29 29 29 29  .  .  .  .  .  .  .
   1 | 33 33 33 33 33 33 33  .  .  .  .  .  .  .
   0 | 37 37 37 37 37 37 37 37  .  .  .  .  .  .
  -2 | 42 15 15 15 15 42 42 42 42  .  .  .  .  .
  -4 | 21 21 21 21 21 21 47 47 47 47  .  .  .  .
  -6 | 26 26 26 26 26 26 26 52 52 52 53  .  .  .
  -8 | 32 31 31 31 31 31 31 32 57 57 58 59  .  .
 -10 | 37 37 37 36 36 36 36 37 38 63 63 64 64  .
 -12 | 42 42 42 41 41 41 41 42 43 43 68 69 70  .
 -14 | 48 47 47 46 46 46 46 47 48 48 74 74 75 76
```
A full run reaches no higher than a standing jump (+2 half tiles, 16 px) and only 1-2 half tiles farther (60 vs 48 px).
**W: wall jump from a hang** (dy from the hang feet, dx from the face). A = cling attack (kick), K = flat kick lanes.
```
  dy |  0  1  2  3  4  5  6  7  8  9 10 11 12 13
   2 | 26 26 26 26 26 26  .  .  .  .  .  .  .  .
   1 | 31 31 31 31 31 31 31  .  .  .  .  .  .  .
   0 | 34 34 34 34 34 34 34 34  .  .  .  .  .  .
  -2 | 40 40 40 16 20 40 40 40 40  .  .  .  .  .
  -4 | 46 46 45 45 45 22 26 45 45 45  .  .  .  .
  -6 | 51 51 50 50 50 26 50 32 50 50 51  .  .  .
  -8 | 57 57 55 55 55 55 30 38 55 55 56 57  .  .
 -10 | 62 62 60 60 60 60 34 60 43 61 62 62 63  .
 -12 | 67 67 65 65 65 65 65 37 65 49 67 67 68 68
 -14 | 73 73 71 71 71 71 71 40 71 71 54 72 73 74
```
**G+n: from the floor at the foot of a wall: jump, n wall jumps on it (hold toward), the last one away** (dy from the floor,
dx from the face, ticks from the ground jump; timings searched: n=1 k in 6..24, n=2 six pairs, n=3 six triples).
```
G+1 dy |  0  1  2  3  4  5  6  7  8  9      G+2 dy |  0  1  2  3  4  5  6  7  8  9 10
     5 | 37 38 32 38 38 38  .  .  .  .           7 | 52 44 44 44 44 44  .  .  .  .  .
     4 | 29 29 29 29 29 29 38  .  .  .           6 | 51 35 35 35 35 51 51 58  .  .  .
     3 | 35 35 35 35 35 35 35 42  .  .           5 | 43 43 43 43 43 43 43 55  .  .  .
     2 | 39 39 39 39 39 39 39 39 51  .           4 | 47 47 47 47 47 47 47 47 58  .  .
     1 | 42 42 42 42 42 42 42 42 42  .           2 | 54 54 54 53 53 53 53 53 53 63  .
     0 | 45 45 45 45 45 45 45 45 45 52           0 | 59 59 59 59 59 59 59 59 59 59 59
G+3 dy |  0  1  2  3  4  5  6  7  8  9 10
     9 |  . 61 61 61 61  .  .  .  .  .  .
     8 | 66 60 60 60 60 60 71  .  .  .  .
     7 | 66 66 66 66 66 66 66 75  .  .  .
     6 | 70 70 70 70 70 70 70 70  .  .  .
     4 | 76 76 76 76 76 76 76 76 76  .  .
     2 | 82 81 81 81 81 81 81 81 81 81  .
     0 | 87 87 87 86 86 86 86 86 86 86 87
```
Max heights: G+1 46.9 px, G+2 62.0, G+3 72.3 (one wall, apex timing 18, 18, 14).

**Shafts (shafts3; 343 threshold triples x 3 hold modes per width, armed = unarmed).** Start standing against the left wall.
"same" = stay on one wall; "next" = hold toward the wall you are flying to; "cross" = start by crossing.

| width (tiles) | best height | apex tick | rate px/t | first >= 32 | >= 48 | >= 64 | best mode |
|---|---|---|---|---|---|---|---|
| 1 | 72.1 | 60 | 1.20 | t17 | t27 | **t42** | same (either wall in range) |
| 2 | 72.1 | 60 | 1.20 | t17 | t28 | t47 | same; alternating: 69.5, >=64 t48 |
| 3 | 72.1 | 60 | 1.20 | t17 | t28 | t47 | same; alternating only 59.5 |
| 4-6 | 72.1 | 60 | 1.20 | t17 | t28 | t47 | same; alternating 44.2 (one wall jump), crossing first 31.9 |
Unarmed: a shaft never climbs higher than one wall (72 px, 4.5 tiles). Armed: the endless chimney climb works in 1-tile shafts
only (0.24 px/t, slower than plain wall jumps but unlimited). Counter: reset only by landing or an air attack.

## 4. Frame data and constants
| quantity | value | source |
|---|---|---|
| wall-jump range | feet within 6 px of a face at feet height | wj1 |
| earliest wall jump after a ground jump | t6 (vy gate -2.0625) | wj1 |
| earliest wall jump after walking off | leave +6 (earlier = coyote) | env2 G |
| wall-jump launch | vx 2.00; vy -2.60 / -2.05 / -1.68 | wj1, cling E |
| flat kick | vx 2.00, vy 0.15 | climb A |
| hang settle | vy halves each tick, 0 after about 6 ticks | probe5 |
| catch slide from any fall | <= 3.1 px | env F |
| slide by count 0/1/2/4 | 0 / 0.428 / 0.749 / 1.497 (down: - / 1.332 / 1.389 / 1.497) | cling D |
| cling kick / throw launch | 2.25 / 3.00 | cling E |
| armed air tap | throw 6 t + stab 23 t, then jump state, count 0 | resets C |
| stab recoil | freeze 3, vx x -0.25, stab 35 t | probe5 |
| unarmed air kick | until landing | resets C |
| fall | +0.15/t, terminal 3.14 at t22 | env F |
| air control from rest | 0.75 / 1.17 / 1.42 at t5 / t10 / t20 | env F |
| 1-tile ceiling | bonk at feet 15.7, landing t25 | env2 D |
| heights 1/2/3 wall jumps (one wall) | 46.93 / 61.98 / 72.28 (presses 18, 18, 14 after the previous jump) | heights1 |
| pit recovery depth | first wall jump <= 38 px below the top | env F2 |
| endless climb | +11.7 px / ~48 t | inf |

## 5. Myths and negative results
- Holding away does not release a settled hang; only down does.
- Unarmed players cannot reset the count usefully in the air (the kick lasts until landing); no unarmed endless climb.
- A running jump reaches no higher ledge than a standing jump.
- Shafts do not climb higher than one wall; wider shafts (4+) lose height when alternating.
- No corner snap and no ledge grab: the feet must rise to the top.
- No step-up: a 1-tile step needs a jump; the feet point falls into 1-tile holes.
- The room border is not a wall. Runtime spike/mine tile ids are walls but harmless; real glyph hazards kill (2.15).
- No wall tech out of a stun from a 24 px hang (lands first).
- Invulnerability does not change wall jumps.

## 6. Coverage
| mechanic | axes swept (ranges) | not swept |
|---|---|---|
| wall jump | distance -1..9 px both sides; press tick x held direction (none/toward/away/up); armed/unarmed; p0 and p1 (climb); tile ids 1-6; thin platform side and 1x1 block (press t4-40); during a fall (press leave+1..20, two x); invulnerable | the other player or a corpse as a wall; the built-in maps; diagonal holds |
| hang / slide | 9 jump distances x 7 holds x 2 sides x armed; run-up 10 distances x armed; 8 inputs while hanging x 2 sides; slide by count 0-3 x down; falls 0-40 ticks | exact number of toward ticks before the hang becomes sticky |
| exits | 11 exits x 2 sides x armed | exits at other heights |
| count reset | 5 actions x 3 delays x armed; 48 reactive loops; air attacks 7 holds x 2 times x armed; stun | death / respawn mid-air |
| endless climb | widths 0-4 x attack delay 1-12 x 4 modes x armed (shaftloop); widths 0-3 x 3 holds x 6 delays (shaftloop2); delay 1-3 x approach 0.5-6 px x p0/p1 (inf) | unarmed with a punch; 2-tile shafts with other attack timings |
| reach | S, R (armed/unarmed), W, G+1..3 with ~45 release ticks x neutral/reverse | from a ledge kick; from the endless climb; left-going (mirror assumed) |
| shafts | widths 1-6 x 3 modes x 343 threshold triples x armed | wall jumps triggered by tick instead of vy |
| ledges / corners | coyote 7 starts x 13 offsets x armed; edge offsets; corner 18 depths x 7 vy; holes 1-3 x 4 ways x armed; stairs 5 inputs | slide off a ledge (slides never reached the edge in ledges A) |
| ceilings | clearance 1-4 tiles x stand/run/stand-right x ids 1/4; wall jump under 2-4 tiles x 3 exits; overhang lip 1548 climbs each | crawl/slide under ceilings (movement/momentum areas) |
| falls / pits | free fall, air control, catch 7 delays, fall-press 20 ticks, recovery 13 depths x 6 policies | real bottomless pits on built-in maps (cross-game agent did these) |
| hazards | spikes on top, hanging spikes beside, floor spikes at the foot (5 exits), mines in the face; armed/unarmed | spike balls, water at a wall |
| demos | 19 scripts in `tech/` run by `tech/run_all.lua`: 19 of 19 OK; endless_climb also with the opponent on the right (fails, as explained in 2.5) | - |
| opponent | throws after wj (4 delays x 5 holds); flying sword vs hang (14 heights x 4 cases); stab from below (6 dx x 5 aims); guard pass (7 D x 7 actions x 3 guards x armed); wall tech (3 D x 6 k) | opponent hanging too; leader/non-leader at room borders; corpses |

## 7. Challenge ideas
(numbers from the demos in `tech/`; see the reference climbs there)
- **Step-up** (room 8 x 6 tiles, a 3-tile wall = 48 px, start touching it): jump t1, wall jumps t6 and t22, hold toward:
  41 ticks to stand on top (`tech/ref_step_up.lua`); gold 42, silver 50.
- **Three-kick tower** (room 8 x 7 tiles, a 4-tile wall = 64 px): jump + 3 wall jumps near each apex (press when vy >= -1.3,
  -0.5, -0.1, i.e. ticks 12, 28, 44): 64 ticks (`tech/ref_tower.lua`); gold 65, silver 75. 5 tiles is impossible on one wall.
- **Shaft choice** (room 12 x 8: three shafts 1, 3 and 5 tiles wide, 4 tiles deep, coin above each): only one wall matters;
  the 1-wide one gives 64 px at t42 (both walls in range), the others t47.
- **Chimney** (armed, room 5 x 12 tiles: a 1-tile shaft 8 tiles = 128 px deep, open at the top, the player starts on its
  floor): endless climb, recipe A. Reference 437 ticks (`tech/ref_chimney.lua`); gold 445, silver 520. Unarmed or without
  the backward stab it is impossible (72 px max), so the room teaches exactly one trick.
- **Ghost kick**: a wall jump that never touches the wall (land on a ledge only reachable with a wall jump taken 3-6 px out).
- **Ledge kick**: an armed player must walk slowly off a ledge and wall jump off its face at leave +6 to reach a platform
  1 tile higher than the ledge, 4 half tiles out.
- **Pit rescue**: drop into a pit beside the ledge, recover within 38 px of depth; a coin 2 tiles down the pit forces the depth.
- **Low ceiling dash**: a 1-tile-high corridor where bunny hops land in 25 ticks instead of 37.
- **Spike chimney**: hanging spikes 4 tiles up beside a wall: climb with exactly 2 wall jumps and exit sideways.
- **Floor-spike escape**: hang over 2 tiles of floor spikes; only the wall jump or the cling kick lands safe (flat kick dies).
- **Guard hop**: an armed dummy 40-64 px from a wall in random guard; pass over it with wall jump + toward (unarmed) or kill a
  high/low guard with wj + air stab at 64 px (armed).

## 8. Open questions and lab problems
- `lab.place(1, {x=560})` puts the opponent on the floor where an armed player 0 switches to fencing walk; scripts here park him
  inside the ceiling with freeze 250 (re-poke for runs over 250 ticks).
- `lab.place` with `x` and no `y` drops a player on the topmost floor at that x, i.e. on top of drawn ceilings, lips or walls:
  pass `from_y` below them (env.lua D/E were rerun as env2 for this reason).
- Runtime tile pokes copy only the tile id: spike and mine behaviour needs map glyphs (maps/haz).
- Not settled: whether the hang becomes sticky after a fixed number of ticks or at vy 0; the other player as a wall.
