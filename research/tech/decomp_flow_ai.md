# EGGNOGG+ decompilation notes: match flow, respawn, camera, input, RNG, built-in AI

Source: `/home/user/loafiieee/yule/eggnoggplus-win/ghidra/eggnoggplus.exe.c` (raw Ghidra export). "L1234" = line in that file.
Supporting Yule files: `lua_manager.c` (L120-230 addresses, L7027-7075 offsets), `hooks.c` (L290-340 addresses), `rollback_schema.c` (L58-90 globals layout), `MAP_FORMAT.md`, `mods/ai_opponent/*`.

Legend: **[code]** = read directly from the decompile. **[inf]** = my inference. **[?]** = could not be recovered.

## 0. Global caveats

* **`ROUND()` = probably truncation.** Ghidra prints every x87 `fistp` as `(int)ROUND(x)`. The process FPU default is round-to-nearest (Yule `fp_control.h`: canonical x87 CW 0x037F), but GCC emits truncating casts for C `(int)` conversions. Several places only make sense with truncation: `thing_roomnum_isra_3` L19005 (otherwise a room would change at its midpoint), `game_update_camera` L20664-20669 (otherwise the camera would snap one room too far). **[inf]** I treat `(int)ROUND(x)` as C truncation toward zero everywhere below.
* **Player state machine not decompiled.** The player animation/state functions (`_player_anim_stance/_run/_jump/_duck/_punch`, called through `thing+0x158`) and the tile callbacks (spikes, mines, ...) are jump-table targets, so Ghidra did not decompile them. Walk speeds, attack frames and hazard kill code are **not** in this file. `_game_start` (0x42F760, the GAME-state enter) and the four map defs `_mapdef2/_bigsmelly/_bubblebattle/_basketsword` were not decompiled either.
* **Thing pool.** 16 slots of 0x15C bytes at `_things` (0x542080) (L20518: 0x570 dwords). Slot 0 is never used. `thing_new` L19488 allocates round-robin starting at `_latest`.

### Struct fields I resolved (player = thing type 1)

Corrections and additions to the framework's `PLAYER_OFS_*` names:

| ofs | meaning | evidence |
|---|---|---|
| 0x0B | player index 0/1 | `player_new` L20444 |
| 0x0D | **per-thing freeze/hitstop counter** (thing update skipped while >0) | game_update L24627-24631; set to 30 on room-transition respawn L23430; ≥3 on blocks L22182/L22970/L23093 |
| 0x10 | "drowned/sunk" flag (set when killed by a liquid tile; suppresses the skeleton and the airborne-corpse hold) | L21621, L22489, L22628, L23244 |
| **0x11** | **UNARMED flag (1 = no sword)**. The Lua name `HAS_SWORD` is inverted. | `player_die` L20856 drops a sword only if 0x11==0; `try_drop_sword` L20620 sets 0x11=1; `player_new` L20452 sets 1 in karate mode; `player_respawn` L22525/L22529 |
| 0x12 | ghost (no body collision) | collision loop L25289/L25292 |
| 0x13 | no gravity | L23533 |
| 0x14 | movement locked (velocity zeroed instead of `player_update_movement`) | L24817-24829, set in liquid death L21655 |
| 0x18 | dead/respawn timer (0 = alive). Set to 120 on death | `player_die` L20851-20852 |
| 0x1C | generic countdown (decremented each tick) | L24633-24637 |
| 0x2C/0x30 | previous x/y (used to revert illegal room crossings) | L21513-21515 |
| 0x4C/0x50 | impulse accumulator, added to velocity after the thing loop | L25265-25275 |
| 0x54/0x58 | sword-hand position; 0x5C/0x60 = sword tip | L22397-22417 |
| 0x70/0x74/0x84 | event flags current/prev/pending; 0x84→0x70 shift at the end of the post loop | L25398-25406 |
| 0x78 | state id: 8 = dead, 9 = "in goal/eaten" (or a sword in water) | `player_die` L20837, L20846; L23465 |
| 0x7C | **invulnerability timer** (no hits while >0): 15 after respawn, 300 in the ending | L21928, L21978, L22556, L24458; decremented in `player_update_logic` L23196 |
| 0x8C | state timer (ticks in the current state) | L23195 |
| 0x98 | facing ±1 | |
| **0x9A** | **HP (100)**. Punch hits subtract 12 or 25 (doubled from behind); a stab subtracts 100 | L20445, L22904-22919, L23030-23034, `player_stab_at` L19427 |
| 0x9B | room index (from x/528, lags one tick) | `player_update_movement` L21457-21459 |
| **0x9C** | **goal direction**: P0 = +1 (pushes right), P1 = -1 (pushes left). Fixed for the whole match | `player_new` L20432-20433 |
| 0x9D | "crossed a room edge this tick" (leader) | L21509, L23447 |
| 0x9E/0x9F | previous/current command bits | |
| 0xA0/0xA1 | jump/attack buffer | |
| 0xA4/0xA8 | analog x/y in [-1,1] (x: +1 = right; y: +1 = down) | L24560-24591 |
| 0xAD | collision flags (1 = ground, 2 = ceiling, 4/8 = walls) | |
| 0x120..0x12C, 0x152..0x154 | AI scratch (see §7) | `ai_input` |

### Globals

All game globals, rule fields and AI/debug flags (0x541E04..0x55A380) are listed in the table in §9.

---

## 1. Tick and frame structure

### Main loop: `mad_run` L3694-3780 [code]
* Logic rate: `mad_set_logic_rate(0x3c)`, i.e. **60 ticks/s** (L3666, L27626).
* Each loop iteration computes `due = wrapper_get_ticks(60) - _logic_ticks`. **The cap is 4**: if more than 4 ticks are due, it runs 4 and drops the backlog (`_logic_ticks = now`), so a long stall makes the game slow down instead of catching up (L3717-3721).
* For each tick: `_mad_ticks++` → `wrapper_handle_events()` (SDL pump) → `input_update_events()` → `state_update()` (the current state's update, i.e. `game_update(1)` in GAME [inf: the state table is behind an unrecovered jump]) → `input_clear_events()` (L3732-3744).
* **Render once per loop iteration, only if at least one tick ran** (L3745-3753). So there are at most 60 rendered frames per second and 1-4 logic ticks per frame. Rendering never runs game logic.
* In menus, `menu_common_update` L27999 calls `game_update(0)`: the attract/background simulation (no input stage). It also consumes RNG (§6).

### Order inside one `game_update(param_1)` L23995-25411 [code]
1. Set glitch-synth inputs. A debug key, `keydown(0x27)`, restarts the match with `game_init()` and, if not started yet, `game_start_countdown()` (L24096-24108). Ctrl+key 0x3F returns to the main menu (L24109-24113). `_debug_slowmo` skips 15 of 16 ticks (L24114).
2. **Paused → return** (no tick counted) (L24117-24121).
3. Waterfall sound (uses `frnd`), crowd/chant (score maps only) (L24127-24280).
4. **Two RNG draws every tick**, unconditionally: `rnd(0,32)` and `rnd(0,11)` pick a random tile of the active room to animate (L24281-24292).
5. Colour lerp (L24293-24347).
6. `tile_action_ex` on all 33×12 tiles of the active room (hazards, chandeliers, mines and so on are driven here) (L24348-24360).
7. **Room-change bookkeeping** when `_game_active_room != _game_old_active_room`: `reset_room()` if the game has started (re-runs the room's tile actions, which re-spawns map swords and resets hazards [inf]), leader HP +25 capped at 100 (L24361-24388).
8. Start countdown: one particle every 30 ticks, then `_start_countdown--` (skipped in debug mode) (L24389-24417).
9. End/score logic (L24430-24521).
10. `tiledef_update`, `_lerp_time--` (L24523-24526).
11. **Input stage**, only if `param_1 && _start_countdown==0 && _end_countdown==0` (L24527). Loops over things in slot order, players only: human `main_player_poll_cmds` or `ai_input` (§5, §7).
12. **Thing update loop**, unless `_freeze` (world hitstop) (L24623-24835). In slot order:
    * `0x0D` freeze>0: decrement and skip everything (including buffer decay) (L24627-24631).
    * Non-players: `sword_update_movement` (swords, with the water and goal-tile logic) or the generic `thing+0x158` callback.
    * Player: skipped entirely if the opponent is the leader and the win condition holds (L24789-24792). Clamp the analog values; `player_update_movement` (or zero velocity if 0x14); `player_update_logic`; `0x9E = 0x9F` (L24793-24831).
    * Then decay the buffers: `0xA1--`, `0xA0--` if >0 (L25250-25256).
13. If `_freeze > 0`: `_freeze--` and skip steps 12-14 (L24836).
14. **Post loops** (L25262-25409):
    * (a) For each player: `vel += impulse`; if `HP<1` and alive, set flag 0x400.
    * (b) For each player: if flag 0x400 → `_freeze += 6` and `player_die`. Then circle push-apart against every other non-ghost living thing. During that push, x is clamped into the active room. Then `check_hits()`, append to the danger list, shift the event flags.
15. **Camera** update (runs even during hitstop) (L24838-24908).
16. Ambient room particles (consume RNG) (L24909-25225); `particles_update`; `_game_ticks++` (L25226-25228).

### P0/P1 asymmetry [code + inf]
* Players are processed in **thing-slot order**, not player-index order. P0 is allocated before P1 in `game_init` L20530/L20542 and is never reallocated (respawn reuses the struct), so **P0 normally has the lower slot and updates first**. Exception [inf]: if allocation wraps (P0 in slot 15, P1 in slot 1). `thing_new` starts at `_latest`, and `game_init` resets `_latest=0` before `mapgen_build_map`; map-spawned things could shift the slots.
* Consequences:
  * P1's movement/logic sees P0's *already updated* position in the same tick, while P0 sees P1's previous-tick position.
  * `check_hits` runs P0 first, then P1, but a hit's lethal effect only appears as a pending flag (0x84) or as HP. Deaths are applied next tick in post loop (b), after **both** HP checks in loop (a). **So mutual same-tick hits trade (double KO)** [code: `player_check_opponent_hit` L21972-21980 only rejects targets already dead/flagged in 0x70/invulnerable, and the victim's 0x70 doesn't include this tick's hit yet].
  * In a double KO, `player_die` runs for P0 then P1, so the final `_leader=P0`, `_loser=P1`. Next tick each dead player's logic sees `opponent.state==8` and clears leader and loser (L23247-23250). **A double KO leaves no GO.** Each kill adds 6 ticks of hitstop, so a double KO adds 12.
  * Room-transition freeze: when P0 is the leader, P1 is respawned before P1's own iteration in the same tick, so it loses that tick's update. When P1 is the leader, P0 already updated that tick. Both lose exactly 30 updates; the start is offset by 1 tick.

---

## 2. Match flow

### Map/room layout [code]
* `mapgen_build_map` L29247: `_map_w = (roomdef_count-1)*66 + 33` tiles, 12 tiles high, room = 33 tiles = **528 px**. Total rooms = **2N-1** (N = `_roomdef_count`). Room `N-1` is the centre; rooms 0 and 2N-2 are the ends. Source rooms are mirrored outward from the centre.
* Start: `game_init` L20463-20566 places both players at the map centre x (`player_new` L20429), **P0 at -28 px, P1 at +28 px**, y = 96 (map_h/2 × 16), then `find_good_spot`. Camera = midpoint. Active room = `camera/528` = centre room. Leader = loser = none.
* Rules come from the map def: `mapdef_start` L28585 zeroes 0x55A2F8..0x55A320 (**this also resets the scores**) and sets the armed respawn limit to 4. Maps: CLASSIC (`mapdef1`), mapdef2, bigsmelly, bubblebattle, basketsword (selector % 5), plus a hidden "SWORDSKETBRAWL" when the selector is <0 (round_end_any=1, armed limit 2, score target 7) (`mapgen_init` L29183-29240). [?] Which vanilla maps set karate (0x55A2F8) or 0x55A2FC: their defs were not decompiled.

### Countdown [code]
* `game_start_countdown` L20803: `_start_countdown = 90` (**1.5 s**), `reset_room()`, crowd cheer. [inf] `_game_start` (not decompiled) is the normal caller; the debug path L24099-24103 shows the same sequence: `game_init` → countdown → `_game_started=1`.
* Each tick: if `start_countdown % 30 == 0`, spawn the number particle `start/30` (3, 2, 1 at 90/60/30); then decrement (L24390-24413).
* **Input stage requires `_start_countdown == 0`** (L24527). During the countdown commands are not polled at all: no movement, no buffering. `0x9F` stays 0. Physics (`player_update_movement/logic`) still run, so the players settle onto the floor.
* The decrement happens *before* the input stage in the same tick. So the tick on which 1→0 happens is already a live input tick: **tick #90 after the countdown starts is the first controllable tick**.
* **Hold-through behaviour**: `0x9F` is still 0 from `player_new`. On the first live tick a button held through the countdown shows a rising edge (`(0x9F & bit)==0 && now set`, L24575-24580), so jump/attack buffers are armed on frame 1.

### Who may leave a room: GO / leader [code]
* `_leader` (0x541E0C) and `_loser` (0x542064) are thing pointers.
* **Only `player_die` creates a leader**: `_loser = victim; _leader = opponent(victim)` (L20844-20845), whatever the cause (kill, pit, liquid, hazard). **A suicide gives the opponent the GO.** In score maps a goal also sets `_leader` to the scorer (L24661).
* GO is cleared when:
  * both players are dead (dead-player logic, L23247-23250);
  * on room entry, if map rule 0x55A2FC is set (L23433-23445; this rule also heals the leader by +50, capped at 100);
  * at game init.
* **Room confinement**, `player_update_movement` L21449-21518:
  * Every player's x is clamped to `[roomL+8, roomR-8]` of the *active* room (roomL = active×528). The exception is the leader while it is in the half of the room toward its goal (`sign(x - roomCentre) == leader.0x9C`), which is not clamped.
  * If a move changes the room number, it is allowed only when the player is the leader **and** `newRoom - oldRoom == leader.0x9C` (forward). Otherwise the position is reverted to the previous x/y. **So only the GO player can advance, and only toward its own goal. Nobody can ever go back into a previous room.**
* GO arrow: drawn by `game_render` L21106-21132 whenever there is a leader and no win condition. It sits at the screen edge on the leader's 0x9C side, in the leader's colour, bobbing on a sine of `_game_ticks*10`.

### Room transition [code] (`player_update_logic` L23424-23446 + `game_update` L24361-24388)
* Every tick the leader writes `_game_active_room = leader.0x9B`. When this differs from the opponent's room and there is no win condition:
  * **The opponent is respawned with `player_respawn(160)`**, alive or dead. A dead opponent's 120-tick timer is overridden: it is revived.
  * Placement: 160 px ahead of the leader in the leader's goal direction. If that point is within 8 px of the leader-room edges, it goes 80 px *behind* instead.
  * Then: `opponent.0x0D = 30` (frozen 30 ticks), `opponent.0x9B = new room`. `player_respawn` sets invulnerability 0x7C = 15, and that only starts counting after the freeze, because 0x7C decrements in `player_update_logic`.
  * **Net: about 45 ticks invulnerable, of which 30 frozen but still solid (collides)** [code: the push-apart loop checks 0x12 and 0x18, not 0x0D].
* Next tick `game_update` notices the room change: `reset_room()` (tile actions of the new room), colour lerp, a sound, and **leader HP +25** (or 100 if it was ≥75).
* Swords/corpses left in the old room: nothing removes them explicitly [inf]. They are no longer in the active room and the camera can't show them. The armed-count for respawns counts all type-2 things, though. A thing pool of only 16 makes `sword_new` recycle the oldest loose sword (L20580-20593).

### Win condition [code]
* `game_is_win_condition` L18990-18999 is **true** if any of these holds:
  * `_end_countdown != 0`;
  * the active room is 0 or 2N-2 and ROUND_END_ANY (0x55A304) == 0;
  * there is a score target and some score ≥ target.
* Effects while it is true:
  * No hits (`player_check_opponent_hit` L21981-21984, `check_hits` L22913-22915).
  * No respawn (`player_respawn` L22482-22485). Dead timers frozen (L23236-23238).
  * **Every non-leader player is turned into a skeleton statue on the first tick, then each tick parked at y=-100 with timer=120 and cmd=0** (L24535-24553). Non-leader input polling and updates are skipped (L24556-24558, L24789-24792).
  * Camera locks onto the leader (L24850-24869).
* **The actual win**: `player_update_logic` L23465-23525. If the player is not in state 9 and its **centre tile is 9 or 10 (eggnogg `^`/`E`)** → `_end_countdown = 600`, "YOU WIN" particle, eggnogg burst, anim switch. There is no owner/side check: whoever touches a pool triggers the end. [inf] In vanilla only the leader can reach an end room.
* **Ending**: `game_update` L24430-24437 decrements `_end_countdown`. **Once it is below 420 (≥180 ticks = 3 s after the win), any attack press (`main_check_start`, keyevent mask 1 = pressed-this-tick, either player) returns to the menu; otherwise at 0 (10 s).** The input stage is off during the ending. Players get 0x7C=300 invulnerability in the score-map ending.
* **Suggested end-of-run timestamp**: the tick when `_end_countdown` (0x542044) goes 0 → 600.

### Score maps [code]
* Score target 0x55A30C, scores 0x55A314/0x55A318. **The only increment site is L24662.**
* A **sword thing (type 2)** that enters a liquid-flag tile of type 0x1E (team pool `1`/`2`):
  * scorer = `(tile.arg + 1) & 1`, so pool `1` gives P0 a point and pool `2` gives P1 a point;
  * score shudder 120, camera shake +5, `_leader = scorer`, cheer;
  * the sword is freed (L24649-24726, L25230-25242).
* When a score reaches the target (L24438-24521): winner/loser are set up; **both reaching it → "BOTH LOSERS"**; `_end_countdown = 599`, HP 100, invulnerability 300.
* **In non-score maps (score target 0, e.g. CLASSIC) the scores never change from 0.** Chant when someone is at target-1 (L24247-24279).

### Game modes/options [code]
* `DAT_0055a2f8 != 0` = **karate**: players spawn/respawn unarmed (`player_new` L20446-20453, `player_respawn` L22522-22530). Map-placed swords (`*` glyphs) still spawn (MAP_FORMAT.md).
* `DAT_0055a310` = armed respawn limit (default 4). At respawn: if (loose swords + armed players, counting the respawner) > limit **and** the respawner is in the active room → respawn unarmed (L22531-22551).
* `DAT_0055a304` = round end any (no automatic win in the end rooms).
* `DAT_0055a2fc` [? name] = on each room entry the leader loses the GO and heals +50 (L23433-23445).
* Player type: `DAT_0055a180/184` (nonzero = CPU, set by the HUMAN/CPU buttons in `main_layout` L27480-27492); chosen per thing in L24531-24534.

---

## 3. Death and respawn

### Causes of death [code unless noted]
1. **HP ≤ 0** (combat).
   * Stab: `player_stab_at` L19405-19429 subtracts 100 (and sets 0x84 bit 0x400000).
   * Unarmed strike: `check_hits` L22904-22919 subtracts 25, or 12 when the anim is `_player_anim_punch`; **doubled when attacker and victim face the same way (hit from behind)**.
   * At ≤0 the pending flag 0x200 is set (L23032-23034). Next tick, post loop (a) L25276-25278 sets 0x400, and loop (b) L25285-25288 does `_freeze += 6` and `player_die`.
2. **Liquid tile** (tile_info+8 flag; e.g. water, team pool 0x1E): `player_update_movement` L21614-21656. `player_die`, then 0x10=1 (sunk), 0x13=1, 0x14=1, velocity 0.
3. **Fall below the map** (`y > map_pixels_h` = 192 px): `player_update_logic` L23414-23422.
4. Hazards (spikes tile 5, mines, chandeliers, tentacles, spike balls): handled in undecompiled tile callbacks [?]. The Yule bot treats spikes as instant death and mines as a ~55-tick fuse (`mods/ai_opponent/bot.lua` L34-41, estimates).
* No off-screen death exists (§4).
* `player_die` is ignored while the victim is in state 9 (in goal) (L20837).

### `player_die` L20816-20907 [code]
* Leader logic as above. Crowd cheer: 0.75 if there was no leader, 0.5 if the leader died.
* State 8, cmd/buffers cleared, 0x02=1.
* If it was alive: timer **0x18 = 120 ticks (2 s)**, `vy -= 1.5` if not already moving up. If armed: drop a sword from the hand with angled velocity; this consumes `frnd(-1,1)`.

### Dead-player tick (`player_update_logic` L23234-23256) [code]
* The timer decrements only when there is no leader or no win condition.
* **Airborne-corpse hold**: if the tile under the corpse exists, is not solid, the corpse isn't "sunk", and the timer just reached 0, the timer is set back to 1. **A corpse in mid-air does not respawn until it lands** or leaves the map (`map_coord_tile` returns 0 outside the map).
* When the timer hits 0: `player_respawn_self()`.

### Early "warp" respawn of the living loser (`player_update_logic` L23205-23219) [code]
* Condition: this player is `_loser`, alive, and a leader exists.
  * d1 = (x - leader.x)·dir and d2 = (x - camera.x)·dir, where dir = **the loser's own** goal direction.
  * If `min(d1,d2) > game_w/2 + 16` → `player_respawn_self()`.
* Because the loser's goal direction is opposite to the leader's, this fires when the loser is **more than half a screen + 16 px behind the leader (in the leader's direction) and that far from the camera centre**. The loser is then teleported in front of the leader. **The leader cannot outrun a living loser.**
* `game_w` depends on the window (§4): **240 px at the default 960×640 window → threshold 136 px**.

### `player_respawn_self` L22618-22655 and `player_respawn(dist)` L22446-22612 [code]
* respawn_self:
  * if (!0x10 && EDX) → `skeleton_statue()` (a statue at the old spot; EDX is a caller register [?]);
  * **if the analog y is held, `vy = 2*analogY`** (hold up → hop -2, down → +2);
  * dist = 16 × `frnd(4,6)` = **64-96 px (random)**; respawn sound.
* `player_respawn(dist)`:
  * **Fails (returns 0) during a win condition.**
  * Base x = leader.x (or, with no leader, active-room centre ± 28 px on the respawner's own side: `centre + 28*opponent.0x9C`).
  * Offset = `opponent.0x9C * dist`, i.e. **ahead of the leader in the leader's travel direction**.
  * If the target is within 8 px of the leader-room edges: offset = -dist/2, i.e. **32-48 px behind the leader** (80 px for a room-transition respawn).
  * y = 96, then `find_good_spot`, with fallbacks at ±dist/2.
  * Clears 0x12/0x13/0x10/0x02, timer 0. Weapon by mode and armed limit. **HP=100, cmd/buffers cleared, invulnerability 0x7C = 15**, `_loser = self`, **facing = toward the base x (the leader)**. Respawn particles consume `rnd(0,3)`/`rnd5050` ×6; anim switch; sword arm update.
  * No input lock beyond what cmd=0 implies: the next input tick polls normally, and a held button gives an edge.

### Both die at once
* Covered in §1: no GO, both respawn after 120 ticks at room centre ±28 (`player_respawn` no-leader branch).

---

## 4. Camera

### Target (`game_update` L24838-24895) [code]
* No leader → midpoint of the two players.
* Leader and win condition → the leader.
* Leader and living loser → `leader + 0.25*(loser - leader)`.
* Leader and dead or no loser → `leader.x + 4 tiles (64 px) * leader.0x9C` (looks ahead).
* y target -16 px. Target x clamped to `[activeRoomL+16, activeRoomR-16]`; y clamped to `[game_h/2, 192 - game_h/2]`.

### Motion: `game_update_camera(tx, ty, 0.95, 0.95)` L20644-20685 [code]
* The target x is pushed so the view never crosses the room the target is in [inf: truncation, see §0].
* `cam = target + (cam - target)*0.95`, i.e. a **5 % per tick exponential approach**: about 20-tick time constant, about 60 ticks to settle.
* Shake: amplitude `_DAT_0055a37c`, random `frnd`, multiplied by `_DAT_0055a380` per tick (gameplay RNG consumed only while shaking).

### View size: `adjust_layout` L25540-25602 [code]
* `game_w = window_w / scale`. The scale is chosen so the virtual view is about 240-320 px wide and at least about 160 px high.
* Default window 960×640 (`app_state_init` L27641-27642) → scale 4 → **240×160 px**.
* 1920×1080 → scale 7 (8 fails the 160-px height test) → about 274×154 [inf with truncation].
* **The view is only about half a room wide.**

### Effects on players [code]
* The camera never kills. The only camera-dependent rule is the loser warp (§3, uses `_camera` and `__game_w`). **So window resolution changes when the loser warps.**

---

## 5. Input pipeline

### Raw keys → keyevent bytes (`input_update_events` L3316-3406, `input_clear_events` L3412-3447) [code]
* bit 1 = pressed this tick, bit 2 = held, bit 4 = released this tick.
* A press sets 1|2. A release sets exactly 4 (clears the held bit).
* At the end of the tick `keyevent = keys ? 2 : 0`.
* **A press and release within one SDL pump (shorter than one tick) leaves keyevent = 4 and is invisible to gameplay.**

### Command bits (`main_player_poll_cmds` L27825-27862) [code]
* 7 logical keys, 2 bindings each; polled with **mask 2 (level/held)**: left→0x08, right→0x04, up→0x20, down→0x10, attack→0x01, jump→0x02, start/menu→0x40.
* Plus `main_player_joy_cmds` L26241-26289: stick/hat/dpad with a deadzone of config% clamped 5-99 (default 15 %); x > dz → 0x04, x < -dz → 0x08, y > dz → **0x10 (down)**, y < -dz → 0x20 (up).
* **0x10 = down is confirmed** by `try_duck` L19062-19080 (duck = 0x10 + jump buffer). The Yule bot's `lib/actions.lua` labels UP=0x10/DOWN=0x20, which is wrong, so its "down_jump"/"slide" actually send up+jump.

### Stored per player (`game_update` L24554-24617) [code]
* `0xA4` = -1 if left, then **+1 if right overrides**.
* `0xA8` = -1 if up, then **+1 if down overrides**.
* **Edge-triggered buffers**: if the jump bit is newly set compared with last tick's `0x9F` → `0xA0 = 10`; attack likewise → `0xA1 = 10`.
* On the unpause tick (`_resumed`) a buffer equal to exactly 10 is cancelled.
* `0x9F = raw bits`, **so L+R or U+D held keeps both bits**. Then OR in a direction bit from the analog value.
* Buffers decay by 1 per tick at the end of that player's update (L25251-25256). Effective window: the press tick plus 9 more. **They do not decay while the player is frozen (0x0D) or during world hitstop (`_freeze`)**, but the input stage still runs then, so a press made during a freeze is kept at 10 and fires on the first live tick.
* Consumers seen: `try_run` L19048 (ground + L/R bit + jump buffer → consumes it), `try_duck` (down + jump buffer, needs state timer > 4), `update_vel_flip` (facing from the L/R bits and the sign of vx), `try_throw_sword` (R bit) L19288+.
* **Input delay**: none. Polled and applied in the same tick, rendered after.
* To re-trigger jump/attack the bit must be released for at least 1 tick.

---

## 6. RNG

### Generator [code]
* A single global `_mrand_seed` (0x496DA0). `u = s*0x41C64E6D + 0x3039; s = (u>>1) ^ u ^ (-(u&1) & 0xD0000001); return s>>16` (`mrand` L4129).
* `rnd`, `frnd`, `rnd5050`, `rndsign` and `onein` all advance the same state (L4143-4299). The `_ex` variants use a caller-supplied state (used by the AI debug stance with a local seed).
* **Seeded with `time(NULL)` at startup** (L3659).

### Consumers [code]
* **Every gameplay tick**: 2 draws for the random tile animation (L24282-24283), plus puzzle-tile draws every 8 ticks.
* Ambient room particles: per tick or `onein`, depending on the room ambience type 1-9 (L24909-25225). Waterfall sound `frnd` when waterfalls are present.
* **Gameplay-relevant**:
  * **respawn distance** `frnd(4,6)` (L22636);
  * dropped-sword velocity `frnd(-1,1)` in `player_die` L20886;
  * sword spin `frnd(0,360)` in `sword_new` L20600;
  * disarm launch `frnd(-5,5)`, `frnd(5,10)`, `rndsign` in `try_disarm_sword` L22695-22699;
  * map generation `_game_level = mrand()` and `__seed = mrand()` in `game_init` L20478/L20482 (decoration "random byte" args per MAP_FORMAT.md).
* **Cosmetic but stream-advancing**: respawn particles, clash sparks (`onein(10)`, `rnd(1,3)`, ... in `player_update_logic` L23307-23410), landing smoke `frnd` (L21542), hit-sound pitch, `sound_sword_ching` (3 draws), camera shake.
* Score maps only: cheer/whistle/crowd. These are gated on `_mad_ticks` differences (L20730, L24174-24175), so their draws depend on wall-clock tick history since boot.
* Menus: `game_update(0)` runs in menus while no game is started, so **the RNG state at match start depends on boot time and on how many ticks were spent in menus**.
* No RNG in the render path (checked `particles_draw_ex`, `draw_things`, `map_draw`, `draw_player_body`). [?] Particle draw callbacks not checked.
* Yule's `docs/classic-last-room-rng-fix.md`: a sound-only branch in `player_update_movement` (0x42440B) calls `frnd` depending on the `sound_creepy` result. So **audio state can perturb the gameplay RNG**.

### TAS/ghost implications [inf]
* Inputs alone don't reproduce a run. You must also pin `_mrand_seed` at a fixed point (e.g. the first tick of the countdown) and keep audio settings identical.
* The built-in AI uses **no** RNG (§7). Its behaviour is a deterministic function of the state.

---

## 7. Built-in AI (`ai_input` L17275-17567, `ai_init` L17573-17584)

**Summary**: the shipped AI is a *defensive stance dummy*. **It never sets the jump or attack buffers, so it never jumps, attacks, throws, ducks or slides.** It only writes the analog values `0xA4` (x) and `0xA8` (y). `game_update` then ORs the matching direction bits into `0x9F` (L24604-24617). [code]

### Per-tick logic
1. `0xA4 = 0`.
2. Probes, stored but unused in vanilla:
   * `0x154 = is_solid(x + 16*facing, y)` (wall one tile ahead);
   * `0x153 = !is_solid(x + 4*facing, y + 16)` (no floor just ahead, i.e. a ledge).
   * [inf] Hooks for unfinished "jump the wall / don't walk off a ledge" behaviour.
3. **Opponent dead (state 8) → do nothing** (skip to the debug tail).
4. **Threat** = nearest thing in the danger list other than itself. The danger list is built only from player things (L25283-25397), so in vanilla the threat is always the opponent.
   * Opponent: threat point = **opponent sword tip** (0x5C, 0x60). Predicted point = tip + 5 × opponent velocity (y uses `vy - 0.15`).
   * The "thrown sword" branch (type 2: predict 5 ticks with gravity 0.075, only when the sword is approaching) is unreachable in vanilla.
   * Stored at 0x120-0x12C.
5. **If the predicted tip is within 64 px (dist² ≤ 4096) of the AI's origin**:
   * Clamp the predicted point into the AI's own sprite bbox (current frame's rect, mirrored by facing).
   * **Turn to face it**: if `sign(tip.x - x) != facing` and |dx to predicted| > 8 → `0xA4 = ±1` for this tick.
   * **Match its height**: d = clampedY - own hand y (0x58); `0xA8 += sign(d)*|d|/(|d|+2)` (clamped ±1 per step). If |result| ≤ 0.5 it resets to 0. `0xA8` persists between ticks and is clamped to ±1 in `game_update`. It maps to the **down bit (>0.75)** or the **up bit (<-0.75)**.
   * So the AI raises its guard toward a high blade and lowers it toward a low blade, needing |d| ≳ 2 px for a full step: **it parries by matching sword height**.
6. **Reach probe**, computed but unused: reach = 22 armed / 5 unarmed + Σ geometric series(3, 0.855, 20) ≈ 19.79, so ≈ **41 px armed, 24 px unarmed** [inf truncation]. The series is "3 px/tick decaying ×0.855 for 20 ticks", the developer's model of a lunge/slide. If |dx + opp.vx*20| ≥ reach, the probe x is self.x + reach*facing; else the opponent's x. Result of `player_check_hit_spot` (1 = body, 8 = near the opponent's hand, i.e. it would be parried) → `0x152`. Never read. [inf] An unfinished "attack when the tip would land on the body" rule.
7. Debug knobs, all zeroed by `ai_init` (the `_testcontrol` block at 0x55A10C, 0x1C bytes):
   * 0x55A110: always walk toward the opponent;
   * 0x55A114: force a fixed stance;
   * 0x55A11C: random stance every 32 ticks (local `rnd_ex` seeded by `game_ticks>>5`);
   * `_testcontrol`: **mirror mode** (copies the opponent's cmd bits and buffers, with x mirrored).

### Bug/quirk [code]
* For AI players `0x9F` is **never cleared**. Only `player_die` L20847, `player_respawn` L22553 and the end-room statue L24540 write 0. `game_update` only ORs bits in.
* So the AI's direction/stance bits **accumulate until it dies**: after it has turned both ways and moved its guard both ways, `0x9F` holds L|R|U|D.
* [?] What this does depends on the undecompiled stance/run code; `update_vel_flip` and `try_run` read these bits. Worth observing in-game.

### Counters the developer's AI encodes (techniques to teach)
* **T1**: the AI turns toward any blade that comes within 64 px on its back side. Cross-ups only work if the hit lands before that turn (it needs the predicted tip to be more than 8 px across).
* **T2**: it predicts the tip only 5 ticks ahead from the *body* velocity, so a stance change (sword height) right before contact is not predicted. Change height late, within the last 1-2 ticks.
* **T3**: guard movement is rate-limited to `|d|/(|d|+2)` per tick with a reset deadband of 0.5. Tiny height differences (<2 px) never move its guard.
* **T4**: its idea of threat range is 64 px around its origin. Outside that it does nothing, so it can't punish a lunge started from outside 64 px.
* **T5**: intended reach model of about 41 px armed / 24 px unarmed with a 20-tick velocity lookahead. A good spacing rule: stay just outside 41 px, then lunge.
* **T6**: no anti-air or ground probes are wired in, so jump attacks and passing over it are unanswered.

### Yule `mods/ai_opponent`
A different AI, by the framework author, adapted from borbog/Eggnogg-AI; `lib/heuristic.lua`. Mechanics it assumes:
* jump is edge-triggered and needs a ≥5-tick release gap in its hold logic;
* the throw is "direction, then direction+attack 1 tick later";
* the slide is described as passing through hitboxes and as a way to pick up swords; crouch grabs swords;
* the loser can deliberately "warp" by running toward its own goal;
* mines are safe to step on and blow after about 55 ticks (an estimate);
* spikes are instant death;
* fight ranges: stab reach 22 px, engage 120×60 px.

These are the author's empirical claims, not code facts here.

---

## 8. Speedrun findings and tech hypotheses (testable)

Confidence: H = directly from code, M = code plus an inference, L = speculative.

1. **Countdown hold-through.**
   * Recipe: hold RIGHT (P0) and JUMP or ATTACK through the whole countdown.
   * Expected: the action starts on the first live tick, exactly 90 ticks after `_start_countdown` is set; `0xA0`/`0xA1` = 10 on that tick.
   * Code: `game_update` L24390-24417, L24527, L24575-24580. **H**.
2. **The opening kill is mandatory.**
   * Nobody can leave the centre room without GO, and GO only comes from a death. Vs the built-in AI (which never attacks) the fastest opening is an immediate kill (stab = -100 HP).
   * Expected: after the kill `_leader` = you, plus 6 ticks of hitstop.
   * Code: `player_update_movement` L21463-21518, `player_die` L20844-20845. **H**.
3. **Never suicide or self-KO.** A pit, liquid or hazard death hands the GO to the opponent. **H** (L20845).
4. **Room entry respawns the opponent 160 px ahead**, frozen 30 ticks and invulnerable for about 45 ticks.
   * Recipe: cross a room edge as leader, then jump over the frozen body within 30 ticks.
   * Expected: the opponent appears 160 px ahead (80 px behind if near the far edge), does not move for 30 ticks and cannot be hit until about 45 ticks.
   * Corollary: killing the opponent shortly before a room edge is wasted. The crossing revives them anyway, overriding the 120-tick timer.
   * Code: L23424-23432, L24627-24631, L22556, L21928/21978. **H** (passability **M**: the frozen body still collides, L25289-25392).
5. **Respawn-behind trick.**
   * When a respawn happens (death timer or warp) while the leader is within about (64..96)+8 px of the room's exit edge, the opponent spawns 32-48 px *behind* the leader.
   * Recipe: time the kill so the opponent's 120-tick timer expires while you're in the last ~100 px before the exit; or kill as you arrive there. Opponent corpses in mid-air add their fall time.
   * Expected: the respawn flash appears behind you and the path ahead is clear.
   * Code: `player_respawn` L22498-22506. **H** (the exact spot after `find_good_spot` **M**).
6. **Delay a respawn with an airborne corpse.**
   * Kill the opponent while it is over a long drop or gap. Its timer is held at 1 until the corpse lands on solid ground; a corpse that falls out of the map respawns normally.
   * Code: L23239-23246. **H** (small gain).
7. **Living loser warp** (for defense training or for predicting the AI).
   * The loser teleports 64-96 px in front of the leader when more than `game_w/2+16` behind both the leader and the camera centre.
   * Recipe: as non-leader, run toward your own goal. **Faster than dying (no 120-tick wait).**
   * Threshold is 136 px at the default window. Record the resolution.
   * Code: L23205-23219, `adjust_layout`. **H**.
8. **The end room removes the opponent.**
   * The moment the leader's room becomes 0 or 2N-2, the opponent is statued and parked at y=-100. No combat or respawn after that. The run ends when your centre tile is an eggnogg tile.
   * Expected: `_end_countdown` 0→600 on contact.
   * Code: L18990-18999, L24535-24553, L23465-23470. **H**.
9. **Don't die in the final room.**
   * Predicted outcome: a death there makes the statued opponent the leader. Its logic then sets `_game_active_room` back to the opponent's old room, which cancels the win condition. Then both are dead with no GO and respawn after about 120 ticks.
   * Recipe to test: walk into a pit or hazard in the end room before touching the pool.
   * Code: L20844-20845, L23424-23427, L24535-24553. **L/M**.
10. **Skip the ending.** Press attack after 180 ticks of the 600-tick ending to return to the menu. Code: L24431-24434. **H** (for timing the end of a run, use the 0→600 tick instead).
11. **Hitstop buffering.** Every kill freezes the world for 6 ticks (12 for a double KO). Inputs are still read and buffers don't decay, so press jump/attack during the hitstop and it fires on the first live tick. Code: L25286, L24623, L24836, L25250-25256. **H**.
12. **Avoid trades.** A same-tick mutual kill clears the GO and both respawn at room centre ±28 after 120 ticks. Code: §1, L23247-23250. **H/M**.
13. **The leader heals on room entry**: +25 HP, or 100 if HP ≥ 75. That's 4 punches' worth of buffer across rooms for unarmed runs. Code: L24381-24387. **H**.
14. **Input hygiene for scripted inputs.**
    * Hold each press for at least 1 full tick and release for at least 1 tick before a re-press.
    * Buffers last 10 ticks.
    * L+R → analog right wins, but both bits are stored; U+D → down wins, both bits stored. Test L+R and U+D for oddities in run/turn.
    * Code: L24560-24591, `input_update_events`. **H**.
15. **Respawn hop.** Holding up/down at the respawn tick sets vy = -2/+2. Probably irrelevant for a leader-only speedrun. Code: L22631-22634. **H**.
16. **Built-in AI exploits.**
    * (a) Approach from more than 64 px and lunge: it reacts only inside 64 px.
    * (b) Change sword height in the last 1-2 ticks before contact.
    * (c) Jump over it: there is no anti-air.
    * (d) After it has turned both ways its `0x9F` direction bits stick (L|R both held). Check whether it then walks or turns oddly.
    * Code: `ai_input` L17405-17520, game_update L24604-24617. **H** (what (d) does in-game **L**).
17. **Determinism for ghosts/TAS.** Write `_mrand_seed` (0x496DA0) on the first countdown tick and keep audio settings identical. Expected: identical runs from identical inputs, AI included. Code: §6. **M**.
18. **Start-room geometry**: P0 starts 28 px left of centre facing right, P1 28 px right facing left; the centre room is `roomdef_count-1`. Code: `game_init` L20540/L20556. **H**.

## 9. Raw address/offset table for scripting

| addr | name | meaning |
|---|---|---|
| 0x541E04 | `_debug` | debug flag (debug mode disables the start countdown) |
| 0x541E08 | `_game_active_room` | active room index |
| 0x541E0C | `_leader` | leader (GO) thing pointer |
| 0x542044 | `_end_countdown` | 600 on win |
| 0x542048 | `_start_countdown` | 90 at start |
| 0x54203C | `_game_started` | match started flag |
| 0x542058/0x54205C | `_player[2]` | player thing pointers |
| 0x542060 | `_controller` | (Yule name) |
| 0x542064 | `_loser` | loser thing pointer |
| 0x542068 | `_score_shudder[2]` | score-display shake timers |
| 0x542070 | `_freeze` | world hitstop counter |
| 0x542074 | `__seed` | map seed |
| 0x547BA0 | `_game_ticks` | game tick counter |
| 0x547BA4 | `_debug_slowmo` | slow-motion debug toggle |
| 0x55A10C | `_testcontrol` | AI mirror mode; AI debug flags 0x55A110/114/11C follow |
| 0x55A180/0x55A184 | P0/P1 CPU flag | nonzero = CPU |
| 0x55A2F4 | map selector | |
| 0x55A2F8 | karate | 1 = unarmed spawns |
| 0x55A2FC | [?] | GO reset + heal on room entry |
| 0x55A304 | round_end_any | 1 = no automatic end-room win |
| 0x55A30C | score target | |
| 0x55A310 | armed respawn limit | default 4 |
| 0x55A314/0x55A318 | scores | P0/P1 |
| 0x55A360/0x55A364 | camera x/y | |
| 0x55A37C/0x55A380 | camera shake | amplitude/decay |
| 0x55A324/0x55A394 | game_h/game_w | virtual view size |
| 0x496DA0 | `_mrand_seed` | RNG state |

## 10. Things I could not determine
* Walk/run speeds, attack frame data, sword clash rules: in the undecompiled anim functions.
* Hazard kill code (spikes, mines): in tile callbacks behind jump tables.
* The vanilla rules of mapdef2/bigsmelly/bubblebattle/basketsword, and the name of 0x55A2FC.
* `_game_start` body (presumably `game_start_countdown` + `_game_started=1`).
* `find_good_spot` placement rules: only partly read (L20161+); it searches within the active room using `0x9C`.
* Whether particle *draw* callbacks consume RNG.
