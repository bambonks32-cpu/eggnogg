# glitches agent notes (instance 12)
- g1_embed: placed inside solids. Ejection = toward nearest free tile, half the distance per tick, vertical integration skipped while embedded.
  LEFT WALL of centre room (x528-560, 2 thick, at room edge): placed at x<=540 -> stuck forever at x=531.5 (resolver pulls left
  to the outer room's free tile, room clamp/revert pushes back). x=544 -> popped on top (y=111.8) or right.
- g2_push: pushing the opponent into a wall gives only 1-2.3 px penetration (resolver pushes back each tick). No clip-through seen
  for hold/jump-on/attack. Slide sweep re-running (start distances fixed).
