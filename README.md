# eggnogg

Mods, tools and notes for [EGGNOGG+](https://madgarden.itch.io/eggnogg) (by madgarden), built
on [Yule](https://loafiieee.itch.io/yule), the modding framework by loaf. Made with
madgarden's permission, for the EGGNOGG+ modding competition.

This repository is standalone. It does not share code or history with any other project.

## Layout

| Path | Contents |
| --- | --- |
| `docs/yule-api.md` | Condensed Yule reference: hooking, mod format, Lua API, maps, map Lua, config, console, security. |
| `docs/capabilities.md` | What Yule can and cannot change, the routes for going deeper, source and contribution status. |
| `mods/` | Our Lua mods, one folder each, laid out as they install. Start with `mods/README.md`. |
| `maps/` | Our map packages (`data.json`, `data.map`, optional `map.lua`, `entities.json`). |
| `tools/` | `modtool.py` (validate and package a mod), `mock_yule.lua` (offline smoke test). |
| `framework/` | Work on Yule itself: proposals, patches, notes for upstream. |
| `research/` | Reverse-engineering notes about the game. |

## Rules

- **Never commit EGGNOGG+ game files or any binaries.** No executable, no `data/` assets, no
  DLLs, no reverse-engineering databases or decompiler output. `.gitignore` blocks the common
  cases; check `git status` before every commit anyway.
- **Do not copy loaf's source, docs or decompilation into this repo.** Yule's source is
  visible at <https://github.com/loafiieee/Yule> but has no licence. Link to it instead.
- Only our own code, tools and notes live here.

## Links

- Yule download: <https://loafiieee.itch.io/yule> (Windows and Linux/Wine installers)
- Yule docs: <https://loafiieee.com/yule/docs/> (older than the source repo; see `docs/yule-api.md`)
- Yule source: <https://github.com/loafiieee/Yule>
- EGGNOGG+ Discord: <https://discord.gg/drZjbDwBQq>

## Quick start

```bash
python3 tools/modtool.py validate mods/yule_starter
```

```bash
python3 tools/modtool.py package mods/yule_starter
```

Then follow `mods/README.md` to install and test in the game.
