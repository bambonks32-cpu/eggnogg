# Verified glitches and collision oddities (EGGNOGG+, lab instance 12)

Status: IN PROGRESS (partial report, updated after every batch).
Scripts: `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/glitches/` (outputs in
`/home/user/eggnogg/.game/inst/12/out/<script>.txt`).

## Early findings (measured)

1. **End-room death softlock** (g6_endroom): if the leader dies inside an end room before touching the pool, both
   players end up dead, parked at y=-100, leader cleared, active room stays the end room, death timers frozen at 119:
   the match never resumes and never ends. Lab arena, lab.kill as cause so far; natural causes being tested.
2. **Wrong-room / room-edge wall lock** (g1_embed, g5_border): a feet point inside a solid tile whose nearest free tile is
   across the room border is held there forever (x=531.5 at the centre room's left wall, 1052.5 at the right ledge),
   gravity accumulates in vy, the player cannot move or jump. A player whose x lies in another room is first clamped
   into the active room and can land in that wall.
3. **Swords that cross the active room's border are deleted** (g5_border D): a loose sword flying from x=1030 to the
   right vanished on the tick it crossed x=1056.
4. **Edge-pinned momentum** (g5_border A): a non-leader holding into the room edge is pinned at x=roomR-8 with vx kept
   (2.07 armed, 2.48 unarmed). If the opponent dies at that moment, the pinned player crosses the border 5 ticks after
   the kill instead of 11-12 from a standstill.
5. Push into walls (g2_push): body pushes put the opponent at most 6 px inside a wall (slide-through then stand up),
   1-2.3 px by walking, jumping on, or lunging; the ejector always returned them to their own side in these tests.
