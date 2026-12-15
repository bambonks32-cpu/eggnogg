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

## Session 2 (continuation) log
- Ran cling.lua, resets.lua, ledges.lua (outputs inst/10/out). Key: hang is sticky once settled (away/none/up keep it, only
  down drops at ~1 px/t); early release (none/away right after first contact) falls. Slide speeds by count 0/0.428/0.749/1.497(count 4);
  down adds: 1.33/1.39. Cling attack: unarmed kick vx2.25 (count stays 0, kick lasts until landing); armed tap = throw state
  -> stab t7, hold>=16 throws. Air attack resets count to 0 at the press. Self-kill: throw held 25 at 72px next to the wall killed p0 (resets A, probe4 P2).
- Coyote 6 ticks (L+0..L+5). Glide off a ledge armed (slow): jump at L+6/L+7 = WALL JUMP off the ledge side (vx 2.0 forward). Feet point:
  stands while x < edge, falls at x >= edge. Falls into 1-tile holes when running; no step-up (1-tile step needs a jump).
- Stab into a wall = recoil (frz3, vx -0.25*v, longer stab ~35 t) when total velocity points to the facing (code try_wall_sword_collide).
- FACING ASYMMETRY (facing.lua): during an air attack after a wall jump, holding LEFT turns the player to face left; holding RIGHT never
  turns them right (same for p0/p1).
- ENDLESS CLIMB CONFIRMED (inf.lua, armed, 1-tile shaft): from hang on left wall: jump (wj off left), next tick attack+left (face back,
  no recoil because moving away from facing), stab drifts to right wall, buffered jump fires wj off right wall at stab end, fly left,
  wait until touching left wall (x-784<=1), wj (count 2, -2.05), attack+left next tick, repeat. ~+11.7 px per ~48 ticks (0.24 px/t).
  Reached the top of a 19-tile shaft (320 px). tA=3 fails (recoil).
- reach.lua done (grids S/R/W/G+1..3 in the report section 3). Report rewritten 09:32 (pass 2 partial).
- NEXT: env.lua (ceilings, corner snap, overhang, wall kinds, falls/pit recovery), shafts3.lua (w1-6 height per tick),
  cross.lua (opponent: wj over guard, hang vs thrown sword, throw direction after wj, kick from wj), tech/ demos, reference climbs.
- Session 3 (after usage pause). tiles.lua: ids 1-6 solid (byte2=0x0f), id 4 ceiling flag, none one-way.
- env.lua (A,B,C,F valid; D,E invalid placement) + env2.lua (D,E fixed, G fall-press, H): material irrelevant (runtime ids);
  thin 1-tile platform side / 1x1 block = wall when feet within that tile's height; no corner snap (feet must rise to top);
  ceilings: feet-point collision -> only a 1-tile (16 px) clearance bonks (apex 15.7, land t25, run jump 32 px vs 57);
  2-tile ceiling bonks a wall jump from a hang (apex 31.7). Overhang lip on a 3-tile wall top: 0/1548 climbs (blocked).
  Falls: terminal 3.14 at t22; air control 0.75/1.17/1.42 at t5/10/20; catch from any speed slides <=3.1 px; press during
  first 6 ticks after leaving = coyote jump, from leave+6 = wall jump off the ledge face. Pit recovery max depth ~38 px (k22).
- border.lua: arena room border x 536/1048 is NOT a wall (no wall jump).
- haz map + hazwall/haz2: mines in a wall face never trigger; floor spikes at a wall foot kill a drop/flat kick, not wj-away/cling kick;
  hanging spikes beside a wall kill when the feet reach them (3-wj climb t53); landing on spikes atop a 4-tile wall kills on landing (t64).
- shafts3.lua: w1-6 x same/next/cross x 343 threshold triples. Best 72.1 single wall; w>=4 crossing gains nothing (44 px); w3 crossing 59.5.
  First >=64: w1 t42, single wall t47, w2-next t48, w3+ crossing never.
- cross.lua: A throw after wj (left held at k10 = self-kill); B hang shrinks the lethal band (feet-level swords miss); C standing stab
  never reaches a hang at 24 px, air stab from dx<=24 kills; D wj+toward passes any guard 24..64 px; armed wj+atk3 at 64-80 kills high/low
  guard; E inv irrelevant; F p1 = p0 (72.28); G no wall tech (lands during the 27-t stun).
- NEXT: rewrite report (done after this line if present), then tech/ demos + run_all, reference climbs.
- tech/: 19 demos + run_all.lua (MAP=maps/blankarmed), 19/19 OK. Refs: step-up t41, tower t64, chimney (8 tiles, armed) t437.
- CORRECTION (facing2): an air attack can turn the player only TOWARD the opponent; a wall jump keeps facing; a hang faces away
  from the wall. Chimney recipe A (from the floor facing the wall, never hanging) works with the opponent anywhere.
- Report rewritten 14:15 with all batches. Remaining: coverage additions for demos; final reply.
