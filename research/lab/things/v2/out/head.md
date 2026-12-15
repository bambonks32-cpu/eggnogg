# Verified: thrown swords (EGGNOGG+)

Author: thrown-swords agent, instance 4 (two sessions). Scripts: `<scratch>/lab/things/v2/` (helpers `tl.lua`,
wrapper `run.sh`, outputs and generated tables in `v2/out/`); demos in `<scratch>/lab/things/tech/` (all 14 PASS);
maps in `<scratch>/lab/things/maps/` (`sky` open, `box` closed room, `surf` every surface, `lanes` 1/2/3-tile
ceilings, `window` one-tile hole). The predecessor's scripts are `<scratch>/lab/things/build/t2..t5`.
Everything below was measured in the real game unless marked "code only" or "not tested yet".
Coordinates: x points right, y points DOWN (screen). "dx" = horizontal distance, "h" = height above the floor
feet line (up positive), "dy" = sword y minus target feet y. The thrower faces right unless said.
"Press" = the tick attack is pressed.

## 1. Summary table

| Technique | Effect | Input | Window (ticks) | Diff | Use (fight/speedrun) | Status |
|---|---|---|---|---|---|---|
| Ground throw | sword leaves 15 ticks after the press | run (direction held on the press tick), attack held | attack held press+6..+14 | 1 | 5/1 | confirmed |
| Air throw | the same, from any airborne tick | attack while airborne, held | the same; no direction needed | 1 | 5/1 | confirmed |
| Throw feint (fleche) | wind-up becomes the fleche/stab | let go of attack on press+6..+14 (or tap) | fleche starts on tick max(6, release tick) | 1 | 4/1 | confirmed |
| Late re-press | tap, let go, press again: still a throw | re-press by press+6 | gap ends by +6 | 2 | 2/1 | confirmed |
| Throw from stance | needs the direction held 1+ tick before attack | dir, then attack | dir lead >= 1 tick | 1 | 4/1 | confirmed |
| Fencing-range lock | no throw from stance near a facing opponent | - | opponent facing you within 57 px | - | 3/0 | confirmed |
| Turn-around throw | facing away, the held direction picks the side | dir + attack | press tick | 2 | 3/1 | confirmed |
| Aim | 11 discrete angles; only the last 5 wind-up ticks count | up/down held on press+10..+14 | 1 held tick per aim step | 2 | 5/1 | confirmed |
| Ground lob (full down) | 45 deg lob, apex 44 px, lands 175 px, kills 156-284 | down held 3+ of the last ticks | - | 2 | 3/1 | confirmed |
| Far lob U1 | kills 208-392 px standing, apex 31 px | up on the last wind-up tick only | 1 tick | 2 | 4/1 | confirmed (ref shot 1) |
| Wall-cling / wall-jump throw | fastest and highest throws (vy to +7.3; apex 240 px) | attack while clinging / after a wall jump | - | 3 | 3/2 | confirmed |
| Throw block | a guard at the arrival height deflects at 0.35x | face the sword, guard height | per distance, 2.10 | 3 | 5/0 | confirmed |
| Jump-forward reflect | armed jump toward an incoming throw deflects it and kills the thrower | jump + toward, hold toward | 80 px: k5-25; 120: 5-40; 160: 11-52 | 3 | 5/0 | confirmed |
| Self-ricochet | your own neutral throw kills you off a wall 12-80 px ahead | throw at a wall | d 12-80 (N) | - | 0/0 (trap) | confirmed |
| Wall return (self-catch) | catch your own rebound | wall 70 px: jump press+32..39; walk at wall from 100 px: jump +21..36 | 8 / 16 ticks | 3 | 3/2 | confirmed |
| Bank shot | a lob rebounds off the wall and kills a guarding target from behind, any guard | e.g. jump, attack on jump tick 2, from 160 px | per position, 2.8 | 4 | 4/1 | confirmed (ref shot 3) |
| Window shot | thread a one-tile hole | U1 from 684-708 / D3 from 780-804 | 24 px positions | 4 | 2/1 | confirmed (ref shot 2) |
| Shoot-down | two swords within 8 px collide: the faster stops | throw into a throw | - | 4 | 2/0 | confirmed (spawned) |
| Mine fountain / launcher | sword on a mine relaunches forever; lying swords near a blast fly lethal | bounce a sword on a mine | fuse 44 ticks, cycle 141-147 | 2 | 3/1 | confirmed (spawned) |
| Double throw | fastest re-arm loop | throw, slide over a spare sword 16 px ahead, throw | 55 ticks between releases | 3 | 3/2 | confirmed |
| Respawn immunity | a fresh spawn ignores lethal swords | - | respawn +2..+13 | - | 3/0 | confirmed |
| Air catch / volley | catch an enemy throw, throw it back | see verified_pickups 3.3 | 2-6 ticks | 4 | 4/1 | neighbour (pickups) |

## 2. Techniques
