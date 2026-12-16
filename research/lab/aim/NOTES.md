# Aimed throws and the reload at a pile (2026-12-16)

Measured for the Arcade room HIGH AND LOW (`tools/arcade/rooms/r1_highlow.txt`), with the
Arcade's own test harness and the official `mod.*` API only (no FFI): the probes are dev
scripts, run with `tools/arcade/run.sh <script> <instance>`. Outputs are in `out/`.

The player stands on a ledge over water and throws to the right. Ticks count from the first
tick of the run; a ground throw is: the direction for one tick, then direction + attack
held for 16 ticks. The sword leaves on tick 17. "Height" is above the floor's top line.

## Where each throw goes (`aim_a.lua`, `aim_b.lua`; SKEWER's room)

| Aim | Buttons during the wind-up | Leaves at (px a tick) | Flight |
| --- | --- | --- | --- |
| flat | none | 3.966, -0.971 | 4 to 7 px high from 12 to 90 px out, below the ledge after about 105 px |
| high | up held throughout | 3.063, -5.071 | 34 px up at 16 px out, 57 at 31, 77 at 46, 96 at 62, 113 at 77; under a ceiling 128 px up it bounces 122 px out |
| lob | down held throughout | 2.298, -2.608 | top of 44 px from 69 to 93 px out, 25 px at 131, at the far wall 154 px out |

A sword falls 0.075 px a tick faster every tick. It starts 9.4 to 10.3 px ahead of the
player. Every standing throw creeps the thrower 2.9 px forward (52.0, 54.9, 57.8 ...), so a
second throw from "the same spot" flies 2.9 px further right. Up or down held only for the
last 5 ticks of the wind-up gives the fourth step of 5, not the full aim: the full aims need
the direction from the first ticks on.

`out/aim_b.txt` has every tick of the three flights (x, height, vx, vy).

## The reload (`hl_b.lua`, `hl_g.lua`)

One more sword lies at the thrower's feet. R is the tick the first sword leaves.

- The throw state lasts until R+14. From R+15 the player is unarmed and free to move, but
  a duck is refused for 5 more ticks: the first tick a pickup can happen is **R+20**.
- Down + jump pressed from R+19 on is a pickup on the next tick (from R+21 on: on the press
  tick itself).
- Pressed earlier, it has to be HELD: the jump press is kept for 9 more ticks, and if down
  is still held on R+20 the pickup happens there. Held presses from R+11 to R+19 all arm on
  R+20; a held press at R+9 or earlier is lost.
- A short tap (2 ticks) of down + jump before R+19 is worse than nothing: the kept press
  comes out as a jump on the first free tick (pressed during the throw state: on R+15).
- After the pickup: 15 ticks of duck, then the stance, the lead tick, 16 ticks of wind-up.
  The next sword leaves 33 ticks after a press on R+19: **52 ticks from throw to throw**
  (ticks 17, 69, 121).

| Down + jump | Pressed on | Armed on |
| --- | --- | --- |
| held 12 ticks | R+3, R+7, R+9 | never |
| held 12 ticks | R+11, R+13, R+15, R+17, R+18, R+19 | R+20 |
| held 12 ticks | R+21 | R+21 |
| tap of 2 ticks | R+9, R+13, R+17, R+18 | never (a jump instead) |
| tap of 2 ticks | R+19 | R+20 |

## The duck-flat throw (`hl_a.lua`, `hl_c.lua`)

New. A flat throw made straight after a duck pickup is not the usual flat throw: it leaves
at (4.000, +0.020) instead of (3.966, -0.971). It does not rise at all and sinks from the
first tick, so it misses a row of eggs hanging 8 px over the floor line that the usual
flat throw pops.

The cause is the duck, not the throw before it: the result is the same after a lob and
after a high throw. The duck pushes the aim fully down and the aim comes back to the
middle only slowly.

| Sequence | Second (third) sword leaves at |
| --- | --- |
| lob, pickup, flat | 4.000, +0.020 |
| high, pickup, flat | 4.000, +0.020 |
| lob, pickup, flat, pickup, flat | 4.000, +0.020 both times |
| lob, wait 300 ticks, pickup... flat thrown long after the duck | 3.966, -0.971 (the usual one) |
| lob, pickup, a jump, flat | 3.972, -0.862 |
| lob, pickup, 2 ticks of up in the stance, 20 ticks, flat | 3.968, -0.941 |
| lob, pickup, a stab, flat | no throw comes out |
| lob, pickup, high | 3.063, -5.071 (full aims are not changed by the duck) |
| high, pickup, lob | 2.298, -2.608 |

One tick of up during the wind-up of the duck-flat throw bends it back. By the tick of the
wind-up (attack held from tick 1):

| Up on wind-up tick | Leaves at | The same tick of up on a fresh flat throw |
| --- | --- | --- |
| 9 | 3.967, -0.953 (the usual flat throw, as good as) | |
| 10 | 3.962, -1.032 | |
| 11 | 3.955, -1.117 | |
| 12 | 3.948, -1.208 | 3.879, -1.875 |
| 13 | 3.940, -1.311 | 3.866, -1.976 |
| 14 | 3.930, -1.419 | 3.852, -2.082 |
| 15 | 4.000, +0.020 (too late: no effect) | 3.966, -0.971 (no effect) |

One tick of down on wind-up tick 12, 13 or 14 after a duck gives a throw that goes down at
once: (3.948, +1.358), (3.936, +1.503), (3.920, +1.666).

What it is good for: a flat, fast sword that hugs the floor (4.0 px a tick, the fastest
ground throw measured) for targets at foot height and for low gaps; and a trap to know:
after a reload the "same" flat throw flies 5 to 7 px lower.

## To run these again

The probes use the room `r1_highlow` (or `r1_skewer`) only as a ledge to throw from. `hl_a`
and `hl_c` were run on a draft of HIGH AND LOW that had two swords lying at the start
(`start: -4`, `pile: -2 6`); the room as built has one (`start: -3`, `pile: 2`), so their
sequences with three throws need a room with a pile of two.

Not measured: the duck-flat throw after a slide pickup or an air catch; how many ticks
after the duck the aim is back in the middle (between 33 and 300); the same in the air.
