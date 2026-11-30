# AK-47 mod: design

A Lua mod (`mods/ak47/`) that adds one contested AK-47 to local matches. Decisions come from
the owner's design interview and follow-up feedback on 2026-11-29.

## Direction

| Topic | Decision |
| --- | --- |
| Form | A global Lua mod, not a map. Works on every map in local play. Yule suspends gameplay mods in online matches, so it is local-only. |
| Feel | As exciting as the base game: juicy, squishy, physical, alive with particles and sound. |
| Art | Must look like the game. Weapons carry their own colours (like the swords: a white-to-grey metal ramp and red / orange / yellow accents); everything else uses the game's white primitives tinted in code. Current art is a placeholder the owner will replace. |
| Tone | Strong but risky. |
| Bots | Later. |

An earlier map-script version (online-capable, but no sound, no screen shake, and unable to
stop the native punch) was dropped; it is in the git history before this file's rewrite.

## Rules

| Topic | Decision |
| --- | --- |
| How many | One AK per match. It stays all match and changes hands. |
| Arrival | Random time, in the current room or a neighbour (anywhere, with `drop_anywhere`). A warning first, then it falls in. |
| Indicator | Built like the game's GO arrow, labelled "AK". On the screen edge nearest the gun, at the gun's own height. Hovers over the gun when it is on screen. |
| Pickup | Exactly like a rapier: down + jump on it (duck, or slide when running), empty-handed and not already holding a gun. Running over it, even with down held, does nothing. Sound: the game's sword ring pitched down plus a rack. No sparkles. |
| Hold | At the hip, both hands on the gun: hip fire. While a player holds the gun the mod hides the game's body and draws its own arm-less body frames, then draws the arms pixel by pixel from the shoulders to the gun. The grip is pinned to a whole-pixel hand position on every body frame, so the gun sits on the body's pixel grid and moves with the run cycle. |
| Fire | AK: full auto while attack is held, 4 shots per second. The holder cannot punch; every other input goes to the game untouched. Recoil pushes the shooter away from where the barrel points, so firing straight down lifts them: a full magazine is a short flight. |
| Aim | Up: diagonal up. Down: straight down. The gun swings toward the target angle (about 11 degrees per tick), like a rapier changing height, and can fire at any point of the swing; the bullet leaves the barrel at the gun's current angle. |
| Bullets | Fast visible tracers. One bullet kills. Swords do not block them. |
| Ammo | 8 rounds. **No ammo counter.** Pulling the trigger when empty dry-fires: the gun rattles, clicks and smokes. |
| Reload | Manual, on its own key per player (default R for player 1, / for player 2; rebindable). About 1 second, acted out by the character: the body hunches over the gun, the near arm goes to the hip, carries a magazine up into the gun, racks the bolt and returns to the grip. |
| Rotation | Only the gun rotates (aim, recoil, dry-fire rattle), like the game's rapiers. |
| Pixel grid | The armed player is drawn at whole game-pixel positions, and the body, gun and arms all go through one rounded world-to-screen transform, so they share a single grid that matches the floor tiles. Particles, tracers, casings and a resting gun snap to the same grid; recoil and the pickup pop settle to exactly zero. Measured in screenshots: every edge of the body, gun and arms falls on the same 4-screen-pixel phase. |
| Throw | Attack during a reload throws the gun. A thrown gun stuns and knocks back; it never kills. |
| Losing it | Put down with down + jump while standing still; dropped on death; fumbled if touched while reloading; dropped on picking up a sword; thrown. Still to do: knocked out by a punch, kick or sword strike. |
| Shotgun | Double barrel, 2 shells, one per trigger pull. 8 pellets in a 16-degree spread that reach about a third of a room. Heavy recoil (one blast straight down is a big jump). Reload is shell by shell and takes 2 seconds for both: break open (spent shells fly out), then for each missing shell the hand goes to the hip, carries a shell to the breech and pushes it in, then the gun snaps shut. A shell counts the moment it goes in, so an interrupted reload keeps it; one missing shell takes 1.25 seconds. Drops on its own timer; a player holds one gun at a time, and putting one down on top of the other swaps them. |
| Bullets also hit | Mines (detonate), loose swords (knocked away), corpses (shoved). |

Tunables are in `mods/ak47/config.cfg` and appear in Options → Mods → AK-47.

## How it works

| Piece | File | Notes |
| --- | --- | --- |
| Native access | `lib/native.lua` | LuaJIT FFI: reads player and "thing" structs, calls the game's own death routine, mine trigger and camera shake. Addresses are the ones Yule's source uses. |
| Rules | `lib/weapon.lua` | One tick at a time: drop, pickup, aim, fire, dry fire, reload, throw, bullets, stun. Removes the attack bit from the holder's input so there is no punch. |
| Effects | `lib/fx.lua` | Pixel particles with gravity and bounce, plus the game's ring, sparkle and smoke sprites. |
| Drawing | `lib/draw.lua` | World-space overlay at the game's pixel scale: gun, hands in the player's skin colour, reload animation, tracers, indicator. |
| Sound | `lib/sound.lua`, `assets/*.wav` | Generated 8-bit effects (`art/ak47/make_sounds.py`). |
| Art | `assets/ak47.png` | Generated from ASCII grids (`art/ak47/make_sheet.py`). |
| Body frames | `assets/body.png` | Arm-less versions of the six frames a bare-fisted player uses, plus a hunched reload frame, as skin / clothing / dark masks (`art/ak47/make_body.py`). |

Two facts measured in the game that the code depends on: a player's position is at the feet
(the sprite reaches about 15 pixels up), and the game draws the world 5.5 pixels lower than
the raw camera position suggests.

## Status (2026-11-29)

Checked in the real game (Yule 2.1.1 under Wine) with scripted matches
(`tools/cloud/test_mod.sh`) and screenshots:

| Feature | Result |
| --- | --- |
| Warning, drop, spin, bounce, dust on landing | Works |
| GO-style indicator on the screen edge at the gun's height | Works |
| Empty-handed pickup with pop and sparkles | Works |
| Hip-fire pose, both facings; diagonal aim | Works |
| Own body frames with pixel-built arms; gun follows idle, run and jump frames | Works facing right and running left; other states fall back to the game's body |
| Full auto, tracers, muzzle flash, casings, smoke, recoil, screen shake call | Works (shake amount not judged by eye) |
| Kill through the game's own death routine | Works |
| Holder cannot punch while armed | Works |
| Dry fire then automatic reload; reload tilt and hand animation | Works |
| Sounds | Calls are made without errors; **not heard** (the test machine has no audio) |
| Throw, thrown-gun stun and knockback | Written, not tested in this version |
| Drop on death, fumble, drop on sword pickup | Written, not tested |
| Mines, loose swords, corpses | Written, not tested |
| Random (unforced) drop time and place | Written, not tested |
| Knocked out of the hands by a hit | Not written |
| Bots | Not written |
