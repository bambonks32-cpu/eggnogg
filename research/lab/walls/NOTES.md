# walls agent running log (instance 10) - STOPPED EARLY, continue from here

Tools: common.lua (C.S = extended player read: real state from 0x158, cling 0x88, 0x89, wj 0x90, frz 0x0D;
C.trace; C.climb = scripted climb policy; runtime tile drawing C.box/C.wall/C.tile via map_coord_tile 0x434b30:
solid id 1, empty id 20; reset restores the map). Maps in maps/ (mk.py builds them): blank and blankarmed are
33x24 variable_cells rooms with floor top y = 352 (run with MAP=<scratch>/lab/walls/maps/blankarmed); tall has
fixed walls. Player 1 is parked unarmed at x = 560 (C.PARKX).
LESSON: in wj1, player 1 parked at 1040 was killed by the armed player 0 (6-tick global freeze). Those cells are invalid.

Which script produces what:
- probe1.lua (ENV=walls): first traces; cling hang at 0 px/tick, slide 0.429 px/tick after 1 wall jump.
- wj1.lua (maps/tall): wall-jump distance range (6 px) and press tick x held direction tables.
- probe2/probe3: debugging (the freeze came from a kill; the tile-poke test).
- climb.lua (blankarmed): flat kick table, mashed-jump chains on a single wall and in shafts 1-4.
- heights1.lua + heights_body.lua: single-wall best heights 23.85 / 46.93 / 61.98 / 72.28 (ks 18,18,14).
- heights2.lua: shaft heights w1-4, hold "next". It WAS RUNNING (background) at shutdown; its output is
  heights2.txt in inst/10/out if it finished (log h2.log).

Written, NOT run yet (run them next, each on MAP=blankarmed):
- cling.lua: cling start table (distance x hold, both sides, armed), run-up arrival, hang inputs, slide by
  wall-jump count, every exit (jump, attack, throw, down, away).
- resets.lua: action after 3 wall jumps (counter reset?), attack-reset climbing loops, air attack durations.
- ledges.lua: coyote table (run, glide, slide), standing at the edge, 1-3 tile holes, stairs.

Still to write: ceilings (head bump vx/vy; feet-only collision; a low ceiling over a gap), falls (terminal
speed, held direction, landing jump), the ledge-corner wall jump with no contact, walls of height h
(standing on top or not), reachability ASCII grids, the other player or a corpse as a wall, player 1 runs,
tech/ demo scripts.
