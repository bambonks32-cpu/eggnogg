# Common brief for the EGGNOGG+ tech-finding agents

## Why this work exists

We are building a training / arcade mod for **EGGNOGG+** (a two-player fencing platformer by
madgarden in the style of Nidhogg, run through Loaf's mod loader "Yule") for a mod competition.
The mod teaches players techniques ("tech") through short challenges with medals and ghosts.
Before designing it we need a **catalogue of every technique that really works in the game**,
with exact inputs and timing windows, including frame-perfect, obscure and unintended ones.
A wrong entry in that catalogue becomes a broken challenge, so every claim must be **measured in
the real game**, not inferred from reading code.

You are one of several agents, each with its own area. Your area, your game instance number and
your output files are given in the message that sent you here.

## The lab (how you test)

Read `/home/user/eggnogg/tools/lab/README.md` first. It is short and complete. Summary:

```bash
cd /home/user/eggnogg && XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh <script.lua> <INSTANCE> [timeout_s]
```

- A script drives both players tick by tick from a saved state and logs every tick. About
  15,000 ticks per second; one launch takes about 10 s of wall time whatever the script does,
  so put **many experiments in one script** (sweeps with `lab.reset()` between them) instead of
  launching once per experiment.
- Output file: `/home/user/eggnogg/.game/inst/<INSTANCE>/out/<script name>.txt`. Query it with
  `tools/lab/labq.py` (see README) or grep the `#` note lines you emit with `lab.note`. Prefer
  computing the answer inside the script and printing a one-line note per experiment over
  reading thousands of rows.
- Default map: `tools/lab/arena` (swords mode; three rooms of 33x12 tiles of 16 px; the world is
  `outer | center | outer mirrored`; players start in the middle room at x=760 and x=824, floor
  at y=143.85; the middle room spans x 528..1056). The outer rooms have sword pickups (`*`),
  two mines (`m`) and platforms. Look at `tools/lab/arena/data.map`.
- **Your own maps:** copy `tools/lab/arena` into your scratch folder, edit `data.map` (and
  `data.json`: change `id`/`name`), then run with `MAP=<your map dir>` in front of the command.
  Glyphs and rules: `/home/user/loafiieee/yule/eggnoggplus-win/MAP_FORMAT.md` (glyph table around
  lines 584-700; `"mode": "karate"` makes an unarmed map, `"swords"` an armed one). Useful
  glyphs: `@` solid, space empty, `*` sword pickup, `m` mine, `K` spike ball, `^`/`v` spikes,
  `~` water (check the table before relying on any of these).
- Scripts run inside a research mod with LuaJIT FFI. `lab.peek/poke` read and write player
  struct bytes; with an absolute address as first argument they read anywhere
  (`lab.peek(0x541E08, 0, "i32")`). You may also `local ffi = require("ffi")` yourself and call
  game functions by address when you know the signature. Yule's API is available as the global
  `mod` (`mod.game.snapshot`, `mod.game.set_rng_seed(n)`, ...), documented in
  `/home/user/eggnogg/docs/yule-api.md`.
- Everything is deterministic for a given start state and inputs. The lab pins the random seeds
  (`mod.game.set_rng_seed(seed)` and the second generator at address `0x496DA0`, u32) when it
  saves the base state. To study randomness, change the seeds yourself after `lab.reset()`.
- Hard rules: use **only your instance number**. Never run `pkill`, `killall`, `wineserver -k`
  by hand, or `tools/cloud/test_mod.sh` (they would kill other agents' games). Do not edit
  anything under `/home/user/eggnogg` (the lab is shared) and run no git command that changes
  anything. Write only inside your scratch folder and your report file. If the lab lacks
  something, work around it in your script and mention it in your report.

## Reading the game's code (to aim your experiments)

- Ghidra C export: `/home/user/loafiieee/yule/eggnoggplus-win/ghidra/eggnoggplus.exe.c`
  (about 28k lines; function names are real). It has **lost many float constants**, so numbers
  must come from disassembly or measurement.
- The binary has symbols: `/home/user/eggnogg/.game/vanilla/eggnoggplus.exe`.
  `objdump -d -M intel --start-address=0x... --stop-address=0x... <exe>`; a symbol's address is
  its symbol-table value + 0x401000. Ready-made disassembly of many player functions is in
  `<scratch>/research/asm/` (`stab.asm`, `swordarm.asm`, `stance.asm`, `punch.asm`, `kick.asm`,
  `stun.asm`, `throw.asm`, `duck.asm`, `jump.asm`, `run.asm`, `respawn.asm`, `dead.asm`,
  `dropsword.asm`, `logic.asm`, `movement.asm`, `helpers.asm`, ...), where
  `<scratch>` = `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad`.
- Digests already written from the code (hypotheses until measured; read the parts for your area):
  - `<scratch>/research/decomp_movement.md`: player state machine, struct fields, movement
    constants, 23 testable tech hypotheses. Sections 0-3 are the best map of the code.
  - `<scratch>/research/decomp_things.md`: swords in flight, throws, pickups, mines, spikes.
  - `<scratch>/research/decomp_flow_ai.md`: tick order, leader/room rules, death and respawn,
    camera, input pipeline, RNG, built-in AI, speedrun hypotheses.
- The game's own manual: `/home/user/eggnogg/.game/vanilla/README.txt` (moves the author
  documents: aim high/mid/low to block, punch near / kick far, fleche = tap attack while
  running, throw = hold attack while running, duck/slide, blade press and offbalance, disarms).

Known so far (measured unless marked code): 60 ticks per second. Buttons: attack 0x01, jump
0x02, right 0x04, left 0x08, down 0x10, up 0x20; a press is "held now, not held the tick
before"; jump and attack presses are buffered for 10 ticks. Run speed builds to about 2.52
px/tick, jump start vy -2.6, gravity +0.15/tick. Players are 0 and 1 (slots 1 and 2 of a
16-slot thing pool; thing types: 1 player or corpse, 2 sword, 3 spike ball, 4 mine fuse). HP
100 (code). State ids seen: 0 run/air, 1 armed stance, 2 unarmed stance, 3 duck, 4 throw, 8/9
dead; the full table is in decomp_movement.md section 3. Player struct offsets (code): 0x0D
freeze counter, 0x11 unarmed flag, 0x7C invulnerability timer, 0x90 wall-jump count, 0x9A HP,
0x9C goal direction, 0x9F command bits, 0xA0/0xA1 jump/attack buffers. Globals: leader pointer
0x541E0C, active room 0x541E08, start countdown 0x542048, end countdown 0x542044, scores
0x55A314 / 0x55A318, RNG seed 0x542074, game ticks 0x547BA0.

## How to work

1. Read the README, the manual and the digest parts for your area. List what you will test.
2. Test in sweeps. For a timing window, sweep the tick of the input and report the first and
   last tick that work. For a spacing, sweep the distance. For anything random, sweep at least
   200 seeds and report the distribution.
3. **Invent.** After the known hypotheses, look for interactions nobody listed: cancels, buffers
   carried across states, state changes on the same tick, actions during hitstop or freeze,
   edge cases at walls, ledges and room borders, things that should not be possible. Try them.
   A surprising result that you can reproduce is worth more than ten confirmations.
4. Write your report file **early** and update it after every batch of experiments, so a useful
   partial report exists at all times, even if you are stopped.
5. Keep one small **demo script per confirmed technique** in `<your scratch folder>/tech/`: it
   starts from `lab.reset()`, performs the technique with explicit inputs and prints a note
   line saying whether it worked. These become ghosts and automated tests later.

## The report

One Markdown file (path in your message). Structure:

1. **Summary table**: one row per technique: name, one-line effect, input, window in ticks,
   difficulty 1-5, usefulness 1-5 (fight / speedrun), status (confirmed / does not work / partly).
2. **One section per technique**:
   - what it does and why a player would want it (fight or speedrun);
   - **recipe**: the inputs tick by tick, from a stated starting situation;
   - **window**: earliest and latest tick (or nearest and farthest distance) that works, what
     happens just outside it;
   - **numbers**: speeds, distances, heights, frame counts (startup / active / recovery), time
     saved against the plain way;
   - **counterplay** where it is a fighting technique: what beats it and with what window;
   - **how a mod can tell it was done**, using only what Yule's official API exposes: per
     player x, y, vx, vy, state id, state timer, sprite index, facing, has_sword, command bits,
     jump/attack buffers, contact flags, room; loose swords (position, velocity); who died;
   - **evidence**: script name and section; "code only" where you could not measure.
3. **Frame data and constants** for your area as tables (these feed level design).
4. **Myths and negative results**: things that sound plausible and do not work.
5. **Challenge ideas**: for each technique, one or two short solo challenge concepts (a few
   seconds long, one clear goal, easy to understand, hard to master) that would teach it.
6. **Open questions and lab problems.**

State measured facts plainly and mark anything not measured as such. Use plain words; define
any label you coin. When you are done, reply with a summary of at most 60 lines: the summary
table, the surprises, and the report path.

## The other agents (added later)

About a dozen agents work at the same time, each on one area, each writing one report in
`<scratch>/research/`. The files may be partial while their authors work:

| Area | Report |
| --- | --- |
| Sword duel (guard, stab, fleche, block, press, disarm) | `verified_swords.md` |
| Unarmed and body combat (punch, kick, stun, pushing, corpses) | `verified_unarmed.md` |
| Movement fundamentals, level-design tables, fastest ways | `verified_movement.md` |
| Thrown swords: flight, bounces, deflecting, catching, target tables | `verified_things.md` |
| Spawns, respawn rules, spawn camping, leader and room rules | `verified_spawns.md` |
| Invulnerability, hitboxes, hit resolution, hitstop, buffers | `verified_iframes.md` |
| Picking up swords and re-arming | `verified_pickups.md` |
| Stage hazards (mines, spikes, spike balls, water, pits) | `verified_hazards.md` |
| Walls and vertical movement (wall jump, cling, shafts, ledges) | `verified_walls.md` |
| Slide, duck, crawl and momentum (speed tech) | `verified_momentum.md` |
| Collision oddities and glitches (clips, zips, borders) | `verified_glitches.md` |
| What a map package can do | `map_capabilities.md` |

Read a neighbour's report when it exists and touches your area, build on what it measured
instead of repeating it, and go deeper in your own area. When your result contradicts a
neighbour's, say so in your report with your evidence.

The machine has 4 CPU cores for all of these games. A launch that takes 10 s alone may take
30-60 s when busy: give `run.sh` a timeout of 300 for long scripts, put many experiments in
one script, and do not launch in a tight loop.

## Depth protocol (added later; where it differs from "How to work" above, this wins)

The person we work for asked for more depth, in these words: "be more in-depth combining
different systems for each system test, different inputs, different ways of doing the same
thing, different timings, different environments that change the way stuff reacts."

A mechanic measured once, on flat ground, with one input, tells us little. For **every**
mechanic in your area, test it along all of these axes and across combinations of them:

1. **Inputs.** Every way the buttons can differ: each direction held or not (none, toward,
   away, up, down, the diagonals); press length (1 tick, 2-5, 6-14, 15 or more, held
   throughout) and the tick of release; the other button pressed on the same tick and 1-3 ticks
   before or after; a press buffered up to 10 ticks before the action becomes possible; left
   and right together, up and down together; a press during the last ticks of the previous
   action.
2. **Timing.** Sweep the tick of each input against every event that matters: landing, leaving
   the ground, wall contact, the top of a jump, the start / active part / recovery of the
   opponent's attack, a hit, a death, the start and end of hitstop, a respawn, a room entry, a
   mine's fuse, the end of the countdown. Give the first and last working tick and what happens
   one tick outside.
3. **The performer's state.** Armed and unarmed; standing, walking, running at different
   speeds, backing away; rising, at the top, falling; ducking, sliding, crawling; clinging to a
   wall; just landed; during the startup, active part and recovery of each other action
   (cancels); stunned; just respawned and invulnerable; as leader and as non-leader; as player
   0 and as player 1 (update order); facing toward and away.
4. **The opponent's or target's state.** Absent; guarding high, middle, low; unarmed; ducking;
   jumping; attacking (each attack, each phase); stunned; dead (a corpse); respawning;
   invulnerable; frozen; at each distance and height difference.
5. **Environment.** Flat open floor; against a wall on each side; under a ceiling 1, 2 and 3
   tiles high; at a ledge edge; on a one-tile platform; in shafts 1-3 tiles wide; over a pit;
   beside and on spikes; on and near a mine; at water; at the room border as leader and as
   non-leader; in the end room; with loose swords lying around; on the built-in maps (a script
   may return `{ map = <selector 0..4>, run = function(lab) ... end }` to start on one). Build
   maps for these.
6. **Other systems.** Cross your mechanic with each other system: movement, sword attacks,
   unarmed attacks, throws and flying swords, pickups, hazards, invulnerability and freezes,
   spawns and room changes, input buffers. Every pair where the result differs from the
   mechanic alone is a finding.
7. **Alternative methods.** For each goal a player might have (get armed, kill from a given
   range, cross a gap, get past a guard, climb, stop a throw, punish a miss, ...), list every
   way of doing it and compare them: ticks, risk, window, conditions.

Do this with large sweeps, not single trials. The lab runs about 15,000 ticks per second, so
one script can run thousands of trials. Classify each trial's outcome inside the script (who
died and when, the final state, speed, distance, what came out) and print compact tables: one
row per value of one axis, one column per value of another, and a note line for every cell
that differs from its neighbours. Read raw tick rows only to understand a surprising cell.

Your report must have a **coverage** section: for each mechanic, which axes and combinations
were swept (with their ranges) and which were not, so a reader can see how deep each claim
goes. Say "tested on flat ground only" when that is the case.

**Inspiration from other games.** Another agent collects techniques and exploits from similar
games (Smash Bros, Nidhogg, TowerFall and others), translated into testable EGGNOGG+
hypotheses, in `<scratch>/research/crossgame_hypotheses.md`. When that file exists, read the
items for your area and test them too.

## Lab additions (read the README again if you read it before 08:25 UTC on 2026-12-15)

- `ENV=<name>` in front of the run command installs a ready-made environment: `flat`, `walls`,
  `shafts`, `ceilings`, `ledges`, `pits`, `hazards`, `swords`. `lab.spots` names the places in
  it (`lab.spots.w4.left.x`). Running one script once per ENV is the cheap way to cover the
  environment axis of the depth protocol; the output is named `<script>@<env>.txt`.
- `lab.run(n, in0, in1, { log = false, events = true })` prints only what changed (state,
  sword, contacts, HP, invulnerability, freeze, loose things, leader, room), one line per
  tick; `lab.last_events` and `lab.find_event` give the same to the script for classifying
  outcomes. `lab.table(title, rows, cols, fn)` prints a two-axis sweep as a table.
- `lab.include("common")` loads `common.lua` from your script's folder: no build step needed.

## If you are continuing someone else's work

Several agents were stopped by interruptions before they finished. If your scratch folder or
report file already holds scripts, outputs or notes, they are from your predecessor on the same
area: skim them (their scripts show what was tried; their outputs are in
`/home/user/eggnogg/.game/inst/<your instance>/out/`), keep what is sound and continue from
there. You can be stopped too: save your report after every batch of experiments, and keep a
short running log `NOTES.md` in your scratch folder (what you established, what you were about
to try), so that nothing found is lost.

## More areas (added later)

| Area | Report |
| --- | --- |
| Aerial combat: everything two players do to each other while one or both are in the air | `verified_aerial.md` |
| Action cancel matrix: every action against every other action at every tick | `verified_cancels.md` |
| Techniques from other games turned into EGGNOGG+ hypotheses, and their tests | `crossgame_hypotheses.md`, `verified_crossgame.md` |

`lab.place(i, {x = ...})` without `y` now puts the player on the first floor below the top of
the room (it used to land inside the ceiling when `from_y` was not given).
