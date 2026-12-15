# Lab: scripted experiments on the real game

A research tool for measuring EGGNOGG+ mechanics and trying out techniques. It runs a Lua
script inside the test game, feeds both players exact inputs tick by tick, and logs every
tick. It does not wait for real time: about 15,000 game ticks per second, and one launch
(about 10 s) can run hundreds of experiments, each from a saved state.

Not a mod for players. It uses LuaJIT's FFI to read game memory (addresses from Yule's own
source), which is fine for research on the test install and never ships.

## Running

```bash
tools/lab/run.sh my_script.lua [instance] [timeout_seconds]
```

- Output: `.game/inst/<instance>/out/<script name>.txt`; screenshots requested with
  `lab.shot("name")` land in `.game/inst/<instance>/shots/<name>.png`.
- Each instance number is an independent copy of the game (own Wine prefix and virtual screen,
  created on first use), so several scripts can run at the same time. One instance per
  person/agent.
- The match is played on `tools/lab/arena` (swords, three rooms of 33x12 tiles, players start
  in the middle room at x=760 and x=824, floor y=143.85). `ENV=<name>` picks one of the ready
  environments below and adds `@<name>` to the output file name; `MAP=<map dir>` uses any map
  package (it becomes custom map selector 5); `MODS="dir dir"` installs mods next to the lab.
- The `*.lua` files next to your script are installed with it: `lab.include("common")` runs
  `common.lua` once and returns what it returns. Keep shared helpers there.
- Exit code 0 and `## DONE` on success. `## ERROR` plus a traceback if the script threw;
  "timeout" if the game never finished (look at `.game/inst/<n>/yule/mods/modframework.log`).

## Script

A script returns `function(lab)`, or a table `{ run = function(lab), ... }` with settings:
`map = <selector>` (0-4 are the built-in maps, 5 the installed package), `settle_ticks = n`,
`seed = n`, `mute = false` (leave the game's sounds on).
When it starts, the countdown is over, both players stand idle and that moment is saved as the
base state. Everything is deterministic: the same script gives the same log on every launch.

```lua
return function(lab)
  for gap = 20, 60, 4 do                       -- a sweep: one experiment per distance
    lab.reset()                                -- back to the base state
    lab.place(0, { x = 700, facing = 1, sword = true })
    lab.place(1, { x = 700 + gap, facing = -1, sword = true })
    lab.run(10)                                -- let them settle, no input
    lab.section("thrust at gap " .. gap)       -- names the rows that follow
    lab.run(40, { {1, 1, "attack"} }, nil)     -- player 0 taps attack on tick 1
    lab.note(("gap %d: victim dead = %s"):format(gap, tostring(lab.p(1).dead)))
  end
end
```

| Call | What it does |
| --- | --- |
| `lab.run(n, in0, in1, opts)` | Advance `n` ticks. `in0` / `in1` are the inputs of player 0 / 1 (below). Returns ticks run. `opts`: `log=false` no rows; `events=true` an `E` row only on ticks where something changed (see Events), `events="quiet"` collects them without printing; `raw=true` also log every byte that changed in the two player structs (to discover fields); `things=true` log loose things (swords, corpses, spike balls) each tick; `globals=true` log leader, room, scores, camera; `stop=function(t, lab)` return true to end early; `each=function(t, lab)` called after every tick. |
| `lab.show(n, in0, in1, opts)` | Same, but one tick per real game tick so the screen shows it (for screenshots). |
| `lab.shot(name)` | Freeze and take a screenshot of the game right now. |
| `lab.reset()`, `lab.save()`, `lab.load(blob)` | Base state / save states (Yule's `full_state_blob`). |
| `lab.place(i, {x, y, vx, vy, facing, sword, from_y})` | Move player `i`. With `x` and no `y` they are put on the first floor below the top of the room at `x` (below `from_y` when given, to choose a floor under a platform); `sword=false` disarms. Run a few ticks afterwards to let the game settle. |
| `lab.p(i)` | Player `i` now: `x y vx vy state timer anim sprite facing sword unarmed cmd jump_buf attack_buf col grounded room respawn dead ptr`. |
| `lab.things()` | Loose things: `slot type x y vx vy state sprite room ptr` (type 1 corpse/player, 2 sword, 3 spike ball, 4 mine fuse). |
| `lab.spawn_sword(x, y, vx, vy, owner)` | A loose rapier. |
| `lab.kill(i)` | The game's own death routine. |
| `lab.peek(i, offset, kind)`, `lab.poke(i, offset, kind, value)` | Raw player-struct access; `kind` is `u8 i8 u32 i32 f32`. `i` may also be an address (e.g. a thing's `ptr`). |
| `lab.floor_y(x, y)`, `lab.solid(x, y)` | Map queries (pixels). |
| `lab.leader()`, `lab.scores()`, `lab.camera()`, `lab.active_room()`, `lab.countdown()` | Match state. |
| `lab.section(name)`, `lab.note(text)` | Structure the output. |
| `lab.table(title, rows, cols, fn, opts)` | A sweep over two axes: calls `fn(row, col)` for every pair and prints the returned cells as an aligned table (`T` lines). `opts.corner` labels the row axis. |
| `lab.range(a, b, step)` | The list `a, a+step, ... b`. |
| `lab.brief(i)` | One word for player `i` now: `dead`, `armed/st1`, `unarmed/st0/air`. |
| `lab.last_events`, `lab.find_event(who, what, to)` | The events of the last `lab.run` with `events`; the first one matching (`who` is `"p0"`, `"p1"`, `"thing"`, `"game"`). |
| `lab.env.name`, `lab.spots` | The installed environment's name and its named places (below). |
| `lab.include(name)` | Load `<name>.lua` from the script's folder. |

**Inputs.** Buttons are `left right up down jump attack`, joined with `+` or spaces. An input
source is one of:

- `nil`: nothing held;
- `"right+attack"`: held for the whole run;
- `{ {from, to, "buttons"}, ... }`: held from tick `from` to `to` (ticks count from 1 inside this
  `lab.run`; segments may overlap);
- `function(t, lab) return "buttons" end`: decided every tick (can read `lab.p(i)` to react).

The game reads a press as "held this tick and not the tick before", so a tap is a one-tick
segment.

## Output

```
## section name
#cols t in0 cm0 x0 y0 vx0 vy0 st0 tm0 an0 sp0 f0 sw0 jb0 ab0 co0 rm0 in1 cm1 ... rm1
R 12 04 04 761.90 143.85 0.860 0.150 0 4 3.31 9 1 1 0 0 01 1 00 00 824.00 ...
```

One `R` row per tick, after the tick ran. Per player: `in` the buttons asked for (hex mask:
attack 01, jump 02, right 04, left 08, down 10, up 20), `cm` the buttons the game saw, `x y`
position of the feet, `vx vy` velocity, `st` state id, `tm` ticks in that state, `an` animation
phase, `sp` body sprite frame, `f` facing, `sw` 1 = holds a sword, `jb ab` the jump and attack
input buffers, `co` contact flags (01 ground, 02 ceiling, 04 wall right, 08 wall left), `rm` room.
`D` rows are byte changes (`offset:old>new`), `H` rows loose things, `G` rows match state,
`#` rows notes.

**Events.** With `events=true` a run prints only what changed, one line per tick:

```
E 31 p0 gnd 1>0
E 85 p0 sw 1>0 | thing+ s5 ty2 801.2,120.4 v3.97,-1.04
E 120 p1 st 8>0 | p1 inv 0>1
```

Per player: `st` state id, `sw` holds a sword, `gnd` / `ceil` on ground / under a ceiling,
`wall` (1 right, 2 left), `face`, `room`, `hp`, `inv` invulnerable, `frz` frozen, `wj` wall-jump
count. Loose things: `thing+` appeared (slot, type, position, velocity), `thing-` gone, state
changes. Match: `leader`, `aroom` (active room), `score0`, `score1`, `ending`. Thousands of
trials stay readable this way; use `R` rows only to look closely at one trial.

`tools/lab/labq.py` filters the file:

```bash
tools/lab/labq.py out.txt --list                              # sections and row counts
tools/lab/labq.py out.txt -s thrust -c t,x0,vx0,st0,sp0,x1,st1 # chosen columns
tools/lab/labq.py out.txt -s thrust --changes st0,sp0,sw1 -q   # only rows where these change
tools/lab/labq.py out.txt -s run -r 80:120 --stats vx0        # tick range, min/max/first/last
```

## Environments

`ENV=<name>` installs one of the packages in `tools/lab/envs/` (generated by `build.py`; three
rooms, the middle one holds the features, the outer ones are flat). `lab.spots` then names the
places in world pixels, for example `lab.spots.w4.left.x`. Columns 13-19 of the middle room are
always clear, because both players start there.

| ENV | What is in the middle room | Spots |
| --- | --- | --- |
| `flat` | nothing | `open`, `left`, `right` |
| `walls` | walls 1, 2, 3, 4 and 6 tiles high, two tiles thick | `w1 w2 w3 w4 w6`, each `.left .right .top .height .x0 .x1` |
| `shafts` | shafts 1, 2, 3 and 4 tiles wide, 6 tiles deep, open at the top | `s1..s4`, each `.floor .width .x0 .x1` |
| `ceilings` | tunnels 1, 2 and 3 tiles high, one low block | `c1 c2 c3` with `.left .right .inside .on_top`, `bonk` |
| `ledges` | pits 3 and 5 tiles wide, a one-tile platform, a 3-tile platform, stairs | `pit3 pit5 plat1 plat3 stairs` |
| `pits` | pits 4 and 6 tiles wide, a 4-tile wall | `pit4 pit6 wall4_then_pit` |
| `hazards` | a mine, two mines together, ground spikes, hanging spikes, shallow water, a spike ball | `mine mines2 spikes hanging_spikes water spike_ball` |
| `swords` | five sword pickup tiles on the floor, one on a platform | `sword1..sword5`, `sword_on_platform` |

Every spots table also has `open` (free floor at x=792), `room_x0`, `room_x1`, `floor_y` and
`about`. To run one script in several environments, launch it once per `ENV`; the outputs are
named `<script>@<env>.txt`. For anything else, copy a package, edit `data.map` and use `MAP=`.

## What is known to hold

- Simulated ticks and live ticks give identical results for the same inputs (checked over a
  450-tick fight with a throw and a kill), and four instances give identical logs. The lab pins
  both random generators and the game clock when it saves the base state.
- The countdown at the start of a match lasts 89 ticks; inputs are ignored during it.
- Yule's `simulate_ticks(n, arg)` needs `arg = 1` or the game does not read inputs.
- Wine needs a sound device or the game dies at startup; `run.sh` starts a PulseAudio null
  sink when none is running.
