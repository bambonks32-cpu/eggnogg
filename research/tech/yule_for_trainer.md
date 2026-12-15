# Yule API notes for a no-FFI training / challenge-arcade mod

Paths: `S/` means `/home/user/loafiieee/yule/eggnoggplus-win/`. The `S/lua_manager.c` line numbers come from the repo source. The shipped DLL at `/home/user/eggnogg/.game/yule/SDL2.dll` reports `YULE_FRAMEWORK_VERSION=2.1.2`. Every `mod.game` name listed below also appears among its strings. Release manifests (checked 2026-12-15): stable 2.1.2, beta 2.2.6. Neither one mentions disabling FFI.

Everything here comes from reading source and docs. Nothing was run in the game. Items marked *inferred* follow from code paths but were not tested.

---

## 1. Save states (full-state blob)

| Function | Line | Shape |
|---|---|---|
| `mod.game.full_state_blob()` | S/lua_manager.c:11184 | returns `blob:string`, or `nil, err` |
| `mod.game.apply_full_state_blob(blob)` | :11213 | returns `true`, or `false, err`. It is a mutation (game-mutation guard, :3425) and is refused while online play suspends the mod |
| `mod.game.full_state_size()` | :11178 | returns the capacity for 128 things (:16696-16704). This is larger than a real blob, so use `#blob` |
| `mod.game.state_checksum()` | :11165 | CRC32 of a fresh capture (:16819-16847) |

**Format.** Magic `"EGG0"` (0x30474745), version 15 (:7077-7078). The header struct is at :7080-7148 and is 0x25808 = 153,608 bytes (static assert at :7154). After the header come:

- player0 (0x15C bytes)
- player1 (0x15C bytes)
- 16 thing slots of 0x15C each, 5,568 bytes
- the tilemap: w × h × 4 bytes, where each cell is (type, frame, flip, state)
- a `YMC3` managed-entity tail, present only when the map has entities (:7386-7407)

A vanilla map gives about **175 KB**. MODDING.md's "~45KB" is out of date.

**Header byte offsets** (little-endian int32 unless noted):

| Offset | Field | Offset | Field |
|---|---|---|---|
| 0 | magic | 92 | score_p0 |
| 4 | version | 96 | score_p1 |
| 8 | thing_count | 172 | score_shudder0 |
| 20 | active_room | 176 | score_shudder1 |
| 24 | start_countdown | 228 | camera_x (float) |
| 28 | end_countdown | 232 | camera_y (float) |
| 32 | game_level | 236 | camera_shake (float) |
| 36 | rng_seed | 240 | camera_shake_decay (float) |
| 40 | native_game_ticks | 244 | game_w |
| 44 | leader_mode | 248 | game_h |
| 56 | framework_tick_count (u64) | 252 | map_script_state (asserted) |
| 72 | map_selector | 30080 | transient slab (0x480) |
| 76 | map_mode | 31232 | thing_info |
| 84 | score_target | 31424 | room_info |
| 88 | armed_respawn_limit | 48900 | particles (0x19900) |
| 148 | freeze | | |
| 152 | player_mode0 | | |
| 156 | player_mode1 | | |
| 164 | loser_mode | | |
| 200 | tilemap_w | | |
| 204 | tilemap_h | | |
| 224 | tilemap_bytes | | |

**What the blob captures** (`full_state_capture_into`, :7522-7801):

- both players and all things
- the tilemap
- RNG (mrand and seed), native ticks, framework tick count
- scores, score target and rules, countdowns
- leader and loser
- active room
- camera, including shake
- particles, room_info and thing_info
- the transient slab (sound dedup timers and similar)
- the map-script snapshot (map.state, RNG, tick, timers, contacts, sprites)
- managed entities

Capture fails when a player pointer is missing ("player state unavailable") or when the camera or geometry values are not finite.

**What the blob does not capture:**

- Lua state
- audio voices and music
- `set_input` overrides
- the render camera
- body-hidden and sword-offset overrides
- mod UI

**Rules for applying a blob** (`full_state_apply_blob`, :7935-8173; validation at :7814-7933):

- The version and layout must match.
- `thing_count` must match.
- The tilemap w, h and byte count must match. In practice this means the **same map must be loaded**.
- The size must match exactly.
- The map-script content must be valid.

Apply loads the map-script state first, then the native fields. It **also restores `g_game_tick_count`**, so `tick_count()` jumps backwards. The rollback variant at :16808 keeps the tick count and cleans up the waterfall and crowd fields; the Lua wrapper does not use it.

**Usage notes**

- Applying from `on_tick` is safe: it runs before the native tick, as the order below shows.
- A rewind ring of about 175 KB per tick costs roughly 10 MB/s at 60 Hz. Store keyframes every N ticks and keep input logs to resimulate the ticks in between.
- Instant retry: capture once at the room start, then call `apply_full_state_blob(saved)`.

## 2. `simulate_ticks`

`mod.game.simulate_ticks(count=1, arg0=0)` → `ok, ran` (S/lua_manager.c:11237-11262).

- A negative count is an error. The count is clamped to 600.
- The current state must be the game state, or the call fails (hooks.c:17571-17606).
- Each tick runs `hooks_native_game_tick_callback` (hooks.c:17495). That covers clock prep, prev-cmd capture, native `game_update(arg0)` (0x42C590, `void(int)`, hooks.c:785), variable-room tile updates, content tile interactions and the map-script `dispatch_tick` (17294-17366). After it comes `hooks_finish_game_tick` (17402), which decrements the `set_input` tick counters.
- It does **not** run Lua `on_tick` or `on_tick_post`. The comment at :8294 confirms this is intentional for rollback.
- It does **not** mute the native synth, so simulated ticks play sound. Online rollback mutes through `hooks_set_native_synth_enabled(0)` (ggpo_net.c:6537 and 6844), but that call is not exposed to Lua.
- Input: native polling still reads the **real keyboard** unless `block_raw_input` is set or a `set_input(..., replace=true)` override is active (hooks.c:17368-17400, 20603).
- `arg0` has no documented meaning. Pass 0.
- Pattern from S/mods/ai_opponent/trainer.lua:126-135:

  ```lua
  set_input(0, m0, 1, true)
  set_input(1, m1, 1, true)
  simulate_ticks(1)
  ```

  This runs inside `on_tick`, up to 120 times per frame (lines 291-295).

**Live tick order** (`hooked_game_update`, hooks.c:20472-20601):

1. online update
2. `lua on_tick` (`g_game_tick_count++`, :15697)
3. block_next_tick check
4. native tick
5. `on_tick_post`
6. finish_game_tick

`on_frame` runs from SwapWindow after the full game render (:15764-15921), so whatever a mod draws ends up on top.

## 3. Reading state

**`mod.game.snapshot(player=0, include_tiles=true)`** (S/lua_manager.c:11749-11923) returns:

- `in_game`, `player_index`, `enemy_index`, `tick`, `native_tick`, `rng_seed`, `game_level`
- `start_countdown`, `end_countdown`, `leader_index` (nil when there is none)
- `error` (only set when a player pointer is missing)
- `player` and `enemy` tables
- flat fields:
  - `player_x/y/vx/vy`, `player_has_sword`, `player_facing`, `player_grounded`
  - `enemy_x/y/dx/dy/vx/vy`, `enemy_has_sword`, `enemy_facing`, `enemy_grounded`
- `room_index`, `room_width`, `room_height`
- `entities`
- `nearest_sword_dx/dy/x/y`
- `tiles_of_current_room[row][col]`

**Player table** (:10813-10888; struct offsets at :7005-7035):

| Field | Offset / notes |
|---|---|
| index, slot | |
| x, y | 0x24, 0x28 |
| prev_x, prev_y | |
| vx, vy | 0x34, 0x38 |
| dx, dy | |
| sprite_index | 0x04 |
| anim_phase | 0x94 |
| has_sword | |
| facing | 0x98, int8 |
| room_index | 0x9B |
| state_id | 0x78 |
| state_timer | 0x8C |
| cmd_bits, prev_cmd_bits | 0x9F, 0x9E |
| jump_buffer, attack_buffer | |
| collision_flags, prev_collision_flags | |
| event_flags, prev_event_flags, pending_event_flags | |
| skin_rgba, clothing_rgba | |
| action_blob, state_blob | hex strings |
| anim_ptr | |
| grounded, ceiling, wall_right, wall_left | |

A `state_id` of 8 or 9 means dying or dead (hooks.c:379; ai_opponent bot.lua:336).

**Other readers:**

- `entities(current_room_only=true, include_players=false)` (:11684). Each record has slot, type, x, y, prev_x, prev_y, vx, vy, dx, dy, room_index, state_id, flags and active. Swords also carry hex blobs. Type 1 is a player, 2 a sword and 3 a hazard. A type-3 thing is a K spike ball when its updater is 0x43C450 (hooks.c:396-398).
- `sword_snapshot()` (:11716) → `{p0_has_sword, p1_has_sword, swords={...}}`.
- `native_state()` (:10999) → game_ticks, rng_seed, game_level, score_p0, score_p1, score_target, leader.
- `combat_ledger()` (:11576) → deaths0/1, scores0/1, match_ends, last_winner.
- `room_tiles(room=0)` (:11299) → `{room, w, h, tile_w, tile_h, origin_x, origin_y, ids}`. `ids` is flat and 1-based; −1 means unreadable.
- `room_tile(col, row[, room=0])` (:11341). It defaults to room 0 in code, even though the docs say "active".
- `tile_solid(id)` (:11383), `is_solid(x, y)` (:13598), `map_size()` (:11559).
- `camera()` (:13536) → `{x, y, w, h}`, where x and y are the centre.
- `tick_count()`, `native_tick()`, `rng_seed()` (:10945-10985).
- `poll_cmds(p)` and `poll_cmds_raw(p, mode=1)` (:11264-11278). Mode 1 reports the press edge; mode 2 reports held state.
- `ai_match()` (:11590), `input_status(p)` (:11648).

## 4. Writing state without FFI

**Official writers:**

- **`apply_snapshot(t)`** (:12065-12155) writes:
  - `active_room`, the countdowns, native_tick, rng_seed, game_level
  - `leader_index`. It **defaults to −1**: leaving it out clears the leader.
  - the player and enemy tables through `game_apply_player_table` (:11960-11989): x, y, prev_x, prev_y, vx, vy, sprite_index, anim_phase, action_blob, state_blob, anim_ptr, state_id, state_timer, facing, room_index, the jump and attack buffers, the collision flags and has_sword. Writing cmd_bits is commented out.
  - entities through :11991. Things in that room that are not listed get **deactivated**.
- **`apply_sword_snapshot(t)`** (:12157-12218). It sets p0/p1 has_sword. It creates or writes each listed sword with slot > 0 that is not a player slot, and deactivates swords that are not listed. To **spawn a sword**, copy a real sword record and change its slot and position.
- `set_native_tick(n)` (:10966), `set_rng_seed(n)` (:10987).
- `set_player_render_colours` (:11104), `set_player_colour_index`.
- `set_player_body_hidden` (:11140), `set_player_sword_idle_offset` (:11155).
- `block_next_tick()` (:11229). Use it to freeze or pause the game while still drawing.
- `set_render_camera(x, y, zoom 0.25-4, {hide_players, hide_head_indicators, hide_go_arrow, hide_pause_button})` and `clear_render_camera()` (:13550-13590). These are visual only.
- `set_map_selector(n)` (:13521).

**No official API was found for:**

- killing a player
- camera shake
- setting the score or score target
- writing tiles
- creating hazards or mines
- teleporting the camera inside the simulation

**General workaround: patch the blob.**

1. `b = full_state_blob()`
2. Splice bytes at the header offsets from section 1, or into the player, thing or tilemap payload.
3. `apply_full_state_blob(b)`

LuaJIT has no `string.pack`, so int32 and float32 values must be encoded by hand (frexp and `bit` work; `bit` is part of the LuaJIT standard library, not FFI). Concrete uses:

- **Scores:** offsets 92 and 96; shudder at 172 and 176.
- **Shake:** camera_shake at 236 and decay at 240 (floats).
- **Tiles:** the tilemap section starts at `153608 + 2*348 + 5568`. Cells are 4 bytes each, in row-major order over tilemap_w.
- **Kill:** use `apply_snapshot` to teleport the player onto spikes, a mine or water (set prev_x and prev_y too), or use a map-script `map.defeat_player` (see section 7).

## 5. Starting and leaving matches; maps

- **`start_match(selector=-1)`** (:11541). The selector wraps modulo the map total. It calls `hooks_start_native_match` (hooks.c:10445-10460): refused online, then `game_reset()`, then the switch to GAME. −1 means the current selector.
- **`map_count()`** returns 5 vanilla maps plus the custom ones (custom_maps.c:5615). It rescans `maps/` if the folder changed (5395-5446).
- **`get_map_selector()`** (:13530) and **`set_map_selector(n)`**.
- **Selector order.** 0-4 are vanilla. Custom maps follow, sorted by `sort_order`, then name, then id (custom_maps.c:4184-4195).
- **No Lua call lists maps by name or id.** `custom_maps_selector_for_key` exists only in C. **Workaround:** give our maps a very low `sort_order` so they land at selector 5, 6 and so on, and/or check `room_tiles` and `map_size` after `start_match` to confirm the right map loaded.
- **Map location.** Custom maps load only from the game's `maps/` folder: nesting up to depth 8, at most 4096 directories, folders starting with `_` skipped, each package needing `data.json` and `data.map` (custom_maps.c:803-836). The mod schema has no `maps` field, so **a mod cannot ship maps inside its own folder**. Installation is a user step, or `io` writes while `io` still exists.
- **In-memory preview.** `custom_maps_install_preview_text` (custom_maps.c:6837; V1 only, 12 KB or less) is **not exposed** to Lua.
- **Leaving:**
  - `mod.goto_main_menu()` switches to MAIN (:13447).
  - `mod.enter_state(name)` and `mod.leave_state()` move in and out of custom states (hooks.c:18484-18509). Leaving returns to the saved `return_state`, or MAIN. *Inferred:* entering from GAME and then leaving resumes the match without a reset.
  - All three are refused online.
- **State names** (:6462-6479): main, main_initial, options, options_paused, pregame, remap1, remap2, game, error, mods, or a custom name. `is_state("menu")` matches any menu state.

## 6. Single-player setup

- **`register_menu_mode{id<=31, label<=23 chars, color, on_activate(player)}`** (:11402-11528), at most 8 per process. `on_activate` returns true to continue into the native map-select flow, or false to handle the mode itself (for example, call `start_match(sel)` directly).
- **`arm_ai_match(cpu_player, flag)`** marks the CPU side. See ai_opponent main.lua:113-142, which calls `arm_ai_match(1-who, false)`.
- **`register_bot_provider(...)`** supplies the per-tick bot input.
- **Dummy P2 without a bot:**
  - `set_input(1, mask_or_table, ticks=1, replace=true)` (:11601). The table keys are jump, attack, right, left, up, down, menu and mask (:10703).
  - `input_override(p, mask, frames, replace=false)` (:11620) works at poll level.
  - `input_clear(p)` (:11639) and `block_raw_input(bool)` (:11675).
  - Holding P2 idle means `set_input(1, 0, 1, true)` every tick.
- **Bit quirk** (measured, docs/yule-api.md): down = 0x10 and up = 0x20, which is the swap of what you might expect. The `CMD_*` constants are exported on `mod.game`.

## 7. Map authoring (MAP_FORMAT.md, in the Yule repo)

- **Rules** (248-271, 357): `mode` (swords or karate), `round_end_rooms` (inner_only or any), `score_target`, `armed_respawn_limit`, `eggnogg_color`.
- **Room format** (273-284): `vanilla_33x12`, or `variable_cells` with rooms 8-128 wide × 6-64 tall.
- **Room graph** (95-122): up to 17 rooms. Connections can apply to both players, player1, player2 or go. Rooms can also set focus and override ambient, tileset, spawn and opponent_spawn.
- **Spawns** (313-355): `players{"1":{x,y,facing},"2":...}`, plus markers of kind deny, allow, allow_p1 and allow_p2. There are at most 128 per room, and each must sit on a safe `@` floor. `opponent_spawn` takes default, always or never (1650-1696).
- **Glyphs** (604-676):
  - `@` floor
  - `X` spikes
  - `v` hanging spikes
  - `m` mine
  - `*` sword spawn
  - `K` spike ball
  - `W` / `w` / `~` water
  - `E`, `^`
  - `1` / `2`
  - `l`
  - `P` puzzley
  - and others

  K, `*` and m share a budget of 13 per room.
- **map.lua sandbox:** 2 MiB, 100k instructions per callback, Map API 36. It provides:
  - `map.players()` (Map API 31)
  - `map.set_player_position` (API 36, line 1836)
  - `map.defeat_player` (API 22, MODDING.md:1893)
  - `map.set_camera_point`
  - `map.state`
  - timers, contacts and sprites

  Shake is not implemented in map scripts.
- **There is no mod ↔ map-script API bridge.** lua_manager.c only calls map_script snapshot functions. Workaround channels:
  - **Mod → map:** drive P2 (the dummy) with `set_input` patterns that the map script decodes from `map.players()`. Or move a player into a trigger zone with `apply_snapshot`.
  - **Map → mod:** read `map.state` out of the blob. Entries are packed structs (map_script.h:236-247): `in_use u8, type u8, key_len u8, string_len u8, bool u8, pad[3], double number, key[], string[]`, stored in the blob from offset 252. Search the bytes for the key. Alternatively, signal through positions or tiles that the mod can see in a snapshot.

## 8. Drawing (call from `on_frame`)

- `mod.draw.rect(x, y, w, h, r, g, b, a | opts)` (:9751), `border` (:9780), `line` (:9811). The opts table takes bg/fill/color, alpha and line_w.
- `begin_overlay()`, `end_overlay()`, `flush()` (:9886-9917).
- `sheet_base(name)` and `sprite_id(sheet, i)` (:9919-9960).
- `draw_sprite(id | {sprite|id | sheet,index}, x, y, opts)` (:9962-10048). The position is the sprite centre in screen pixels. Options: flip, layer (0 or 1), scale, scale_x, scale_y, angle, tint, r/g/b/a.
- `text_at(text, x, y, scale | opts, r, g, b, a)` (:10119) uses the native 8×8 font. The scale goes through `ui_readable_text_scale` (:6530), which clamps it to 0.85-4, multiplies by a window factor, then clamps to 1.2-5. Width is about `len × 9 × scale` (:6538). For large titles, draw sprites from `sheet_base("glyphs")` at any scale.
- **World → screen** (mods/ak47/lib/draw.lua:49-70):

  ```lua
  s  = sw / cam.w
  sx = (x - cam.x) * s + sw / 2
  sy = (y - cam.y + 5.5) * s + sh / 2
  ```
- **Layering.** Mod drawing is always above the game. Only a map entity with `draw_layer:"behind"` draws behind the actors.
- **Ghosts.** Record `{x, y, sprite_index, facing, has_sword}` each tick, then draw `draw_sprite({sheet="sprites", index=...}, ...)` with a tint and low alpha. This needs no second simulation.

## 9. Audio

- `mod.audio.play_sfx(id | file, opts{loops, ticks, volume})` (:12359-12462). Volume is ignored for file sounds (measured).
- `play_music(file)` (:12464) uses the single global SDL_mixer music channel. `stop_music()` works only for the mod that started it (:12539).
- Limits (:108-113): 32 channels total, 8 per mod, 16 bytebeat cache entries, 4 MiB of PCM.
- Not available: pausing or ducking the native game music, pan, and pitch.

## 10. Input

- Callbacks:
  - `on_event(e)` with fields type, sym, scancode, mod, x, y and button (:15924-15936). Returning true consumes the event.
  - `on_tick`, `on_tick_post`, `on_frame` and `on_layout`.
- Game commands come from `poll_cmds(p, mode)` and `poll_cmds_raw(p, mode)` (mode 1 is the press edge, mode 2 is held), or from `snapshot().player.cmd_bits`.
- **Recording inputs for replays:** read `cmd_bits` in `on_tick_post`, or `poll_cmds(p, 2)` in `on_tick`.
- **Playing them back:** `set_input(p, mask, 1, true)` each tick.
- `mod.console.register(name, {help, usage, arguments, handler, gameplay})` (MODDING.md:238-289).
- config.cfg option types: bool, int[min,max], float[min,max], str, options[...] and action (MODDING.md:297-336).

## 11. Persistence and sharing

- **`mod.storage`** (S/lua_manager.c:2762-2852):
  - Values are bool, number or string.
  - **Strings are truncated silently at 255 bytes** (`MOD_STORAGE_STR_MAX` 256 with snprintf, :650, :2784-2815).
  - Keys must be under 64 characters and contain none of `: , CR LF TAB`. `__schema` is reserved.
  - Every set rewrites the whole file with `fopen("w")`, which is not atomic. Batch writes, and avoid writing every tick.
  - The ai_opponent codec writes 2000-character chunks, which conflicts with this cap. Use chunks of 250 bytes or less.
- **`mod.http`** (mod_http.c:23-40): GET only, 8 slots, 8 MiB response, URL up to 2048 wide characters, so about 2 KB of query payload.
- **`mod.fs`** offers only pick_file, pick_folder and find_file, which return paths and cannot read or write (mod_fs.c:506-512).
- **`mod.net`** provides a raw socket: connect, check, send, recv, close, connected and connecting (:13807-13813).
- **`mod.json`** provides encode and decode (:13869).
- **No clipboard API for Lua.** Clipboard exists only for the console's copy and paste.
- **Sharing ghosts or codes:** run-length encode the inputs and split them across storage keys. Share by HTTP GET or by a short code typed into a console command.

## 12. Lifecycle and safety

- Error handling: callback errors are logged and `error_count` goes up. There is no auto-disable and no time budget, only perf counters (:15712-15726).
- Hot reload runs in `on_frame` (:15764+).
- The game-mutation guard (:3425) flags a mod as gameplay-affecting the first time it calls any mutating `mod.game` function. Such mods are suspended or refused online.
- `os.exit` is redirected into the crash-report path (:6408-6442).
- Mods share one LuaJIT VM. Each mod's environment falls back to `_G`, so today `io`, `os` and `ffi` are reachable; our ak47 `lib/dev.lua` uses `io.open`. Expect `ffi`, and possibly `io` and `os`, to disappear.
- Capabilities: 29 ids in both the source and the shipped DLL (docs/capabilities.md).

## 13. Other relevant findings

- The `delta_time` event / time scale (:15582-15691) is clamped to 0.05-100. It could give slow-motion practice, but it was not checked whether a mod can set it outside the console.
- `block_next_tick` gives frame stepping: block every tick, and run `simulate_ticks(1)` on a key press. Remember that simulated ticks skip Lua `on_tick`.
- `apply_full_state_blob` resets `tick_count`, so mod timers should be keyed off our own counter, not `tick_count()`.
- Online play rejects every mutating call, so the trainer is offline only, which is fine.
- `define_state`, `list_box`, `grid_layout` and `with_style` (ui_helpers.lua) are all present in the 2.1.2 DLL and suit menus and medal screens.

---

## Risks for a no-FFI trainer mod

| Need | Official API? | Closest workaround |
|---|---|---|
| Kill or fail a player | No | Teleport onto a hazard with `apply_snapshot` (set prev_x/prev_y too), or have the map script call `map.defeat_player`, signalled through P2 inputs |
| Screen shake | No | Patch blob offsets 236 and 240 (float), or jitter `set_render_camera` |
| Set scores or target | No | Patch blob offsets 92, 96 and 84 |
| Write tiles | No | Patch the tilemap section of the blob, or author the layout in the map |
| Spawn sword or hazard | Partial | `apply_sword_snapshot` with a copied sword record. Hazards and mines come from map glyphs only |
| Instant retry | Yes | `full_state_blob` and `apply_full_state_blob`. Same map only. Tick count resets |
| Rewind or ghost via resim | Yes, with caveats | `simulate_ticks` skips Lua hooks, **plays sound**, and leaks the real keyboard unless `replace=true` or `block_raw_input` is used. Prefer recorded sprite ghosts |
| Find our map's selector | No | Low `sort_order` puts our maps at fixed selectors 5+. Verify with `map_size` or `room_tiles` |
| Ship maps with the mod | No | The user copies them into `maps/`, or `io` writes them while `io` still exists |
| Talk to the map script | No | P2 input channel plus reading `map.state` out of the blob |
| Store ghosts or records | 255-byte strings | Chunk at 250 bytes or less and run-length encode. Writes are non-atomic, so write rarely |
| Share | No clipboard or file read | HTTP GET about 2 KB, or console-typed codes |
| Large text | Font capped near 5× | Glyph sprites through `draw_sprite` at any scale |
| Packing floats for blob patches | No `string.pack` | Manual IEEE-754 encode with `math.frexp` and `bit` |
| Mute simulated ticks | No | Avoid resimulating during play, or resimulate only while paused |
