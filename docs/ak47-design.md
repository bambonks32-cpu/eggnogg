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
| Arrival | One shared drop timer (`drop_min_seconds` to `drop_max_seconds`). Each time it runs out a random weapon that is not in play falls in, in the current room or a neighbour (anywhere, with `drop_anywhere`), unless `max_weapons` (default 3) are out already. A warning first, then it falls in. It always comes down on a real floor inside the map with room for it, the one nearest the players (never on top of the map's roof), falling from the top of the view or from under the ceiling. The tank and the bike drop into the room being played. |
| Indicator | Built like the game's GO arrow, labelled "AK". On the screen edge nearest the gun, at the gun's own height. Hovers over the gun when it is on screen. |
| Pickup | Exactly like a rapier: down + jump on it (duck, or slide when running), empty-handed and not already holding a gun. Running over it, even with down held, does nothing. Sound: a rack. No sparkles. One weapon at a time: after putting a weapon down, nothing can be picked up until down or jump is let go (no swapping in one move), and ducking onto a rapier while holding a mod weapon does not arm you (the mod puts the rapier back on the floor just behind you). |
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
| Portal gun | Drops in like a weapon. A placeholder white gadget with a glowing core (`assets/ak47.png` cells 27 and 28, drawn in `art/ak47/make_sheet.py`; meant to be repainted). Each attack press shoots a fast glowing bolt, alternating portal 1 and portal 2; up aims straight up, down straight down. No ammo and no reload, a short wait between shots. A bolt that lands on any solid surface (floor, wall or ceiling) with two tiles of room opens its colour's portal there, replacing the old one; otherwise it fizzles. Portals stay until replaced, whoever holds the gun, and both are always in the same room (opening one in another room closes the other). With both open, players, bullets, rockets, tank shells, loose rapiers, dropped and thrown weapons and grenades that go into one come out of the other with their speed turned to point out of it (fall into a floor portal, fly out of a wall one; a floor portal under a ceiling portal is an endless fall). Standing on a floor portal, or pushing into a wall one, takes you through. Anything too slow to clear the exit is sped up to a small minimum, keeping its angle. A bullet that comes out can hit its own shooter. The gun never hurts anyone itself. Look, as plain as the game's own effects: a flat line of its colour sunk into the surface and a glow above it in three flat steps whose top wavers by whole pixels; one low step until its partner opens. Colours are settings (`portal_color_a`, `portal_color_b`, as "#rrggbb"). |
| Tank | Drops in like a weapon. About 72 by 34 pixels, drawn at the same pixel size as the players and floor (one art pixel per game pixel): olive hull, turret, long barrel, shaded road wheels, tracks whose links move with the ground covered. **Getting in:** jump into the open hatch on the turret (empty-handed). Left / right drive (slow to speed up, heavy to stop), up / down raise and lower the barrel, attack fires the cannon (3 second reload: the shell is rammed, then the breech slams), down + jump climbs out of the hatch. **No jump:** it tilts and crawls over steps one tile high (it rears up against the edge, crawls over, settles; tips nose down off ledges) and stops at anything taller; it rests on the ground under its whole track length, so it is never drawn into the floor. **Suspension:** the hull rides on springs over the tracks, lagging their lean when climbing (the tracks push up into the hull), and bounces on landings. **Solid:** players are pushed back out of the side they walked into (its ends, or the turret's sides when on the deck); they can land on it, stand, run and jump on top like on a floor (the game's own idle and run frames, its running speed and jump height), and ride along while it drives, turns and leans; the low end of a leaning deck can be stepped onto. It kills anyone it drives into or lands on. **Armour:** an RPG rocket takes half its health, an anti-materiel round a fifth (two rockets or five rounds destroy it); every other bullet, pellet and thrown rapier ricochets off with a ping and sparks. Smokes when badly hurt, burns and sparks near the end. Destroyed: a big explosion, the crew dies, the turret is blown off and the wreck burns for a while. The driver is hidden inside and cannot be shot; the game still keeps a player who is not the leader out of the next room, and the tank stops there too. Sounds after World of Tanks: diesel idle and driving loops, engine start, cannon blast with echo, loading, ricochet, armour hits, destruction. |
| Sportbike | Drops in like a weapon. An original red bike modelled on the Akira bike's silhouette (big disc wheels with glowing cyan rims, a tall angular cowl with a clear canopy, low seat, tail fin, light pod with the tail light), at the game's pixel size. The rider sits on the seat: the game's own head pixel for pixel, the torso and shorts leaning forward over the seat, the thigh along it, the shin down to the foot peg, and the arm out to the grip, all in the game's own part sizes and colours. **Getting on:** jump into its seat from above, like dropping into the tank's hatch (empty-handed or holding the G-17); down + jump gets off. Very fast (top speed 4.2 against 2.4 running). Jump to leap; jump again in the air for a double jump with a full backflip; landing a flip badly, or hitting a wall at speed, throws the rider off. Runs people down at speed. The rider is exposed: bullets, blasts and swords reach them. **G-17 while riding:** one hand stays on the grip, the other holds the pistol out over the cowl; up / down aim, attack fires, the reload key reloads. **Suspension:** a front fork and a rear shock: it dives when braking, squats when accelerating, droops in the air and bounces on landing. The tail light leaves a long red streak that follows every path the bike took, flips included. Sounds, kept soft: a low electric hum at rest that rises through three steps to a turbine at top speed (no separate rev: the motor's speed steps are the rev), jump, a whoosh for the flip, landing, a short tyre scrub, crash. The motor is a stream of overlapping grains (one every 12 ticks, each 24 ticks long under a sine window, three takes of each step), so it holds a steady level and fades from one speed to the next instead of restarting a loop. |

Tunables are in `mods/ak47/config.cfg` and appear in Options → Mods → AK-47.

## How it works

`main.lua` owns the match: it reads the settings, builds one instance per enabled weapon or
vehicle, runs the drop timer and calls every module once per tick and once per frame. The
modules are plain Lua files loaded with `mod.dofile`; each returns a constructor that is
given the modules it uses, so the dependencies are visible at the top of `main.lua`.

| Piece | File | Notes |
| --- | --- | --- |
| Native access | `lib/native.lua` | LuaJIT FFI: reads player and "thing" structs, calls the game's own death routine, mine trigger and camera shake, reads and clears map tiles (the map is one array of four-byte cells that the game draws and collides from every frame), the score and the camera. Addresses are the ones Yule's source uses. |
| Shared world | `lib/world.lua` | What weapons and vehicles share: players riding inside a vehicle, solid things that are not map tiles, freeze-frame requests (every module asks here; `main.lua` blocks the game's update for the longest one), the put-down lock, the stun from a thrown weapon, explosions and the craters they leave, where a drop can land and a vehicle's drop warning, plus small helpers (`rnd`, `sign`, `ease`, `rotate`, `player_colour`). |
| Guns | `lib/weapon.lua` | One table of numbers per weapon kind, then one tick at a time: drop, pickup, aim, fire, dry fire, reload, throw, bullets, rockets, fuse, stun. Removes the attack bit from the holder's input so there is no punch. |
| Portals | `lib/portal.lua` | The portal pair, placing it, and carrying players, swords, bullets and shells through. |
| Vehicles | `lib/tank.lua`, `lib/bike.lua` | Same interface as a gun (`tick`, `post_tick`, `holds`, `replaces_body`, `drop`), so `main.lua` treats them alike. |
| Basketball | `lib/basketball.lua` | The AK Court's rules and ball physics. |
| Effects | `lib/fx.lua` | Pixel particles with gravity and bounce, plus the game's ring, sparkle and smoke sprites. A particle that has come to rest stops testing for collisions. |
| Drawing | `lib/draw.lua`, `lib/draw_court.lua` | World-space overlay at the game's pixel scale: guns, bodies and arms, vehicles, portals, tracers, indicators, the court. Sprites are drawn by global sprite id (sheet bases looked up once a frame) with one reused options table. Lines, streaks, portal glow and letters go out as runs of rectangles rather than one call per pixel, particles off screen are skipped, and an error while drawing still closes the overlay. |
| Sound | `lib/sound.lua`, `assets/sfx/` | See "Sound" below. |
| Test harness | `lib/dev.lua` | Scripted test matches. Inert unless the mod folder holds a `dev_scenario.lua`, which is never shipped (`tools/cloud/test_mod.sh` installs one). |
| Art | `assets/*.png` | Generated by the scripts in `art/ak47/` (gun sheet from ASCII grids, arm-less body frames, tank, bike, ball). |

Two facts measured in the game that the code depends on: a player's position is at the feet
(the sprite reaches about 15 pixels up), and the game draws the world 5.5 pixels lower than
the raw camera position suggests.

## Sound

Yule plays a mod's sound files at the files' own level (the volume options are ignored; see
`docs/yule-api.md` 6.9) and hard-clips the mix, and it gives a mod 8 channels. So:

- `art/ak47/make_sounds.py` writes each sound five times, at loudness steps 1, 0.6, 0.36,
  0.22 and 0.13, all under a shared headroom (0.32 of full scale), into `assets/sfx/`, and
  writes their lengths to `lib/sound_lengths.lua`.
- `lib/sound.lua` plays the step nearest the volume the code asks for (times the
  `sound_volume` setting).
- Yule hands out a mod's 8 channels in rotation and, when all are busy, cuts off the one the
  rotation points at. `lib/sound.lua` runs the same rotation with each sound's length, so it
  knows which sound a new one would cut off (with 3 ticks of slack for the mixer's buffer).
  Every sound has a priority (small details and the engines' looping grains 1, most sounds
  2, explosions, cannon, sniper, crashes and the court's whistle and buzzer 3); a sound that
  would cut off a more important one is skipped instead. The rotation is reset at the start
  of every match.
- A sound plays at most once per tick, so several bullets hitting at once do not stack.
  Some repeat on purpose less often: a portal's enter sound at most every 8 ticks, crumbling
  rubble once per crater, a rapier's ping off the tank once per throw.
- No built-in game sounds are layered on top any more (they always play at full level).

Measured by recording the game's output in the cloud test install (same scripted fight,
5.5 seconds of AK fire): the previous build clipped 9,516 samples; this one 602, at about the
loudness of the game's own sounds; the game alone 12. A bike ride that clipped up to 1,200
samples a second now does not clip. Whatever is left happens when our sounds land on top of
the game's own loud ones.

## Basketball (AK Court)

`maps/ak_court/` is a walled basketball court (three rooms, play in the middle one, karate
rules, `score_target` 11). The mod recognises it (three rooms, a score target, walls at both
ends of the middle room) and turns the match into one-on-one basketball: no weapons, no
vehicles, no punches or kicks. The game's own score mode draws the score in the players'
colours (shaking it on every point) and ends the match at 11. Code: `lib/basketball.lua`
(rules, ball physics), `lib/draw_court.lua` (drawing), sprite `assets/ball.png`
(`art/ak47/make_ball.py`), sounds `bb_*` in `art/ak47/make_sounds.py`.

| Part | How it plays |
| --- | --- |
| Tip-off | "TIP OFF!" and the ball is thrown up between the players; one line of controls shows at the top for five seconds. |
| Hoops | One at each end: pole with padding in the colour of the player who shoots there, backboard seen edge on with a target square in that colour, a rim that wobbles when hit and bends on dunks, a net of five strings on springs that the ball pushes and that whips on a swish. Each player shoots at the hoop at the far end from where they start; an arrow in their colour floats over it while they have the ball. |
| Ball | 7 pixels, spins with its speed, squashes on bounces, casts a shadow that shrinks with height, leaves a trail when fast. Bounces off the floor, walls, the rim (two points) and the backboard (bank shots); the net slows it. |
| Grabbing | Touch a loose ball. |
| Dribbling | Tap the dribble key once per bounce: L for player 1 (its own binding, "Player 1 dribble"), the reload key for player 2 (slash by default). The ball goes down and back up, faster when running, with a thump; tap again within two thirds of a second of it coming back up to keep the dribble alive. Without dribbling a player may take two steps (two pips over the head, red on the second); a third is TRAVEL. Jumping and landing with the ball is TRAVEL. Letting the dribble die and starting again is DOUBLE DRIBBLE. A violation: whistle, banner with the reason, the ball goes to the other player. |
| Shooting | Hold attack: the ball goes up over the head and a meter beside the player fills and falls back; let go in the green band for a perfect arc (PERFECT, it swishes). Early or late shots fall short or long and can rim out or bank in. From beyond the line on the floor a basket is worth 3, else 2. |
| Dunk | Jump at your hoop with the ball and press attack near the rim: the player reaches up, slams it through, hangs on the bent rim for half a second; freeze frame, flash, shake, rim and backboard rattle, big confetti. |
| Defence | Without the ball attack swipes (an arm shoots out): it knocks away a low dribble, or a ball held with your back to the defender (STEAL); facing the defender protects it (PROTECTED). Jumping into a shot on its way up swats it (BLOCKED, freeze frame). A loose ball can be tipped. |
| Fouls | A swipe that hits a player winding up or just after releasing a shot is a FOUL: 2 free throws (3 on a three-point attempt), or if the shot went in anyway, AND ONE (1). |
| Free throws | Whistle, the shooter is put on the free-throw line and the defender behind; both are held still; one dot per free throw over the shooter, lit as they are taken; one point each; after the last one play goes on from the rebound. |
| Scoring | Banner (BUCKET, SWISH, THREE, DUNK; none for free throws) in the scorer's colour, +2 / +3 rising from the rim, confetti, crowd cheer; the other player gets the ball back with a puff. Three in a row: ON FIRE, the ball smokes and burns until the other player scores. GAME at 11 with a buzzer. |
| Camera | The game's own camera, moved after each update to frame the ball and the hoop in play (it never zooms: the game does not draw players outside its own view). |
| Small things | Sneakers squeak when a player skids to turn; painted keys and line ticks on the floor; the rim glows on a make. |

Install: copy `maps/ak_court/` into the game's `maps/` folder and pick **AK Court**.

## Test map: AK Proving Ground

`maps/ak_proving_ground/` is a map for trying every weapon and vehicle (karate rules, so the
mod's drops are the only weapons besides one rapier). Five source rooms, mirrored by the game
into nine, each a full 33-tile screen with a flat floor and a ceiling:

| Room | What it is for |
| --- | --- |
| centre | The range: a long flat floor with a crate of cover at each side: two tiles high on the left (a wall for wall portals), one tile on the right (the tank leans on it). |
| steps | One tile up, two tiles up onto a plateau wide enough for the tank, back down; a rapier spawns on the plateau. |
| wall | A two-tile wall the tank cannot climb, a high ledge beside it with three tiles of headroom under it (the tank fits), reached from the wall's top or from the tank's roof. |
| dip | A one-tile hollow with two mines in its floor, and a two-tile lump of terrain to blow apart. |
| runway | A one-tile kicker for the bike, then flat to the end. |

Install: copy the folder into the game's `maps/` folder, so its manifest is at
`<game>/maps/ak_proving_ground/data.json`, and pick **AK Proving Ground** from the map list.
The cloud test runs it with `MAP=maps/ak_proving_ground tools/cloud/test_mod.sh ...`.

## Notes for other modders

- **Layout.** Every module is a constructor that takes what it uses, so `main.lua`'s first
  40 lines show the whole dependency graph. Weapons and vehicles share one small interface
  (`tick`, `holds`, `replaces_body`, `drop`, optional `post_tick`, `solid_at`, `blast`,
  `bullet_hit`), so the main loop does not care which is which.
- **Per tick vs per frame.** Rules run in `mod.on_tick` (before the game's own update);
  `mod.on_tick_post` puts back what the game's update undid (players standing on the
  tank); drawing runs in `mod.on_frame`. Leaving a match is noticed in both, because menus
  do not always tick.
- **Freeze-frames.** `mod.game.block_next_tick(true)` called inside `on_tick` holds that same
  tick's update, and only that one; call it again each tick for a longer freeze.
- **Cheap drawing.** Draw by sprite id (`mod.ui.sheet_base(name) + cell`, looked up again
  every frame because atlas rebuilds move it) and reuse one options table; by name, Yule
  searches for the sheet on every call. Merge pixels into rectangles where you can.
- **Online.** This mod changes gameplay, so Yule suspends it online. What would have to
  change for lockstep play: every `math.random` in rules code would need a seeded,
  synchronised generator (effects can stay random); the FFI writes (kills, positions,
  velocities, tiles) would have to come from inputs both sides see; and sound, particles
  and drawing must never feed back into the rules (here they do not).

## Status (2026-12-13, cleanup for sharing)

Went through every file for structure, dead code, speed and bugs.

- Shared code moved into `lib/world.lua` (stun, drop spot, vehicle drop warning, helpers);
  copies of `rnd`, `sign`, `ease`, the player colour lookup, the room picker and the drop
  warnings removed from the other files. All freeze-frames go through one request.
- Dead code removed: unused exports and fields in the tank and bike, `fx.glint`, the
  pickup and tank-jump sounds (their wav files too), the court's unused parameters.
- Bugs fixed: the tank kept players' standing state, its walk speeds and shells across
  drops; climbing out dropped the player straight back into the hatch; a player holding a
  rapier could get in; a rapier inside the hull pinged every tick; the barrel's muzzle was
  computed differently for firing, smoke and drawing; turning on the spot confused which
  side a player came from; an empty tank ran people over; a tank or bike that fell out of
  the map exploded or kept its rider. On the court: free throws after a missed, rebounded
  or and-one shot, a ball scored while dead, timers firing after free throws were called,
  the hint and pick-up guards. Portals: diagonal hits, the exit check, swords moved without
  their previous position, portals left on a surface that was blown away.
- Speed: no tables built per tick or per frame in the hot paths (tank ground samples, bike
  trail, ball trail, laser, poses, particle options), sprites by id, run-merged lines.
- Checked in the cloud test install: weapons, crater, tank, bike, court and portal
  scenarios, no errors in the log.

## Status (2026-12-03, basketball: speed, less text, tap to dribble)

The first version drew every letter and most of the court one pixel at a time (thousands of
draw calls a frame; the user saw about 3 frames a second). Now shapes are whole rectangles
and words use the game's own font (two calls each); the controls card is one line; the
PERFECT / REBOUND / PROTECTED / TURNOVER words and banner subtitles are gone (sounds, sparks
and pips say it); free throws show dots. In the cloud test install, same scenario: about 50
frames per 120 ticks while the old card was up, 105-118 now. Tap-to-dribble checked in the
game (four taps, four bounces, then a shot).

## Status (2026-12-03, basketball)

Checked in the real game with staged scenes (logs and screenshots; sounds unheard):

| Feature | Result |
| --- | --- |
| Court recognised, tip-off, ball physics and coming to rest | Works |
| Grab, dribble, wind up, perfect release, swish from beyond the line: 3 points on the game's own score | Works |
| Camera framing the ball and the hoop | Works |
| Travel (three steps without dribbling) | Works |
| Dunk | Works |
| Steal of a low dribble | Works |
| Foul in the windup: 3 free throws at the line, made ones count 1 | Works |
| Block | Works (the blocked ball now flies off the hand instead of being caught at once) |
| Double dribble, AND ONE, ON FIRE, squeaks, the end of the game at 11 | Written, not seen in a test yet |

## Status (2026-12-02, portal gun and sound)

| Feature | Result |
| --- | --- |
| Portal gun: drop, pick up, shots alternate colours, floor and ceiling portals open, a shot at a one-tile crate fizzles | Works |
| A floor portal under a ceiling portal: the player falls through endlessly at full falling speed and can steer out | Works |
| An AK round fired into a ceiling portal comes out of a floor portal on the other side, same speed | Works |
| A tank shell into a floor portal comes out of the ceiling portal | Works |
| Same relative angle (logged for each pass: the angle to the entry portal's normal going in, to the exit's normal coming out) | AK round 45.0 in, 45.0 out, speed 7.00 both; thrown grenade 21.8 / 21.8, speed 3.78 both; player walking 3.7 / 3.7 |
| Wall portal (on the two-tile crate): a thrown grenade and a walking player go in and come out of a floor portal | Works |
| Loose rapiers through portals | Not tested in the game yet |
| Sound clipping (see "Sound") | Measured: 9,516 clipped samples down to 602 in the same fight |

## Status (2026-11-30, playtest fixes)

Checked in the real game with scripted matches, logs and screenshots (sounds unheard):

| Feature | Result |
| --- | --- |
| Test map loads (nine rooms, 4752 pixels wide) | Works; only the centre room seen (a player cannot go on until they win a room) |
| Tank lands on the floor near the players, under the ceiling, also half on a crate (leaning) | Works |
| Standing on a level tank: land on the deck, walk into the turret (stopped flush), jump on the deck, jump onto the turret roof, run off the front | Works; idle and run frames shown up there |
| Standing on a leaning tank (13 degrees): walk up the deck, jump, jump off | Works |
| Riding on top while it turns round, drives off the crate and climbs back up; walking off its end | Works |
| Tank crushes a player it lands on or drives into | Works (seen again) |
| Bike rider seated with a hand on the grip; with the G-17 the other arm holds the pistol | Works (screenshots) |
| Bike motor sound | Rebuilt; not heard. In a simulation with up to 23 ms of start-time jitter the stream stays within about 2-6 % of a steady level at the grain rate (the old loop faded fully in and out every replay) |

## Status (2026-11-30, vehicles)

Tank and bike checked in the real game with scripted matches and screenshots (sounds unheard;
no real keyboard this round):

| Feature | Result |
| --- | --- |
| Tank: drop, crush on landing, enter through the hatch, drive, fire, raise the barrel, reload, turn, climb out | Works |
| Tank: up a one-tile step (leans to about -22 degrees, settles level 16 pixels higher), down into the next room, back up, down again | Works; no part drawn in the floor in the frames checked |
| Tank: run over a player | Works |
| Tank: blocked by the room edge while its driver may not go on | Written after a test showed the problem; not re-tested |
| Tank: suspension (hull lag and bounce) | Visible in frames; strength not judged |
| Tank: ricochets, standing on top, two rockets, five rifle rounds, a two-tile wall | Tests ran but were set up wrongly (the shooter faced away, the drive ended early); not verified |
| Bike: get on, accelerate, run a player down, jump onto a step, double jump with a full backflip, land | Works |
| Bike: crash into a step at speed throws the rider | Works |
| Bike: G-17 while riding (fire, aim up, reload), get off with the pistol back in hand | Works |
| Bike: getting on by dropping into the seat (with the G-17 in hand) | Works |
| Bike: tail-light streak, suspension | Visible in frames |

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
