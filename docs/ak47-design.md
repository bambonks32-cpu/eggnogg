# AK-47 mod: design

Decisions from the design interview on 2026-11-29. "Decided" rows are the owner's answers;
"Default" rows were not asked and are my proposals, open to change.

## Shape of the project

| Topic | Decision |
| --- | --- |
| Deliverables | Both: an **AK kit for maps** (works online) and a **global Lua mod** (every map, local play only). |
| Build order | AK map kit first, then the global mod using the same design. |
| Tone | Strong but risky. |
| Bots | Later, once it plays well between two humans. |
| Art | Low-res placeholder pixel art in the game's palette; the owner replaces it later. |
| Testing | Try to run the game in the cloud session (Wine); if that fails, test on the owner's PC. |

## Rules of the weapon

| Topic | Decision |
| --- | --- |
| How many | One contested AK per match. It stays for the whole match and changes hands. |
| Arrival | Random room, random time. A warning marker shows first, then it falls in from above. |
| Pickup | Only when empty-handed (no sword). |
| Fire mode | Full auto while attack is held, about 4 shots per second. |
| Magazine | 8 rounds. Reload starts automatically when empty and takes about 1 second. Unlimited reloads. |
| Aim | Three directions chosen with up/down: diagonal up, forward, diagonal down. |
| Bullets | Fast visible tracers. One bullet kills. Swords cannot block them. |
| Throw | Pressing attack during a reload throws the gun. A thrown AK stuns and knocks back, never kills. |
| Losing it | Dropped on death; knocked out by a punch, kick or sword strike; dropped if hit or touched while reloading; thrown. |
| Bullets also hit | Mines (detonate), corpses and loose swords (shoved), swords in the air (knocked down). |
| Effects | Gunshot sound, muzzle flash, tracers, shell casings, screen shake, ammo counter over the holder, arrow pointing to the unheld AK. |

Defaults (not asked):

| Topic | Default |
| --- | --- |
| Pickup action | Touching the AK while empty-handed picks it up. |
| Holder grabs a sword | The AK is dropped (one weapon at a time). |
| Movement while armed | Unchanged: run, jump and shoot freely. |
| Bullets and walls | Bullets stop at solid tiles and at the edge of the map. |
| Friendly fire | A bullet cannot kill the player who fired it. |
| Tunables | Fire interval, magazine size, reload time, bullet speed, drop delay range and knockback strength are constants at the top of the script. |

## How each rule maps onto Yule's map-script API

Names are from the source repo's `map.*` / `entity.*` functions (see `docs/yule-api.md`,
section 16). Nothing below has been run in the game yet.

| Rule | Mechanism | Confidence |
| --- | --- | --- |
| AK on the ground, held AK, bullets, casings, flash, markers | Custom object types in `entities.json`, drawn from our own PNG declared in the map tileset | Good: matches loaf's projectile example |
| Reading attack / up / down | `map.players()` `input` and `pressed` tables | Good |
| Empty-handed check | `map.players()` `has_sword` | Good |
| One-bullet kill | Bullet hitbox touching a player, then `map.defeat_player(player)` | Good: same pattern as loaf's moving-hazard example |
| Bullets stop at walls | `map.solid_box` each tick | Good |
| Detonate mines | `map.tile_at` to find a mine tile, then `map.trigger_mine_at` | Good |
| Drop on death | Holder missing from `map.players()` (dead players are omitted) | Good |
| Random room and time | `map.random`, `map.room_count`, `map.room_info`, timers | Good |
| Ammo counter, arrow, warning marker | Objects repositioned every tick next to players | Good: loaf's double-jump demo does this |
| Thrown AK knockback | `map.set_player_velocity` on contact | Good |
| "Stun" | Scripts cannot block a player's input. Approximated by holding their velocity for a short time | Partial |
| Knocked out by a hit without dying | Needs the holder's `native_state` values for "being hit"; to be read from the decompilation | Needs research |
| Shove corpses and loose swords, knock swords out of the air | Scripts only see swords and corpses through tile sensors, not as a list. Needs an experiment | Uncertain |
| Hiding the native punch when firing | Firing uses the attack button, which also punches or kicks. `map.set_player_sprite` can replace the body sprite, but the punch still hits at point-blank range | Accepted side effect |
| **Gunshot sound** | **Map scripts have no audio functions.** Not possible in the online kit today | Blocked |
| **Screen shake** | Scripts can only pin the camera to a fixed point, and cannot read where the native camera is | Probably blocked |

Sound and screen shake are both available to the global Lua mod (`mod.audio`,
`mod.game.set_render_camera`), which is local-only anyway. For the online kit they would
need a small addition to Yule (for example a `map.play_sound` call); worth raising with loaf.

## Layout in this repo

| Path | Contents |
| --- | --- |
| `maps/ak47_arena/` | First AK map: `data.json`, `data.map`, `entities.json`, `map.lua`, `ak47.png`. |
| `mods/ak47/` | Global local-play mod (second phase). |
| `art/ak47/` | Source for the placeholder art and the script that generates the sheet. |

## Status of the AK map kit (2026-11-29)

Tested in the real game (EGGNOGG+ with Yule 2.1.1 under Wine) using scripted matches
(`tools/cloud/test_map.sh`), checked by screenshots:

| Feature | Result |
| --- | --- |
| Warning marker, timed drop, landing on floor and platforms | Works |
| Arrows over both players pointing at the unheld gun | Works |
| Empty-handed pickup by touch | Works |
| Full auto at 4 shots per second, tracers, muzzle flash, shell casings | Works |
| One-bullet kill | Works |
| Aim diagonal up / forward / diagonal down | Works |
| Ammo counter, 8-round magazine, automatic reload with reload bar | Works |
| Throw by pressing attack during a reload | Works (the gun leaves the hand and becomes loose) |
| Thrown gun shoving the other player | Written, not tested |
| Gun dropped when the holder dies | Written, not tested |
| Fumble when touched during a reload | Written, not tested |
| Dropping the gun when the holder picks up a sword | Written, not tested |
| Bullets detonating mines | Written, not tested |
| Random room and random time | Written; tests forced the position and time |
| Online match between two players | Not tested (needs two real installs) |
| Knocked out of the hand by a hit | Not written (needs research) |
| Bullets shoving corpses and swords | Not written (needs an experiment) |
| Gunshot sound, screen shake | Not possible from a map script today |

Known side effect: attack still performs the native punch or kick while the gun fires, so
down + attack also does a slide kick.
