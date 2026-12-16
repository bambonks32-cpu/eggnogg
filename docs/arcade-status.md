# Arcade mod: where the work stands

Hand-off note, kept up to date while the work goes on (last update 2026-12-16).
Read this first when picking the work up again.

**Stopped on 2026-12-16** at the user's word ("send me the current mod and stop until i tell
you to finish"). What was sent is a zip of commit `f8909bb`: nineteen rooms, every developer
run replaying, all eleven regression tests passing, and started from the game's own menu in
a clean copy with no test script. Saved after that and not in the zip:

- WATER FOUR (`d2_water`): built, solved (120 ticks), played by hand. It has no door yet and
  is reached only as FIFTH BEEP's next room. With it in, the developer runs were replayed
  (20 of 20); the regression tests were not run again.
- WALL OF FIRE: a draft in `tools/arcade/rooms/wip/` (the builder skips that folder), its
  route still to be written. The measurements for both rooms and the exact next steps are in
  `research/lab/rooms/NOTES.md`.
- The sword duel research of session 2, filed as the agent left it and not yet worked into
  `docs/eggnogg-tech.md` or the SALLE room designs.

To pick up: WATER FOUR's door and WALL OF FIRE (the MINES set), then the regression tests,
then the docs for set 9; after that the WATER set, the movement candidates, the dummy rooms.
To make a zip again: `git archive <commit> mods/arcade maps/arcade_hall maps/arcade_foot
maps/arcade_walls maps/arcade_range maps/arcade_danger`, add a readme, zip it into `dist/`
(a packaging script is still to be written).

## The goal

A single-player training arcade for the Yule mod competition (deadline 2027-01-24 06:59 UTC):
short challenge rooms that teach real fighting and movement techniques, Duck Game style, with
five medal tiers per challenge, instant retry, ghosts to race (developer ghost and the
player's best), a physical hub, bots of rising difficulty. Official Yule API only (FFI is
being removed), base-game look, very polished and juicy.

Order of work: (1) find and measure techniques, (2) write the technique catalogue and design
the challenges and speedruns from it, (3) build the mod, (4) polish, test, package.

## 1. Technique research (step 1): mostly measured, several areas partial

Reports are in `research/tech/`; the lab scripts and test maps that produced them are in
`research/lab/<area>/` (each with a `NOTES.md` saying what is done and the exact next steps).
`research/tech/AGENT_BRIEF.md` is the brief every lab agent worked from (how to use the lab,
depth protocol, report format): hand it to any agent that continues an area.

| Area | Report | State when stopped |
| --- | --- | --- |
| Sword duel | `verified_swords.md` | complete (two sessions; part 1 of the report is session 2, part 2 is session 1 with its 19 techniques and 11 demos). Session 2: the latch stab (up or down held one tick before the attack gives a full-height stab: it kills a middle guard from 40 px on tick 8); the fastest opener for every gap (up to 40 px a standing stab, tick 7; 60 to 80 px a fleche or the glide stab, ticks 23 to 33; from 100 px a flat throw, 38 to 66; across the screen a throw aimed up, 74); frame advantage (after a blocked stab the blocker is ahead by 31 ticks at gaps 16 to 20, down to 26 at gap 40; a whiff 22; a blocked fleche 10; a blocked jump-in 25); the guaranteed punishes (a high or low stab 9 to 13 ticks after a whiff at 50 px; a low stab 5 to 27 ticks into a stun the other player gave themselves; after a press disarm, run in and attack 39 to 43 ticks after contact); no safe pressure (a chain of stabs is not a frame trap); throws (a high stab sends a flat throw from 60 px back and kills the thrower; a slide passes under a flat throw from 60 to 100 px; a fleche always kills a thrower who aims up); ring-outs (a blocked stab pushes the blocker about 18 px); the built-in CPU (it copies the guard height within 2 or 3 ticks and never attacks; press disarm, stay high, go low and stab as the stun ends wins 20 of 20) and the full flip that beats any height copier; near a room's middle the bind winner depends on the half of the room. It corrects some numbers of session 1 and of the i-frames and map-runs reports. 13 passing demos, 12 drill designs with medal ticks (its section S13). Open: a latch before a fleche tap, maps 1 and 4, hazards, crawling or falling targets |
| I-frames, hitboxes, hit rules | `verified_iframes.md` | complete for its scope (two sessions): on flat floor invulnerability, hurtboxes per posture, hit order, hitstop and buffers; then by environment and player slot: a step of one tile is a wall for the lower player (no ground attack reaches up, only jump stabs and air kicks), two tiles are a fortress, the step-down stab (a low stab from 8 px or less from the edge kills at gaps 24 to 46 on tick 10 or 11), tunnels change only jump attacks, walls change short jump attacks and stop the knock; frame advantage for every strike (blocked stab -25 to -30, punch +1 / -16, kick +9 / -17, air kick +22 / -4, blocked jump stab -13, blocked fleche -28); stun in depth (no safe tick, a stunned player cannot block, on open floor walking away beats every follow-up); the corner kick combo (the one true combo: a second strike pressed 10 to 24 ticks after an up kick, second hit on tick 27 at best) and no corner infinite (mashed jump escapes); block punish (a stab at another height 12 / 11 / 10 ticks after the block at gaps 20 / 26 / 36; fails at 30 and 40); a hurtbox timeline for 21 animations; thrown swords against every guard by distance; the bind winner by slot and position (the second player on the left always wins; the first player on the left wins up to the room's middle, then nobody for 16 px, then the second player on the right). Corrections to earlier reports: ducking dodges a flat throw only when it is pressed within about 100 px; a stab pressed early into a respawning body pushes it away (from 30 px only presses 5 to 7 or 11 to 12 ticks after it appears kill); "the left player wins binds" holds only in part of the room. 10 passing demos, 10 dummy drill designs with medal ticks; open list in its section 22 (jump height in a one-tile tunnel, longer wall hangs, follow-ups after a block at gaps 30 and 40, whether the bind switch follows the room or the camera, the advantage after a blocked throw) |
| Cross-game ideas (Smash, Nidhogg, TowerFall, Mario) | `crossgame_hypotheses.md`, `verified_crossgame.md` | 18 confirmed (10 with demo scripts), 6 refuted; open list in `lab/crossgame/NOTES.md` |
| Unarmed and body combat | `verified_unarmed.md` | complete (two sessions): punch/kick ranges, damage, stun and the exit tick, blocking and height mixups, hop-kick lock with its escape and the answer, jump-over cross-up (fastest kill against any guard, armed or not), unarmed against a sword, ring-outs (edge closer than the knock: punch 12, kick 26, hop 30, air kick 22 px), pushing, mine kicks, corpses, karate against swords maps; 10 demos, 13 dummy drills with medal ticks; not swept: strikes at ledges, walls and ceilings, player 1 unarmed against armed |
| Movement | `verified_movement.md` | complete (two sessions): speeds, the jump and its air control, coyote time by every way of leaving a ledge, the landing buffers (and the dead zone of down + jump), slide rules, ceilings and bonks, fall and drift tables for 1 to 10 tiles, edges (the coyote turn-back, saving yourself on a one-tile platform), pits (a pit of 5 tiles falls to one wall jump off its far wall; how deep a fall can still be climbed out of), steps and stairs, the other player as terrain (pushing, the shove off a ledge, the head-bounce double jump), the kick dive (the only fast fall), the fleche leap; no pivots, no faster ground movement than running; nine room designs with measured times and a table of what each technique needs from a room; 16 demos. Open: being knocked off a ledge by a hit, a head bounce over a real pit |
| Walls and vertical movement | `verified_walls.md` | complete: wall jump rule and its three launch speeds (vx 2.00; vy -2.60, -2.05, -1.68), cling, single-wall and chimney climbs (an armed player climbs a chimney without limit), ledges, ceilings, reach grids, demos; open list in its section 8 |
| Slide and momentum | `verified_momentum.md` | run curve (75 ticks to full speed), braking and turning, slide rules and distances, speed sources (none lasts; unarmed running is the fastest sustained movement), pit / step / tunnel costs; open: 1000 px leader run (`lead1.lua` output unread), forced run in duel range, pushes, demos |
| Thrown swords | `verified_things.md` | complete: throw rule (release 15 ticks after the press), 11 aim vectors, flight, bounces (walls x-0.5), ceilings and windows, kill and block boxes, target tables, 14 passing demos; open list in its section 8 |
| Pickups and re-arming | `verified_pickups.md` | complete (two sessions): duck, slide and air pickup radii for both players, what follows a pickup tick by tick (duck: throw released 33 ticks later, 32 through a jump; slide: 35, 34), races for one sword (the earlier press wins, player 0 wins ties), catching thrown swords by phase and by sliding into them (a 39-tick window at 200 px), the volley (release 16 ticks after the catch), the reload cycle by sword spacing (55 ticks at 16 to 24 px), boomerang catch bands for 22 throws by wall distance and which of them allow a second throw, disarm drops (54 px toward the attacker; the victim never gets it back), throws that light a mine (one spot of 2 to 12 px per aim), pickups during landing, hitstop and stun, room changes and `*` tiles, what `apply_sword_snapshot` can do, 11 passing demos. Refuted: the 144-tick fountain and catching its sword, a re-throw from the boomerang at 70 px, a held attack turning into a throw. Open: a third throw in a boomerang loop, duck against slide for one sword, slide catches at other distances |
| Stage hazards | `verified_hazards.md` | complete (two sessions): mine timing and blast field, the mine jump as full tables (52 px high, lands up to 91 px out), mine plus wall jumps (5 and 6 tile walls), mines give no ground speed, water and pit gaps (no coyote time over water), every way of arriving on spikes, spike ceilings by clearance, throws that light mines, blast ring-outs, mine chase, the ball geyser of built-in map 2, level-design tables, 11 room and drill designs with measured times, 11 passing demos; open: jump windows over a resting spike ball, balls on ledges, a second boost from a mine in a platform, head bounce across gaps |
| Spawns and spawn camping | `verified_spawns.md` | complete: respawn timer and placement formula, the seed that picks the spot (for the mod's dummy drills), camping tables against 24 victim behaviours, a spawn-camping manual, room-entry rules, armed respawn limit, round start, 12 passing demos, 8 drill designs with medal numbers; open: mines near a spawn, built-in maps, other window sizes |
| Aerial combat | `verified_aerial.md` | complete (two sessions): air stab, air throw, unarmed air kick (disarms), passive blade, head bounce and pin, anti-air, air against air; then by environment: fall height changes nothing (bounce and kick are the same from 14 to 160 px, and the bounce can miss at top fall speed), the kick dive, a bounce gives the three wall jumps back (head-step climb, 92 px), bouncing off a head in the air, attacks from a hang and after each wall jump (the cling throw beats a high guard 56 to 112 px away), ceilings and shafts (double kick in a one-tile shaft), ledge drops, kick ring-outs into pits, water and mines, air attacks stop air control (a jump with an attack over a 48 px pit falls in), landing frames (stab on the landing tick, jump buffered 9 ticks), kick loop, air steal, empty jump into a low stab, cross-ups, player order, a sword in flight against a jumper; 24 passing demos; open list in its section 13 (5-tile head-step, attacks on stunned or ducking targets, blast against an airborne player) |
| Action cancel matrix | `verified_cancels.md` | complete for its scope (two sessions): about 25 actions, armed and unarmed, by press tick: glide stab, landing stab, slide entries, the recovery and buffer table; then the same in situations (stun keeps a jump pressed in its last 10 ticks and drops an attack; a blocked stab lasts 32 ticks and guards from tick 7; two buffered presses: the attack wins; player 1 behaves like player 0; left+right is right, up+down is down), in environments (walls, ledges, pits, mine launch; a stab into a wall lasts 35 ticks; a fleche started 10 to 60 px before a pit ends in it), in the real freezes (a kill: presses on death ticks 1 to 7 act on tick 7; a room entry: an attack pressed in entry ticks 1 to 30 is an air throw on tick 30), a fall attack lock (after leaving an edge, attack is held back until fall tick 6), a last-moment trade (your own stab two ticks before you would die is a double kill), hit tables for 12 actions against every stab height and unarmed strike, and chains for speed over 600 px: nothing beats plain running (unarmed 2.51 px a tick, armed 2.10, best slide loop 2.09, fleche chain 1.93, stab loops about 1), and armed the only gain is to throw the sword away first (271 against 286 ticks); 29 demos; open: the code behind the fall lock and the stun drop was not read, the 1-tile ceiling result is doubtful, no matrices for 3-tile ceilings, shafts, water, spikes or the end room, hit tables cover one gap each |
| Glitch hunt | `verified_glitches.md` | complete (two sessions): 12 findings and 10 refuted ideas. Confirmed: the ledge spawn kill (a spawn 8 px from a drop is pushed in by one strike while still safe; it happens in the room the karate map starts in), a trade at different heights erases the lead (both back after 132 ticks, nobody has the GO), a leader killed on the tick it crosses any border is back after 7 ticks, swords vanish at room borders (real throws, and everything left in the old room), an air throw 1 to 8 px from a wall kills the thrower, the respawn search and where it fails (only on custom maps), nobody can stand on a roof, a full thing pool recycles the oldest sword, the built-in CPU as a perfect height guard and the five ways to kill it, the end-room softlock; refuted: corner clips (0 of 4,312 bodies, 0 of 256 swords), swords through a one-tile wall, respawns inside walls on built-in maps, a failed throw with a full pool; 9 passing demos; open list in its section 12 (about 90 predicted ledge-spawn spots on the built-in maps, 2 rooms checked in the game) |
| Full-map speedruns (built-in maps) | `verified_mapruns.md` | finished for this round (greedy planner, not proven optimal): a map atlas in words and numbers; terrain-only runs of CLASSIC (1196 ticks unarmed, 1314 armed) and BUBBLE BATTLEFIELD (1618), runs against an idle opponent and against the CPU on CLASSIC (1477, 1395) and COMBAT CAVERNS (920, 946), SWORDSKETBRAWL to 7 points (2006); opening kills on every map; the slide under a standing guard (4 to 7 ticks); 10 demo scripts. Findings that bind the mod: a player leaves a room only as the leader, so every map needs an opening kill (or the mod makes player 0 the leader); frames drawn between ticks use the gameplay random numbers, so respawn places depend on frame timing unless the generator is set before every tick (the mod does that in a run); routes against an opponent mostly hold on one seed only (COMBAT CAVERNS against the CPU holds on all 30); maps 3 and 4 still vary between identical runs. Open: THE BIG STINKY (no full route), BUBBLE BATTLEFIELD against an opponent, the source of the leftover variation |
| Map package capabilities | `map_capabilities.md` | room graph, variable rooms, custom tiles, sword targets, springs, removable gates, respawn markers, state restore all work; open: 200-seed respawn check, goal tiles (`m08` not run), horizontal exit lock, 17-room limit |
| Web research | `web_tech.md` | v3; six itch.io pages rate-limited, YouTube / speedrun.com / Reddit / madgarden.net blocked from the session (section 10 lists URLs; first video to watch: "EGGNOGG+ Tutorial and Techniques") |
| Decompilation digests (from reading code; the hypotheses the lab tests) | `decomp_movement.md`, `decomp_things.md`, `decomp_flow_ai.md` | complete |
| Duck Game arcade structure | `web_duckgame.md` | complete |

Findings that shape the design (details in the reports):

- A sword held still kills: mid beats a high or low guard on contact, high and low kill each
  other, equal heights just touch. Stabs are blocked by a matching guard height.
- The fleche is a cancelled throw wind-up; a press-disarm needs attack 2 to 8 ticks after
  starting to hold up or down; whiff-punish and parry windows are tabulated.
- Unarmed: punch at 22 px or less, kick beyond; a repeated hop kick out-paces its own stun.
- Head bounce squashes the victim (no guard for 15 ticks); an unarmed jumper can catch a sword
  flying at it; jumping 8 to 12 ticks before a mine blast within 12 px gives a double-height
  jump that is survived.
- Respawn: 120 ticks after death, 64 to 96 px in front of the leader, 15 ticks of
  invulnerability (44 after a room entry); map respawn markers decided the place in every
  trial so far.
- The game is deterministic given the random seed and the native tick; turning sound on or
  off does not change the random stream.
- Height decides a duel: from one tile below no ground attack reaches up (only a jump stab
  does), from two tiles nothing does, and the upper player's low stab from the edge kills on
  tick 10. The one true combo is a second strike on a kicked victim whose back is to a wall;
  on open floor every follow-up can be walked away from. A stab pressed too early into a
  fresh spawn pushes it away instead of killing it.

More findings worth a challenge each: the glide stab (release the direction and press attack
on the same tick at full run: an instant stab at 4.59 px/tick), the 1-tick landing stab, the
3-wall-jump climb, front catches and volleys of thrown swords, the mine jump, the press
disarm, the hop-kick lock, the head-bounce pin, slide pickups that keep speed.

Known traps: the lab's `up`/`down` names versus Yule's `CMD_UP`/`CMD_DOWN` constants differ
(the lab's "down" is bit 0x10, which is what a real DOWN key press reports); a player moved
with `lab.place` keeps its sword hitbox at the old spot (park opponents unarmed); the API's
`state_id` reads 1 for both stance and stab, so tell actions apart by sprite (stab 3/1/0,
fleche 5, wind-up 16); `lab.reset()` does not restore the second random generator; the lab
arena's middle room has a block at x 608 and a step from x 960, use `ENV=flat` for clean
measurements; never put a hazard in an end room (softlock).

## 2. Catalogue and challenge design (step 2): written, to be proven room by room

- `docs/eggnogg-tech.md` is the technique catalogue: every measured technique with what it
  does, how, its window and a difficulty from 1 to 5, in twelve sections (written from the
  reports' summary tables; the reports hold the full tables).
- `docs/arcade-challenges.md` is the content design: the rules in one page, how a room
  teaches (the card, a teacher with its buttons shown, then the run, then the medal), the hall
  with doors of three rooms each, about sixty rooms in nine wings (FOOTWORK, WALLS, THE
  RANGE, DANGER, THE SALLE, FISTS, THE CAMP, THE LONG RUN, SPARRING) each with its idea and
  its tight part, dares, hat-tricks, a cellar for the one-tick rooms, the speedrun
  categories, a table of which room holds which technique, the feel of every moment, and
  the order of building. Races only: no score attacks.
- A room is only accepted when the solver's run uses the technique the room is about
  (look at its trace picture). Rooms that fail that are redrawn or dropped. So far the
  twelve rooms of FOOTWORK and WALLS went through this: nine came out as designed, three
  were replaced (LEDGE KICK measured as no gain over a plain jump, and THE LIP and LOW ROAD
  went with it; THE DROP, FOUR TILES and UP AND OVER took their places), and two were
  corrected because the solver's line showed a flaw (an egg that made LEAP OF FAITH's
  3-tick jump a 2-tick one; a route in UP AND OVER that missed the far wall's top egg).

## 3. The mod (step 3): the core loop works, content and polish to come

Files (the head of `mods/arcade/main.lua` lists them): `lib/game.lua` is the only file that
calls `mod.game` (official API, no FFI); `lib/arcade.lua` is the flow; `lib/hall.lua` the
hall; `lib/things.lua` the objects of a room (eggs, the cup, what a mine's flame pops); `lib/tape.lua`,
`lib/store.lua`, `lib/ghost.lua` runs and their storage; `lib/fx.lua`, `lib/hud.lua`,
`lib/draw.lua` what is drawn; `lib/sound.lua` what is heard; `lib/dev.lua` the scripted
test driver (inert in a shipped copy). `tools/arcade/build_map.py` packs the room files in `tools/arcade/rooms/*.txt` into
the maps `maps/arcade_<wing>/` and the room table `mods/arcade/lib/rooms.lua`;
`tools/arcade/build_art.py` draws the mod's sheet and the maps' own tiles from text;
`tools/arcade/solve.py` finds each room's developer run.

Rooms built (developer run in ticks, found by the solver; all twenty replay in a newly
started game; the twentieth, WATER FOUR 120 of the MINES set, has no door yet): FIRST STEPS: THE LINE 91, HURDLES 252, FIRST STEPS 202. EDGES: LEAP OF
FAITH 258, DOWNHILL 190, THERE AND BACK 224. WALL JUMP: WALL JUMP 101 111, THE WELL 307,
THE TOWER 367. HIGH PLACES: THE DROP 131, FOUR TILES 131, UP AND OVER 216. THROW 101:
SKEWER 49, RELOAD 178, HIGH AND LOW 90. SPIKES: SPIKE CARPET 264, THE JAWS 304, IRON
MAIDEN 234. MINES: FIFTH BEEP 129. Every one has its door in the hall: twelve on the
ground floor, seven upstairs (THROW 101, SPIKES, MINES).

A room's `next:` may name a room that is not built yet: the builder says so and leaves it
out, so the result offers the hall and not a room that does not exist.

What works, each checked in the game:

- Menu entry ARCADE starts a match on the companion map and boots into the hall. A door (UP)
  leads into a room behind a cover; on entering, the room's card is shown and its teacher
  plays the room; a press makes the room the player's; the game is held until the first
  press after that; the clock counts game ticks; eggs and the cup end the run; the medal
  (a coloured sword) falls and sticks in the floor; jump = again, attack = next room,
  down = back to the hall, left and right = the ghost to race.
- The result (`lib/hud.lua` `result`): the time, the medal's name between two of its
  swords, the best time or what was gained on it, the next medal's time, what can be
  pressed (the buttons as the game's own pictures) and the ghost that is raced. A shade
  comes down behind it and thins out towards the floor, and the view settles so that the
  player's feet are in the lower fifth of the picture: the result is readable over any
  wall and never lies on the player (before, a finish near a room's top put the time on
  the player's head, and the walls of the `walls` wing made the small lines hard to read).
- The ghost to race is a choice of three, made on the result with left and right: the
  player's own best run, the developer's run (`mods/arcade/dev/<room>.txt`, in a pale
  rose), or none. It is one choice for all rooms, kept in the mod's storage
  (`hall.ghost`). The ghost just chosen runs the room once more to be watched: the result
  makes way for the ghost's clock, the view goes to the room's start (the ghost waits for
  it, half a second at most), follows the ghost to the end, and comes back. Any button of
  the result still works meanwhile. (`tests/d14_choice.lua`.)
- The card and the teacher (`lib/arcade.lua` "the teacher", drawn by `lib/hud.lua`): first
  the whole card (name, goal as pictures, five medals with times, the best time), with the
  view moved so the player stands between its bars; then the card draws back to two thin
  strips and the player's own character plays the room's first finishing route live
  (`teach` in `rooms.lua`, a tape recorded by the solver). The buttons it holds float over
  its head (lit while held, a short afterglow, a one-pixel hop on the press), a paler copy
  stays hanging where each jump or attack was pressed, and the upper strip shows the
  room's tip (`tip:` in the room file; `{jump}`, `{down}` and the like become the game's
  own pictures). Card and teacher take turns; any press goes back to the room's first tick.
  The card is drawn over the cover, so the room changes behind it.
- The hall (`lib/hall.lua`, room file `tools/arcade/rooms/hub.txt`): one door for every
  room, in bays of three under a hanging sign with the set's name; a plate over each door
  shows the medal won behind it; standing at a door shows the room's name and best time. A
  set that is still shut has chains and padlocks across its doors and says how many medals
  are missing (set 3 opens at 3, set 4 at 6). Leaving a room brings the player back out of
  its door; a new medal is thrown up onto its plate there (a better one knocks the old one
  off); a set's chains break when the player first walks up to it with medals enough. What
  the hall has shown is kept in the mod's storage, so neither happens twice and neither is
  missed if the game was closed in between.
- The hall has floors (27 doors and more do not fit one room). A floor is one screen high:
  nine rows of air over its floor row, the next floor's slab right above. The ground floor
  holds FOOTWORK and WALLS, the one above THE RANGE and DANGER (THROW 101 and MINES so far,
  both at 8 medals for now). A stairwell (`U` in `hub.txt`, a tile like a door: an open arch
  with a flight of steps) stands at the left end of every floor. UP there leads a floor up,
  DOWN a floor down: the player is put at the other floor's stairwell at once and the game
  is held for 14 ticks while the view glides there (fast at first, arriving softly), with
  dust at both ends and four steps up or down a chord. The stairwell's plate shows the
  arrows that lead somewhere; standing at it shows what the floors above and below hold
  (the `floorN:` lines of `hub.txt`). The view stays on the player's floor and ends at the
  rock that ends the floor (`floors` in `rooms.lua`, measured from the room file). A player
  who leaves a room comes out of its door, on its floor. NEW DOORS OPEN has an arrow when
  the set that waits is on another floor. Checked in the game: up, down, UP held all the
  way to the stairwell (one flight), a locked and an opened set upstairs, medals and chains
  shown on the floor they belong to.
- The hall's doors, plates, signs and chains are not drawn by the mod: they are tiles of the
  hall's map with a sheet of their own (a v2 map's `tileset`, see MAP_FORMAT.md), so the
  game draws them behind the players. The mod draws only what changes (medal swords, chains
  and padlocks, writing), kept clear of where a player on the floor can be. Measured in the
  test game: such tiles are multiplied by the room's first colour (so they are drawn in
  greys), a sprite larger than its cell is centred on the cell, `offset_y` counts upwards,
  and both tile layers lie behind the players.
- A run is its tape: the buttons held on each tick. The mod reads the devices itself (both
  players' keys and controllers drive the one player), hands the game exactly that mask, and
  reseeds the game's random numbers before every run tick, so a tape played from the room's
  first tick is the same run (`tools/arcade/tests/d7_tape.lua`: 0 differences).
- The rooms lie in several small maps ("wings": `hall`, `foot`, `walls`, `range`, `danger`), each one wide room in
  which its chambers are sealed in rock at places that never change
  (`tools/arcade/places.json`). The mod knows a map by its size (128 cells minus the wing's
  number wide). Entering a room of another wing starts a match on that wing's map under the
  cover, which the game does within one tick. One huge map was tried first and dropped: the
  game visits every cell of the map on every tick (about 21 ns a cell: 0.41 ms a tick at
  256x64 cells against 0.12 ms for a wing).
- A room's first tick is the same in every session, whatever was played before
  (`tests/d12_start.lua`): entering a wing saves the map once after its colours have faded
  in (both players in sealed closets), and every room entry loads that state, places the
  players on the room's marks and lets 8 ticks pass, each with its own fixed seed. So a tape
  recorded in one session is the same run in any other (`d7_tape.lua` run twice, the second
  time with `KEEP=1` after playing other rooms first).
- Eggs pop when the player's body touches them, or the sword in the hand (the line from
  the hand to the end of the drawn blade, 4.5 px past the point the game kills with), or a
  sword in flight (the way it came on that tick and 6 px ahead of it). A wall between the
  sword and the egg stops it. The room hash contains a rules number (`RULES` in
  `build_map.py`): raise it whenever a rule changes what a tape does, and every stored run
  is forgotten.
- A mine's blast pops the eggs its flame touches, on the tick it blows (`in_flame` in
  `lib/things.lua`). The flame is the game's own picture, measured on screenshots: a ball
  of 25 px around the middle of the mine's tile and a column on top of it, 9 px to either
  side and 58 px high. The mod learns of a lit mine from `mod.game.entities` (a thing of
  type 4 at the tile's middle, from the tick it lights to the tick before the blast) and
  of the mines' places from the room file. An egg 24 or 40 px over the floor above a mine
  goes, one 56 px up stays (by one pixel: do not hang eggs at 48 or 56 px unless the body
  is meant to take them).
- Swords lie in rooms (`*` in a room file: a sword on the floor under that cell). The game
  has 13 places for loose things in a whole map, so a wing with swords has a sealed store
  of them (its "armory": real `*` cells in the wing's margin, as many as its fullest room
  wants), and on every room entry and every retry the mod moves as many as the room wants
  to its marks and puts the rest away (`game.place`, with `mod.game.sword_snapshot` and
  `apply_sword_snapshot`: moving a sword that exists keeps it drawn and working; one made
  in an empty slot is real but never drawn, so none is ever made). A sword thrown or left
  lying is gone or back in place at the next try. A room can also start with swords at
  the player's feet and with the player off the middle of its cell (`pile: 2` and
  `start: -3` in the room file, in pixels: a sword 2 px right of the start, the start 3 px
  left of its cell's middle). HIGH AND LOW needs both: its eggs lie on the measured paths
  of two throws, with 1.7 px to spare, and a throw creeps the thrower 2.9 px forward.
- A throw after a throw (`research/lab/aim/NOTES.md`, measured for HIGH AND LOW): the
  pickup can happen 20 ticks after a sword leaves at the earliest; down + jump pressed up
  to 9 ticks before that and held is taken then, while a short tap before it comes out as a
  jump; the next sword leaves 52 ticks after the last. A flat throw made straight after a
  duck pickup leaves dead level and flies 5 to 7 px lower than the usual one (the
  "duck-flat throw", new in the catalogue).
- Eggs under the clock: in a room whose view stands still, an egg in the top two rows
  between columns 5 and 9 would be hidden by the clock for the whole run. HIGH AND LOW's
  first version had two. `build_map.py` now names every such egg when it builds (also
  under the count of eggs and the best time in the top corners).
- A room just larger than the screen does not scroll (`still_view` in `build_map.py`,
  `view` in `rooms.lua`): 16 cells wide instead of 15, or 11 high instead of 10 (12 where
  nobody can stand on the bottom row). The view leaves out half a cell of each side wall,
  the ceiling row, and the bottom row too in the 12-high case, and stands still. Before,
  such a room followed the player by a cell, which hid RELOAD's lower floor and its sword
  at the start. Three older rooms (FIRST STEPS, THE WELL, FIFTH BEEP) stand still
  vertically by the same rule. (The hall's view stands on the player's floor instead.)
- Developer runs are found by search, not played by hand (`tools/arcade/solve.py`, the
  search itself is `solve.lua` running inside the game). A room file carries a rough route
  (`route:` lines: "right until col 6, right jump for 2, right until land ..."); the solver
  plays it, then tries thousands of small random changes to the buttons, each played in the
  game from the last kept moment before the change (about 4500 ticks a second). Until a run
  finishes the room, a change stays if it gets closer to the next egg; after that, if it is
  faster, or as fast with fewer button changes. Results: `tools/arcade/dev/<room>.txt`
  (hash, ticks, tape, the route's own time) and the developer's ghost
  `mods/arcade/dev/<room>.txt`; `build_map.py` takes the developer medal's time from there
  (the found time plus 4%). `solve.py --check` replays every developer run in a newly
  started game against its ghost file. The search also starts from the run it found last
  time and, after a room was changed or moved, from its last version's run. It does not
  leave a wrong idea by itself: a route must carry the right one (UP AND OVER stayed 37
  ticks slow until its route jumped from the ledge's edge).
- Best runs persist: time and tape in `mod.storage` (forgotten when the room's layout hash
  changes), the ghost as a pose file `mods/arcade/ghosts/<room>.txt`. The ghost is drawn by
  the game itself: the idle second player is posed as the recording around each frame
  (and is itself again before every tick: a script, like the game, only ever meets it in
  its closet).
- Sounds (`lib/sound.lua`), with no sound files: everything is played on the game's own
  synth through `mod.audio.play_sfx` with the built-in ids, in the voices the game itself
  uses (the tone of its jump, the hiss of its slide, the thud of its landing, the ring of
  its swords). Eggs climb a scale, the last egg always on the same top note; drops ring in
  the cup; a finish is a thud and two notes, then the medal's sword rings into the floor
  and the medal plays its notes (more and higher the better its colour, the top note again
  an octave up for a new best); a medal's time passing is one low note; the hall's doors
  tick like menu entries, three notes to a set; chains rattle and snap; a card's letters
  tick and its medal swords ring; a step of the ghost choice is a note of the menu's
  cursor. Notes are played one after another (the synth's voices
  add up and clip), small things on the sword's ring (the one voice with a loudness).
  Checked by recording: `tests/d13_sounds.lua` plays every sound and logs it,
  `tools/arcade/check_sounds.py` finds each one in the recording (290 logged, all there,
  no sample at full scale in 69 s). Nobody has listened to them yet: they are designed
  from measurements and need ears.
- The hall says NEW DOORS OPEN when the medals are enough for a set whose chains are still
  on: after the medals in sight have gone up and a beat of nothing, on every visit until
  the player has walked to the set. (Found by the sound test: it used to be said only when
  no medal at all was left to hang, so three wins in a row, with the first room's door out
  of sight, opened a set without a word.)
- A run cannot be paused: after the pause menu (Escape), the mods menu, or the game's bare
  pause key (F10), the room starts over. The menu button (P, or Start on a controller) in a
  room: tap = start over, held 40 ticks = back to the hall; in the hall it is the game's own
  pause. F5 restarts the match and lands in the hall again. Quitting to the title (Ctrl+Q or
  the pause menu's QUIT) switches the Arcade off; it starts cleanly when launched again.
- Holding the menu button is seen as well as heard: from its tenth tick the cover that
  will close over the room leans in from its corner (`fx.lean`), and closes from where it
  leans when the hold is long enough; let go, it falls back open. Before a run, a line at
  the foot of the picture says what the button does (MENU: AGAIN, HOLD: HALL). It comes
  only to a player who waits (half a second, then it fades in), so a quick retry never
  sees it flash, and its shade is 11 px high: a player standing on the bottom row of the
  picture (HIGH AND LOW, FIFTH BEEP) is clear of it.
- Found while testing that: a hold that lasted until the hall was on the screen (about a
  second and a half) opened the game's pause menu there, because in the hall the button
  is handed to the game. It is now the game's only after it was let go once.

Facts about Yule and the game found on the way (not in the docs, or different from them):

- `mod.on_tick` / `on_tick_post` also fire in every menu, the pause menu included (once per
  menu update), not only during play. The Arcade does nothing unless the UI state is `game`.
- What a mod draws in `on_frame` lies on top of the pause menu, so nothing is drawn there.
- Simulating ticks (`simulate_ticks`) plays all their sounds at once and a mod cannot mute
  the game's own sounds: 300 ticks in one go is a clipped burst. So nothing is simulated
  during play (ghosts are files, the start countdown is ended through `apply_snapshot` with
  `start_countdown = 0`). Simulation remains a build-time and test tool.
- The game plays a loud boom whenever the active big room changes (also at match start).
- `start_match(selector)` switches to another map within the same tick, from a tick hook, a
  frame hook or a menu callback. A new match fades its colours in over about 32 ticks. Maps
  have no names in the API, only places in the game's list (built-in ones first, then the
  installed ones by `sort_order`, name, folder).
- Random numbers that only decide looks (particles, tile decoration, some sounds) have seeds
  of their own that are not part of the saved state and that `set_rng_seed` does not set;
  Yule keeps them apart for its rollback netcode. Play never reads them. Starting a match
  draws a few values from the play seed (tile decoration flips), so the mod seeds it first.
- Default keys in this version: player 1 WASD, B attack, V jump, P menu; player 2 cursor
  keys, period attack, comma jump, no menu key; controllers: button 2 attack, 0 jump, 7 menu.
  The README's Space, Shift and Ctrl are not bound. Ctrl+Q leaves to the title, F5 restarts
  the match, F10 is a bare pause.
- `mod.ui.draw_sprite` enlarges a sprite by one factor only: its `scale_y` is ignored,
  because Yule passes both factors to the game's `turtle_set_scale`, which takes a single
  number (the game has `turtle_set_scalex` / `turtle_set_scaley` for the other case). So
  the mod builds rectangles from squares and never squashes a sprite (`lib/draw.lua`).
  Worth reporting to Loaf.
- `mod.audio.play_sfx`'s built-in ids are the game's own synth functions and take
  parameters (`pip {pitch, duration}`, `noise {freq, duration}`, `thump {freq}`,
  `sword_ching {pitch, tone}` and six more): measured voice by voice in `docs/yule-api.md`
  6.9. The synth has 12 voices and no headroom; only the ching has a loudness (its
  `pitch` option is in fact the level). **`play_sfx("warble")` silences the whole synth
  until the game is restarted** (the game's function expects a pointer). Worth reporting
  to Loaf.
- A player's picture is centred on its `y`: a standing player's `y` is 0.15 px above the
  floor's top edge and its feet are drawn 7 px into the black of the floor. The box swords
  hit (y-9 .. y+7) is the picture's cell, give or take a pixel.
- UI state names seen: `game`, `options_paused`, `mods` (reachable from the pause menu),
  `main`, `main_initial`, `pregame`, `options`, `remap1`, `remap2`, `error`.

How to test: `tools/arcade/run.sh <script> [instance] [timeout]` (builds the map, installs
mod and map into the test game, runs the script, collects its output and screenshots).
`KEEP=1` keeps the saved runs of the run before, `AUDIO=file.wav` records the sound. Scripts
are in `tools/arcade/tests/`: `d4_slice` (the loop: hall, door, runs, back, the medal going up), `d6_ghost` (a ghost changes nothing),
`d7_tape` (tape = run, storage, ghost file; run twice, the second time with `KEEP=1`),
`d8_noise` (how loud a tape played under the cover is), `d9_keys`, `d10_pause`, `d11_quit`
(real key presses and mouse clicks through xdotool: `dev.real()`, `dev.keys(...)`,
`dev.wait_frames(n)`, `dev.snap(name)`), `d12_start` (a room's first tick after different
ways of getting there), `d14_choice` (the result's buttons, the ghost choice and its
watched replay, the menu button held into the hall; run twice, the second time with
`KEEP=1`; it ends with ALL OK or a count of BAD lines), `d13_sounds` (every sound once, logged; run it with `AUDIO=` and
give the recording and the output to `tools/arcade/check_sounds.py`, which also draws the
spectrogram with `--picture`; put `music_volume=0` into the test game's
`mods/modframework.cfg` first), `check_dev` (every
developer run replays; also `tools/arcade/solve.py --check`), `trace_dev` (a picture of
every solved room, whole, with the developer run's path, its button presses and what
popped each egg: `.game/inst/0/shots/trace_<room>.png`).
Offline: `luajit tools/arcade/test_tape.lua`, `luajit tools/arcade/test_ghost.lua`.

Writing a route for the solver, learned the hard way: a direction held toward a wall in
the air makes the player hang on the wall and never land (release it before the wall and
use `wait until land`); a step one tile wide is overshot (the player ends on the next
step's face); letting go of the direction at full speed slides 15 to 20 px; `dev.wait(n)`
in a test script runs ticks with no buttons, it does not keep what `dev.set` set.

Next, roughly in this order (`docs/arcade-challenges.md` section 8 has the plan): the other
rooms of THE RANGE and DANGER (the trick shots, OUT OF HAND, SPIKES, the two other mine
rooms); a ghost's thrown swords (a ghost is only a body so far); dummy
drills (with the spawn seed); bots; full-map speedruns; dares, hat-tricks, the cellar.
Small things seen and not yet done: in the hall a door's name can lie over the glow of the
lamp next to it (the third door of a bay).
For the hall: more of a room than a wall of doors (its walls are bare), and map particles
(v2 maps can define their own, drawn by the game; the test game has the feature, not yet
tried).

Design decisions taken so far (not yet shown to the user for confirmation): the rooms in a
few small companion maps (wings), each chamber sealed in rock; the unused player parked in a
sealed closet; a run starts held and begins on the first button press; timer in ticks;
medals drawn as swords (the only coloured things in the base game); HUD text white and grey
only; five medal tiers from a developer time (1.0, 1.1, 1.3, 1.75, 2.6 times it); one door
per room instead of one per set, every room of an open set open at once, sets 3 and 4 at 3
and 6 medals; the rooms that replaced the dropped ones; the teacher is the player's own
character playing live (not a ghost) and shows the room's written route, which is close to
the best medals in the simplest rooms; a tip in words on every room; sounds played on the
game's own synth, with no sound files and no volume setting of the mod's own; the ghost
choice lives on the result screen (no settings menu), is one choice for all rooms, and
the developer's ghost can be raced and watched from the first finish on (the design had
it locked until gold: dropped, because showing how a room is done is what the ghosts
are for); a shade behind the result; the button is called MENU on the screen (the game
itself never names it; Yule calls it CMD_MENU, the default key is P); a blast pops what
its flame is seen to touch (not everything in its kill radius); FIFTH BEEP as a column of
eggs over the mine instead of a ledge to reach; the order of THE RANGE (RELOAD moved up
into THROW 101, set 7 renamed OUT OF HAND, THE FOUNTAIN dropped); RELOAD with two floors
and one sword to pick up instead of four in a row; one-screen rooms with a still view
that cuts into their ring of rock; the hall as floors of two wings each, joined by a
stairwell at the left end (UP and DOWN there, no walking up steps), and sets 5 and 9
opening at 8 medals; HIGH AND LOW with two fans of eggs (lob and high) and one spare
sword instead of three fans and two; the hint about the MENU button shown only after
half a second of waiting; a room's card showing up to 16 eggs (it stopped at 8).

Open product questions for the user: the mod's name; whether an online leaderboard is wanted
for the competition build (`mod.http` is GET-only and a server is needed) or shareable ghost
codes are enough; whether to ask Loaf for a silent `simulate_ticks`, and to report to him
the `scale_y` bug of `mod.ui.draw_sprite` and the `warble` call that silences the synth.
