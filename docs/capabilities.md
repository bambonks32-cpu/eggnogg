# What Yule can and cannot change

Based on three sources, checked 2026-11-29 (details in `docs/yule-api.md`):

1. the website docs at <https://loafiieee.com/yule/docs/> (oldest);
2. the source repo <https://github.com/loafiieee/Yule> at commit `82fe442`
   (2026-10-01, framework 2.0.3, mod API 1 revision 15);
3. the shipped release manifests and the 2.1.1 `SDL2.dll` (strings only).

Nothing here has been run in the game yet. Statements marked **(inferred)** are our reading,
not something loaf's docs or source say outright.

## Summary

- **Maps are the strongest route.** A map package can carry custom objects (`entities.json`)
  and a sandboxed, rollback-safe `map.lua` that can read player input, move and damage
  players, give players health, spawn objects with hitboxes, health, signals and animations,
  lock doorways and move the camera. This works in online matches when both players have the
  identical package. The website docs still say none of this exists; the source and the
  shipped DLL say it does.
- **Ordinary Lua mods** have a wide presentation surface (HUDs, screens, menus, sprites,
  fonts, textures, audio, console commands) and an offline-only gameplay surface (read state,
  inject input, change time, save/restore state, start matches, menu modes, render camera).
  Gameplay-affecting mods are switched off during online matches.
- **Ordinary mods are not sandboxed.** The Lua VM is created with every standard library, so
  LuaJIT's `ffi` should be available. That would let a mod read and write game memory and call
  native functions directly, offline.
- **Core engine rules** (movement physics, sword combat resolution, player count, the native
  entity types) are not exposed as settings. Changing those needs new native hooks: extend
  Yule, or reverse engineer further.
- **The source is public but unlicensed**, and it includes loaf's Ghidra decompilation of the
  game. Ask before reusing any of it.

## 1. What can already be changed

### With a map package (works online)

| Goal | How |
| --- | --- |
| New levels | `data.json` + `data.map` with the native glyph set. |
| Room sizes and layout | 33×12 mirrored rooms; the repo adds `variable_cells` rooms (8–128 × 6–64) and a room graph with doorway connections. |
| Rules per map | `rules.mode` (swords/karate), `round_end_rooms`, `score_target`, `armed_respawn_limit`; spawn markers; per-room opponent spawning. |
| Look and feel | Per-room palettes and ambience, full tileset reskin, forced Eggnogg colour. |
| New tiles | Symbolic tiles with collision presets, animation, tint, constant forces. |
| Interactive tiles | Sensors with `on_enter` / `on_contact` / `on_leave`; change velocity and position of players, corpses, swords, hazards. |
| Read what players do | `map.players()` gives position, velocity, facing, grounded state, sword ownership and per-tick input edges. |
| Move or kill players | `map.set_player_velocity`, `set_player_position`, `move_player_to_room`, `defeat_player`. |
| Health systems | Optional player health with damage, healing, invulnerability and events. |
| New objects | `entities.json` types with sprites, named animations, regions (body / sensor / hitbox / hurtbox / solid), health, per-object variables, signals, spawn at runtime. Native punches, kicks, swords, spike balls and mines deal typed damage to them. |
| New mechanics built from those | Double jump, pickups, switches and doors, projectiles, checkpoints, portals, moving hazards, bosses: all are script-level combinations of the calls above. The repo mentions a `double_jump_demo` built this way. |
| Player appearance in a map | Tints, hide body, replace the player sprite with a custom object's animation. |
| Camera | Fixed point and zoom (draw only). |
| No-code authoring | The Greggnogg browser editor in the source repo (block logic compiles to `map.lua`). |

### With a cosmetic Lua mod (stays active online)

| Goal | How |
| --- | --- |
| HUD / overlay | `mod.on_frame` with `mod.ui` drawing. |
| Full custom screens and widgets | `mod.ui.define_state`, buttons, sliders, lists, grids, themes. |
| Native menu changes | `mod.ui.native_button`, `mod.on_layout`. |
| Art | Mod spritesheets, same-size texture packs for the four native atlases, 8×8 font glyphs. |
| Sound and music | `mod.audio` files, built-in synth ids, bytebeat; `data/tune*.txt` playlist. |
| Settings, saves, keybinds | `config.cfg`, `storage`, `mod.input`. |
| Read the match | `mod.game.snapshot`, `entities`, `combat_ledger`, `room_tiles`, `camera`, `poll_cmds`: stat trackers, kill feeds, coaching overlays. |
| Console commands | `mod.console.register`. |
| Outside world | `mod.http.get`, `mod.net` TCP, `mod.json`, file pickers, `interop` between mods. |

### With a gameplay Lua mod (offline/local only)

| Goal | How |
| --- | --- |
| Per-tick logic | `mod.on_tick`, `mod.on_tick_post`. |
| Bots | `mod.game.set_input`, `block_raw_input`, `register_bot_provider`, `arm_ai_match`. `mods/ai_opponent` in the repo is a full example. |
| Input macros, remaps, handicaps | Input injection; consuming events in `mod.on_event`. |
| Speed changes | Mutable `delta_time` event; `time.scale`. `mods/speedhack` is the example. |
| Flight, free camera | `mods/flight`, `mods/freecam` in the repo; `mod.game.set_render_camera`. |
| New main-menu modes | `mod.game.register_menu_mode` (max 8). |
| Save states, rewind, training tools | `full_state_blob` / `apply_full_state_blob`, `block_next_tick`, `simulate_ticks`. |
| Edit live state | `apply_snapshot`, `apply_sword_snapshot`, `set_rng_seed`, `set_native_tick`. |

## 2. What Yule does not expose

- **Movement and combat rules as data.** Gravity, run and jump speeds, attack timing, parry /
  stab / throw resolution and respawn logic are native. Scripts can override results
  (velocity, position, defeat, health) but cannot redefine the rules **(inferred)**.
- **Native entity types.** Custom objects are a separate managed system. They are not native
  swords, corpses or spike balls and do not get native physics for free. The repo says full
  weapons/equipment are still "under work".
- **More than two players.**
- **Synced gameplay Lua outside a map.** Only `map.lua` and `entities.json` are rollback-safe.
  An ordinary mod cannot add in-match network messages, and gameplay-affecting mods are
  suspended online.
- **Game-event callbacks for ordinary mods.** No "on kill" or "on sword pickup"; poll
  `combat_ledger()` and snapshots. (Map scripts do get player damage/defeat events when
  managed health is enabled.)
- **Broad networking.** HTTP GET only, four shared TCP client slots, no UDP, no listening.
- **Rendering beyond sprites, rectangles, lines, text** and same-size atlas replacement. No
  shaders. One global atlas of 8,192 sprite cells.
- **Other executables or platforms.** Hooks are fixed addresses in one 32-bit Windows
  `eggnoggplus.exe`. Linux support is that same executable under Wine. Release notes for beta
  2.1.0 mention restructuring "for future Linux/macOS support".
- **Security.** Not a sandbox for ordinary mods and not anti-cheat.

## 3. Routes, from least to most effort

| Route | Reach | Cost / risk |
| --- | --- | --- |
| A. Map package with `map.lua` + `entities.json` | New mechanics, objects, health, hazards, level rules. Online-safe. | Low to medium. Deterministic sandbox: no upvalues, no `^`, instruction and state budgets. Bound to a map rather than global. |
| B. Cosmetic Lua mod | UI, art, audio, telemetry, tools. Online-safe. | Low. |
| C. Gameplay Lua mod | Input, time, state save/restore, snapshot writes, menu modes. Applies to every map. | Medium. Offline only. |
| D. Lua mod using LuaJIT `ffi` | Direct memory access and native calls: physics constants, hidden state, anything with a known address. | High. Needs addresses (available in loaf's `hooks.c`, `lua_manager.c` and decompilation), can crash the game, bypasses rollback, offline only, breaks on a different exe. |
| E. Extend Yule | New hooks, new Lua or map-script APIs, synced state. | High. C, 32-bit MinGW, address work, rollback schema must stay correct. Needs loaf's agreement to be useful online (clients are paired on build fingerprints). |
| F. Our own proxy / rival API | Same SDL-proxy technique, our design. | Very high. Repeats solved work. |
| G. Decompile into an editable game | Everything. | Highest. Loaf's Ghidra output is a head start but is not ours to republish. |

## 4. Yule's source and contributing

- **Where it is.** The website's build page points at `github.com/loafiieee/Yule-src`, which
  this session could not open (not found, or no access). The repo that is actually public is
  <https://github.com/loafiieee/Yule>, with everything under `eggnoggplus-win/`. Its own
  `PUBLIC_SOURCE.md` calls it the *private development repository* and describes exporting a
  sanitised copy to `Yule-src`, so its public visibility may be unintentional or temporary.
- **How fresh.** Last commit 2026-10-01 (framework 2.0.3). The stable release is 2.1.1 and the
  beta is 2.1.0, so the published source is behind what players run. The gap looks like
  online/netcode and restructuring work; the mod API capability list is identical in the
  shipped DLL. Treat the repo as accurate for modding and possibly stale for netcode.
- **Licence: none.** There is no licence file, and `PUBLIC_SOURCE.md` itself says that
  visible source without a licence grants no reuse or redistribution rights. Read it, learn
  from it, link to it; do not copy code, docs or decompilation into this repo without loaf's
  permission.
- **Contribution process: not defined.** No CONTRIBUTING file or PR policy. `PUBLIC_SOURCE.md`
  says to add a licence "before inviting third-party contributions". Ask loaf in the EGGNOGG+
  Discord (<https://discord.gg/drZjbDwBQq>) before starting framework work.
- **Building.** Windows, MSYS2 32-bit MinGW (`C:\msys64\mingw32\bin`), 32-bit LuaJIT dev
  package, PowerShell, Python, Node.js. `bash compile.sh` links `build/SDL2_test.dll` and
  copies it to `SDL2.dll`. Tests run only through the guarded PowerShell runners in `tests/`;
  never launch test executables or the game from automation (`AGENTS.md`).
- **Rules for API changes** (from `MODDING.md`): breaking changes bump `MOD_API_MAJOR`,
  additive ones bump `MOD_API_REVISION` and add a capability id, and the manifest schema,
  docs and native tests are updated together. UI helpers live in `ui_helpers.lua` and are
  embedded with `tools/embed_ui_helpers.py --write`.

Files in the source repo worth reading (paths under `eggnoggplus-win/`):

| File | Why |
| --- | --- |
| `MODDING.md`, `MAP_FORMAT.md`, `docs/custom-content-system.md` | Fullest references for the mod API, map format and custom objects. |
| `mods/ai_opponent`, `flight`, `freecam`, `speedhack`, `options_demo`, `texture_pack_test` | Working example mods. |
| `maps/*`, `docs/examples/` | Example maps and an example entity package. |
| `hooks.c` (about 1 MB) | Every native hook and address. |
| `lua_manager.c` | Lua API implementation; player struct offsets (`PLAYER_OFS_*`); snapshot field names; the command-bit fix. |
| `rollback_schema.c` | Labelled description of the game's authoritative state. |
| `entity_*.c`, `map_script.c`, `content_*.c`, `room_graph.c` | The managed-object and map-script runtime. |
| `ghidra/eggnoggplus.exe.c`, `.xml` | Loaf's decompilation of the game executable. |
| `greggnogg/` | The browser map and object editor. |
| `docs/*.md`, `TODO.txt` | Design notes, audits and planned work. |

## 5. To verify on a real install

Console one-liners (`dev on` first):

| Question | Check |
| --- | --- |
| Installed version and API | `framework.api`, `sys.info` |
| Capability list | `lua.mod <id> return table.concat(mod.api.capabilities, " ")` |
| Is `ffi` really available? | `lua return jit.version`, `lua return pcall(require, "ffi")` |
| Snapshot shape | Dump the keys of `mod.game.snapshot(0, false)` and `mod.game.entities()` in a match. |
| Do custom objects work on stable? | Install an example map with `entities.json` from the repo and play it offline. |
| Does the example skeleton load? | `mods.info yule_starter` (see `mods/README.md`). |

## 6. Notes for the longer-term goals

- **Deeper gameplay mods.** Prototype a mechanic as a map package first (route A): it is the
  only route that works online and it is where loaf is investing. Use route C or D when the
  change must apply to every map or touch something scripts cannot reach.
- **Extending Yule.** The natural contributions are new map-script capabilities (they already
  have a versioned "Map API" counter) and new `mod.*` capabilities. Agree the design with loaf
  first; a private fork cannot play online with stock clients.
- **Reverse engineering.** Loaf's repo already contains a Ghidra export, hook addresses and a
  rollback schema. Our own notes, symbol maps and tools go in `research/`. Never commit the
  executable, game data, Ghidra project databases, or copies of loaf's decompilation.
- **Permission.** The project owner has madgarden's permission to mod the game. A full
  decompilation or redistributable rebuild is a bigger ask than modding, and building on loaf's
  unlicensed source needs loaf's permission too. Confirm both before publishing derived work.
- **Competition.** Rules, deadline and judging criteria are not in the docs or the repo. Get
  them from the Discord before choosing the first mod.
