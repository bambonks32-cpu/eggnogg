# AK-47 mod: design

A Lua mod (`mods/ak47/`) that adds contested weapons to local matches: AK-47, double-barrel
shotgun, G-17, anti-materiel rifle, RPG-7 and a grenade. Decisions come from the owner's design
interview and follow-up feedback on 2026-11-29 and 2026-11-30.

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
| How many | One of each weapon per match. A weapon stays all match and changes hands (the grenade is gone once it explodes and can drop again). |
| Arrival | One shared drop timer (`drop_min_seconds` to `drop_max_seconds`). Each time it runs out a random weapon that is not in play falls in, in the current room or a neighbour (anywhere, with `drop_anywhere`), unless `max_weapons` (default 3) are out already. A warning first, then it falls in. |
| Indicator | Built like the game's GO arrow, labelled "AK". On the screen edge nearest the gun, at the gun's own height. Hovers over the gun when it is on screen. |
| Pickup | Exactly like a rapier: down + jump on it (duck, or slide when running), empty-handed and not already holding a gun. Running over it, even with down held, does nothing. Sound: the game's sword ring pitched down plus a rack. No sparkles. One weapon at a time: after putting a weapon down, nothing can be picked up until down or jump is let go (no swapping in one move), and ducking onto a rapier while holding a mod weapon does not arm you (the mod puts the rapier back on the floor just behind you). |
| Hold | At the hip, both hands on the gun: hip fire. While a player holds the gun the mod hides the game's body and draws its own arm-less body frames, then draws the arms pixel by pixel from the shoulders to the gun. The grip is pinned to a whole-pixel hand position on every body frame, so the gun sits on the body's pixel grid and moves with the run cycle. |
| Fire | AK: full auto while attack is held, 4 shots per second. The holder cannot punch; every other input goes to the game untouched. Recoil pushes the shooter away from where the barrel points, so firing straight down lifts them: a full magazine is a short flight. |
| Aim | Up: diagonal up. Down: straight down. The gun swings toward the target angle (about 11 degrees per tick), like a rapier changing height, and can fire at any point of the swing; the bullet leaves the barrel at the gun's current angle. |
| Bullets | Fast visible tracers. One bullet kills. Swords do not block them. |
| Ammo | 8 rounds. **No ammo counter.** Pulling the trigger when empty dry-fires: the gun rattles, clicks and smokes. |
| Reload | Manual, on its own key per player (default R for player 1, / for player 2; rebindable). About 1 second, acted out by the character: the body hunches over the gun, the near arm goes to the hip, carries a magazine up into the gun, racks the bolt and returns to the grip. |
| Rotation | Only the gun rotates (aim, recoil, dry-fire rattle), like the game's rapiers. |
| Pixel grid | The armed player is drawn at whole game-pixel positions, and the body, gun and arms all go through one rounded world-to-screen transform, so they share a single grid that matches the floor tiles. Particles, tracers, casings and a resting gun snap to the same grid; recoil and the pickup pop settle to exactly zero. Measured in screenshots: every edge of the body, gun and arms falls on the same 4-screen-pixel phase. |
| Throw | Attack during a reload throws the gun: a short, flat toss (it used to sail over the target). A thrown gun stuns and knocks back; it never kills. The attack button is ignored until it is released, so the throw is not followed by a punch. |
| Losing it | Put down with down + jump while standing still; dropped on death; fumbled if touched while reloading; dropped on picking up a sword; thrown. Still to do: knocked out by a punch, kick or sword strike. |
| Shotgun | Double barrel, 2 shells, one per trigger pull. 8 pellets in a 16-degree spread that reach about a third of a room. Heavy recoil (one blast straight down is a big jump). Reload is shell by shell and takes 2 seconds for both: break open (spent shells fly out), then for each missing shell the hand goes to the hip, carries a shell to the breech and pushes it in, then the gun snaps shut. A shell counts the moment it goes in, so an interrupted reload keeps it; one missing shell takes 1.25 seconds. Drops on its own timer; a player holds one gun at a time, and putting one down on top of the other swaps them. |
| Bullets also hit | Mines (detonate), loose swords (knocked away), corpses (shoved). |
| G-17 | Held out in front at chest height with both hands, like a handgun. One shot per pull, 12 rounds, light recoil, a bright high crack. Reload (1.3 s): the pistol is pulled in, one hand keeps it and thumbs the magazine out with a little shake, the other fetches a new one from the hip, pushes it up into the grip and drops the slide. |
| Anti-materiel rifle | Bolt action, like the sniper in Duck Game: each pull of the trigger alternates fire, then work the bolt (hand up to the knob, back, out flies a big case, forward, down), then fire. 5 rounds, a very fast round that goes through players, heavy recoil, a huge crack with a long echo, a freeze-frame and a white flash on every shot. Laser sight: an always-on thin red beam from the muzzle to the first wall or player, with a dot where it lands. Support hand on the handguard. Reload (2.8 s, heavy): thumb the release, the heavy magazine thuds to the floor, fetch a new one, shove it up, work the bolt. Heavy: running speed 1.3 instead of 2.4, jumps about a fifth lower, a thump on hard landings. On the ground down makes the holder duck instead of aiming down. |
| RPG-7 | Long (16-pixel tube, about 22 pixels with the green rocket in it), on the shoulder. The rocket leaves slowly, speeds up and roars in flight (a looping whoosh), with a flame and smoke trail; it explodes on a wall, player, mine or after a while. Explosion: freeze-frame, white flash, a big blocky fireball, embers, smoke, a deep boom; everyone within about 40 pixels dies (the shooter included), players further out are thrown, mines go off. **It destroys the map:** solid tiles within about 36 pixels are removed, the middle at once and the rest crumbling outward, each tile bursting into chunks in its own colour; holes last until the match ends and a floor blown through is a pit. Reload (2.7 s): the tube is swung down to stand upright on the floor (thunk), one hand steadies it while the other fetches a rocket from the hip, lifts it over the muzzle and pushes it in, then the tube is heaved back onto the shoulder. Same weight and duck rules as the rifle. |
| Grenade | Bright metal "pineapple" with a yellow lever and an orange ring. The reload key pulls the pin (the ring flies off): a 5 second fuse (`grenade_fuse_seconds`) with a light on the fuse head that flares on each tick, ticking faster near the end; it goes off wherever it is, in the hand included. Attack works like a rapier: a tap is an ordinary punch or kick with the grenade staying in the fist; holding attack winds up into a throwing pose (grenade up behind the head) and holds it; letting go throws, pinned or not, with a follow-through. Up and down aim the throw, running adds distance. Heavier than a gun in flight: more friction, less bounce. A thrown grenade that hits the other player stuns and knocks back. No indicator arrow over a live grenade. |

Tunables are in `mods/ak47/config.cfg` and appear in Options → Mods → AK-47.

## How it works

| Piece | File | Notes |
| --- | --- | --- |
| Native access | `lib/native.lua` | LuaJIT FFI: reads player and "thing" structs, calls the game's own death routine, mine trigger and camera shake, and reads and clears map tiles (the map is one array of four-byte cells that the game draws and collides from every frame). Addresses are the ones Yule's source uses. |
| Rules | `lib/weapon.lua` | One table of numbers per weapon kind, then one tick at a time: drop, pickup, aim, fire, dry fire, reload, throw, bullets, rockets, fuse, explosions, craters, stun. Removes the attack bit from the holder's input so there is no punch. |
| Effects | `lib/fx.lua` | Pixel particles with gravity and bounce, plus the game's ring, sparkle and smoke sprites. |
| Drawing | `lib/draw.lua` | World-space overlay at the game's pixel scale: gun, hands in the player's skin colour, reload animation, tracers, indicator. |
| Sound | `lib/sound.lua`, `assets/*.wav` | Generated 8-bit effects (`art/ak47/make_sounds.py`). |
| Art | `assets/ak47.png` | Generated from ASCII grids (`art/ak47/make_sheet.py`). |
| Body frames | `assets/body.png` | Arm-less versions of the six frames a bare-fisted player uses, plus a hunched reload frame, as skin / clothing / dark masks (`art/ak47/make_body.py`). |

Two facts measured in the game that the code depends on: a player's position is at the feet
(the sprite reaches about 15 pixels up), and the game draws the world 5.5 pixels lower than
the raw camera position suggests.

## Status (2026-11-30, second round)

Checked in the real game (Yule 2.1.1 under Wine) with scripted matches
(`tools/cloud/test_mod.sh`), log lines and screenshots. No sound can be heard on the test
machine, so **every sound is unheard**; nothing below was played with a real keyboard in this
round except where noted.

| Feature | Result |
| --- | --- |
| Rifle bolt action: fire, bolt (case ejected), fire, bolt; heavy reload to 5 rounds | Works |
| Weight (rifle): run speed 1.30 against 2.40 empty-handed; jump peak 18 pixels against 23 | Works (measured) |
| RPG: shoulder hold, slow accelerating rocket, upright reload with the rocket pushed into the muzzle, second shot | Works |
| G-17: two-handed hold out in front, shots, reload with magazine out, new one in, slide | Works |
| Grenade: tap gives a punch with the grenade in the fist, pin, wind-up pose held while attack is held, throw on release, follow-through | Works |
| No swap: weapon put down with down + jump held, nothing else picked up until a fresh press | Works |
| Ducking onto a rapier with the RPG: no rapier, RPG kept, rapier back on the floor behind | Works |
| Holding down with the RPG (real key presses): ducks, does not drop it | Works |
| Freeze-frames and screen flash | Run without errors; length and strength not judged by eye |
| Map destruction, explosions, mines, drop timer | As in the first round (works) |
| Grenade going off in the hand; rifle and RPG facing left; heavy landing thump | Written, not tested |
| Drop on death, fumble, drop on sword pickup by the game; knocked out of the hands by a hit; bots | First two written and untested, the rest not written |
