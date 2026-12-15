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
- Instances `0..3` are independent copies of the game (own Wine prefix and virtual screen), so
  four scripts can run at the same time. Use one instance per person/agent.
- The match is played on `tools/lab/arena` (swords, three rooms of 33x12 tiles, players start
  in the middle room at x=760 and x=824, floor y=143.85). `MAP=<map dir>` uses another map
  package instead (it becomes custom map selector 5); `MODS="dir dir"` installs mods next to
  the lab.
- Exit code 0 and `## DONE` on success. `## ERROR` plus a traceback if the script threw;
  "timeout" if the game never finished (look at `.game/inst/<n>/yule/mods/modframework.log`).

## Script

A script returns `function(lab)` (or `{ run = function(lab), settle_ticks = n, seed = n }`).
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
| `lab.run(n, in0, in1, opts)` | Advance `n` ticks. `in0` / `in1` are the inputs of player 0 / 1 (below). Returns ticks run. `opts`: `log=false` no rows; `raw=true` also log every byte that changed in the two player structs (to discover fields); `things=true` log loose things (swords, corpses, spike balls) each tick; `globals=true` log leader, room, scores, camera; `stop=function(t, lab)` return true to end early; `each=function(t, lab)` called after every tick. |
| `lab.show(n, in0, in1, opts)` | Same, but one tick per real game tick so the screen shows it (for screenshots). |
| `lab.shot(name)` | Freeze and take a screenshot of the game right now. |
| `lab.reset()`, `lab.save()`, `lab.load(blob)` | Base state / save states (Yule's `full_state_blob`). |
| `lab.place(i, {x, y, vx, vy, facing, sword})` | Move player `i`. With `x` and no `y` they are put on the floor under `x`; `sword=false` disarms. Run a few ticks afterwards to let the game settle. |
| `lab.p(i)` | Player `i` now: `x y vx vy state timer anim sprite facing sword unarmed cmd jump_buf attack_buf col grounded room respawn dead ptr`. |
| `lab.things()` | Loose things: `slot type x y vx vy state sprite room ptr` (type 1 corpse/player, 2 sword, 3 spike ball, 4 mine fuse). |
| `lab.spawn_sword(x, y, vx, vy, owner)` | A loose rapier. |
| `lab.kill(i)` | The game's own death routine. |
| `lab.peek(i, offset, kind)`, `lab.poke(i, offset, kind, value)` | Raw player-struct access; `kind` is `u8 i8 u32 i32 f32`. `i` may also be an address (e.g. a thing's `ptr`). |
| `lab.floor_y(x, y)`, `lab.solid(x, y)` | Map queries (pixels). |
| `lab.leader()`, `lab.scores()`, `lab.camera()`, `lab.active_room()`, `lab.countdown()` | Match state. |
| `lab.section(name)`, `lab.note(text)` | Structure the output. |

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

`tools/lab/labq.py` filters the file:

```bash
tools/lab/labq.py out.txt --list                              # sections and row counts
tools/lab/labq.py out.txt -s thrust -c t,x0,vx0,st0,sp0,x1,st1 # chosen columns
tools/lab/labq.py out.txt -s thrust --changes st0,sp0,sw1 -q   # only rows where these change
tools/lab/labq.py out.txt -s run -r 80:120 --stats vx0        # tick range, min/max/first/last
```

## What is known to hold

- Simulated ticks and live ticks give identical results for the same inputs (checked over a
  450-tick fight with a throw and a kill), and four instances give identical logs. The lab pins
  both random generators and the game clock when it saves the base state.
- The countdown at the start of a match lasts 89 ticks; inputs are ignored during it.
- Yule's `simulate_ticks(n, arg)` needs `arg = 1` or the game does not read inputs.
- Wine needs a sound device or the game dies at startup; `run.sh` starts a PulseAudio null
  sink when none is running.
