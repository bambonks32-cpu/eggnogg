# pickups running log (instance 8)

- common.lua helpers: C.reset (re-pins RNG2 0x496DA0; lab.reset does NOT restore it), C.float (gravity-off sword), C.lying, C.sname (state by fn pointer 0x158).
- Lying sword rests at y = feet + 6.08 (149.93 on floor 143.85), byte2 = -2.
- p10_duck: rule = sword.y > feet.y strictly, dist <= 13.0 inclusive; only on duck entry tick (armed tick 1 = press tick). Reach on lying sword +-11.4 px.
  Attack after duck pickup: first stab tick 16 (attack pressed 7..16); jump during lock -> stance at 16.
  Order: down held at or before jump tick; jump first by 1 tick = jumps instead. Down+direction+jump from stance = run (+kick if attack), no duck.
- Next: slide (p20), air catch (p30), ground states/envs (p40), tiles (p50), races (p60), losing sword (p70), armed vs unarmed (p80), invent (p90).
