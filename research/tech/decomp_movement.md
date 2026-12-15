# EGGNOGG+ movement and player state machine (decompilation notes)

Scope: movement, player state machine, map collision, body collision, momentum.
Read-only static analysis. No game was run.

## 0. Sources and an important caveat

- `E` = `/home/user/loafiieee/yule/eggnoggplus-win/ghidra/eggnoggplus.exe.c` (Ghidra C export). Line numbers below are `E:<line>`.
- **The player state functions are NOT decompiled in E.** `_player_anim_stance`, `_player_anim_run`, `_player_anim_jump`,
  `_player_anim_duck`, `_player_anim_kick`, `_player_anim_punch`, `_player_anim_stab`, `_player_anim_throw`,
  `_player_anim_stun`, `_player_anim_dead`, `_player_anim_eggnogg`, `_player_anim_nothing` only exist as labels
  (`E:1022-1034`, symbols in `eggnoggplus.exe.xml:7960-8143`). Also every `anim_switch_ex()` call in E has lost
  its register arguments (target state + message), so E alone cannot tell which state is entered.
- I therefore disassembled the game binary itself (read-only, `objdump -d -M intel`), which is byte-identical to the
  decompiled one: `/home/user/eggnogg/.game/yule/eggnoggplus.exe` md5 `9d4d4b875d58fa934dedbd95fdfffee3`
  (same md5 as `.game/vanilla/eggnoggplus.exe`; addresses match the XML symbols, e.g. `_player_update_movement` at
  0x423a80). Claims about the anim functions cite **binary addresses** `@0x......`.
  Annotated per-function listings (float constants resolved from .rdata) are in
  `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/research/asm/*.asm`
  (stance.asm, run.asm, jump.asm, duck.asm, kick.asm, punch.asm, stab.asm, throw.asm, stun.asm, helpers.asm,
  logic.asm, movement.asm ...) produced by `research/annot.py`.
- "Code says" = read directly; "Inference" = my interpretation, marked as such.

### Anchors confirmed (measured facts vs code)
| measured | code | where |
|---|---|---|
| jump velocity 2.6 | `do_jump` sets vy = -2.75 (0xc0300000), gravity +0.15 is added the same tick after the state callback -> -2.60 at the next movement | E:19123, E:23532-23535 |
| ground drag 0.85 | stance multiplies vx by 0.85 every tick | @0x4286d2 |
| max air speed ~1.7 | air: vx = 0.89*(vx + 0.21*xaxis) -> fixed point 0.21*0.89/0.11 = 1.699 | @0x42913f/0x42931d + apply_brakes E:18654-18659 |
| run cap ~2.5 | run: vx = 0.9*vx + 0.21*xaxis*(1.2 if unarmed) -> 2.52 unarmed, 2.10 armed | @0x428b8d-0x428be5 |
| run frames 8/9/10 | run sprite = ((int)(phase*0.125+1) mod 3) + 8 | @0x428c46-0x428c8a |
| duck 11, slide 12 | duck enter sprite 0xb, slide enter sprite 0xc | @0x426548, @0x4265da |
| idle 24/25 | unarmed stance sprite = 24 + frame (frame 0..2 from a sine bob) | @0x4287c7 |
| punch 32 -> 21 | punch sprite 0x20 then 0x15 | @0x41e53c, @0x41e54f |
| kick 36 | ground kick sprite 0x24 | @0x42496e |
| "+0.075 per tick" | **does not match** the code: first run tick gives +0.252 (unarmed) / +0.21 (armed) then 0.9 decay. The measurement may have averaged several ticks or measured something else; re-check. | |

Note: the run cap 2.5 measured matches the UNARMED value, and idle 24/25 is the unarmed stance sprite set, so the
measurement player was probably unarmed (see the 0x11 note below).

## 1. Frame order (one game tick)

`game_update` E:23995 onwards:
1. Input poll for each player (E:24554-24617): raw cmd bits -> `0x9f`. Edge of jump (bit 0x02) sets `0xa0 = 10`;
   edge of attack (0x01) sets `0xa1 = 10` (E:24575-24580). x axis `0xa4` = -1 (left) / 0 / +1 (right; **right wins
   if both held**, E:24560-24567); y axis `0xa8` = +1 down / -1 up (**down wins if both held**, E:24568-24574). The
   raw bits stay in 0x9f (both 0x04 and 0x08 can be set at once). Then derived bits are OR-ed back (E:24604-24617).
2. If `_freeze != 0` nothing below runs (E:24836); per-thing freeze counter `0xd` skips that thing (E:24627-24631).
3. Per player (E:24793-24831): if `0x14 == 0` -> `player_update_movement` (position integration and map collision);
   then `player_update_logic` (timers, events, **state callback**, gravity). Then `0x9e = 0x9f`.
4. Buffers decremented AFTER the update: `0xa1--`, `0xa0--` if > 0 (E:25250-25256). Skipped for a thing whose `0xd`
   freeze counter is running and during global `_freeze`.
5. After all things: `vel += impulse(0x4c,0x50)`, impulse cleared (E:25262-25275) -- applied after all caps.
6. Player-player body collision (E:25289-25388), then `check_hits` (combat), then events latch `0x70 = 0x84` (E:25398-25406).

Inside `player_update_logic` (E:23135-23537): `0x89--` if > 0 (E:23192), `0x8c++` (state timer, E:23195), `0x7c--`
(invulnerability), `0x99` decays toward 0 by 1 (E:23199-23203), event reactions, ceiling reaction (E:23450-23464), then
the state callback `(*0x158)(p, 0)` (E:23526-23531, @0x42abe6), `0xb0 *= 0.8`, then **gravity `vy += 0.15f` unless
`0x13 != 0`** (E:23533-23535, @0x42ac0b).

Consequence: the state code sees vy *before* this tick's gravity, and positions move by the velocity left at the end
of the previous tick.

## 2. Player struct fields (movement-relevant)

| ofs | meaning (code / inference) |
|---|---|
| 0x04 | sprite index (body frame) |
| 0x0d | per-thing freeze counter (skips update and buffer decrement) |
| 0x10 | died-in-liquid flag |
| **0x11** | **UNARMED flag** (1 = no sword). lua_manager calls it HAS_SWORD but it is inverted: `try_throw_sword` requires 0x11==0 (E:19297), respawn sets 0x11=0 normally and 1 in fists-only mode or when too many swords exist (E:22524-22551), unarmed attacks (punch/kick) are chosen when 0x11!=0 (E:19349-19360). |
| 0x12 | "no body collision" flag; set while sliding (@0x4265e1) |
| 0x13 | gravity disabled |
| 0x14 | movement disabled (velocity zeroed) |
| 0x18 | dead/respawn timer (0 = alive) |
| 0x24/0x28 | x,y (feet) ; 0x2c/0x30 previous x,y (written at end of movement) |
| 0x34/0x38 | vx, vy |
| 0x4c/0x50 | external impulse, added after the update (E:25265) |
| 0x54..0x60 | hand / sword points (from update_sword_arm) |
| 0x6c | body radius = 6.0 (player_new E:20447) |
| 0x70/0x74/0x84 | events (current, previous, pending) |
| 0x78 | per-state sub-state, **reset to 0 on every state switch** (anim_switch_ex @0x41b9d0). NOT a global state id: stance writes 1 (armed) / 2 (unarmed), duck 3, punch 2, kick 2, stab 1, throw 4, stun 10, jump/run leave 0. |
| 0x7c | invulnerability timer, 15 on respawn (E:22556) |
| 0x80 | attack flags |
| 0x88 | per-state aux byte: jump = wall-cling flags (4/8/0xc); duck = 1 sliding / 2 squashed; stance = 2 when unarmed; punch = 1; 2 after death |
| 0x89 | per-state countdown (decremented in logic before the callback) |
| 0x8c | state timer (0 on switch, 1 on the first per-tick callback) |
| 0x90 | wall-jump counter (jump state) |
| 0x91 | aux flag (air attack / kick phases) |
| 0x94 | anim phase |
| 0x98 | facing (+1/-1) |
| 0x99 | recoil counter (signed, decays to 0); blocks forward acceleration while != 0 |
| 0x9b | room ; 0x9c leader direction ; 0x9d room-transition flag |
| 0x9e/0x9f | prev / current cmd bits |
| 0xa0 | **jump-press buffer** (10..0). Also consumed by run and duck transitions, see 4. |
| 0xa1 | attack-press buffer (10..0) |
| 0xa4/0xa8 | x axis, y axis (-1..1) |
| 0xac/0xad | prev / current collision flags (1 floor, 2 ceiling, 4 wall right, 8 wall left) |
| **0x158** | **current state = function pointer. This is the real state id.** |

`anim_switch_ex(p, state, msg)` @0x41b9c0: stores 0x158, zeroes 0x0e,0x0f,0x78,0x80,0x94,0x91,0x88,0x89,0x8c,0x90,
0x3c,0x40,0x04,0x09,0x0a,0x12,0x14,0x02, then calls `state(p, msg)` immediately (same tick). Per tick the state is
called with msg 0. Messages used: 1 = normal entry, 1000 = alternate entry (fall / slide), 1001 = squashed.

## 3. State table

State pointer values (read 0x158): stance 0x428550, run 0x428ab0, jump 0x428f80, duck 0x4262b0, punch 0x41e4a0,
kick 0x424680, stab 0x4272f0, throw 0x427000, stun 0x427ca0, dead 0x41f5f0, eggnogg 0x421d50, nothing 0x41dea0.

### 3.1 STANCE (0x428550) -- idle / fencing stand
Per tick (msg 0) and on entry (msg 1), @0x428550-0x428aac:
- Not grounded: msg 1 -> jump(1); msg 0 -> **jump(1000)** (walk-off, coyote). @0x428581, @0x428742-0x42876c
- `vx *= 0.85` every tick. @0x4286d2
- Order of checks while grounded:
  1. If down held: `try_run` (needs grounded + left/right held + jump buffer) -> run(1). So **down + direction + jump
     press from stance gives RUN, not a slide**. @0x4285bf/0x428731
  2. `try_duck(0)`: down held AND state timer 0x8c > 4 AND jump buffer -> duck(1). E:19065-19086, @0x4285d0
  3. attack buffer -> `try_attack_ex` (armed: stab; unarmed: punch if opponent within 22 px and grounded, else kick).
  4. sprite/phase: unarmed sprite 24+frame, armed sprite 0+frame (frame from sine bob, or from facing*vx when L/R held).
  5. `try_jump` (grounded, down NOT held, jump buffer) -> jump(1). @0x4286f0
  6. `try_run` again (only reachable when down is held, since try_jump took the other case).
  7. "Fencing mode" flag (ebp): opponent alive, |dy| < 48 (3 tiles), |dx| < 58, I face the opponent, and (opponent
     faces me OR |dx| < 15). @0x4287f6-0x4288bc
     - fencing: holding a direction only turns you toward the opponent side and accelerates `vx += 0.21*xaxis`
       -> with 0.85 drag the walk speed is **1.4 px/tick** (back-pedal too). @0x428a18-0x4289b8
     - not fencing: holding L/R -> **run(1)** unless the hand point (0x54, y-1) is inside a solid tile and you push
       toward facing (then stay and push at 1.4). @0x428921-0x428a75
  8. `vx += 0.21*xaxis` is skipped if `0x99 != 0` and xaxis == facing (recoil blocks forward). @0x4289a0-0x428a16
- Unarmed stance writes `0x88 = 2` every tick (@0x4287d4) -- see deadly tiles, hypothesis T15.

### 3.2 RUN (0x428ab0)
@0x428ab0-0x428f79
- Entry msg 1: if airborne -> jump(1) (no coyote); else skip the wall/stop checks and do the per-tick body.
- msg 0: airborne -> **jump(1000)**; hand point in solid tile -> stance(1); event 0x70&1 (body contact) and timer > 15 -> stance(1).
- `try_duck(|vx| > 1.0)` -> duck(1000) = SLIDE if |vx| > 1, duck(1) otherwise. Needs down + jump buffer + timer > 4. @0x428b04-0x428b15
- `try_jump` -> jump(1). @0x428b82
- `apply_brakes`: grounded `vx *= 0.9`, then |(vx,vy)| capped at 3.0, |vx| < 0.1 -> 0. E:18647-18670
- if `0x89 == 0`: `vx += 0.21*xaxis` (x1.2 = 0.252 if unarmed), skipped when 0x99 != 0 and xaxis == facing;
  then `update_vel_flip` (facing := sign(vx) if that direction is held, E:19383-19396). @0x428b92-0x428bf2
- Phase/sprite 8/9/10, footstep when the frame becomes 10.
- event 0x70 & 0xe (hit/clash) -> stance(1). **xaxis == 0 -> stance(1)** (immediately, also on the entry tick). @0x428e44-0x428e67
- `try_wall_sword_collide` true -> stance(1) (E:22144-22198; armed with sword thrust flag only).
- msg 0: `try_throw_sword` (armed + attack buffer -> throw wind-up). Then attack buffer -> `try_attack_ex(1)` (unarmed running attack = kick).
- Steady speed: unarmed 2.52, armed 2.10. Turning: no skid state; opposite input decelerates by 0.9v - a and facing flips when vx changes sign (update_vel_flip).

### 3.3 JUMP (0x428f80) -- airborne (rising, falling, wall cling, wall jump)
@0x428f80-0x4299ad. Prelude every call:
`walls = (0xac|0xad) & 0xc`; `leftSolid = solid(x-6, y)`, `rightSolid = solid(x+6, y)` (tiles at FEET height);
`wallDir = leftSolid ? -1 : (rightSolid ? +1 : 0)`; `0xd0 *= 0.9`.
- Entry msg 1000 (walked/fell off, from stance/run/duck): `0x89 = 6`; if jump buffer -> **do_jump now** (vy -2.75, vx*0.5), 0x89 = 0. @0x429075-0x4290a0
- Entry msg 1001: 0x89 = 15, 0x91 = 1 (no sender found; unused).
- Entry msg 1: straight to the air update.
- msg 0 with `0x89 > 0` (**coyote window**): jump buffer -> do_jump (normal jump, vx halved, no state switch), 0x89 = 0.
  While 0x89 > 0 the landing check, wall jump, attacks and head bump are all skipped. @0x429280-0x429287
- msg 0 normal:
  - grounded -> **run(1)** (landing; run(1) with no input goes on to stance(1) in the same tick). @0x429297/0x429700
  - ceiling flag -> `0x90 = 3` (no more wall jumps).
  - if `wallDir != 0 or 0x88 != 0`, `vy >= -2.0625`, `0x90 <= 2`, jump buffer -> **WALL JUMP** (3.4).
  - else: `try_throw_sword` (armed + attack): if `0x88` (cling) -> vx = leftSolid ? +3.0 : -3.0, vy = 0, facing set.
    Else attack buffer -> `try_attack_ex(0)` (armed stab / unarmed kick); if `0x88` -> vx = leftSolid ? +2.25 : -2.25,
    vy = 0, sprite 44. @0x429483-0x4294f9, @0x429730-0x429775
  - event 0x70&1 -> `head_bump` (3.8).
- Air update (all paths): phase += 1; sword arm; then
  - not clinging: `update_vel_flip` (unless 0x91), `vx += 0.21*xaxis`. Rising (vy<0): sprite 29 armed / 8 unarmed.
    Falling: sprite 30 armed / 9 unarmed. **Cling start**: falling (vy >= 0), `walls != 0`, xaxis != 0 and
    sign(xaxis) == sign(vx) (after the accel) -> `0x88 = walls`, 0x8c = 0. @0x429780-0x4297c0
  - recoil (0x99 > 0) without cling: sprite 41, 0xc0 *= 0.5.
  - `0x89 == 0 -> 0x91 = 0`; `apply_brakes` (air vx *= 0.89, |v| <= 3); unarmed: `try_pickup(8)`.
- Wall cling (0x88 != 0), see 3.5.

### 3.4 Wall jump (inside JUMP) @0x429600-0x4296fa
Conditions (code): in JUMP, msg 0, `0x89 == 0`, `(wallDir != 0) || (0x88 != 0)`, `vy >= -2.0625` at callback,
`0x90 <= 2`, jump buffer > 0. No facing or direction requirement. No contact required: a solid tile within 6 px of the
feet point, at feet height, is enough.
Effect: consume buffer; `do_jump` (vy = -2.75, vx *= 0.5); `n = old 0x90`; `vy *= 1/(1 + 0.25n)` (-2.75, -2.2, -1.833);
switch to jump(1) (runs one full air update inline); **if down held: vy = 0** else wall-jump sound; restore phase;
`0x90 = n+1`; **vx = rightSolid ? -2.0 : +2.0** (overrides the halving and the inline braking); if xaxis == 0 facing := sign(vx).
Gravity is then added: next movement uses vx = ±2.0, vy = -2.6 / -2.05 / -1.68 (or +0.15 with down).
Note the direction asymmetry: `wallDir` prefers the left tile, the kick direction prefers the right tile. If the jump is
allowed only by `0x88` (cling memory) while no tile is within 6 px, rightSolid = 0 -> vx = +2.0 regardless of side.

### 3.5 Wall cling / slide (inside JUMP) @0x429137-0x429247, 0x4293e5-0x429450, 0x429160-0x429204
- While clinging and `walls != 0` (contact this or last tick): 0x8c = 0 (cling never expires while in contact);
  push `vx += 0.21*s` with s = toward the wall (left flag -> -1, else +1). Only when `0x90 > 2` does a held direction
  override s. **Input direction is ignored while clinging (0x90 <= 2): you cannot let go by pressing away.**
- Clinging and no contact for 2 ticks: normal air control.
- Vertical: f = clamp(0.15*0x90 + 0.5 + (down ? 1 : 0), 0, 0.9).
  - 0x90 == 0, not holding down (yaxis <= 0): `vy = (vy - 0.3) * 0.5` -> converges to vy = 0 at the movement step (hang).
  - 0x90 == 0, holding down: `vy *= 0.9` -> terminal slide 1.5 px/tick.
  - 0x90 = 1/2: `vy *= f` (0.65 / 0.8; 0.9 with down) -> terminal 0.43 / 0.75 (1.5 with down).
  - 0x90 >= 3: vy *= 0.9, sprite 61; on the tick 0x90 == 3: 0x90 = 4, 0x1c = 15, `0x99 = max(|0x99|,15)` (exhausted slip).
- Sprite 40, facing := away from the wall. If 0x8c > 5 -> 0x88 = 0 (cling ends 6 ticks after losing contact).
- Slide particles/sound when not in the "hang" case.

### 3.6 DUCK (0x4262b0) -- duck, slide, prone crawl, squashed
@0x4262b0-0x42684d. Sub-state 0x78 = 3.
- msg 1 (duck): sprite 11, `0x89 = 15`; unarmed: try_pickup(12).
- msg 1000 (**slide**, from run with |vx| > 1): sprite 12, `0x12 = 1` (no body collision), `0x88 = 1`, `0x89 = 15`.
- msg 1001 (**squashed**, someone landed on your head): sprite 35, `0x88 = 2`, `0x89 = 15`, `0x99 >= 10`.
- Every tick: sword points pinned to the body, 0xc0 = 40.
- If `0x89 == 0` (inputs read only after the 15-tick lock):
  - down held: squashed (0x88==2) -> stance(1); otherwise continue.
  - down released: sliding -> `0x88 = 0, 0x12 = 0, 0x89 = 3`, sprite 11 (slide turns into a 3-tick duck); else -> stance(1).
  - jump buffer -> consume; duck (0x88==0) -> **stance(1)**; slide -> duck(1). (No jump from duck/slide.)
  - attack buffer -> try_attack_ex(0) (duck attack, combat).
- Grounded physics:
  - slide (0x88==1): if |vx| > 1: smoke, 0xf = 30, **vx *= 0.975 only (no apply_brakes, no 3.0 cap)**.
    If |vx| <= 1: 0xf--, `apply_brakes` (x0.9) then x0.975; if xaxis held, vx² < 0.0625 and 0xf == 0 ->
    **vx = 0.25*sign(xaxis)** (prone crawl, sprites 12/63). Slide never ends on its own while down is held.
  - duck (0x88 != 1): `apply_brakes` (x0.9); if xaxis held and 0x89 == 0 and vx² < 0.5 -> **vx = 0.25*sign(xaxis)**
    (duck-walk, sprites 11/62).
- Not grounded -> **jump(1000)** (coyote).

### 3.7 Attack states (movement side only; combat agent owns the rest)
- try_attack_ex (E:19322-19363): if facing away from opponent and holding a direction, facing := held direction first.
  Armed -> STAB. Unarmed -> KICK if no opponent, |dx| > 22, airborne, or called from run (edx=1); else PUNCH.
- PUNCH (0x41e4a0): every tick apply_brakes first. Entry: `vx += 2*facing` (after the brake, so no cap that tick),
  0x89 = 13. At 0x89 == 6 a recoil `vx -= facing` (if it hit) or `-0.5*facing`. Ends -> stance(1). No jump cancel.
- KICK (0x424680):
  - ground entry: `vx += 3*facing`, 0x89 = 22, then x0.95 and apply_brakes (cap 3) -> at most 3.0 next movement. @0x424c30
  - air entry: 0x91 = 1, 0x89 = 44, sprite 18, **vx *= 0.975 per tick, no air control, no 0.89 drag, no 3.0 cap**. @0x424adf-0x424a14
  - landing while 0x91 set and kick timer 0x8c <= 4: hop: `vy -= 1.5`, `vx = facing*max(2,|vx|)`, 0x89 = 33, sprite 60, then x0.95 and apply_brakes (cap 3). @0x424912-0x424a02
  - air kick with body contact -> head_bump; success -> jump(1). @0x424b8c-0x424be0
  - 0x89 -> 0: stance(1) (which goes to jump(1) if airborne).
- STAB (0x4272f0): ground: x0.95 and apply_brakes then lunge `vx += 3*facing` or (some entry paths) `vy = -0.75`
  and `vx += 2.25*facing` (@0x4279c4-0x4279d6, path selection not fully traced). Air: if moving in facing direction,
  **vx *= 0.975 per tick, no brakes, no cap** (@0x42734f-0x4277a9). 0x89 = 32. Ends -> stance(1).
- THROW (0x427000): armed + attack while running or airborne (`try_throw_sword` is checked before attack in run and
  jump). 0x89 = 30, apply_brakes every tick (decelerates; no run accel). Sword released at 0x89 == 15 only if attack
  is still held; if attack is released after timer > 5 (and before release) -> stab(1000). Ends -> run(1).
- STUN (0x427ca0, entered from events 0x700000 E:23228-23229/@0x42b246): lasts while 0x99 != 0; `vx *= 0.925`;
  attack buffer cleared every tick, **jump buffer is not**; ends -> run(1) (which runs try_jump on entry).
- Squash (duck 1001) see 3.6.
- DEAD / EGGNOGG: not movement-relevant (dead body bounces: landing `vy *= -0.5` when 0x18 != 0, E:21570-21575).

### 3.8 Head bump (E:21788-21814)
In JUMP (msg 0, non-coyote, no wall jump) or air KICK, if last tick's events have bit 1 (body overlap) and
`opp.y - my.y > 6` (opponent's feet more than my radius below mine) and `my.vy >= 0`: `my.vy = -2.0`, opponent gets
pending event 0x80 -> next tick opponent switches to duck(1001) (squashed 15 ticks, inputs ignored) (E:23222-23226,
@0x42add2). vx is untouched.

## 4. Movement constants (all code-read)

| quantity | value | where |
|---|---|---|
| gravity | +0.15/tick (float), after the state callback, unless 0x13 | E:23533-23535 |
| jump impulse | vy = -2.75, **vx *= 0.5** | do_jump E:19116-19130 |
| jump height | fixed: no jump-cut; jump bit is only read as an edge (buffer). Apex 17 ticks, height 23.85 px (feet) | no code reads held jump in JUMP |
| fall terminal | |(vx,vy)| <= 3 in apply_brakes, then +0.15 gravity -> vy <= 3.15 at the movement step | E:18660-18665 |
| air accel | +0.21*xaxis, then x0.89; terminal 1.699 | @0x42913f/0x42931d, E:18655 |
| ground run accel | +0.21 (armed) / +0.252 (unarmed) after x0.9; terminal 2.10 / 2.52 | @0x428b8d-0x428be5 |
| stance drag | x0.85 (+0.21*xaxis only in fencing / wall-push cases -> 1.4) | @0x4286d2, @0x4289a9 |
| speed cap | |(vx,vy)| <= 3.0 in apply_brakes (run, jump, duck(non-slide), punch, kick ground, stab ground, throw); |vx| < 0.1 -> 0 | E:18647-18670 |
| duck walk / prone crawl | exactly 0.25 px/tick | @0x426822, @0x4267c6 |
| slide | entry needs |vx| > 1 from run; decay x0.975/tick while |vx| > 1, no cap; then x0.8775 | @0x426617-0x426745 |
| wall jump | vx ±2.0, vy -2.75/(1+0.25n), max 3 per airtime | @0x429600-0x4296fa |
| wall cling hang | vy -> 0; slide with down 1.5 terminal | @0x429160-0x429204 |
| wall-cling attack kick | vx ±2.25 (unarmed kick) / ±3.0 (armed throw), vy = 0 | @0x4294b0, @0x429730 |
| head bounce | vy = -2.0 | E:21810 |
| ceiling bonk | y snapped, vy *= -0.5 in movement, then logic sets vy = -0.15 (-> 0 after gravity) and **vx *= 0.5** | E:21526-21531, E:23450-23452 |
| wall hit | vx *= -0.25, wall flag 4/8 | E:21584-21593 |
| landing | vy = 0 (alive) ; dust+thump if vy > 1.5 | E:21533-21579 |
| body radius | 6.0 (players collide at distance <= 12) | E:20447, E:25296 |
| coyote | 6 ticks (leave tick + 5) | jump(1000) @0x429075 |
| jump/attack buffer | 10 ticks (usable on the press tick and 9 more) | E:24575-24580, E:25250-25256 |
| duck/slide lockout | state timer > 4 (5th tick in stance/run) | E:19073 |
| duck input lock | 15 ticks after entering duck/slide/squash | @0x42654f |

Hitboxes: map collision uses a single point (the feet) only (check_map_collide E:18676-18718). Combat bbox
`bbox_hit_ex` (E:19185-19241): width 12 armed / 8 unarmed centered on x, height taken from the current sprite's metrics
-> ducking/sliding lowers the hurtbox through the sprite, not through a state flag.

## 5. Input handling

- Jump and attack are **edge-triggered with a 10-tick buffer** (0xa0, 0xa1). Set to 10 on the press tick (before the
  update), decremented after the update; consumed (set to 0) by whatever uses it. Re-press needs a release tick.
- **The jump buffer is also the trigger for duck, slide, and stance->run-with-down.** Down alone never ducks (down alone
  only changes the sword guard/y axis). Duck = hold down + press jump (stance, timer > 4). Slide = run with |vx| > 1,
  hold down + press jump (timer > 4). From stance, down + direction + jump = run(1).
- Down blocks every ground jump (`try_jump` requires down not held, E:19143). Down does not block the wall jump; it
  turns it into a flat kick (vy = 0).
- Coyote: 6 ticks after walking off (entry tick plus 5). A jump buffered within 10 ticks before walking off fires on the
  entry tick only if it was not already consumed on the ground (i.e. it was pressed while down was held, or during a
  state that does not jump).
- Landing jump: landing goes jump -> run(1); run(1) runs try_jump, so a jump pressed up to 9 ticks before landing fires
  on the landing tick (no ground tick). Each such hop halves vx.
- Left+right: x axis = +1 (right) but raw bits 4 and 8 both stay in 0x9f; try_run/update_vel_flip/try_attack read raw
  bits. Up+down: y axis = +1 (down) and bit 0x10 is set.
- Up: no movement effect in the code paths read (sword guard only; respawn_self uses y axis, see 7).
- Recoil: 0x99 != 0 blocks acceleration toward facing in stance and run (not in air).

## 6. Walls, ledges, special tiles, rooms

- Map collision is a single feet point (E:18676-18718, E:21461, E:21523). Horizontal: x += vx; if the point is in a
  solid tile, x = previous x, wall flag, `vx *= -0.25`. Vertical: y += vy; if solid: moving up -> ceiling (flag 2,
  snap, vy *= -0.5, then logic vy=-0.15 and vx*=0.5); moving down -> floor (flag 1, snap to 0.15 above the tile,
  vy = 0). **The body above the feet never collides with tiles**: overhangs and low ceilings only matter when the feet
  point reaches them, walls only block if the tile at feet height is solid.
- If the feet point starts inside a solid tile: `resolve_pos_dir` (E:21262-21369) spirals up to 4 tiles to the nearest
  free tile and moves half the distance per tick; the vertical integration (y += vy) is skipped that tick, vy keeps
  accumulating gravity.
- No step-up, no slopes, no one-way platforms (no tile flag other than solid / deadly / ids 5, 6, 9, 10, 0x1e is read
  by the movement code), no ladders, no ledge grab. No ice/conveyor/bounce: no friction is read from tiles.
- Tile table at 0x55ab44, stride 0x2c: +2 solid, +4 deadly.
  - deadly tile (water/pit; 0x1e is a player-coloured pit) at the feet after movement -> die, unless `0x88 == 2`
    (E:21614-21621). 0x88 == 2 is also written every tick by unarmed STANCE and by squashed duck (see T15).
  - id 5 (spikes; inference from player_stab_at): only on a VERTICAL collision, kills if old vy > 0.45 or old vy < 0.15
    (E:21594-21598, @0x423ff5). Standing/walking on it gives vy = 0.15 exactly -> safe. Horizontal contact -> plain wall.
  - id 6: trigger_mine_pos on vertical contact (E:21599-21601).
  - id 9/10: eggnogg goal (E:23465-23524).
- Falling below the map -> die (E:23414-23423).
- Rooms (528 px wide): unless you are the leader moving toward your goal, x is clamped to [roomL+8, roomR-8]
  (E:21463-21502). **The clamp does not touch vx and sets no wall flag** (the `0xad & 1` test at @0x423b80 always reads 0,
  0xad was cleared at @0x423ac6): no bounce, no cling, speed is kept while pinned. Leader crossing in his direction
  sets 0x9d, the active room follows the leader, the loser is respawned 160 px ahead with a 30-tick freeze (0xd)
  (E:23424-23432). Loser more than half a screen + 16 px behind -> respawn_self (E:23206-23217).

## 7. Player vs player

- Circle collision of feet points, radius 6 each (E:25289-25388): if distance <= 12, both are pushed apart along the
  normal, **x only** (y never changes), by half the integer-rounded overlap each, clamped to the room; then
  `circle_collide(0.5)` (E:18858-18904) averages the normal velocity components (perfectly inelastic) and vy is
  restored -> only vx is exchanged. Both get event bit 1.
- Skipped if either player is dead (0x18) or has 0x12 set (sliding / prone crawl): **sliders pass through**.
- No standing on heads: falling onto a head (feet > 6 px above the other's feet, overlap) -> head bump (vy -2.0) and
  the other is squashed (duck 1001, 15 ticks no input). Re-squashed on every bounce.
- Running into a stationary opponent: relative normal speed is averaged -> you lose about half, they gain it.
- Run: body contact (event 1) for more than 15 ticks in RUN -> stance(1) (@0x428afe-0x428b57).

## 8. Momentum quirks (the valuable part)

Q1. **Jumping halves vx** (do_jump). Ground jump from a 2.52 run -> 1.26 -> after the same-tick air update 1.31.
    Running off a ledge without jumping keeps 2.52 (then x0.89+0.21/tick toward 1.7).
Q2. **Wall jump sets vx = ±2.0** (not halved, above the 1.7 air terminal), the only jump that does not lose speed.
    Down + wall jump = vy 0 horizontal dash at 2.0.
Q3. Wall jump needs no contact: any solid tile within 6 px of the feet at feet height. A ledge you just walked off
    counts once your feet drop below its top and coyote (6 ticks) is over.
Q4. Head bounce: vy -2.0 with vx untouched.
Q5. Ground lunges are added AFTER the 3.0 cap of that tick: punch entry vx += 2 (up to ~4.3 px moved on the next
    movement from a run), stab entry vx += 3 (up to ~4.8 armed from a 2.1 run). Ground kick is capped (adds before the brake).
Q6. Air kick (unarmed) and air stab (armed, moving toward facing) replace air physics by x0.975/tick, no drag, no cap,
    no control: long horizontal carries (a 1.7 start covers ~1.7*(1-0.975^44)/0.025 = 45 px horizontally during a 44-tick kick
    vs ~15 px of normal air drift without input).
Q7. Wall-cling attack/throw kicks: vy = 0 and vx 2.25 (kick, then x0.975 no cap) / 3.0 (throw wind-up, x0.89).
Q8. Slide decays only x0.975 with no cap while |vx| > 1 -> any speed above 3 that enters a slide is preserved.
    (Only way above 3 found on the ground: punch/stab lunge tick, external impulse 0x4c.)
Q9. Impulse 0x4c/0x50 (sword clash pushes, E:23305, E:23369) is added after all caps (E:25265).
Q10. Room-edge clamp keeps vx (no bounce): you can stand pinned at a room edge with vx = 2.52.
Q11. Ceiling bonk halves vx and kills vertical speed.
Q12. Fast fall: the |v| <= 3 vector cap trades vx for vy: near terminal fall, horizontal speed is limited to
     sqrt(9 - vy²); holding a direction while falling also lowers vy at the movement step (3.15 -> ~2.86).
Q13. Wall-jump counter 0x90 is reset by ANY state switch (anim_switch_ex) other than the wall jump itself, e.g. an
     air attack, or landing.
Q14. Kick-hop: landing within 4 ticks of starting an air kick gives vy -1.5 and vx = facing*max(2,|vx|) (then cap 3).
Q15. Stance glide: releasing the direction switches run -> stance on the same tick, and stance only multiplies by
     0.85 (no 3.0 cap, no 0.1 snap-to-zero): from 2.52 you glide 2.52*0.85/0.15 = 14.3 px.

## 9. Tech hypotheses (testable)

Conventions: tick = one game update. "T0" = the tick the first listed input is pressed (it is polled before movement).
Observe x,y (0x24/0x28), vx,vy (0x34/0x38), state pointer 0x158, sprite 0x04, 0x88, 0x89, 0x90.
Confidence: H high (direct code read, simple path), M medium (path traced but interactions untested), L low.

T1. Coyote jump (H). Run unarmed at full speed toward a ledge, keep holding the direction, never press jump. On the tick
    the feet leave the floor (state goes run -> jump with 0x89 = 6), press jump on any of that tick or the next 5.
    Expect: normal jump (vy -2.6 at the next movement, vx halved). Press on the 7th tick (0x89 == 0): no jump unless
    near a wall (T4). @0x429075-0x4290a0, @0x429280.
T2. Buffered landing jump / bunny hop (H). In the air, press jump 1..9 ticks before landing. Expect: on the landing
    tick state goes jump -> run -> jump in one tick (0x158 stays jump), vy = -2.75 that tick, no grounded tick, vx halved.
    Press 10+ ticks before: no jump. @0x429700 + run entry try_jump @0x428b82.
T3. Jump-halving test (H). Run at 2.52, press jump. Expect vx after the jump tick = (2.52*0.5 + 0.21)*0.89 = 1.308.
    Same speed run off a ledge without pressing jump: vx after 1 air tick = (2.52+0.21)*0.89 = 2.43.
T4. Wall jump (H). Stand next to a wall at least 1 tile high at feet height, jump (T0), keep the jump released, press
    jump again at T0+5 or later while still within 6 px of the wall. Expect vx = ±2.0 away from the wall, vy -2.6 at the
    next movement, 0x90 = 1. Pressing at T0+1..T0+4 is buffered (10 ticks) and fires automatically at T0+5 if still
    in range. Second and third: vy -2.05 / -1.68 effective; fourth press does nothing (0x90 = 3). @0x429600.
T5. Down wall-kick (H). As T4 but hold down when pressing jump. Expect vy = 0.15 at the next movement (flat), vx ±2.0,
    0x90 incremented.
T6. No-contact wall jump / ledge kick (M). Stand still at a ledge edge, step off slowly (e.g. let stance drift carry
    you: tap the direction 1 tick, release) so that 6+ ticks after leaving the floor your x is still within 6 px of the
    ledge tile's side. Press jump. Expect a wall jump (vx +2.0 away from the ledge, vy -2.75) although you never touched
    a wall: a "double jump" off ledges. @0x428f99-0x42902b, @0x429600.
T7. Wall cling hang (H). Jump at a wall, hold toward it; once falling (vy >= 0) and touching (wall flag this or last
    tick), state stays jump with 0x88 = 4 or 8, sprite 40. Keep holding or release: vy at the movement step goes to 0 and
    stays (indefinite hang). Pressing away does nothing (still 0x88, vx pushed into the wall each tick). Hold down:
    vy -> 1.5. @0x4293e5, @0x429160-0x429204, @0x429930.
T8. Cling counter dependence (M). After 1 or 2 wall jumps, cling again: hang speed is 0.43 / 0.75 px/tick instead of 0.
    After the 3rd wall jump (0x90 = 3) cling gives the exhausted slip (sprite 61, 0x99 set to 15) and pressing away
    works.
T9. Wall-attack launch (M). Unarmed, cling (T7), press attack. Expect state kick, vx = ±2.25 away from the wall,
    vy = 0, sprite 44, then vx *= 0.975 per tick (no control) while falling under gravity. Armed: state throw, vx = ±3.0,
    vy = 0, then x0.89. @0x4294b0, @0x429730.
T10. Air-kick carry (M). Unarmed, jump while running, then press attack in the air (far from the opponent). Expect
    state kick, sprite 18, vx decays exactly x0.975 per tick, holding directions has no effect, for up to 44 ticks or
    until landing. Compare horizontal distance with a plain jump. @0x424adf, @0x424a08.
T11. Kick-hop (M). Unarmed, in the air press attack so that you land within 4 ticks (kick timer 0x8c <= 4). Expect on
    landing: state stays kick, sprite 60, vy = -1.5 (before gravity), vx = facing*max(2,|vx|) then x0.95 x0.9 capped
    at 3, 0x89 = 33. @0x424912-0x424a02.
T12. Punch / stab lunge exceeds the cap for one tick (M). Unarmed close to the opponent (<= 22 px), standing: press
    attack -> next movement moves vx = 2 (+ previous vx*0.9). Armed, standing or running: press attack -> stab lunge
    adds 3 (or 2.25 with a -0.75 hop on some entry paths) after the brake; expect one movement step > 3 px.
T13. Head bounce + squash (H). Fall onto the opponent so that your feet are > 6 px above theirs and within 12 px.
    Expect: your vy = -2.0 (vx unchanged), next tick opponent state duck with sprite 35, 0x88 = 2, 0x89 = 15, inputs
    ignored for 15 ticks. Bouncing again re-squashes. E:21788-21814, @0x42add2.
T14. Slide through the opponent (H). Run at |vx| > 1 for >= 5 ticks in run state, hold down, press jump -> slide
    (sprite 12, 0x12 = 1). Slide into the opponent: no push, no velocity exchange, you pass through. Keep holding down:
    after |vx| <= 1 for 30 ticks you can crawl at 0.25 px/tick, still with 0x12 = 1. E:25289-25292.
T15. Unarmed stance water immunity (M/L). Unarmed, find water (deadly tile) one tile deep on a solid floor at the same
    level. Run toward it, release the direction ~14 px before so that you glide in stance (x0.85) into the water.
    Expect: no death while in stance (0x88 == 2 each tick); death as soon as you run/jump (0x88 != 2) inside it.
    E:21614-21621, @0x4287d4. Low confidence that such a pool exists in a map.
T16. Safe spikes (M). Walk onto a spike tile (id 5) from floor at the same height, stand and jump on it. Expect no
    damage while vy at the vertical collision is 0.15..0.45 (standing, landing after <= 3 ticks of fall). Landing from a
    real jump kills. E:21594-21598.
T17. Duck/slide needs the jump button (H, negative for "down ducks"). Hold down alone: no duck (state stays stance,
    only the sword guard changes). Hold down then press jump with timer > 4: duck. In stance, down + direction + jump
    -> run, not slide. In run before 5 ticks: the jump press is buffered and the slide happens on run tick 5 if the
    buffer (10 ticks) still holds and |vx| > 1 (unarmed reaches 1.03 at run tick 5; armed needs 7 ticks).
T18. Fencing walk (H). Facing an opponent who faces you within 58 px (|dy| < 48), hold a direction in stance: state
    stays stance, speed converges to exactly 1.4 px/tick (forward and backward); no run. Opponent turned away and
    > 15 px: run instead. @0x4287f6-0x4288bc.
T19. Stun-exit jump (M). While stunned, press jump within the last 9 ticks of the stun. Expect jump on the exit tick
    (stun -> run(1) -> try_jump), attack presses during stun are discarded. @0x427ce8, @0x427da7.
T20. Attack resets wall-jump count (M). Do 3 wall jumps (0x90 = 3), then an air attack; after it ends you are in jump
    with 0x90 = 0 and can wall jump 3 more times. anim_switch_ex @0x41ba07.
T21. Room-edge speed retention (M). As a non-leader (or with no leader), run into the room edge: x pinned at
    roomL+8 / roomR-8 while vx stays 2.52 (not zeroed). @0x423b80.
T22. Fall-speed strafing (L). Fall long enough to reach terminal: no input -> vy 3.15 at each movement; hold a direction
    -> vy lower (~2.9-3.0) because of the |v| <= 3 vector cap. E:18660-18665.
T23. Feet-only collision (H). Walk under a 1-tile-high gap: passes standing (no duck needed). Jump into a ceiling next
    to an overhang: only the feet point matters, so the head enters tiles freely. E:18676-18718.

Negative findings (code):
- No variable jump height / jump cut: the JUMP state never reads the held jump bit.
- No double jump except via wall jump (incl. the no-contact ledge case), head bounce, coyote.
- No jump out of a slide or duck on the ground (jump press = stand up / slide->duck).
- No step-up, slopes, one-way platforms, ladders, ledge grab, ice/conveyor/bounce tiles in player movement.
- You cannot release a wall cling by pressing away (while 0x90 <= 2); only jump, attack/throw, landing, or slide down with down.
- Air control is identical rising and falling; no air brake beyond x0.89.
- Up has no movement effect (except respawn_self: vy = 2*yaxis at respawn, E:22631-22634, i.e. hold up to respawn with vy -2, down with +2; respawn enters jump(1), 15 ticks invulnerable).

## 10. Open points
- STAB entry paths (which of +3 vs +2.25/-0.75 hop applies when) not fully traced; combat agent may confirm.
- Measured "+0.075/tick" ground accel disagrees with code (+0.21/+0.252 then x0.9); re-measure the first ticks.
- Sprite numbers in jump (8/9 unarmed vs 29/30 armed) overlap run frame numbers; 0x09 may select a sheet.
