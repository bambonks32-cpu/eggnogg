# Arcade mod: where the work stands

Hand-off note, kept up to date while the work goes on (last update 2026-12-15, evening).
Read this first when picking the work up again.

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
| Unarmed and body combat | `verified_unarmed.md` | complete (two sessions): punch/kick ranges, damage, stun and the exit tick, blocking and height mixups, hop-kick lock with its escape and the answer, jump-over cross-up (fastest kill against any guard, armed or not), unarmed against a sword, ring-outs (edge closer than the knock: punch 12, kick 26, hop 30, air kick 22 px), pushing, mine kicks, corpses, karate against swords maps; 10 demos, 13 dummy drills with medal ticks; not swept: strikes at ledges, walls and ceilings, player 1 unarmed against armed |
| Movement | `verified_movement.md` | flat ground measured (speeds, jump, coyote 6 ticks, 10-tick landing buffer, slide, turnaround, slide cancel); open: pits, ceilings, falls, everything involving the opponent |
| Walls and vertical movement | `verified_walls.md` | complete: wall jump rule and its three launch speeds (vx 2.00; vy -2.60, -2.05, -1.68), cling, single-wall and chimney climbs (an armed player climbs a chimney without limit), ledges, ceilings, reach grids, demos; open list in its section 8 |
| Slide and momentum | `verified_momentum.md` | run curve (75 ticks to full speed), braking and turning, slide rules and distances, speed sources (none lasts; unarmed running is the fastest sustained movement), pit / step / tunnel costs; open: 1000 px leader run (`lead1.lua` output unread), forced run in duel range, pushes, demos |
| Thrown swords | `verified_things.md` | complete: throw rule (release 15 ticks after the press), 11 aim vectors, flight, bounces (walls x-0.5), ceilings and windows, kill and block boxes, target tables, 14 passing demos; open list in its section 8 |
| Pickups and re-arming | `verified_pickups.md` | pickup ranges and timing, catch windows, volley, disarm drops, mine-launched swords; open: races (`p60_race` output unread), player 1, throw-slide loops |
| Stage hazards | `verified_hazards.md` | mines (fuse 44 ticks, kill 24 px, push 32 px, mine jump window), spikes (kill only on landing or rising into them), spike ball, water, pits, hazards of all five built-in maps; open: thrown sword onto a mine (`h14_throwmine.lua` not run), pushing the opponent into hazards, demos |
| Spawns and spawn camping | `verified_spawns.md` | complete: respawn timer and placement formula, the seed that picks the spot (for the mod's dummy drills), camping tables against 24 victim behaviours, a spawn-camping manual, room-entry rules, armed respawn limit, round start, 12 passing demos, 8 drill designs with medal numbers; open: mines near a spawn, built-in maps, other window sizes |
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

## 3. The mod (step 3): the core loop works, content and polish to come

Files (the head of `mods/arcade/main.lua` lists them): `lib/game.lua` is the only file that
calls `mod.game` (official API, no FFI); `lib/arcade.lua` is the flow; `lib/things.lua` the
objects of a room (eggs, the cup); `lib/tape.lua`, `lib/store.lua`, `lib/ghost.lua` runs and
their storage; `lib/fx.lua`, `lib/hud.lua`, `lib/draw.lua` what is drawn; `lib/dev.lua` the
scripted test driver (inert in a shipped copy). `tools/arcade/build_map.py` packs the room
files in `tools/arcade/rooms/*.txt` into `maps/arcade/` and `mods/arcade/lib/rooms.lua`.

What works, each checked in the game:

- Menu entry ARCADE starts a match on the companion map and boots into the hall. A door (UP)
  leads into a room behind a cover; first time in, the room's card is shown; the game is held
  until the first press; the clock counts game ticks; eggs and the cup end the run; the medal
  (a coloured sword) falls and sticks in the floor; jump = again, attack = next room.
- A run is its tape: the buttons held on each tick. The mod reads the devices itself (both
  players' keys and controllers drive the one player), hands the game exactly that mask, and
  reseeds the game's random numbers before every run tick, so a tape played from the room's
  first tick is the same run (`tools/arcade/tests/d7_tape.lua`: 0 differences).
- Best runs persist: time and tape in `mod.storage` (forgotten when the room's layout hash
  changes), the ghost as a pose file `mods/arcade/ghosts/<room>.txt`. The ghost is drawn by
  the game itself: the idle second player is posed as the recording around each frame.
- A run cannot be paused: after the pause menu (Escape), the mods menu, or the game's bare
  pause key (F10), the room starts over. The menu button (P, or Start on a controller) in a
  room: tap = start over, held 40 ticks = back to the hall; in the hall it is the game's own
  pause. F5 restarts the match and lands in the hall again. Quitting to the title (Ctrl+Q or
  the pause menu's QUIT) switches the Arcade off; it starts cleanly when launched again.

Facts about Yule and the game found on the way (not in the docs, or different from them):

- `mod.on_tick` / `on_tick_post` also fire in every menu, the pause menu included (once per
  menu update), not only during play. The Arcade does nothing unless the UI state is `game`.
- What a mod draws in `on_frame` lies on top of the pause menu, so nothing is drawn there.
- Simulating ticks (`simulate_ticks`) plays all their sounds at once and a mod cannot mute
  the game's own sounds: 300 ticks in one go is a clipped burst. So nothing is simulated
  during play (ghosts are files, the start countdown is ended through `apply_snapshot` with
  `start_countdown = 0`). Simulation remains a build-time and test tool.
- The game plays a loud boom whenever the active big room changes (also at match start).
- Default keys in this version: player 1 WASD, B attack, V jump, P menu; player 2 cursor
  keys, period attack, comma jump, no menu key; controllers: button 2 attack, 0 jump, 7 menu.
  The README's Space, Shift and Ctrl are not bound. Ctrl+Q leaves to the title, F5 restarts
  the match, F10 is a bare pause.
- UI state names seen: `game`, `options_paused`, `mods` (reachable from the pause menu),
  `main`, `main_initial`, `pregame`, `options`, `remap1`, `remap2`, `error`.

How to test: `tools/arcade/run.sh <script> [instance] [timeout]` (builds the map, installs
mod and map into the test game, runs the script, collects its output and screenshots).
`KEEP=1` keeps the saved runs of the run before, `AUDIO=file.wav` records the sound. Scripts
are in `tools/arcade/tests/`: `d4_slice` (the loop), `d6_ghost` (a ghost changes nothing),
`d7_tape` (tape = run, storage, ghost file; run twice, the second time with `KEEP=1`),
`d8_noise` (sound), `d9_keys`, `d10_pause`, `d11_quit` (real key presses and mouse clicks
through xdotool: `dev.real()`, `dev.keys(...)`, `dev.wait_frames(n)`, `dev.snap(name)`).
Offline: `luajit tools/arcade/test_tape.lua`, `luajit tools/arcade/test_ghost.lua`.

Next, roughly in this order: a hold-to-leave indicator; developer tapes and ghosts made at
build time; ghost choice on the card (best, developer, none); demonstrations (a tape played
live with an input display); sounds; the hall with doors per discipline and medals on show;
real rooms from the reach tables; targets; dummy drills (with the spawn seed); bots;
full-map speedruns; tutorial boards.

Design decisions taken so far (not yet shown to the user for confirmation): all rooms in one
companion map; each chamber sealed in rock inside a big room; the unused player parked in a
sealed closet; a run starts held and begins on the first button press; timer in ticks;
medals drawn as swords (the only coloured things in the base game); HUD text white and grey
only; five medal tiers from a developer time (1.0, 1.1, 1.3, 1.75, 2.6 times it).

Open product questions for the user: the mod's name; whether an online leaderboard is wanted
for the competition build (`mod.http` is GET-only and a server is needed) or shareable ghost
codes are enough; whether to ask Loaf for a silent `simulate_ticks`.
