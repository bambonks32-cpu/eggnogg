# Mods

Each folder here is one Yule mod, laid out exactly as it sits in the game's `mods/` folder.

| Mod | What it is |
| --- | --- |
| `ak47/` | One contested AK-47 for local matches: full auto, hip fire, 8 rounds, one bullet kills. Design and status: `docs/ak47-design.md`. |
| `yule_starter/` | Skeleton: a toggleable overlay with in-game settings, a saved counter and a rebindable key. Cosmetic-only, so it stays active in online matches. Copy it to start a new mod. |

## Install

You need EGGNOGG+ with Yule installed (<https://loafiieee.itch.io/yule>). Then either:

- **Copy the folder**: copy `mods/yule_starter/` into the game's `mods/` folder, so the manifest
  is at `<game>/mods/yule_starter/mod.json`; or
- **Use a package**: build a zip and extract it into the game's `mods/` folder.

  ```bash
  python3 tools/modtool.py package mods/yule_starter
  ```

  The zip lands in `dist/` (git-ignored) with the mod folder as its top level. It leaves out
  `storage.cfg`, `binds.cfg` and logs, which belong to the player.

On Linux the game folder is wherever the Wine installer put it (by default under
`~/.local/share/yule/`).

## Test in the game

1. Start the game, or if it is already running open the console with backtick and run
   `reload.mods`.
2. Check it loaded:

   ```text
   mods.info yule_starter
   dev on
   log.tail 20
   ```

   The log should contain `Yule Starter v0.1.0 loaded`. Load errors name the file and line.
3. A small panel appears in the top-left corner. Press **F8** to hide or show it.
4. Open **Options → Mods → Yule Starter** and change the message, text scale and corner; use
   **Reset launch counter**. The same settings work from the console:

   ```text
   mods.config yule_starter
   mods.config.set yule_starter corner bottom_right
   ```
5. Rebind the key in the Mods options screen, or with `binds.set yule_starter toggle_overlay f9`.
6. Test the lifecycle: `mods.disable yule_starter`, `mods.enable yule_starter`, and
   `reload.mods` after editing a file.

## Check before the game

These run anywhere and catch mistakes early. Neither proves the mod works in the game.

```bash
python3 tools/modtool.py validate mods/yule_starter
```

```bash
luajit tools/mock_yule.lua mods/yule_starter
```

`modtool.py validate` checks the manifest (strict JSON, required fields, length limits, files
exist) and the `config.cfg` row syntax. `mock_yule.lua` runs the entry script and its
callbacks against a stubbed Yule API to catch syntax errors and nil calls.

## Status of the skeleton

The skeleton passes both offline checks and has been run in the real game: EGGNOGG+ with
Yule 2.1.1 under Wine (see `tools/cloud/`). It loaded without errors and the overlay drew on
the main menu. Settings, rebinding and behaviour inside a match have not been exercised.

## Starting a new mod

1. Copy `yule_starter/` to a new folder and change `id`, `name`, `author`, `description` in
   `mod.json`. Keep the id lowercase and stable.
2. Before releasing, add `api_revision` (the revision you tested on, shown by `framework.api`)
   and `api_requires` (only capabilities the mod cannot start without). The skeleton omits
   both so it loads on any API-1 build.
3. Keep gameplay code (`mod.on_tick`, mutating `mod.game` calls) in a separate mod from HUD
   code: Yule suspends a gameplay-affecting mod as a whole during online matches.
4. Write Lua 5.1 (LuaJIT): no `|`, `&`, `//`; use `bit.bor` for command flags.

Reference: `docs/yule-api.md`. What is and is not possible: `docs/capabilities.md`.
