# Verified: thrown swords (EGGNOGG+) -- PARTIAL, being written

Author: thrown-swords agent, instance 4. Scripts: `lab/things/v2/` (outputs `v2/out/*.notes`), predecessor scripts
`lab/things/build/t2..t5` (notes next to them). All numbers measured in the real game unless marked "code only".
Coordinates: x right, y DOWN (screen). "dy" = sword y - target feet y. Facing right unless said.

## Early findings (batches b1, b2)

- **Throw rule (b1, both players, every run length, ground and air).** Press attack while running (direction held on
  the press tick) or while airborne -> wind-up (state 4). If attack is held on every tick from press+6 to press+14 the
  sword leaves exactly **15 ticks after the press**. Ticks press+1..press+5 do not matter (tap, let go, re-press by
  press+6 still throws). If attack is up on any tick r in 6..14, the wind-up becomes the fleche/stab (state 1) on tick
  max(6, r). Facing is locked from the press; switching direction later changes nothing.
- From stance: the direction must be down at least 1 tick before the attack press (same tick = stab). Fencing range
  stops it: opponent facing you within 57 px -> walking + stab, no throw (58+ throws). Opponent facing away: only
  gap < 15 stops it. Facing away from the opponent, the direction held at the press picks the throw side.
- Air: any press from the first airborne tick throws, no direction needed; a press on the jump tick of a running jump
  releases at press+16. A press on the landing tick gives a stab (no throw) even with the direction held; one tick
  before (air) or after (run) throws.
- No throw from slide or duck (attack there does nothing / later stab).
- **Launch vector (b2):** sword spawns at (+10.3, -1.0) from the feet (neutral), first-tick velocity = player velocity
  + base vector. Base (first logged tick): N (3.97, -1.12); up after 1..5 held ticks U1 (3.85,-2.23) U2 (3.68,-3.19)
  U3 (3.48,-4.02) U4 (3.26,-4.72) U (3.06,-5.22); down D1 (3.99,0.53) D2 (3.86,2.00) D3 (3.64,3.21) D4 (3.34,4.27)
  D (3.06,5.02). Only the last 5 ticks of the wind-up matter for aim.
- The run adds little: 15 ticks of braking (x0.9) leave 0.13..0.38 px/tick at release (full run +0.42 max).
  Backing (run away, turn at press): -0.27. Cling throw: +0.52 and the thrower falls (vy 2.4 at release).
- Ground full-down (D3, D4, D) spawns inside the floor line and bounces on its first tick: a 45 deg lob
  (2.3..2.6, -2.6) instead of a down throw.
- Flight: vx constant, vy +0.075 per tick, no drag. Floor bounce vy x-0.5 (0 when < 0.3), vx x0.75 per floor
  contact tick; lying (harmless) once |v| < 0.707.
