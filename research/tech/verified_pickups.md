# Verified: picking up swords and re-arming (EGGNOGG+ lab, instance 8)

Status: PARTIAL, written during work. Scripts: `<scratch>/lab/pickups/` (p10_duck.lua, p20_slide.lua, ...).
Outputs: `/home/user/eggnogg/.game/inst/8/out/<script>@<env>.txt`.

## Measured so far

### Pickup rule (all methods share try_pickup)
- A sword is taken when its y is strictly greater than the picker's feet y (the sword is below the feet line) and
  the distance from feet to sword point is <= 13.0 px (duck and slide; radius 12 + 1). Inclusive: dx 12, dy 5 picks up.
- A sword lying on the floor sits 6.08 px below the feet line (y 149.93 on the 143.85 floor), so the horizontal reach on a lying sword is
  +-11.4 px (measured, both facings).

### Duck pickup (p10_duck@flat)
- Only on the tick the duck starts. A sword placed during the duck (ticks 1..20 of holding down) is never taken.
- Armed on the press tick (tick 1).
- Button order: down must be held on the jump-press tick (down first by any number of ticks, or same tick). Jump 1+ tick before down = a jump.
  Down tapped for 1 tick works only on the same tick as jump. Holding left/right with down+jump from stance gives RUN, not a duck.
- First stab: tick 16 after the press (duck lock 15 ticks); attack pressed on ticks 7..16 is buffered to tick 16; pressed 1..6 is lost.
  Jump pressed during the lock: stance at tick 16.

### Slide pickup (p20_slide@flat)
- Slide = down held + jump press while running with |vx| > 1 and run older than 4 ticks (5 run ticks unarmed give vx 1.03).
- Picks up on every slide tick (also on the entry tick and during the prone crawl that follows). Velocity unchanged (traces identical with/without sword).
- Reach: the sword is taken when it is 10.2..11.5 px ahead of the feet (lying sword).
- First attack: slide tick 16 (stab carries the slide speed: vx 4.29 from a 20-tick run-up). Throw: needs run state; earliest about slide tick 22.
- Two swords on the path: only the first is taken, the other stays.
