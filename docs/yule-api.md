# Yule reference (condensed)

Condensed from the official Yule docs at <https://loafiieee.com/yule/docs/> as read on
2026-11-29 (31 HTML pages, the `api-data.js` file that the API pages render from, and the
linked `REPOSITORY_UPDATER.md`). Yule is by loaf (loafiieee); EGGNOGG+ is by madgarden.
This file is our working summary, not a copy of the docs. When the two disagree, the docs
and the running game (`help`, `framework.api`, `mod.api.capabilities`) win.

Nothing here has been tested against a live install yet. Places where the docs contradict
themselves are collected in [section 15](#15-doc-inconsistencies-and-things-to-verify).

### How current is this?

Three sources exist and they are not in step (checked 2026-11-29):

| Source | Version | Notes |
| --- | --- | --- |
| Website docs (`loafiieee.com/yule/docs`) | Oldest | Sections 1–15 below follow these. |
| Source repo <https://github.com/loafiieee/Yule> | Framework 2.0.3, mod API 1 revision 15, last commit 2026-10-01 | Its bundled `docs-site/` is a strict superset of the website. It adds custom objects, a much larger `map.*` API, `mod.console`, a render camera and more. See [section 16](#16-newer-than-the-website-what-the-source-repo-adds). |
| Shipped releases (`/yule/releases/latest.json`, `beta.json`) | Stable 2.1.1, beta 2.1.0 | Newer than the repo source. Release notes describe online work (EOS peer-to-peer, TLS matchmaking, netcode fixes, restructuring). The shipped 2.1.1 `SDL2.dll` contains all 29 capability ids found in the repo source and no others, so the Lua mod API appears unchanged since the repo snapshot. |

For anything beyond this summary, the repo's `eggnoggplus-win/MODDING.md`,
`MAP_FORMAT.md`, `docs/custom-content-system.md` and `docs-site/api-data.js` are the fullest
references. They are loaf's files; we link to them rather than copy them.

Contents: [1 What Yule is](#1-what-yule-is) · [2 How it hooks the game](#2-how-it-hooks-the-game) ·
[3 Mod package](#3-mod-package) · [4 Config, storage, binds](#4-config-storage-binds) ·
[5 Lifecycle and callbacks](#5-lifecycle-and-callbacks) · [6 Lua API](#6-lua-api) ·
[7 Map format](#7-map-format) · [8 Map Lua](#8-map-lua-maplua) · [9 Audio and music](#9-audio-and-music) ·
[10 Framework config files](#10-framework-config-files) · [11 Console](#11-console) ·
[12 Online play](#12-online-play) · [13 Security model](#13-security-model) ·
[14 Limits cheat sheet](#14-limits-cheat-sheet) · [15 Inconsistencies](#15-doc-inconsistencies-and-things-to-verify) ·
[16 Source-repo additions](#16-newer-than-the-website-what-the-source-repo-adds)

---

## 1. What Yule is

A modding framework for EGGNOGG+ that adds: a Lua mod API, custom maps (V1/V2 plus sandboxed
map scripts), online multiplayer with rollback netcode, extra character colours, a developer
console, an auto-updater, and Discord integration.

- Downloads: <https://loafiieee.itch.io/yule> (Windows installer ~424 kB, Linux installer ~368 kB;
  status "In development").
- Public Lua API: **major 1**, with additive revisions and named capabilities.
- Online protocol tuple at time of reading: control 3 / match 3 (one page says 4) / P2P 17.
- Default online server: `eggnogg.loafiieee.com:47778` (TCP control + UDP rendezvous/relay).

## 2. How it hooks the game

Yule is a **32-bit native DLL that impersonates `SDL2.dll`**.

```
eggnoggplus.exe
  └─ loads local SDL2.dll            (Yule proxy)
       ├─ loads SDL2_real.dll        (the original SDL, renamed by the installer)
       ├─ forwards the exported SDL API (stubs.c + SDL2.def)
       └─ initialises the framework after loader-safe startup (dllmain.c)
            ├─ native hooks and state adapters   (hooks.c)
            ├─ Lua mod manager                   (lua_manager.c, LuaJIT via lua51.dll)
            ├─ custom content, maps, assets
            ├─ console and framework menus
            ├─ online control + rollback transport
            └─ updater, Discord, audio, logging, launch IPC
```

- `hooks.c` bridges **known function and state addresses in one specific executable**: events,
  game ticks, render swaps, menus, player commands, maps, presentation, online lifecycle. The
  addresses come from reverse engineering and are version-specific. A different `eggnoggplus.exe`
  can move code or data; "it launches" does not prove the hooks are safe.
- `rollback_schema` describes and hashes the authoritative game-state regions; `fp_control`
  normalises floating-point state for determinism.
- Threading: the game/render thread owns native state and all Lua callbacks. Network, update
  checks, audio producers and Discord IPC run asynchronously and hand results over through
  bounded queues. Nothing heavy runs under the Windows loader lock.
- Failure policy: parsers have explicit size/count limits; online and update data fail closed;
  optional services degrade without stopping gameplay.

Installed game folder:

| File | Role |
| --- | --- |
| `eggnoggplus.exe` | The game; the only normal launch target. |
| `SDL2.dll` | Yule proxy. |
| `SDL2_real.dll` | Preserved original SDL. |
| `lua51.dll`, `libgcc_s_dw2-1.dll`, `libwinpthread-1.dll` | LuaJIT and MinGW runtimes. |
| `SDL2_mixer.dll` | Optional file-audio backend. |
| `YuleUpdater.exe` | One-shot update helper. Never launch it yourself. |
| `data/` | Base game data and `tune*.txt` music. |
| `maps/` | Custom map packages. |
| `mods/` | Mods, framework config, logs, runtime data. |

Install with the installer's `INSTALL.bat` (it renames the original `SDL2.dll` to
`SDL2_real.dll`); uninstall with `UNINSTALL.bat`. Copying only the proxy DLL does not work.
The website only describes Windows. The source repo's docs add Linux: `bash install-linux.sh`
runs the Windows game under Wine (needs Wine, `python3`, `sha256sum`, `curl` or `wget`,
`xdg-mime`) and installs to `~/.local/share/yule/`.

Runtime files under `mods/`: `modframework.cfg`, `online_hub.cfg`, `modframework.log`,
`updater.log`, `crash.log`, `desync_dump.log`, `console_history.txt`.

First-launch check: Options → Mods lists the framework and each discovered mod; backtick opens
the console; run `framework.api`, `mods.list`, `state`, and (after `dev on`) `log.tail 20`.

## 3. Mod package

One folder directly under `mods/`. Folders starting with `_` are ignored (handy for templates
and for disabling a mod while the game is closed).

```
mods/my_mod/
  mod.json       strict JSON manifest (no comments, no trailing commas)
  main.lua       entry script named by the manifest
  config.cfg     optional typed settings shown in Options → Mods
  storage.cfg    runtime-owned persistent data (do not ship)
  binds.cfg      player-owned binding overrides (do not ship)
  lib/           more Lua, loaded with mod.dofile
  assets/        images, audio, data
```

### `mod.json`

```json
{
  "id": "my_mod",
  "name": "My Mod",
  "version": "1.0.0",
  "author": "you",
  "description": "Optional text",
  "api_version": 1,
  "api_revision": 1,
  "api_requires": ["input.bindings", "ui.native"],
  "allow_api_mismatch": false,
  "entry": "main.lua",
  "config": "config.cfg",
  "storage": "storage.cfg",
  "binds": "binds.cfg",
  "priority": 10,
  "depends": ["shared@>=1.0 <2"],
  "optional_deps": ["ui_pack@^1.3"],
  "conflicts": ["other_mod"],
  "load_after": ["ui_pack"],
  "load_before": ["late_overlay"]
}
```

| Field | Contract |
| --- | --- |
| `id` | Required, 1–63 chars. If the mod registers content: ≤47 chars, letters/digits/`._-`, no leading dot or hyphen. Used by logs, dependencies, console, interop. |
| `name`, `author` | Required, 1–63 chars. |
| `version` | Required, 1–31 chars; semver recommended. |
| `entry` | Required mod-relative Lua path, 1–127 chars. |
| `description` | Optional, ≤255 chars. |
| `api_version` | API major. A different major is rejected before the entry script runs. |
| `api_revision` | Minimum additive revision, default 0. |
| `api_requires` | Up to 32 capability ids that must exist before load. Ids in the repo source (API revision 15), all present in the shipped 2.1.1 DLL: `api.capabilities`, `assets.spritesheets`, `audio.bytebeat`, `audio.dollchan_js`, `console.commands`, `content.tiles.v1`, `events.removable`, `font.unregister`, `fs.pick_file`, `game.render_camera`, `game.rollback_state`, `http.async_get`, `http.response_metadata`, `input.bindings`, `interop.services`, `json.v1`, `map.lua.v1`, `net.tcp`, `online.status`, `storage.v1`, `texture.unregister`, `ui.control_navigation`, `ui.list_box`, `ui.native`, `ui.navigation`, `ui.responsive_grid`, `ui.scoped_style`, `ui.themes`, `ui.virtual_list`. Confirm at runtime with `mod.api.capabilities`. |
| `allow_api_mismatch` | Overrides major/revision/capability failures. Local testing only. Env override: `LUNA_ALLOW_API_MISMATCH=1`. |
| `config`, `storage`, `binds` | Optional relative paths, ≤127 chars. Storage and binds default to `storage.cfg` / `binds.cfg`. |
| `priority` | Integer tie-breaker; higher loads earlier. |
| `depends`, `optional_deps` | Up to 32 strings, each ≤159 chars. Hard deps block loading; optional deps only affect order. |
| `conflicts`, `load_before`, `load_after` | Up to 32 mod ids each. |

Dependency forms: `other`, `other@>=1.2 <2`, `other>=1.2`. Operators: `= == != > >= < <= ^ ~`.

API policy: a major is the compatibility boundary; revisions only add; capability ids never
change meaning within a major; deprecated functions survive until the next major.

### Packaging checklist (from the docs)

- Stable lowercase id and semantic version.
- Set `api_version`, the minimum `api_revision` you tested, and only the `api_requires` you
  cannot start without. Check the build with `framework.api`.
- Leave out secrets, logs, console history and user storage.
- Test clean install, enable/disable, hot reload (`reload.mods`), missing optional dependency,
  dependency mismatch, config migration, every window size and input method, and that unload
  stops owned audio and removes owned UI/content.
- Distribution is simply the mod folder (zipped); players extract it so the manifest lands at
  `mods/<folder>/mod.json`.

Example mods in the source repo (`eggnoggplus-win/mods/`): `options_demo`, `speedhack`,
`ai_opponent`, `flight`, `freecam`, `texture_pack_test`. Example maps: `v2_symbolic_demo`,
`ambiance_demo`, `basketsword`, `flooded_caves`, `leafy_greens`, and others. The repo also
ships `mod.schema.json`, a JSON Schema for `mod.json`.

## 4. Config, storage, binds

### `config.cfg` (typed, one row per setting)

```
# comments start with # or //
enabled: bool, true
lives: int[1,9], 3
gravity: float[0.2, 2.5], 1.0
player_name: str, "Loaf"
difficulty: options[easy, normal, hard], normal
reset_stats: action, "Reset Everything"
```

- `int`/`float` bounds are optional and inclusive. `options[...]` always resolves to a declared
  value (bad default falls back to the first). Quote strings containing spaces or commas.
  `action` rows store no value; the quoted text is the button label.
- Menu behaviour: bool toggles, numbers increment on click, strings open a text edit, options
  cycle, actions call the registered handler.
- Lua: `config.get`, `config.set`, `config.on_action`, `config.path`.
- Console: `mods.config <id>`, `mods.config.get/set/action`.

### Storage

Persists boolean, finite number and string values, with an integer schema version and a
migration callback. Outside a migration, `set`, `delete` and `set_schema` save immediately
(atomic replace). Not a user options file; do not hand-edit while the game runs.

### Binds

`binds.cfg` holds player overrides keyed by the ids passed to `mod.input.bind`. Binding names
are keyboard tokens such as `space`, `a`, `left`, `escape`, `F1`. Write it only through the
menu, API or `binds.*` console commands.

## 5. Lifecycle and callbacks

Register handlers, bindings, services and migrations **while the entry script loads**; use
`on_load` for work that needs the fully installed package.

| Callback | Runs | Notes |
| --- | --- | --- |
| `mod.on_load(fn)` | After the entry script finishes and the package is active. | |
| `mod.on_unload(fn)` | Before disable, hot reload or shutdown. | Owned native resources are also cleaned up automatically. |
| `mod.on_frame(fn)` | Once per rendered frame. | Presentation only; frame rate is not deterministic. |
| `mod.on_tick(fn)` | Immediately before a native gameplay update consumes commands. | **Marks the mod gameplay-affecting.** Suspended online. |
| `mod.on_tick_post(fn)` | Immediately after a native gameplay update. | Same classification. |
| `mod.on_event(fn(event))` | For each translated SDL input/window event. | Return `true` to consume. Fields may include `type`, `sym`, `scancode`, `mod`, `x`, `y`, `button`. A synthetic `delta_time` event exposes a mutable `value` in seconds; changing it is gameplay-affecting. |
| `mod.on_layout(state, fn)` | While the named native or custom screen lays out controls. | States: `main`, `options`, `options_paused`, `remap1`, `remap2`, `mods`, `game`, or a custom state. |

`on_frame`, `on_tick`, `on_tick_post` and `on_event` append: each registration adds another
callback. Callback errors are logged against the owning mod and do not escape into the game loop.

### Online suspension

A mod becomes **gameplay-affecting** after any of: registering a tick handler, registering a
bot or menu mode, starting a content transaction, changing `delta_time`, or making a mutating
`mod.game` call. Gameplay-affecting mods are suspended as a whole from match assignment
through cleanup (matchmaking, countdown, gameplay). Read-only/cosmetic mods keep running.
If a mod has both a gameplay feature and a HUD, split it into two packages. Suspension is a
compatibility guard, not anti-cheat. `mod.info()` and `mods.info <id>` show the classification
and its reason.

Hot reload: `reload.mods` rescans manifests and recreates every mod runtime (unsaved Lua state
is lost); `reload.assets` rebuilds fonts, textures and atlases.

## 6. Lua API

Conventions: recoverable failures return `false, error` or `nil, error`; contract violations
raise a Lua error that stops the owning callback. Each mod has isolated globals but all mods
share one Lua VM and keep the standard Lua libraries. The runtime is **LuaJIT** (`lua51.dll`),
so write Lua 5.1 syntax (see section 15 about the `|` operator in doc examples).

Tags used below: **G** = gameplay-affecting (suspended/refused online), **L** = legacy.

### 6.1 `mod` (package)

| Call | Result |
| --- | --- |
| `mod.id`, `mod.name`, `mod.version` | Manifest strings. |
| `mod.framework_api`, `mod.framework_api_revision` | Compatibility aliases for `mod.api.major` / `.revision`. |
| `mod.log(msg)`, `mod.warn(msg)`, `mod.error(msg)` | Log lines tagged with the mod id (`mods/modframework.log`). |
| `mod.info()` | Table: `id, name, version, author, description, entry, api_version, api_revision, enabled, folder_path, gameplay_affecting, suspended_online, gameplay_reason`. |
| `mod.get_path([relative])` | Absolute path to the mod folder or a file in it. |
| `mod.dofile(relative)` | Runs another Lua file in this mod's environment and returns its values. Prefer over `require`. |

### 6.2 `mod.api` (feature discovery)

| Call | Result |
| --- | --- |
| `mod.api.major`, `mod.api.revision` | Integers. |
| `mod.api.capabilities` | Sorted array of capability ids (read-only). |
| `mod.api.has(cap)` | Boolean; never raises. |
| `mod.api.require(cap)` | `true`, or `false, reason`; malformed ids raise. |

### 6.3 `config`

| Call | Result |
| --- | --- |
| `config.path` | Absolute config file path. |
| `config.get(key [, default])` | Stored boolean/number/string, else `default`. |
| `config.set(key, value)` | `true` after conversion, clamping and save; `false` for unknown key, action row or invalid option; `false, err` when suspended online. |
| `config.on_action(key, fn)` | Registers an action-row handler (appends). Handlers stop while the mod is suspended online. |

### 6.4 `storage` (also `mod.storage`)

| Call | Result |
| --- | --- |
| `storage.path` | Absolute storage file path. |
| `storage.get(key [, default])` | Stored value or default. |
| `storage.set(key, value)` | Saves immediately. `nil` deletes. `true` or `false, err`. |
| `storage.delete(key)` | `true` if the key existed. |
| `storage.save()` | Force an atomic write. `true` or `false, err`. |
| `storage.schema()` | Integer schema version (0 if unversioned). |
| `storage.set_schema(n)` | Sets and saves. |
| `storage.migrate(target, fn(from, target))` | Suppresses intermediate saves, saves once on success. Returns `ok, schema_or_error`. The callback may return `false, reason`. On failure the file is untouched, but in-memory changes are **not** rolled back. |

### 6.5 `interop` (also `mod.interop`)

| Call | Result |
| --- | --- |
| `interop.provide(namespace, version, api_table)` | Publishes a versioned service (namespace convention `author.mod:service`). The table is snapshotted recursively. `true` or `false, err`. |
| `interop.require(namespace [, range])` | `api_table, provider_version` or `nil, err`. Fails if the provider is missing, disabled, suspended or incompatible. |

### 6.6 `mod.input` (rebindable mod actions)

| Call | Result |
| --- | --- |
| `mod.input.bind(key [, default_binding, label])` | Registers an action. Returns the effective binding name, or `nil, err`. |
| `mod.input.get(key)` | Binding name or `nil`. |
| `mod.input.set(key, binding)` | Changes and persists. `true` or `false, err`. |
| `mod.input.clear(key)` | Restores the default. |
| `mod.input.down(key)` / `pressed(key)` / `released(key)` | Held state / press edge / release edge for this frame. |
| `mod.input.list()` | Array of `{key, label, binding, conflict}`. |

### 6.7 `mod.ui` (drawing, widgets, screens)

Draw between `begin_overlay()` and `end_overlay()` from `on_frame` or a custom state's render
callback. Colours are normalised 0..1 RGBA.

State and input queries:

| Call | Result |
| --- | --- |
| `state_name()` | `main`, `options`, `game`, `mods`, or a custom id. |
| `is_state(name)` | Boolean. |
| `state_ptr()` | Native state pointer (build-specific). |
| `screen_size()` | `width, height`. |
| `mouse_pos()` | `x, y` in UI coordinates. |
| `mouse_buttons([button])` | With 1/2/3 (left/middle/right): `down, pressed`. Without: a table of `left_down`, `left_pressed`, etc. |
| `hitbox([id,] x, y, w, h [, button_or_options])` | `hovered, clicked, down`. |

Primitives:

| Call | Notes |
| --- | --- |
| `begin_overlay()`, `end_overlay()`, `flush()` | Batch control. Always balance begin/end. |
| `rect` / `fill_rect(x, y, w, h [, options_or_r, g, b, a])` | Options: `bg`/`fill`/`color`/`alpha`. |
| `border` / `stroke_rect(x, y, w, h [, options_or_line_width, r, g, b, a])` | Options: `border`/`color`/`line_width`/`alpha`. |
| `line(x1, y1, x2, y2 [, options_or_line_width, r, g, b, a])` | |
| `text_at(text, x, y [, options_or_scale, r, g, b, a])` | Native 8×8 font; options `scale`/`color`/`alpha`. |
| `measure_text(text [, options_or_scale])` | `width, height`. |
| `readable_scale([requested])` (alias `text_scale_factor`) | Scale that stays legible at the current size. |
| `wrap_text(text, max_width [, scale])` | Array of lines. |
| `text_wrapped(text, x, y, width [, options])` | Returns drawn height. |
| `draw_sprite(sprite_or_descriptor, x, y [, options])` | Sprite id, `{sprite=id}`, `{id=id}` or `{sheet=name_or_base, index=n}`. Position is the sprite centre. Options: `flip`, `layer`, `scale`/`scale_x`/`scale_y`, `angle`, `color`/`tint`, `alpha`. Returns boolean. |
| `sheet_base(sheet_id)`, `sprite_id(sheet_or_base, index)` | Resolve global sprite ids (built-in or mod sheets). |
| `tile_preview(tile_id [, frame, arg, x, y, scale, tile_y, options])` | Draws one built-in tiles-sheet cell. |
| `cursor_sprite([index])`, `draw_cursor([options])` | Native cursor presentation. |

Stateful layout and immediate-mode widgets:

| Call | Result |
| --- | --- |
| `layout(x, y [, row_height, gap, width, text_scale])` | Configures this mod's layout cursor (defaults 30, 6, 260, 1). |
| `cursor([x [, y]])`, `next_row([rows])` | Read/move the cursor. |
| `text(text [, options_or_r, g, b, scale, a])` | Draws at the cursor and advances one row. |
| `button(id, label [, width, height])` | `true` on left press. |
| `button_at(id, label, x, y [, width, height])` | `true` on left press. |
| `icon_button(id, icon, x, y, w, h [, options])` | `activated, hovered`. |
| `close_button(id, x, y, size [, options])` | `activated, hovered, down`. |
| `panel([id,] x, y, w, h [, options])` | `clicked, hovered, down`. |
| `progress_bar([id,] value, x, y, w, h [, options])` | `value, changed, hovered`; `interactive=true` makes it draggable. |
| `slider(id, value, min, max [, options])` | `value, changed`. |
| `checkbox(id, value [, options])` | `value, changed`. |
| `tabs` / `segmented(id, items, selected [, options])` | `selection, changed`. |
| `swatch_grid(id, colors, selected [, options])`, `item_grid(id, items, selected [, options])` | `index, changed`. |
| `tooltip(text [, options])` | Boolean. |
| `push_style(style)`, `pop_style()`, `current_style()`, `theme(style)`, `define_theme(name, style)`, `set_theme(name)`, `style_color(key [, fallback])` | Per-mod style stack and named themes. |

Custom screens:

| Call | Result |
| --- | --- |
| `define_state(name, spec)` | Preferred. `spec` has `enter(prev)`, `leave(next)`, `update(dt)` (real time, clamped 0..0.25), `render()`, `event(event)`, and `cursor` (table for a custom cursor, `false` to hide). Update/render run from `on_frame`, so they are presentation-timed. |
| `create_state(name)` / `register_state(name)` | Low-level: only reserves the state name. |
| `enter_state(name)`, `leave_state()`, `goto_main_menu()` | Transitions; refused when online play owns the match lifecycle. |

Native menu buttons (owner-tracked, removed when the mod unloads):

| Call | Result |
| --- | --- |
| `native_button(id, label, grid_x, grid_y [, layout_x, layout_y])` | Creates/updates a native button in the current menu state; returns `true` once when activated. Ignored outside menu states. |
| `native_set_pos(id, x, y)`, `native_set_layout(id, lx, ly)`, `native_resize(id, w, h [, shrink])`, `native_set_text_scale(id, sx [, sy])`, `native_hide(id, hidden)`, `native_remove(id)` | Adjust by id. |

Legacy raw-pointer button helpers (**L**, build-specific; re-apply after state rebuilds):
`find_button_by_label(label [, nth])`, `find_button_by_action_ptr(ptr [, nth])`,
`button_rect_ptr`, `button_set_pos_ptr`, `button_set_label_ptr`, `button_invoke_ptr` /
`button_activate_ptr(ptr [, event_code])`, `button_resize_ptr`, `button_hide_ptr`,
`button_remove_ptr`. Internal, do not use: `_set_default_cursor_visible`, `_draw_native_cursor`.

### 6.8 `mod.assets`, `mod.font`, `mod.texture`, `mod.anim`

| Call | Result |
| --- | --- |
| `mod.assets.load_spritesheet(id, path [, options])` | Registers a grid PNG. Options: `cell_w`/`cell_h` (16), `padding` (0), `flags` (1), `force`. Sheet metadata or `nil, err`. |
| `mod.assets.begin_batch()` / `end_batch()` / `cancel_batch()` | Register several sheets with one atlas rebuild (nesting ≤32). |
| `mod.assets.sprite_id(sheet_id [, index])` | Global sprite id. |
| `mod.assets.info([sheet_id])` | Sheet metadata, or all owned sheets. |
| `mod.assets.build_color_masks(source, options)` | Splits exact colours into a base image plus white-alpha mask layers (≤2048², ≤8 layers, ≤128 colours per layer). |
| `mod.font.font_loaded()` | Boolean. |
| `mod.font.alloc_glyph(path)` | Registers an 8×8 PNG at the next free byte `0x80..0xFF`. |
| `mod.font.register_glyph(byte, path [, {override=true}])` | Explicit byte. |
| `mod.texture.register(target_path, replacement_path [, options])` | Same-size PNG replacement of a known native atlas. |
| `mod.texture.register_spritesheet` / `register_tilesheet` / `register_miscsheet` / `register_glowsheet(path [, options])` | Wrappers for `data/sprites.png`, `data/tiles.png`, `data/misc.png`, `data/glow.png`. |
| `mod.texture.loaded(target)`, `sprites_loaded()`, `reload_all()` | Status and live reapply (`ok, report`). |
| `mod.anim.frame_strip{sheet, first, count, step}` | Array of `{sprite=id}` frames. |
| `mod.anim.frame_table{frames, sheet}` | Normalised frame list with per-frame `duration`. |
| `mod.anim.new{frames, fps, loop, ping_pong, ...}` | Animation with `:update(dt)`, `:frame()`, `:draw(x, y [, options])`, `:reset([i])`. |

### 6.9 `mod.audio`

| Call | Result |
| --- | --- |
| `play_sfx(path_or_builtin [, {loops, ticks, volume}])` | Mod file or built-in id: `pip`, `noise`, `thump`, `shred`, `fm`, `ringmod`, `warble`, `creepy`, `pulse`, `sword_ching`/`ching`. |
| `play_music(path [, {loops, volume}])` | One global music channel; ownership tracked. |
| `stop_music()` | `false, err` if another mod owns playback. |
| `set_music_volume(v)`, `set_sfx_volume(v)` | Per-mod multipliers 0..1. |
| `play_bytebeat(expression [, options])` | Bounded bytebeat/floatbeat. Options: `mode`, `sample_rate`, `duration`, `fade_ms`, `gain`, `volume`, `loops`, `ticks`. `true, info` or `false, err`. |
| `bytebeat_info(expression [, options])` | Validate without playing. |
| `stop_sfx()`, `clear_generated()`, `status()` | Stop owned voices, free generated cache, diagnostics. |

Measured in the game (Yule 2.1.1 and 2.1.2, recording the game's output through PulseAudio
in the cloud test install, 2026-12-02), and read in the 2.0.3 source (`lua_manager.c`):

- **Volume is ignored for file sounds.** `play_sfx(path, {volume = v})` plays at the same
  level for v = 1, 0.5, 0.25, 0.1 and 0; `set_sfx_volume(v)` changes nothing either. Bake the
  level into the file. (The source sets `Mix_Volume` after `Mix_PlayChannelTimed`; 2.1.x also
  logs "mixer output upgraded from 22050 Hz to 48000 Hz" when the music starts.)
- **Built-in ids ignore volume** (source): `noise`, `thump`, `ching` and the rest play at full
  level whatever `volume` says (0 only skips them).
- **8 channels per mod** (`AUDIO_CHANNELS_PER_MOD`). A ninth sound halts one of the 8 by
  rotation, not the oldest or quietest, mid-sound (a click). No priorities, no query.
- **No voice handle**: no way to stop, fade or change one sound; `stop_sfx()` stops them all,
  so a `loops = -1` sound cannot be ended on its own. `ticks` is SDL_mixer's hard time limit.
- **No headroom or limiter**: channels are summed and hard-clipped. The game's output came
  out about 1.4 times the file's level; the game's own start sound clips by itself.
- Mixer buffer 1024 samples in the source (about 46 ms at 22,050 Hz): sounds start up to one
  buffer late, unevenly.

**The built-in ids are the game's own synth, and they take parameters** (source:
`audio_play_builtin_sfx` in `lua_manager.c` calls the game's `sound_pip`, `sound_noise`
and so on; measured in Yule 2.1.2 by recording the game's output, 2026-12-15, music off).
None of this is in the docs. A mod that uses them needs no sound files and sounds like the
game, because it plays on the same instrument.

| Id | Options (defaults) | What comes out (measured) | Where the game uses it |
| --- | --- | --- | --- |
| `pip` | `pitch` (1), `duration` ms (100) | a clean tone of 1046.5 Hz x `pitch` (C6 at 1) that fades linearly over `duration`; even 3 ms plays about 7 ms; peak about 0.58 of full scale (0.46 at pitch 4) | jump `pip(1, 150)`, head bump `pip(0.5, 50)`, menu cursor `pip(1, 10)` |
| `pulse` | `pitch` (1), `duration` ms (50) | the same pitch, square-like and louder (rms 0.34 against 0.21) | |
| `noise` | `freq` (250), `duration` ms (100) | a hiss with nothing above about `freq` Hz (centre of the spectrum 219 Hz at 50, 6100 Hz at 10000), fading over `duration`; `freq = 1` is silent; peak 0.5 to 0.7 | slide `noise(250, 5)`, stab `noise(1, 100)`, respawn `noise(50, 100)` |
| `thump` | `freq` (250) | a thud of 220 ms, `freq` is its brightness; peak about 0.58 | landing `thump(1000)`, wall jump `thump(500)`, block `thump(100)`, hits `thump(250)` |
| `sword_ching`, `ching` | `pitch` (1), `tone` (1) | steel on steel, 220 to 250 ms. **The names mislead: `pitch` is the loudness and `tone` the share of hiss** (the game's function is `ringmod(3, 50)` plus `noise(2000, 50)` with a random pitch of its own). Peak 0.57 at 1/1, 0.32 at 0.5/1, 0.16 at 0.5/0, 0.09 at 0.25/0, 0.04 at 0.1/0; from 1.5/1 it clips. The game plays one per tick at most | sword against sword, menu button `sword_ching(1, 0.5)` |
| `fm` | `carrier` (5), `mod` (1000), `index` (100) | tones of about 480 ms | room change `fm(5, 40, 40)`, countdown `fm(60, 100, 105)`, winner `fm(60, 1000, 1000)` |
| `ringmod` | `freq` (3), `duration` ms (50) | a metallic tone at 1500 Hz x `freq` | inside the ching |
| `shred` | `amount` (1), `duration` ms (250) | noisy, 100 to 460 ms | |
| `creepy` | `freq` (50) | a drone of 1.9 s, loud (peak 0.77) | |
| `warble` | `amount` (1) | **do not call it: see below** | respawn |

- **Only the ching has a loudness.** Every other voice plays at the game's one level, and
  `volume` in the options does nothing for built-in ids (0 skips the sound). For anything
  quiet, use a ching with a small `pitch`.
- **Voices add up and clip.** Three pips on the same tick peak at full scale; six are a
  distorted block. Play notes one after another, not as chords.
- **12 voices** (`synth_effects_init(12, 8)` in the game). A thirteenth sound is not played:
  of sixteen 900 ms pips started one tick apart, exactly the first twelve sounded. The
  game's own sounds use the same twelve.
- **`play_sfx("warble", ...)` silences the whole synth until the game is restarted**
  (confirmed twice: every sound after it, the game's own included, was silent). The game's
  `sound_warble` takes a pointer to a table of its own; Yule hands it a number. Worth
  reporting to Loaf.
- The synth plays normally while a mod holds the game still (no ticks simulated), and a
  sound starts within about 25 ms of the tick that asked for it (-25 to +28 ms measured).
- Each call first looks for a mod file of that name, so a mod can also replace a built-in id
  with a file of its own.
- The player's "SFX volume" in Options, Mods, Framework (`sfx_volume` in
  `mods/modframework.cfg`, 0 to 100) scales the synth's output (`hooked_syn_update` in
  `hooks.c`) and is handed to the mod audio as its master level (source, not measured), so
  a mod on the synth needs no volume setting of its own. `music_volume = 0` in that file
  gives a recording without music.

### 6.10 `mod.game` (telemetry and control)

**Player arguments are zero-based (0 or 1).** Read calls are telemetry. Writes mark the mod
gameplay-affecting and are refused while online play suspends it.

Read-only:

| Call | Result |
| --- | --- |
| `snapshot([player [, include_tiles]])` | Always a table: deterministic counters, player and enemy state (for example `player_x`, `player_y`), room/camera, active entities and swords, countdown/leader state, optional tiles. Contains `error` if the player pointer is unavailable. Field names are not fully listed in the docs. |
| `sword_snapshot()` | `{p0_has_sword, p1_has_sword, swords = {...}}`. |
| `entities([current_room_only [, include_players]])` | Array of native "thing" records. |
| `tick_count()`, `native_tick()`, `rng_seed()` | Framework tick counter, native tick global, native RNG seed. |
| `native_state()` | Compact core match state. |
| `player_colour([player [, clothing]])`, `player_colour_index(...)` | RGBA / palette index (`_color` aliases exist). |
| `player_body_hidden([player])` | Boolean. |
| `state_checksum()`, `full_state_blob()`, `full_state_size()` | Rollback checksum, serialised state (binary string), its size. |
| `poll_cmds([player [, mode]])`, `poll_cmds_raw(...)` | Command bitmask after / before framework overrides. |
| `input_status([player])` | Override state table. |
| `ai_match()` | `{active, ai_player, training}` or `nil`. |
| `map_count()`, `get_map_selector()`, `map_size()` | Selector count, current selector, `{w, h}` in world pixels. |
| `combat_ledger()` | `{deaths0, deaths1, scores0, scores1, match_ends, last_winner}` (monotonic counters). |
| `room_tiles([room])` | `{room, w, h, ids = flat row-major array, ...}`. |
| `room_tile(column, row [, room])` | `{exists, id, frame, arg, room_index, ...}`. |
| `tile_solid(tile_id)`, `is_solid(x, y)` (alias `is_pos_solid`) | Solidity queries. |
| `camera()` | `{x, y, w, h}`. |
| `CMD_ATTACK=0x01, CMD_JUMP=0x02, CMD_RIGHT=0x04, CMD_LEFT=0x08, CMD_UP=0x10, CMD_DOWN=0x20, CMD_MENU=0x40` | Command-mask constants. |

Mutating (**G**):

| Call | Effect |
| --- | --- |
| `set_input(player, mask [, ticks [, replace]])` | Tick-synchronous injected input (preferred bot surface). Defaults: 1 tick, replace. |
| `input_override(player, mask [, polls [, replace]])` | **L** poll-counted override. |
| `input_clear(player)`, `block_raw_input(player, blocked)` | Clear overrides; suppress the real controller/keyboard for a player. |
| `set_native_tick(v)`, `set_rng_seed(v)` | Low-level deterministic globals. |
| `block_next_tick([blocked])` | Suppress the next gameplay update. |
| `simulate_ticks(count [, arg0])` | Run native ticks immediately. `true, completed`. |
| `apply_snapshot(snapshot)`, `apply_sword_snapshot(snapshot)` | Write telemetry tables back to native state (experimental). |
| `apply_full_state_blob(blob)` | Transactional restore of a rollback blob from the same build. |
| `set_player_colour_index(player, clothing, index)` | Palette selection; returns the effective index. |
| `set_player_render_colours(player, skin, clothing)` | Transient RGBA override. |
| `set_player_body_hidden(player, hidden)` | Hide the body (swords are separate). |
| `set_player_sword_idle_offset(player [, x, y])` | Offset clamped to ±16 px. |
| `register_bot_provider()` | Marks this mod as the bot provider. |
| `register_menu_mode{id, label, color, on_activate(player)}` | Adds a play mode to the main menu (max 8; id ≤31 bytes, label ≤23). |
| `arm_ai_match(ai_player [, training])` | Next match is bot-controlled for that player. |
| `start_match([selector])`, `set_map_selector(selector)` | Start a local match / choose the map. |

### 6.11 `mod.online`

`mod.online.status()` returns a table with `gameplay_mods_suspended`, `active`, `connected`,
`mode`, local/remote player, and sync status. Read-only; there is no API for sending custom
network data inside a match.

### 6.12 `mod.content` (symbolic tiles from a mod)

```lua
mod.assets.load_spritesheet("terrain", "assets/terrain.png", {cell_w=16, cell_h=16})
local tx = assert(mod.content.begin())
assert(tx:register_tile({
  id="moss_floor", sheet="terrain", sprite_index=0,
  frame_count=4, frame_ticks=6, animation="loop",
  collision="solid", native_visual="underlay",
}))
assert(tx:commit())
```

| Call | Result |
| --- | --- |
| `mod.content.owner` | Owner id used to qualify tile ids. |
| `mod.content.begin()` | Transaction (**G**). |
| `tx:register_tile(def)`, `tx:commit()`, `tx:abort()` | Commit atomically replaces the owner's whole set; an empty commit removes it. |
| `mod.content.qualify(id)`, `find_tile(id)` | Qualified key; immutable definition or `nil`. |
| `mod.content.fingerprint()` | `sha256_hex, tile_count, generation` for the whole registry. |

Tile fields match the V2 map tile fields in section 7 (`sheet`/`sprite_sheet` may be a mod
sheet id or `builtin:sprites|tiles|misc|glyphs`). Unknown keys are errors. Limits: 4,096
definitions per owner, 65,535 process-wide. The registry does **not** create entities,
weapons, combat hitboxes or moving physics bodies.

### 6.13 `mod.fs`, `mod.json`, `mod.net`, `mod.http`, `os`

| Call | Result |
| --- | --- |
| `mod.fs.pick_file{title, filters, allow_all, filter_index}` | Native modal file picker. Path, or `nil, "cancelled"`. Only call from an explicit user action. |
| `mod.fs.pick_folder([title])` | Native folder picker. |
| `mod.fs.find_file(root [, name])` | Recursive search, depth ≤12, default name `character.json`. |
| `mod.fs.pick_character_file([title])` | Deprecated. |
| `mod.json.encode(value)` | Deterministic compact JSON (sorted keys). Limits: depth 32, 65,536 nodes, 1 MiB output. |
| `mod.json.decode(text)` | Strict parser, ≤1 MiB, duplicate keys rejected. JSON null becomes `mod.json.null`. |
| `mod.json.array([t])`, `object([t])`, `is_null(v)`, `null` | Container tags and the null sentinel. |
| `mod.net.connect(host, port)` | Non-blocking TCP client; returns a slot (4 slots process-wide). |
| `mod.net.check(slot)` | `"connecting"`, `"connected"` or `"failed"`. |
| `mod.net.send(slot, data)`, `recv(slot)`, `close(slot)`, `connected(slot)`, `connecting(slot)` | `recv` returns up to 4,096 bytes, `nil` if none, `false` on error. Frame messages yourself. |
| `mod.http.get(url)` | Async HTTP(S) **GET only**. Handle or `nil, err`. 10 s timeouts, 8 MiB body cap, 8 workers process-wide. |
| `mod.http.poll(handle)` | `"pending"`, or `"done", body`, or `"error", message`. Only status 200 succeeds. |
| `mod.http.cancel(handle)` | Non-blocking cancel. |
| `os.exit([code])` | Overridden to go through the crash-report path. Do not use for ordinary errors. |

## 7. Map format

A map is a folder under `maps/` (folders starting with `_` are ignored).

```
maps/my_map/
  data.json     metadata (strict JSON)       ≤4 MiB
  data.map      room text                    ≤4 MiB
  tiles.png     V2 only, optional tileset
  map.lua       V2 only, optional script     ≤256 KiB
```

Engine constraints for both versions: a source room is exactly **33 columns × 12 rows**; a map
has **1–9 source rooms** listed from the centre outward; the engine mirrors every room after
the first, so the final layout has `2n − 1` rooms. No variable room sizes, no asymmetric
layouts, no room callbacks.

Choosing a format:

| Need | Use |
| --- | --- |
| Vanilla glyphs with custom room order, colours, ambience | `eggnogg-map/v1` |
| Reskin all normal tiles from one sheet | V2 with `tileset.native_layout=true` |
| New symbolic sprites, collision, animation | V2 `tileset.tiles[]` |
| Springs, fans, contact logic | V2 plus `map.lua` |

### `data.json`

```json
{
  "format": "eggnogg-map/v1",
  "id": "mossy_caverns",
  "name": "Mossy Caverns",
  "author": "you",
  "description": "A compact duel",
  "sort_order": 10,
  "rules": {
    "mode": "swords",
    "round_end_rooms": "inner_only",
    "score_target": null,
    "armed_respawn_limit": 4
  },
  "layout": {
    "kind": "mirrored_source_rooms",
    "room_format": "vanilla_33x12",
    "order": ["center", "outer"]
  },
  "defaults": {"room": {"ambient": "none", "appearance": {}}},
  "rooms": {"center": {"ambient": "dust"}, "outer": {"ambient": "bubbles"}}
}
```

| Field | Contract |
| --- | --- |
| `format` | `eggnogg-map/v1` or `eggnogg-map/v2`. |
| `id` | Optional in V1 (folder name fallback). Required in V2: letters/digits/`._-`, no leading dot/hyphen, ≤43 chars. Owner is `map.<id>`; tiles are `map.<id>:<tile-id>`. |
| `name`, `author` | Required. |
| `sort_order` | Integer, default 0. |
| `rules.mode` | `swords` or `karate` (changes the natural spawn loadout only). |
| `rules.round_end_rooms` | `inner_only` (default) or `any`. |
| `rules.score_target` | Positive integer or `null`. |
| `rules.armed_respawn_limit` | Integer, default 4. |
| `layout.kind` / `room_format` | Must be `mirrored_source_rooms` / `vanilla_33x12`. |
| `layout.order` | Unique room ids, centre outward; each must exist in `data.map`. |
| `rooms.*.hook` | Reserved; must be omitted or `null`. |

Ambience: integer 0–9 or `none`, `bugs`, `clouds`, `art`, `flies`, `drips`, `dust`, `bats`,
`bubbles`, `boil`/`fumes`.

Appearance: banks `primary` and `mirror`, each with optional `fg1`, `fg2`, `bg1`, `bg2`,
`water`, `water_hi`, `special`, `special2` as `[r, g, b]` in 0..1. Rooms inherit field by
field from `defaults.room`; `mirror` inherits from the resolved `primary`. Visual only.

### `data.map`

```
; comments outside rows start with ; or //
[center]
"@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@"
"                                 "
... exactly 12 quoted rows of exactly 33 bytes ...
```

V1 rejects unknown characters. V2 may bind any printable ASCII byte to a custom tile.

### Native glyphs

| Glyph | Meaning |
| --- | --- |
| space, `.` | Empty. |
| `@` | Automatic terrain (wall-like under solid tile above, otherwise floor-like). |
| `!` | Floor/platform variant. |
| `_` | Ceiling tile. |
| `X` / `v` | Ground spikes / hanging spikes. |
| `m` | Mine. |
| `K` | Spiked-ball physics hazard (gravity, bounce; counts against the spawn budget). |
| `*` | Sword spawn (works in karate mode too). |
| `W` / `w` | Deep water / shallow water. |
| `~` | Waterfall (may fill the tile above). |
| `T`, `t` / `s` | Large / small tentacle column. |
| `1` / `2` | Team score-target Eggnogg for side 1 / side 2. |
| `l` | Score light. |
| `E` / `^` | Unmoving Eggnogg / waving Eggnogg (place `^` above `E`). |
| `A` | Spinning tile. |
| `C` / `c` | Chandelier with long / short swing. |
| `O` | Sun. |
| `P` | Changing art tile. |
| `i` | Crowd backdrop. |
| `f` | Scrolling decoration. |
| `G` | 3×3 mural (needs 3 rows of headroom, cannot touch side edges). |
| `L`, `N`, `Y` | 2×3 art blocks (same placement rules). |
| `(` `)` `u` | Arch pieces. |
| `#` `=` `-` `:` `F` `H` `I` `Z` `S` `Q` `q` `e` `x` `` ` `` `+` `\|` | Decorations: brick outline, hashtag shape, row, column, columns, metal plate, eye, skull on stick, hanging skeleton, head piece, fences, mushrooms, pipe. |
| `?` | Reserved no-op. |

A room may hold at most **13** combined `K`, `*` and `m` spawners (native pool of 16 records).

### V2 `tileset`

```json
"tileset": {
  "sprite_sheet": "tiles.png",
  "asset_sha256": null,
  "cell_w": 16, "cell_h": 16, "padding": 0,
  "native_layout": true,
  "tiles": []
}
```

- `sprite_sheet`: a PNG filename in the package, or `builtin:sprites|tiles|misc|glyphs`.
- `native_layout=true`: the first 128 row-major cells replace the native `data/tiles.png`
  prefix for all unlisted glyphs; extra cells are available to explicit tiles.
- `tiles`: 0–64 definitions. At most 16 distinct external sheet/grid configurations per package.

`tileset.tiles[]` fields:

| Field | Type / default / limit |
| --- | --- |
| `id` | Required, unique, ≤47 chars. |
| `symbol` | Required, unique, one printable ASCII byte `0x20..0x7E`. |
| `name` | Defaults to id. |
| `collision` | `native` (default), `solid`, `pass_through`, `hazard`. Presets map to native `@`, `x`, `X` behaviour. |
| `native_glyph` | Safe single-cell glyph to borrow behaviour from when `collision` is `native`. Multi-cell generators, waterfalls, blanks and `K` are not allowed. |
| `force_mode`, `force_x`, `force_y` | `add` (default) or `set`; each axis −64..64, opt-in by presence. |
| `max_speed_x`, `max_speed_y` | Clamp 0..64 (0 = unclamped). |
| `sprite_sheet`, `asset_sha256`, `cell_w`, `cell_h`, `padding` | Per-tile sheet override. |
| `sprite_index` | Default 0. |
| `frame_count`, `frame_ticks` | 1..256 frames; 1..3,600 ticks per frame. |
| `animation` | `loop`, `ping_pong`, `once`. |
| `layer` | Native batch 0 or 1. |
| `mirror_with_room` | Flip visuals and horizontal force on mirrored rooms. |
| `random_phase` | Deterministic per-cell animation phase. |
| `native_visual` | `replace` or `underlay` (draw native terrain underneath). |
| `offset_x/y`, `scale_x/y`, `angle_degrees`, `tint` | Presentation transform; tint is RGBA 0..1. |

External PNGs: filename only (no paths), ≤64 MiB, 1..4096 px per side, grid must divide
exactly, ≤8,192 cells. Missing or invalid assets fall back to native collision/rendering.

### Identity and reload

- Online map key: `custom:<normalised-id>:<sig>`; the signature covers JSON, room text, hashes
  of every external sheet, and exact script bytes. Vanilla keys are `vanilla:<index>`.
  Numeric selectors are local and must not be compared between installs.
- A scan validates the whole package before atomically replacing the live registry. A bad edit
  keeps the last valid generation. Online rollback freezes reloads.
- V2 tileset/definition objects reject unknown keys.

## 8. Map Lua (`map.lua`)

One optional file per V2 package, auto-discovered. It runs in a **restricted deterministic VM**:
no filesystem, network, OS, UI, audio, dynamic code, modules, FFI or debug access. Its state
takes part in rollback, so it is the only custom behaviour that works in online matches.

Rules: callbacks cannot capture upvalues (keep state in `map.state`); contacts are processed
top-to-bottom, left-to-right over one pre-callback physics sample; a callback fault rolls back
its partial changes, disables the script, and leaves native collision active; the `^` power
operator is rejected; `math.random`/`randomseed` are removed.

| Call | Meaning |
| --- | --- |
| `map.sensor(tile_ref, options)` | Configure the contact sensor for a tile (symbol or qualified key). Load-time only. |
| `map.on_enter(tile, fn(object, tile))` | First tick of a new overlap. |
| `map.on_contact(tile, fn(object, tile))` | Every tick while overlapping. |
| `map.on_leave(tile, fn(object, tile))` | When the object leaves. |
| `map.on_tick(fn)` | Once per gameplay tick. |
| `map.random([min [, max]])` | Deterministic RNG (rollback-serialised). |
| `map.tick()` | Script tick counter. |
| `map.state[key]` | Up to 64 entries; keys 1–31 bytes; values nil/boolean/number/string (≤63 bytes). |

Sensor options: `tile_box = {left, top, right, bottom}` in tile-local units (edges −2..3,
quantised to 1/256); `object_box` = `center`, `body`, `feet` or an edge table (−2..2);
`objects` = non-empty list from `player`, `alive_player`, `dead_body`, `sword`, `hazard`;
`contact_scope` = `cell` or `binding` (treat adjacent same tiles as one pad);
`mirror_with_room`.

Callback `object`: `kind` (`player`, `dead_body`, `sword`, `hazard`), `id`, `contact_radius`
(read-only); `x`, `y`, `vx`, `vy` (writable); `:set_velocity(vx, vy)`, `:add_velocity(dx, dy)`,
`:set_velocity_limits({min_vx, max_vx, min_vy, max_vy}, ticks)`, `:clear_velocity_limits()`.

Callback `tile`: `x`, `y`, `key`, `symbol`, `mirrored` (read-only);
`:set_sprite(index, ticks [, {offset_x, offset_y}])`, `:reset_sprite()`.

Native facts exposed by the docs: contact radius 6 px (player, dead body), 4 px (sword),
0 px (hazard); native gravity 0.15 (player, dead body), 0.075 (sword, hazard).

Limits: 256 KiB source, 2 MiB VM memory, 100,000 instructions per load/callback.

```lua
map.sensor(">", {
  tile_box={left=0, top=0, right=1, bottom=.375},
  object_box={left=-.375, top=0, right=.375, bottom=.375},
  objects={"alive_player", "sword"},
  contact_scope="binding",
})
map.on_enter(">", function(object, tile)
  local launch = object.kind == "player" and -4.0 or -2.8
  object:set_velocity(object.vx, launch)
  object:set_velocity_limits({min_vy=launch}, 8)
  tile:set_sprite(129, 16, {offset_y=8})
end)
```

## 9. Audio and music

- Mod audio: section 6.9. File codecs depend on the installed `SDL2_mixer`; generated PCM does not.
- Bounded expression language (for `play_bytebeat` and playlist tracks): variables `t`, `sr`,
  `time`, `pi`, `e`; JS-like numeric operators including `**`, shifts, bitwise, `&&`/`||`, `?:`;
  functions: trig, `abs`, `floor`, `ceil`, `round`, `trunc`, `int`, `fract`, `sign`, `sqrt`,
  `log`, `exp`, `pow`, `min`, `max`, `clamp`, `noise(value)`. No strings, arrays or assignment.
- Playlist: `data/tune.txt`, `data/tune1.txt`, … must be contiguous (a gap hides later tracks).
  Unmarked files use the game's native postfix stack language. Marked tracks:

  ```
  $"Track title"
  ( yule:bytebeat engine=dollchan mode=bytebeat sample_rate=44100 output_rate=48000 volume=0.25 )
  <expression>
  ```

  Marker keys: `engine` = `bounded` (default) or `dollchan`; `mode` = `bytebeat`,
  `signed-bytebeat`, `floatbeat`, `funcbeat`; `sample_rate` 4,000..48,000 (default 8,000);
  `output_rate` 8,000..192,000; `volume` 0..1 (default 0.25). Dollchan tracks run real
  JavaScript in an isolated runtime (Chakra or vendored QuickJS-NG) with no host access.
- Generated audio is presentation-only and never enters game state or rollback.

## 10. Framework config files

`mods/modframework.cfg` (`key=value`):

| Key | Values |
| --- | --- |
| `show_log_console` | `0\|1`, separate log window (default hidden). |
| `main_menu_mode` | `play`, `online`, or a mod-registered mode id. |
| `auto_update` | `0\|1`, missing means on. |
| `update_channel_url` | HTTPS channel override (HTTP only for loopback). |
| `music_output_rate` | 8,000..192,000 Hz, normally 48,000. |
| `discord_presence` | `0\|1`. |
| `discord_application_id` | Public Discord application id. |

`mods/online_hub.cfg`: `username`, `remember_me`, `server_host`, `server_port`, `local_port`
(0 = auto), `challenge_notifications`, `match_hud`. Passwords are never stored here (Windows
Credential Manager is used).

Close the game before hand-editing any config. Never put secrets in configs, manifests or logs.

## 11. Console

Open with backtick. `Esc`, `exit`, `quit` close it. `Tab` completes; `Up`/`Down` history
(saved to `mods/console_history.txt`); `Ctrl+L` clear; `Ctrl+C` copy; `Ctrl+V` paste.
`help` is the authoritative command list. Commands marked `*` need `dev on`.

| Area | Commands |
| --- | --- |
| Console | `help [topic]`, `commands`, `clear`, `history [n]`, `echo`, `find <text>`, `console.stats`, `console.copy [output\|input]` |
| Runtime | `state`, `state.last`, `state.return [main\|main_initial\|options\|options_paused\|mods\|mods_entry]`, `state.switch <state>` *, `sys.info`, `ui.size`, `time.scale [value\|auto]` (0.05..100), `framework.api`, `log.level [debug\|info\|warn\|error]`, `log.tail [n]` *, `discord.app [id]` |
| Music | `music.status`, `music.scan`, `music.rescan`, `music.play <index\|random>`, `music.output_rate [hz]` |
| Mods | `mods.count`, `mods.list`, `mods.find <text>`, `mods.info <id>`, `mods.trace <id\|all> [on\|off]`, `mods.enable\|disable\|toggle <id\|all>`, `reload.mods` (alias `mods.reload`), `reload.assets` |
| Mod config | `mods.config <id>`, `mods.config.find <text>`, `mods.config.get <id> <key>`, `mods.config.set <id> <key> <value>`, `mods.config.action <id> <key>` (alias prefix `mods.cfg`) |
| Binds | `binds.list [id]`, `binds.find <text>`, `binds.set <id> <key> <value>`, `binds.clear <id> <key>` |
| Online | `online.hub`, `online.troubleshoot` (alias `net.trouble`), `net.diag` |
| Rollback * | `ggpo.net [status\|off\|key\|host\|join\|hud\|delay\|autodelay\|advantage\|predict\|highping\|smoothping\|correction\|sim\|rngtrace]`, `ggpo.roundtrip`, `ggpo.selftest [frames]`, `ggpo.local [on\|off]` |
| Input * | `input.show [player]`, `input.override <player> <mask> [frames] [replace]`, `input.clear <player>` |
| Lua * | `lua <code>` (alias `eval`), `lua.mod <id> <code>` (alias `eval.mod`), `lua.file <path>` |

Hotkeys: `F1` window size, `F11` fullscreen, `F5` restart an offline game, `F2` rollback
roundtrip test, `F3` loopback harness, `F4` local callback session, `F6`/`F7` debug host/join,
`F9`/`F10`/`F12` native developer controls inherited from the executable.

Typical mod debugging loop: `mods.info my_mod` → `mods.trace my_mod on` → edit →
`reload.mods` → `dev on` → `log.tail 60` and `lua.mod my_mod return <expr>`.

## 12. Online play

Flow: account → queue or friend challenge → hidden deterministic setup → authenticated direct
UDP or server relay → rollback match → confirmed result.

- Both clients need identical game exe, framework DLL and protocol versions (the server pairs
  on build fingerprints), plus the identical map package including PNG and `map.lua` bytes.
- Gameplay-affecting Lua mods are suspended for the whole match; cosmetic mods keep running.
- P2P packets are authenticated (HMAC-SHA-256) but not encrypted; the TCP control channel has
  no TLS; results rely on client reports.
- `yule://` deep links: `hub`, `requests`, `queue/casual`, `queue/competitive`,
  `challenge/<name>`.
- Updater: checks an HTTPS channel after the first frame, verifies SHA-256 of every payload,
  swaps files via `YuleUpdater.exe` from a safe menu. Controlled in Options → Mods → Framework.
- Server, updater-release, Discord LFG and deployment details exist in the docs
  (`guides/server-deployment`, `guides/updater-release`, `guides/discord`,
  `guides/testing-releasing`); they matter only if we run our own server or fork the framework.

## 13. Security model

"This is a compatibility framework, not an anti-cheat or hostile-mod sandbox."

| Component | What it is | What it is not |
| --- | --- | --- |
| Proxy DLL | Native code inside the game process. | Isolated from anything. |
| Ordinary Lua mod | Separate globals plus ownership bookkeeping. | A sandbox. Mods share one VM, keep the standard Lua libraries, and can use file pickers, TCP and HTTP. The source creates the VM with a plain `luaL_openlibs` and removes nothing, so `io`, `os`, `debug`, `jit` and (with a stock LuaJIT) `require("ffi")` should all be reachable. Treat a mod like any program. |
| `map.lua` | Restricted deterministic VM with bounded state and instructions. | A guarantee of fair or bug-free behaviour. |
| Online control | Validates sessions, queues, protocol and build fingerprints. | Encrypted (raw TCP). |
| P2P / relay | Per-match authenticated packets. | Confidential. |
| Updater | HTTPS, SHA-256, path checks, journalled recovery. | Signed by an offline publisher key. |

Practical rules for our mods: keep network use to known endpoints with bounded responses; no
credentials in config/storage/logs; call file pickers only from explicit user actions; review
any third-party mod before installing it.

## 14. Limits cheat sheet

| Thing | Limit |
| --- | --- |
| Players | 2 (indices 0 and 1). |
| Room | Website: 33×12 cells, 1–9 source rooms, mirrored layout `2n − 1`. Repo: also `room_format: "variable_cells"` (8–128 × 6–64 cells per room) and room-graph layouts with doorway connections. |
| Spawners per room (`K`, `*`, `m`) | 13 combined. |
| Global sprite atlas | 8,192 cells across all registered sheets. |
| Content tiles | 4,096 per owner; 65,535 total; 64 per map tileset. |
| Font glyph bytes for mods | `0x80..0xFF`, 8×8 PNG each. |
| Texture replacement | Same-size PNG for `data/sprites.png`, `tiles.png`, `misc.png`, `glow.png`. |
| Custom menu modes | 8. |
| TCP slots / HTTP workers | 4 / 8 process-wide; HTTP is GET-only, 8 MiB body, 10 s timeouts. |
| JSON | 1 MiB, depth 32, 65,536 nodes. |
| Audio | 8 voices per mod, 32 total; 16 generated chunks / 4 MiB per mod; expression ≤1,024 bytes. |
| `map.lua` | 256 KiB source, 2 MiB memory, 100,000 instructions per callback, 64 state entries. |
| `time.scale` | 0.05..100. |

## 15. Doc inconsistencies and things to verify

Found while reading; check each against a live install before relying on it.

1. **Bitwise operators.** Doc examples write `mod.game.CMD_LEFT | mod.game.CMD_ATTACK`, but the
   runtime is LuaJIT (Lua 5.1), where `|` is a syntax error. Use `bit.bor(a, b)` or `a + b`
   for distinct flags.
2. **Player numbering.** Early `mod.game` examples use player 1 and 2; the later corrections say
   players are zero-based (0 or 1). Trust zero-based.
3. **`room_tile` vs `room_tiles`.** `room_tile(column, row)` is documented as one-based, while
   the `room_tiles().ids` example indexes with zero-based row/column arithmetic.
4. **Callback registration.** One note says a registration replaces the previous callback; the
   correction says `on_frame`/`on_tick`/`on_tick_post`/`on_event` append.
5. **`storage.migrate`.** The guide calls it transactional; the correction says in-memory
   changes are not rolled back when the callback fails.
6. **Function signatures.** Many `mod.ui`, `mod.input`, `mod.assets`, `mod.anim` and `mod.game`
   entries are defined once and then patched later in the same data file. This reference uses
   the patched versions (for example `native_button` takes grid coordinates and returns a
   boolean, not a handle).
7. **`native_visual`.** One example passes `"mine"`; the documented values are `replace` and
   `underlay`.
8. **Match protocol number.** "control 3, match 4, P2P 17" in two places, "3/3/17" elsewhere.
9. **`ggpo.loopback`.** Listed in the getting-started console page; the reference says it has no
   working console dispatch (use `F3`).
10. **Platform.** The website requires Windows; the repo's docs describe the Linux installer
    (Wine).
11. **Undocumented details.** The full field list of `mod.game.snapshot()`, `entities()` and
    `native_state()` and the event `type` names for `on_event` are not on the website. They
    can be read from `lua_manager.c` in the source repo (which also holds the player struct
    offsets, for example `PLAYER_OFS_X`) or dumped from a running game.
12. **Player numbering differs by API.** `mod.game` uses players 0 and 1; the map-script API
    (`map.set_player_velocity`, `map.damage_player`, `source_player`, ...) uses players 1 and 2.
13. **Website vs repo.** The website says the content registry and sensors cannot create
    entities and that rooms are fixed 33×12. The repo and the shipped 2.1.1 DLL both contain
    the managed-object system and variable room sizes described in section 16.
14. **Up and down command bits are swapped in practice.** Measured with real key presses in
    Yule 2.1.1: down arrives as `0x10` and up as `0x20`, the opposite of the documented
    `CMD_UP = 0x10`, `CMD_DOWN = 0x20`. Attack `0x01`, jump `0x02`, right `0x04`, left `0x08`
    match the docs.
15. **`poll_cmds_raw` modes.** Mode 1 (the default) reports only the instant a control is
    pressed; mode 2 reports what is currently held. Use mode 2 to read a player's input.

## 16. Newer than the website: what the source repo adds

From `loafiieee/Yule` at commit `82fe442` (2026-10-01). Each feature below was also found by
name in the shipped 2.1.1 `SDL2.dll`, so players on the stable channel have it. This is an
index, not a full reference: read the repo's `MODDING.md`, `MAP_FORMAT.md` and
`docs/custom-content-system.md` before building on any of it.

### Mod API (ordinary Lua mods)

| Addition | Summary |
| --- | --- |
| `mod.console.register(local_name, spec)` | Adds a console command named `mod.<mod-id>.<local-name>`. `spec` has `help`, optional `usage`, `arguments` (`"raw"` or a typed list of `string`/`integer`/`number`/`boolean`), `handler`, and `gameplay = true` for commands that affect simulation. Returns a handle with `name` and `remove()`. Capability `console.commands`. |
| `mod.game.set_render_camera(x, y, zoom [, options])`, `clear_render_camera()` | Draw-only camera override, zoom 0.25..4. Options: `hide_players`, `hide_head_indicators`, `hide_go_arrow`, `hide_pause_button`. Not available during managed online play. Capability `game.render_camera`. Example: `mods/freecam`. |
| `mod.font.unregister_glyph`, `mod.texture.unregister` | Remove registrations (capabilities `font.unregister`, `texture.unregister`). |
| `mod.ui.grid_layout`, `list_box`, `list_window`, `navigate_items` | Responsive grids, virtual lists and controller navigation. |
| Removable event handlers, HTTP response metadata | Capabilities `events.removable`, `http.response_metadata`. |
| Framework config | `music_volume` and `sfx_volume` (0..100) in `mods/modframework.cfg`. |
| Console | `update.channel [stable\|beta]` switches release channel. |

### Map packages

| Addition | Summary |
| --- | --- |
| Nested map folders | Maps are found up to eight levels below `maps/`. |
| `room_format: "variable_cells"` | Each source room may be 8–128 cells wide and 6–64 tall. |
| Room graph | `layout.connections` describes doorways between placed rooms; see the repo's `docs/room-graph-design.md`. |
| Spawn markers, forced Eggnogg colour, per-room opponent spawning | Sections of `MAP_FORMAT.md`. |
| `entities.json` | Declares **custom objects** (managed entities): types, sprites and named animations, regions with roles (`body`, `sensor`, `hitbox`, `hurtbox`, `solid`), placements, optional health. ≤1 MiB. Part of the map's online identity. |

### Map-script API (`map.lua`, rollback-safe, works online)

The map-script API has its own version counter ("Map API", at least 36 in this snapshot),
separate from the mod API revision. **Players are numbered 1 and 2 here.**

| Area | Calls |
| --- | --- |
| Timers and state | `map.every`, `map.on_timer`, `map.timer_start`, `map.timer_cancel`, `map.timer_remaining`, `map.state_keys`, `map.state_clear` |
| World queries | `map.tile_at(x, y)`, `map.has_tile`, `map.tile_bindings`, `map.solid_box(x, y, w, h)`, `tile:get_sprite` |
| Rooms | `map.room_count()`, `map.start_room()`, `map.room_info(room)`, `map.move_player_to_room(player, room, x, y)`, `map.set_exit_locked(connection, locked)`, `map.exit_locked(connection)` |
| Player observation | `map.players()`: position, velocity, contact radius, `room`, `facing`, `has_sword`, `native_state`, `collision_flags`, `grounded`, `previously_grounded`, palette indices, and `input` / `pressed` / `released` tables (`attack`, `jump`, `right`, `left`, `up`, `down`, `menu`) |
| Player control | `map.set_player_velocity(player, vx, vy)`, `map.set_player_position(player, x, y)`, `map.defeat_player(player)` (all queued and committed after the script succeeds) |
| Player health | `map.enable_player_health`, `map.player_health`, `map.set_player_health`, `map.set_player_max_health`, `map.damage_player`, `map.heal_player`, `map.set_player_invulnerable`, `map.player_invulnerable`, `map.disable_player_health`; events `map.on_player_damage`, `map.on_player_health_changed`, `map.on_player_defeated` |
| Player presentation | `map.set_player_presentation(player, {body_visible, skin_tint, clothing_tint})`, `map.reset_player_presentation`, `map.set_player_sprite(player, object_type, animation, restart, restore)`, `map.clear_player_sprite`, `map.player_sprite`, `map.set_player_sprite_transform`, `map.reset_player_sprite_transform` |
| Camera | `map.set_camera_point(x, y, zoom)`, `map.clear_camera()`, `map.camera_override()` (draw only) |
| Native mines | `map.trigger_mine_at(x, y)` |
| Object lifecycle | `entity.spawn(type, properties)`, `entity.find(name)`, `entity.type(handle)`, `entity.get(handle)`, `entity.set(handle, {...})`; callbacks `entity.on_spawn`, `entity.on_update`, `entity.on_remove` |
| Object contacts | `entity.regions(handle)`, `entity.contacts()`, `entity.at(x, y)`, `entity.solid_box(...)`, `entity.player_contacts([handle [, selector]])`; callbacks `entity.on_contact`, `entity.on_player_contact` |
| Object health and damage | `entity.enable_health`, `entity.health`, `entity.heal`, `entity.damage(target, amount [, source])`, `entity.set_invulnerable`, `entity.invulnerable`, `entity.disable_health`, `entity.was_hit_by_player(handle, player)`, `entity.set_mine_knockback`; callbacks `entity.on_damage_filter`, `entity.on_damage`, `entity.on_defeated` |
| Object state and messaging | `entity.value`, `set_value`, `change_value`, `has_value`, `value_keys`, `clear_values` (512 entries per package); `entity.signal(target, name [, value [, source]])`, `entity.on_signal` |
| Object animation | `entity.play_animation`, `entity.animation`, `entity.animation_status`, `entity.on_animation_finish`; `entity.set` fields such as `visible`, `scale_x/y`, `visual_offset_x/y`, `visual_rotation`, `visual_tint`, `draw_layer`, `mirrored`, `automatic_motion` |

Facts worth knowing:

- Custom objects are framework-owned, not native EGGNOGG "thing" slots. They do not inherit
  native gravity, terrain collision, sword combat or corpse behaviour unless the script (or the
  editor's generated logic) implements it. `solid` regions do block native players, corpses,
  swords and hazards.
- Native attacks reach custom objects as typed damage: punch 12, kick 25, held sword, thrown
  sword, spike ball and mine blast 100 each (`native:punch`, `native:kick`, `native:sword`,
  `native:thrown_sword`, `native:spike_ball`, `native:mine`).
- The repo calls weapons/equipment and paired live soak testing "under work".

### Greggnogg

`eggnoggplus-win/greggnogg/` is a dependency-free browser editor for maps: room canvas, tile
palette, appearance, object designer, and block-based logic that compiles to `map.lua`.
Run it with a static file server (`py -m http.server 4173` in that folder). Preview hands the
package to the running game through the `yule://` handler and a local HTTP session on
`127.0.0.1:31785`.
