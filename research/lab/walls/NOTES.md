# walls agent running log (instance 10)

Tools: common.lua (C.S extended player read incl. real state from 0x158, cling 0x88, 0x89, wj 0x90;
C.trace; C.climb policy runner; runtime tile drawing C.box/C.wall via map_coord_tile 0x434b30,
solid id 1, empty id 20; reset restores the map). Maps in maps/ (blank, blankarmed = 33x24
variable_cells, floor top y=352; tall = fixed walls). Park p1 unarmed at x=560 (C.PARKX).
LESSON: p1 parked at 1040 got stabbed by armed p0 in wj1 L-side armed tests -> 6-tick global freeze
(_freeze += 6 on a death). Those cells are invalid.

Established:
- wall jump: needs solid tile at (x+-6, feet y); earliest 5 ticks after a ground jump press (vy gate);
  buffered press from t3 fires at t6; vx +-2.0, vy -2.60/-2.05/-1.68; 3 max; down held on the press
  tick -> vy 0.15 flat kick (only the press tick matters); held direction irrelevant.
- cling: hang forever at wj0; 0.43 px/t at wj1; exhausted after 3.
- single wall best heights (feet above floor): N0 23.85, N1 46.93, N2 61.98, N3 72.28 (press at each apex: ks 18,18,14)
- mash chains: ~57 px single wall.

Next: shaft heights (heights2 running), cling details, frz, attack resets, ledges, coyote, ceilings, fall.
