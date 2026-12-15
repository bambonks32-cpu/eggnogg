# Verified glitches and collision oddities (EGGNOGG+, lab instance 12)

Status: PARTIAL. The session was stopped mid-work. Anything marked "not tested yet" is still open.
Scripts: `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/glitches/`
(outputs in `/home/user/eggnogg/.game/inst/12/out/<script>.txt`). Map: lab arena unless noted.

## 1. Summary table

| # | Glitch | Effect | Recipe / input | Natural? | Use (fight / speedrun) | Status |
|---|---|---|---|---|---|---|
| G1 | End-room death softlock | Leader dies in an end room before touching the pool: both players end up dead, parked at y=-100, no leader, active room stays the end room, death timers frozen at 119. The match never resumes or ends. | Leader enters end room (opponent statued), then dies there. | NATURAL, confirmed in the lab arena: P0 stabs P1, runs into end room 2 and dies there on tick 592 of the run (the mine at x~1408-1424 is the likely cause, not checked). 400 ticks later: both dead at y=-100, timers 119, leader nil (tech/endroom_softlock.lua). Vanilla maps 0-3 end rooms have no hazards before the pool (scan), so on vanilla it is probably forced only. | Softlock (a bug for map makers: never put hazards in end rooms) | confirmed (natural on maps with an end-room hazard) |
| G2 | Border-kill quick revive | Leader takes a lethal stab on the tick before crossing into the END room: he dies in the end room, the opponent (never statued) becomes leader, the active room flips back after the 6-tick hitstop, and the dead ex-leader is respawned at once (7 ticks after death instead of 120), frozen 30 ticks plus invulnerable. The end room's map swords spawn for 7 ticks and are then deleted, along with the ex-leader's dropped sword. | P1 stabs P0 from behind as P0 crosses x=1056 into room 2: g8_endkill table, cells marked "d2" (P0 start x 1022-1043, P1 attack tick 2-11, a window of about 1 tick per start x) | natural (two-player fight) | Fight: the victim is back 113 ticks sooner. The killer gains nothing. | confirmed |
| G3 | Room-edge wall lock | If the feet point is inside a solid tile whose nearest free tile is across the room border, the player is held there forever (x=531.5 in the centre-room left wall, x=1052.5 in the right ledge). They cannot move or jump, and vy builds up from gravity. | lab.place inside the wall at x<=540 (g1_embed), or a player in the wrong room (g5_border C: x 400/520/527/1057/1100 all clamped into the wall and locked) | forced only (no natural route found: body pushes reach 6 px deep at most) | none in play | confirmed (forced) |
| G4 | Swords deleted at the room border | A loose sword that crosses the active room's border vanishes on that tick. | spawn a sword at x=1030 flying right (g5_border D) | natural (throws and drops near an edge) | Fight: a throw toward the border is lost | confirmed (spawned swords only. Real throws not tested yet) |
| G5 | Edge-pinned momentum | A non-leader holding into the room edge stays pinned at roomR-8 with vx kept (2.07 armed, 2.48 unarmed). If he becomes leader (opponent dies) he crosses 5 ticks after the kill instead of 11-12 from a standstill. Jump, slide and attack all start from the kept vx (jump 1.12/1.28, slide 2.0/2.4). | hold right at the edge, opponent dies | natural | Speedrun: saves about 6 ticks per room start | confirmed |
| G6 | Shallow wall push | Body push puts the opponent at most 6 px into a wall (slide through, then stand up inside him), 1-2.3 px by walking, landing on him or lunging. The ejector always sent him back to his own side. No clip-through. | g2_push (3 walls x 4 armed combos x 4 victim inputs x hold/slide/jump-on/attack sweeps) | natural | none (myth: "push clip") | confirmed negative |

## 2. Details

### Embedding / ejection (g1_embed)
- The resolver moves the feet toward the nearest free tile edge by half the distance per tick. Vertical integration is skipped
  while embedded. Floor: 1-5 ticks to get out, usually straight up. At y=160.5 and y>=176 it also moves x 8 px left.
  Ceiling: ejected downward in 0-5 ticks. 1x1 block: out on the nearer side. Placed at the block's midpoint (x 610 vs 612),
  the result flips side. Left wall at x=544, y<=120: popped on top (y 111.8).
- Inputs held while embedded have no effect until the player is free.

### Border (g5_border)
- A: pinned numbers in table G5. "kill p1 while pinned" crossed at tick 5, compared with 11-12 with vx zeroed.
- C: wrong room means a permanent lock (G3). x=1300 (on the ledge top) is clamped to 1048 on the ledge and is not locked.
- E: if the leader dies just past the clamp line, his corpse is pulled back to 1048 with nothing else unusual.

### End room (g6_endroom, g8_endkill, g8b)
- g6: P0 leader in room 2, lab.kill(0) at +0 or +30 ticks: tick 2 both parked y=-100, leader nil, timers 119 forever (G1).
- g8b: a stab from behind, tick by tick (E 7: HP 0, E 8: death in room 2, leader to P1, aroom 2, E 9: end-room swords spawn,
  E 15: aroom back to 1, P0 revived at x=872 frozen and invulnerable, all 4 loose swords deleted) (G2).
- Writing HP=0 alone does not kill. The pending flag from a real hit is needed.

### Map scans (maps/map0-4.lua)
- Map 0: 11 rooms, 5808 px. Map 1 (karate): 7 rooms. Map 2: 9 rooms. Map 3: 11 rooms. Map 4: 1 room, score mode.
- End rooms are big goal pools (ids 9/10). No hazards were seen before the pool in maps 0-3. Map 0 and map 1 have openings
  in row 0, but every floor below them is 96+ px down, so no out-of-bounds over the top looks reachable (not tested yet in play).

## 3. Not tested yet
- Slot overflow: g7_slots.lua is written and never run (fill 12-16 swords, then throw, kill, respawn, a sword recycled in flight; mine with a full pool needs ENV=hazards).
- Same-tick cases (death/landing/pickup/hitstop), L+R and U+D, both players crossing together, a corpse crossing, thrown
  swords crossing, coincident players (normalize(0) returns 0, so there is no push-apart: they stack. Code only), push-apart also
  acts on non-sword things (code: loop over all things with 0x12==0, swords set 0x12=1), top out of bounds, camera.
- Coverage: everything so far was on the lab arena only (no ENV maps), mostly one tick sweep per case.

## 4. Myths / negatives
- Pushing the opponent through a 1-tile wall: does not happen (max 6 px inside, needs >8).
- Writing HP 0 kills: no.

## 5. Challenge ideas (natural glitches)
- G5 "Pinned start": stand pinned at the edge holding forward. The opponent dummy dies at a random tick. Cross the border within 6 ticks.
- G2 "Last-second revenge": a dummy leader runs into the end room. Stab him on the exact crossing tick (1-tick window).
- G4 "Don't lose it": throw your sword so it lands before the room edge, from various distances.

## 6. Lab problems
- `lab.include` only finds files next to the script, so tech/ has its own copy of common.lua.
- `lab.place` without from_y puts the player on the top platform. Use from_y=100 for the floor under platforms.
