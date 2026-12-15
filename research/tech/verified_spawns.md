# Verified: spawns, respawn rules, spawn camping, leader and room rules

Status: **PARTIAL** (session stopped). Instance 5. Scripts in
`/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/spawns/`,
outputs in `/home/user/eggnogg/.game/inst/5/out/`. Everything under "Measured" was run; everything
under "Not tested yet" was not.

## Spawn manual (for a human player; measured parts only)

- **When:** the opponent comes back exactly **126 ticks (2.1 s) after a real kill** (stab, throw), which is 120 ticks plus the 6-tick world freeze of the kill. (The lab's scripted kill gives 120.) A corpse in the air does not delay it if it lands within the 120 ticks (tested drops up to 80 px).
- **Where:** **64-96 px ahead of you** in your goal direction, on the **centre of a 16-px tile column**, **16 px above the surface** of that column, falling at 2 px/tick. They **land 7 ticks later**, **face you**, and are **unhittable for 15 ticks** (first hittable tick = appearance + 15). They come back armed in the normal case.
- **Only your x counts**, read on the tick they appear (after your own movement that tick, because player 0 updates first). Your height, facing, being in the air, or where you stood at the kill do not matter. Running at 2.5 px/tick shifts the spawn by 2.5 px.
- **Stand on a tile boundary (x divisible by 16) and there are only 2 possible spots: 72 or 88 px ahead, 50/50.** Anywhere else 3 spots: 25% / 50% / 25% (the middle one 80 px ahead when you stand on a tile centre).
- **Near the exit edge they appear behind you:** if (your x + distance) would reach within 8 px of the room's exit edge, they appear 32-48 px behind you instead. Within **72 px** of the exit edge: always behind. **72-104 px**: a mix (probability rises linearly). Farther than **104 px**: always ahead. Ahead spawns never go past the last column before the edge (x = edge - 24).
- **Platforms and walls:** they appear on top of whatever is in that column. A wall, a 1-tile pillar or a raised step: on top of it (even on top of a 6-high wall with only a 1-tile gap under the ceiling). A column with two surfaces (platform over floor, low ceiling block over a tunnel): top or bottom, 50/50. They never appear inside solid tiles; the bottom of a shaft is a valid spot (they can appear inside a shaft).
- **The exact spot is random** (the 3rd random draw of the appearance tick). Changing the kill tick by one tick changes it unpredictably. A human cannot steer it beyond the rules above.
- **Victim inputs at the appearance tick:** hold **up** = hop (vy -2, lands much later); **down** or nothing = drop at +2; **left/right** = slow float down and drift, turning to face the held side; **hold attack** = enters the throw state (state 4) on the first tick, in the air; **hold jump** = jumps again on landing (tick +7).

## Summary table

| Technique / rule | Effect | Input | Window | Diff | Use (fight/speed) | Status |
|---|---|---|---|---|---|---|
| Respawn timer | back 126 ticks after a real kill | - | exact | - | 5/4 | confirmed |
| Spawn placement | 64-96 px ahead, tile centre, 16 px up | leader x | 3 spots (2 on a tile boundary) | 2 | 5/3 | confirmed |
| Two-spot stance | stand at x%16==0: spawn at +72 or +88 | stand still | exact px | 3 | 4/1 | confirmed |
| Behind rule | spawn 32-48 px behind | be within 72 px of exit edge | 72 always / 104 mix | 2 | 3/5 | confirmed |
| Respawn invulnerability | 15 ticks, landing at +7 | - | exact | - | 5/2 | confirmed |
| Respawn hop | vy -2 at appearance | hold up | held on appearance tick | 1 | 3/1 | confirmed |
| Respawn throw stance | state 4 from tick +1 | hold attack | held on appearance tick | 1 | ? | partly (outcome not measured) |
| Spawn on wall/platform tops | appears on any top surface in the column | - | - | - | 3/2 | confirmed (walls, shafts, ceilings) |
| Hazard funnel | spawn slides to the first safe floor after a pit/hazard: one exact spot | stand just before a pit or hazard | 100% one column | 2 | 5/2 | confirmed (placement only) |
| Spike-ball spawn kill | spawn beside a spike ball dies when its invulnerability ends | leader x=988 in ENV hazards | 48/48 | 2 | 4/1 | confirmed, one spot |
| Spawn camping setups | - | - | - | - | - | **not tested yet** (s06 written) |
| Room entry respawn | - | - | - | - | - | **not tested yet** (s07 written) |
| Armed limit | - | - | - | - | - | **not tested yet** (s08 written) |

## Measured details

### Timing (s03_rule section A)
- `lab.kill(1)`: back at tick 120, inv 15, lands 127, vulnerable 135.
- Standing stab on an unarmed victim, gaps 12-40 px: death 2-9 ticks after the press, back exactly 126 ticks after the death tick (world freeze 6 at the death). Gap 44: no kill.
- Throw kills at 80/120/160 px: back 126 ticks after death.
- Standing stab on an **armed, guarding** victim (same height): no kill at any gap 12-44 (blocked). Punch/kick loops of my script did not kill (left to the unarmed agent).
- Airborne corpse killed at 0/16/40/80 px height: still back at 120 (lands in time).

### Which moment counts (B, C)
- Leader moved from 700 to 800 at any tick 1..120 after the kill (including the appearance tick itself): spawn always relative to 800.
- 200 seeds each: standing facing right or left, in the air at y=100 or y=60: identical distributions (824:49 840:99 856:52 at x=760). vx +2.5 / -2.5: same rule applied to x after the leader's own move (762.5 / 757.5).
- Leader x 752: {824, 840} 50/50; 756: 37/50/13 %; 760: 25/50/25 %; 764: 11/50/39 %.

### Distribution (D, s02 predecessor, rng.py)
- 1000 seeds at x=760: 824 29%, 840 49%, 856 22%; at x=752: 824 53%, 840 47%. y always 128 (floor 143.85), landing +7 and vulnerable +15 in all 2000 trials.
- Model: spawn x = 16*floor((Lx + g*d)/16) + 8, d = 16*(4 + 2*r/65535), r = **the 3rd mrand of the appearance tick** (60/60 match from the pre-tick seed; the first two are the per-tick tile animation draws). A 4th draw (rnd5050) picks top-down or bottom-up search in the column.
- Kill tick 0..119 with the base seed: offsets 64/80/96 in an irregular sequence: no human-usable timing rule; only a tick-perfect (TAS) one.

### Behind rule (G, G2), 200 seeds per x
- P0 leader, exit edge 1056: x<=952 always ahead; 954: 6% behind; 968: 51%; 982: 92%; >=984: 100% behind. Matches "behind if Lx + d >= 1048".
- Behind spots: Lx-48..Lx-32 (e.g. Lx=992 -> 952 every time).
- Ahead spots are clamped to x<=1032 (column 31), so for Lx 944-983 the ahead spawn piles on x=1032.
- Mirror (P1 leader, edge 528): x<=600 always behind, 604 88%, 616 51%, 628 12%, >=632 never; ahead spots clamp at x>=552.

### Geometry (s04_geo per ENV, 48 seeds x every 8 px x both leaders)
- walls: spawns on top of 1-, 2-, 3-, 4- and 6-high walls (y = top - 16); on the 6-high wall the head starts inside the ceiling rows and the player ends standing on the wall top in a 1-tile gap. No column is skipped, nobody died, nobody stuck.
- shafts: spawns either on top of the 1-tile pillars (y 32 -> stands at 48 under the ceiling) or at the shaft floor (inside the shaft). No skip.
- ceilings: columns with a ceiling block: top of the block or the tunnel floor beneath, about 50/50 (spawn inside a 1-tile tunnel happens). Platform columns likewise.
- ledges and pits (finished after the stop notice; P0 leader rows read): **pit columns are never used.** When the target column is over a pit, the search moves forward (in the leader's goal direction) to the first floor column after the pit: e.g. in `pits` every leader x from 828 to 892 sends 48/48 spawns to x=984, the first floor tile after the 6-wide pit. In `ledges` leader x 588-636 sends all spawns to x=728 (past the 5-wide pit). Nobody ever spawned over a pit or fell in. Stepped ground: spawns sit 16 px above each step (y 112/96/80/64).
- hazards: mine, spike and water columns are skipped the same way (spawns cluster at x=680, 744 and 968, the floor columns after the hazards). **Exception: the column beside the spike ball (`K`, x~1016): leader at x=988 sent 48/48 spawns to x=1016 and all 48 victims died right after their invulnerability ended** (death recorded on the first tick of the watch, which starts once the victim has landed and its 15 invulnerable ticks are over). A spike ball next to a floor tile is a guaranteed spawn kill. When the leader stood in the water (y 159.9, x 924-956) all spawns went to x=824, about 100-130 px behind it; this case is not understood yet (the leader may have been dead or sinking).
- Practical rule: **you cannot make the opponent appear over a pit, water, spikes or a mine; the spawn slides forward to the next safe floor.** Standing just before a hazard field therefore makes the spawn spot fully predictable (one column, 100%). That is the best camping setup found so far (exact spot, no randomness), not yet tested with attacks.

### Victim input at the appearance tick (F; held from death, pressed on the tick, or pressed 1 tick before: all identical)
- none / down / up+down: vy +2.0, lands +7 in stance (state 1).
- up (and up+left/right, up+jump, up+attack): vy -2.0, still rising at +11.
- left / right / left+right: vx +-0.19, vy -0.25 (float), faces the held side from +1 (left+right acts as right), not landed by +11.
- down+left / down+right: vy +2, drifts, lands +7 running.
- attack held: state 4 (throw) from +1, lands +7 still in state 4.
- jump held: lands +7 and jumps at once (vy -2.6).

## Not tested yet (scripts ready)
- `s05_prim.lua`: stab/fleche/throw reach and aim against armed guards; stab pressed during victim invulnerability.
- `s06_camp.lua`: camping table (policies stab/fleche/throw x 13 victim behaviours, 60 seeds then 300).
- `s07_room.lua` (run with `MAP=<scratch>/lab/spawns/maps/rooms`): room-entry respawn position (code suggests the "behind" check uses the victim's OLD room, so the victim may appear near the entrance, not 160 ahead: check!), freeze/invulnerability, earliest kill after entry, frozen body collision, jump over, edges, living-loser warp threshold, double deaths, killing the leader, end room.
- `s08_armed.lua`: armed respawn limit counting (expect unarmed from the 3rd kill in a room if dropped swords stay).
- Round start (Q7), speedrun clears (Q5), hazard spawns, spawn markers / opponent_spawn: not started.

## Myths and negative results
- "Spawn depends on the leader's height or facing": no (C).
- "Kill timing lets a human choose the spot": no (E), only TAS.
- "The respawn searches for safe open ground": not for walls/shafts/tunnels; any top surface is used, including 1-tile gaps and shaft floors.

## Challenge ideas
- "Two-spot read": stand on a tile boundary, kill the dummy, and be in stab range of the correct spot within 15 ticks of its return, 3 times in a row.
- "Behind you": kill the dummy so that it reappears behind you (be within 72 px of the exit when it returns), then exit the room without being touched.
- "Hop out": as the respawner, hold up at the return and land on the far side of the camper.

## Coverage
- Placement rule: leader x swept every 4 px over the whole room (predecessor) and every 8 px in 3 ENVs; 200-1000 seeds per point at key spots; leader air/facing/velocity tested at one x. Kill methods: lab.kill, stab, throw. Victim inputs: 15 combinations x 3 press timings, one seed.
- Pits, ledges and hazards: P0-leader rows read, P1-leader rows not yet analysed. Not covered: real double KOs, built-in maps.
