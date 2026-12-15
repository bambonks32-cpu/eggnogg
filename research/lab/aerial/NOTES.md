# Aerial agent running notes (instance 14)

## Established (a01, a02, a02b)
- Armed air attack press = THROW wind-up (state W, 0x427000). Tap / hold <= 6 -> air stab ("air fleche", 0x91=1) on wind-up tick 7
  (press+6). Hold r ticks (7..14) -> stab at press+r. Hold >= 15 -> sword thrown at press+15. Stab lasts 23 ticks fixed,
  flag 0x10 from stab start, 0x04 (retract) last 7 ticks. No vx/vy change from the air stab itself (vx x0.975 only if moving).
  Landing does NOT end the air stab; if the stab starts on/after landing it is a ground lunge (moves ~39 px).
- Unarmed air attack = air kick, entry flags 0x82, 0x20 (hit active) from press+1 until landing (or 44 ticks), 0x04 from press+21.
  Ends on landing -> stance on the landing tick. Kick-hop if landing <= 4 ticks after press: 33 px forward hop, kick to +23.
- Held direction never changes which attack comes out (only drift and armed aim with up/down, aim +-40 -> tip +-5 px).
- Passive blade flag 0x400 is set in stance and in jump (armed), cleared during throw wind-up.
- Jump: 36 ticks airborne, land tick 37 (from jump press tick 1), apex t18-19 y=120 (23.85 px).
- Thrown sword vs armed idle p1 gets deflected back and can kill the thrower (seen in a02 back-held trials).

## Doing
- a04 jump-in tables (stand/run, armed/unarmed, vs mid/hi/lo/duck/unarmed).
