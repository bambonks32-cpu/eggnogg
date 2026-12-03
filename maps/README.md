# Maps

Our Yule map packages, one folder each, laid out as they install under the game's `maps/`
folder: `data.json`, `data.map`, and for V2 maps optional `tiles.png`, `map.lua` and
`entities.json`.

Map packages are the only way to ship custom gameplay that works in online matches. See
sections 7, 8 and 16 of `docs/yule-api.md`.

Only our own art goes here. Never commit the game's `data/*.png` atlases or edits of them.

| Map | What it is |
| --- | --- |
| `ak_court/` | One-on-one basketball for the ak47 mod, first to 11: dribble, shoot with a meter, dunk, steal, block, fouls and free throws. Rules: `docs/ak47-design.md`. |
| `ak_proving_ground/` | Wide rooms for trying the ak47 mod's weapons and vehicles: a flat range, steps, a two-tile wall with a high ledge, a hollow with mines, a runway. Room by room: `docs/ak47-design.md`. |

## Install

Copy the folder into the game's `maps/` folder, so the manifest is at
`<game>/maps/ak_proving_ground/data.json`, then pick the map from the map list in the game.
