# Arcade mod: where the work stands

Hand-off note, written when the session of 2026-12-15 was shut down mid-way. Read this first
when picking the work up again.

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
| Sword duel | `verified_swords.md` | complete: 19 techniques, 11 passing demo scripts; open: stab against a flying sword, one-tile platform duel, built-in maps |
| I-frames, hitboxes, hit rules | `verified_iframes.md` | flat floor measured (invulnerability, hurtboxes per posture, hit order, hitstop, buffers); open: walls, steps, ceilings (`t11_env.lua` written, not run), stun buffers, player 1 as attacker, demos |
| Cross-game ideas (Smash, Nidhogg, TowerFall, Mario) | `crossgame_hypotheses.md`, `verified_crossgame.md` | 18 confirmed (10 with demo scripts), 6 refuted; open list in `lab/crossgame/NOTES.md` |
| Unarmed and body combat | `verified_unarmed.md` | partial, flat karate arena only: punch/kick ranges, damage, stun, blocking, hop-kick lock; open: air attacks, slide as attack, pushing, ledges, hazards, corpses; rerun `b4.lua` (fastest front kill) |
| Movement | `verified_movement.md` | flat ground measured (speeds, jump, coyote 6 ticks, 10-tick landing buffer, slide, turnaround, slide cancel); open: pits, ceilings, falls, everything involving the opponent |
| Walls and vertical movement | `verified_walls.md` | wall jump rule and launch speeds, cling, single-wall climb heights (3 jumps, 72 px at most); open: `cling.lua`, `resets.lua`, `ledges.lua` written but not run, ceilings, reach grids |
| Slide and momentum | `verified_momentum.md` | run curve (75 ticks to full speed), braking and turning, slide rules and distances, speed sources (none lasts; unarmed running is the fastest sustained movement), pit / step / tunnel costs; open: 1000 px leader run (`lead1.lua` output unread), forced run in duel range, pushes, demos |
| Thrown swords | `verified_things.md` | half: throw rule (release 15 ticks after the press, hold from +6 to +14), 11 aim vectors, flight, kill and block boxes, throw-versus-target matrix; open: bounces (`b5_bounce.lua` not run), room borders, other environments, target-practice table |
| Pickups and re-arming | `verified_pickups.md` | pickup ranges and timing, catch windows, volley, disarm drops, mine-launched swords; open: races (`p60_race` output unread), player 1, throw-slide loops |
| Stage hazards | `verified_hazards.md` | mines (fuse 44 ticks, kill 24 px, push 32 px, mine jump window), spikes (kill only on landing or rising into them), spike ball, water, pits, hazards of all five built-in maps; open: thrown sword onto a mine (`h14_throwmine.lua` not run), pushing the opponent into hazards, demos |
| Spawns and spawn camping | `verified_spawns.md` | respawn rule measured (126 ticks after a real kill, 64 to 96 px ahead of the leader, tile-centred, edge and geometry rules, victim inputs on return); open: camping success table (`s06_camp.lua`), room-entry rules (`s07_room.lua`), armed respawn limit, hazards, map spawn markers |
| Aerial combat | `verified_aerial.md` | flat ground, player 0 jumping: air stab, air throw, unarmed air kick (disarms), head bounce and pin, anti-air, air against air; open: walls, ledges, ceilings, landing follow-ups, demos |
| Action cancel matrix | `verified_cancels.md` | done for about 25 actions, armed and unarmed, flat floor, opponent far, player 0: glide stab, landing stab, slide entries, buffer table; open: situation scripts (stun, hitstop, respawn, duel range, player 1) and the other environments need rerunning |
| Glitch hunt | `verified_glitches.md` | 5 confirmed (end-room death softlock, early revive on the crossing tick, swords vanish at room borders, edge-pinned head start), 1 refuted; open: thing-slot overflow (`g7_slots.lua` not run), same-tick cases, out of bounds |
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

## 2. Catalogue and challenge design (step 2): not started

To write: `docs/eggnogg-tech.md` (every verified technique with recipe, window, counter) and
the challenge list (families: movement sprints, wall climbs, slide courses, throw targets and
trick shots, duel drills against a scripted dummy, disarm, parry, spawn camping, hazards and
mine jumps, bot ladder, full-map speedruns). Medal thresholds from a developer time D found by
scripted runs: roughly 2.65 D, 1.75 D, 1.29 D, D, and a top tier near the scripted optimum.

## 3. The mod (step 3): skeleton only

- `mods/arcade/lib/game.lua`: the only file that calls `mod.game` (official API).
- `mods/arcade/lib/ghost.lua`: run recordings packed into text chunks that fit `mod.storage`
  (values are strings of at most 255 bytes; no tables). Test: `luajit tools/arcade/test_ghost.lua`.
- `mods/arcade/lib/arcade.lua`, `draw.lua`, `dev.lua`, `main.lua`: first flow (menu entry
  ARCADE, start on the map, enter a room, camera) and a scripted test driver.
- `tools/arcade/build_map.py`: packs the room files in `tools/arcade/rooms/*.txt` into a few
  very large rooms (the game allows 17 rooms per map) and writes `maps/arcade/` and
  `mods/arcade/lib/rooms.lua`. `tools/arcade/run.sh <script> [instance]` runs the mod in the
  test game under a script from `tools/arcade/tests/`.

**Blocker to fix first:** the game rejects the generated map: `invalid room_graph
(unreachable, node=1)`. Every room of a `room_graph` must be reachable through a connection;
add connections between the big rooms (see `map_capabilities.md` and
`research/lab/maps/gen_trainer_test.py` for a package that loads).

Verified building blocks (official API, on the installed Yule 2.1.2):

- `apply_snapshot` moves both players anywhere, including another room when the top-level
  `room_index` and both players' `room_index` are set; `leader_index` sets the leader
  (`apply_snapshot` clears the leader unless it is passed).
- `apply_sword_snapshot` arms and disarms players, spawns a loose sword from a copied real
  record and removes loose swords.
- `full_state_blob` / `apply_full_state_blob`: instant retry (the map script's state is
  restored too). `block_next_tick` freezes the game. `simulate_ticks(1, 1)` steps it.
- `set_render_camera(x, y, zoom, {hide flags})` frames a room; zoom 1, 0.75, 0.5 are crisp.
- `snapshot().player.sprite_index` is the cell of `sprites.png` (8 columns), enough to draw
  ghosts with `mod.ui.draw_sprite`.
- `mod.storage`: 200 separate `set` calls cost about 1.2 s (each rewrites the file); inside
  `storage.migrate` they cost 0.02 s. Spread writes over frames or batch them.
- `mod.audio` volume calls do not affect the game's own sounds.
- `register_menu_mode` adds the main-menu entry; there is no call to find a map's selector by
  id, so the mod tries selectors from 5 upward and recognises its map by its size.

Design decisions taken so far (not yet shown to the user for confirmation): all rooms in one
companion map; each chamber sealed in rock inside a big room; the unused player parked in a
sealed closet with its body hidden; a run starts frozen and begins on the first button press;
timer in ticks; ghosts are pose recordings drawn by the mod; medals drawn as swords (the only
coloured things in the base game); tutorial boards in the style of the base game's mural
tiles; hub with arched doors built from the game's own tiles.

Open product questions for the user: the mod's name; whether an online leaderboard is wanted
for the competition build (`mod.http` is GET-only and a server is needed) or shareable ghost
codes are enough.
