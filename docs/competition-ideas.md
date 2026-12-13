# Yule mod competition: 20 concepts from random word pairs

Drawn 2026-12-13. Deadline: 2027-01-24 06:59 UTC (`<t:1800773940:f>`), about six weeks.

## How the words were drawn

- **Words:** the EFF large diceware list (7,776 words, the list made for random passphrases),
  in its published order, so each word has a five-dice code (abacus = 11111 ... zoom = 66666).
  Taken from PyPI (`xkcdpass` 1.30.0, `xkcdpass/static/eff-long`), SHA-256
  `6d557f0693958fb5e650b68b5bee585eb82cf4da32965505c789e924743bc522`; same words and order as
  `https://www.eff.org/files/2016/07/18/eff_large_wordlist.txt`.
- **Dice:** `tools/ideagen.py`. Seed text `1800773940` (the deadline timestamp in the
  announcement, picked before the run), SHA-256 of it, then a SHA-256 counter stream; each byte
  under 252 is one fair d6. Five dice per word, two words per idea.
- **No cherry-picking:** one run, 20 pairs, all used in the order drawn. Anyone can rerun it and
  get the same list:
  `python3 tools/ideagen.py eff_large_wordlist.txt 1800773940 20` (EFF's file as published, or the
  words-only copy in `xkcdpass`).
  For a fresh, publicly verifiable draw, use a drand beacon round's randomness as the seed text.
  (drand was not reachable from the build machine, hence the published-in-advance seed.)

```
 1. 52353 rocking    + 15565 chummy        11. 51136 refutable + 36262 livestock
 2. 43236 overlook   + 64563 unstirred     12. 54416 single    + 33646 heaviness
 3. 24226 drift      + 66446 wool          13. 15652 clammy    + 63231 tying
 4. 42616 outer      + 26466 feast         14. 25252 enchilada + 42444 omnivore
 5. 14353 bullion    + 62113 tattered      15. 32323 glaucoma  + 62553 trickle
 6. 35611 lasso      + 21256 craftsman     16. 31662 garlic    + 11334 aghast
 7. 44233 pension    + 55235 snare         17. 65254 upstroke  + 36551 manila
 8. 24513 easel      + 11531 amicably      18. 46121 purist    + 43653 pastor
 9. 11451 alphabet   + 33664 helping       19. 43434 palpable  + 52524 sabotage
10. 12361 arson      + 13265 barn          20. 13466 blubber   + 62212 thirstily
```

## What decides which ideas can win

- **Online or not.** A V2 map package with `map.lua` (and `entities.json`) is the only custom
  gameplay that runs in online matches; cosmetic mods also keep running online. A gameplay Lua
  mod like `ak47` is suspended online. "Community Favorite" and "day to day" go to what people
  actually play, and people play online, so the vehicle matters as much as the idea.
- **What a map can do** (Yule source, map API ≥ 36, in the shipped DLL): rooms 8-128 cells wide,
  a room graph with lockable exits, custom objects with sprites, animations, health and
  hit/hurt/solid regions, native attacks damaging them (sword 100, kick 25, punch 12), player
  health, player sprite and colour overrides, deterministic timers and RNG, a camera point,
  moving players between rooms, reading every player's inputs and velocity. No audio, UI, FFI or
  files in `map.lua`; a companion cosmetic mod could add sound and screen effects (to verify how
  much of the map's state it can see).
- **Focus.** The organisers want one polished thing, not a bundle. Each concept below is one
  mechanic or one system, built out deep.

Scores are 1-5 guesses per category: Cre(ative), Fun, Gam(eplay addition), Tech(nical),
Pol(ish risk inverted: 5 = easy to polish), Com(munity favourite), Day (day to day).

## The 20 concepts

### 1. rocking + chummy → Chum Tide
*Rocking: a ship rolling in a swell. Chummy, read as chum: bait that draws sharks.*
A duel on a ship's deck that rolls with the waves: players, swords and bodies slide with the
roll, and the low rail dips into the sea on each swing. Every death on deck puts chum in the
water; enough chum and sharks arrive, so the rails get deadlier the bloodier the match gets.
Cut the rigging to swing across. **Build:** map package (online); the roll is velocity nudges on
everything plus a camera sway; sharks are objects. **Hard part:** selling the roll without
rotating tiles. Cre 4 · Fun 4 · Gam 4 · Tech 3 · Pol 3 · Com 4 · Day 2

### 2. overlook + unstirred → The Overlook
*Overlook: a high vantage point that watches. Unstirred: perfectly still.*
A giant eye on a tower sweeps its gaze across each room; anyone moving inside the beam is struck
down. The duel carries on between sweeps, so the game becomes freezing at the right moment and
baiting the other player into moving while watched: feint, stop dead, let them flinch. Stab the
eye to blind it for a few seconds; pillars cast shade. A pack of five rooms that teach and remix
it: two eyes crossing, an eye that follows the leader, mirrors that bounce the gaze, a dark room
lit only by the beam. **Build:** map package (online): the beam is a sensor region on an
animated object, movement comes from `map.players()` velocity and input, `map.defeat_player`
does the rest. **Hard part:** fairness: a clear warm-up before every sweep. EGGNOGG already has
eyes in its art, so it looks native.
Cre 5 · Fun 5 · Gam 5 · Tech 3 · Pol 4 · Com 5 · Day 3

### 3. drift + wool → Static
*Drift: sliding sideways on a slick floor. Wool: a sock on a carpet, which builds static.*
A polished floor where players slide in socks with real momentum, and wool rugs that grip.
Sliding over wool charges you with static (crackle, rising hum); touch the opponent or a metal
rail while charged and you discharge: a zap that throws them back and stuns them. Rugs can be
kicked into new places. **Build:** map package; slide physics through velocity limits, charge in
`map.state`. **Hard part:** the map API cannot knock a sword out of a hand, so the zap stuns.
Cre 4 · Fun 4 · Gam 4 · Tech 3 · Pol 3 · Com 3 · Day 2

### 4. outer + feast → Banquet
*Outer: the outside crust. Feast: a table you can eat.*
A level built of food: bread walls, cake floors, jelly that bounces, soup that slows. Swords
carve it (every food block has health and takes sword, kick and punch damage), so rooms change
shape mid-fight: tunnel through the cake, slice the floor out from under the opponent. Ducking
on food eats it: you get heavier, stomp through floors, sink in soup, shrug off knockback.
**Build:** map package with block objects (online). **Hard part:** object count; design in
chunky blocks. Cre 5 · Fun 4 · Gam 4 · Tech 4 · Pol 3 · Com 4 · Day 2

### 5. bullion + tattered → Wear and Gold
*Bullion: gold bars. Tattered: worn to rags.*
Swords wear: every clash chips the blade visibly, a ragged blade has less reach, and enough
clashes snap it to a stub. Gold bars lie in the rooms: slow to carry, deadly when thrown in a
heavy arc, and dunked into the forge in the middle room they make a gold blade that never chips
but swings slowly. The clash, EGGNOGG's core, becomes a resource decision. **Build:** Lua mod
(local only: needs sword internals). Cre 3 · Fun 4 · Gam 5 · Tech 4 · Pol 3 · Com 3 · Day 1

### 6. lasso + craftsman → Lariat
*Lasso: a rope you throw. Craftsman: someone who builds.*
A lasso as new equipment: catch a hook and swing, yank the opponent's sword away, drag a body,
or lasso the opponent and reel them in. Tie it between two hooks and it becomes a tightrope
anyone can cross, or that you cut while they are on it. Rope physics (verlet). **Build:** Lua mod
for full control, or a map item for online play. Cre 4 · Fun 5 · Gam 5 · Tech 5 · Pol 3 · Com 4 · Day 1

### 7. pension + snare → Compound Interest
*Pension: savings that grow with time. Snare: a trap.*
Set a snare on the floor and it matures while it waits: a trip wire, after 10 s a bear trap,
after 25 s a spike pit, after 45 s a mine. Spend time seeding the route you will be chased along,
or press the attack now. Both can see every trap, so reading the floor's "portfolio" is part of
the game, and breaking the opponent's mature trap pays you. **Build:** map package (online):
trap objects, timers, the native mine trigger. Cre 4 · Fun 4 · Gam 5 · Tech 3 · Pol 4 · Com 4 · Day 2

### 8. easel + amicably → Masterpiece
*Easel: a canvas. Amicably: a friendly keepsake after a fight.*
Everything paints the level in your colour: footsteps, sword arcs, slides, splatter. Your paint
grips, the opponent's is slick, so the floor becomes a map of who controls the room. At the end
the rooms are framed and saved as a picture with the date and both names: a gallery that grows
and gets posted. **Build:** the painting and gallery as a cosmetic mod (online); the grip rule
needs gameplay code (local, or one map's `map.lua`). Cre 5 · Fun 4 · Gam 3 · Tech 4 · Pol 4 · Com 5 · Day 4

### 9. alphabet + helping → The EGGNOGG Alphabet
*Alphabet: learning from A to Z. Helping: a teacher.*
A dojo of 26 lessons, one technique each (air throw, backstab, catch, dive kick, ledge drop,
parry...): a ghost demonstrates it with the inputs on screen, then a challenge checks you did it,
bronze/silver/gold, and a certificate at the end. Makes the game's hidden depth learnable.
**Build:** Lua mod with input recording and playback. Cre 3 · Fun 3 · Gam 3 · Tech 4 · Pol 5 · Com 4 · Day 5

### 10. arson + barn → Hayfire
*Arson: setting a fire. Barn: hay and wood.*
A barn where fire spreads cell by cell: hay fast, planks slower, stone never. Kick a lantern to
start it. Burnt platforms collapse, smoke rises and hides, burning ropes drop the loft, water
troughs put it out. Every match burns differently. **Build:** map package; flammable blocks as
objects, propagation as a small deterministic automaton (online). Cre 4 · Fun 5 · Gam 4 · Tech 5 · Pol 3 · Com 5 · Day 2

### 11. refutable + livestock → Herd
*Livestock: a flock. Refutable: every claim can be overturned.*
No running to the end: a flock of sheep with flocking AI wanders the rooms and flees from
players; drive them into your pen, but anything penned can be stolen back until the round ends.
Kills scatter the flock in panic. **Build:** map package (online). **Hard part:** flocking inside
the per-callback instruction budget. Cre 4 · Fun 4 · Gam 5 · Tech 5 · Pol 3 · Com 4 · Day 2

### 12. single + heaviness → The One Blade
*Single: there is one. Heaviness: weight.*
One sword in the whole match, and it is heavy: the holder walks slower, jumps lower, and it gets
heavier the longer they hold it, until they have to throw it. The unarmed player is fast and can
punch, kick and dive for it. Pure, readable, asymmetric. **Build:** map package (online), small.
Cre 3 · Fun 5 · Gam 4 · Tech 2 · Pol 5 · Com 4 · Day 3

### 13. clammy + tying → Tethered
*Tying: two people tied together. Clammy: sticky slime.*
Both players are tied together by an elastic rope. Nobody can run away: swing each other, yank
the other off a ledge, wrap the rope round a pillar to pin them, pull them onto your sword. To
advance you drag the opponent along. Slime patches glue the rope down as new anchors.
**Build:** map package (rope solver steering both players' velocities, online) or Lua mod.
**Hard part:** the rope fighting the game's own movement. Cre 5 · Fun 5 · Gam 5 · Tech 5 · Pol 3 · Com 5 · Day 2

### 14. enchilada + omnivore → The Whole Enchilada
*Omnivore: eats anything. "The whole enchilada": all of it.*
A ravenous beast chases the duel through the level, eating everything behind it: terrain,
swords, bodies, a slow player. Throw a sword in its mouth and it spits it back; feed it a body and
it slows to chew. **Build:** map package (object, camera point). Cre 4 · Fun 4 · Gam 4 · Tech 4 · Pol 3 · Com 4 · Day 2

### 15. glaucoma + trickle → Weeping Eyes
*Glaucoma: pressure behind the eye. Trickle: water seeping.*
Giant eyes in the walls swell with pressure; stab one and it bursts, weeping water that floods
the room from the floor up. Water slows, swords float, deep water is deadly. Flood the room the
opponent has to cross. **Build:** map package; rising water as a custom body (tiles cannot become
water). Cre 4 · Fun 3 · Gam 4 · Tech 4 · Pol 3 · Com 3 · Day 2

### 16. garlic + aghast → Nightfall
*Garlic: against vampires. Aghast: horror.*
Each death brings you back as a vampire for your next life: turn into a bat for a short flight,
bite to kill, but garlic growing in the rooms burns you and shafts of sunlight sweep in as the
match goes from dusk to dawn. The killer becomes the hunted. **Build:** map package (player
sprite override, light beams as sensors). Cre 4 · Fun 4 · Gam 4 · Tech 3 · Pol 3 · Com 4 · Day 2

### 17. upstroke + manila → Ink
*Upstroke: a brush stroke. Manila: paper.*
A full restyle: EGGNOGG in ink on manila paper. Every sword swing leaves a brush stroke that
fades, blood is ink that soaks into the grain, deaths leave a red seal stamp. Purely cosmetic,
so it runs in online matches every day. **Build:** cosmetic mod (texture replacement plus
overlays). **Hard part:** the amount of art. Cre 4 · Fun 2 · Gam 1 · Tech 3 · Pol 5 · Com 4 · Day 5

### 18. purist + pastor → The Sermon
*Pastor: a preacher. Purist: it never touches the rules.*
A fire-and-brimstone preacher narrates the match in bursts of text ("BEHOLD, A THROW ACROSS THE
ROOM"), keeps every stat (parries, throws, longest run, revenge kills) and closes with a sermon
card summing up the match and your week. Cosmetic, works online. Cre 3 · Fun 3 · Gam 1 · Tech 3 · Pol 4 · Com 4 · Day 5

### 19. palpable + sabotage → Saboteur
*Sabotage: wrecking the machinery. Palpable: you see and feel every part move.*
Arenas full of machinery to sabotage mid-fight: kick a lever to drop the chandelier on the
opponent, cut a counterweight rope to launch a platform, open trapdoors, jam a gear to stop a
crusher. Every room is a small machine with visible cause and effect; environmental kills get a
slow-motion replay. **Build:** map package (objects, signals, animations; online).
Cre 4 · Fun 5 · Gam 5 · Tech 4 · Pol 4 · Com 5 · Day 3

### 20. blubber + thirstily → Leviathan
*Blubber: a whale. Thirstily: drinking in gulps.*
The duel happens inside a whale that breathes: every 20 seconds it gulps a wave through its
mouth, flooding the stomach rooms and washing everything toward the throat, then spouts,
launching anyone at the blowhole into the upper rooms. Blubber walls bounce, ribs are
platforms, the whole level moves to its rhythm. **Build:** map package (timers, sensors,
velocity; the water as a custom body). Cre 5 · Fun 4 · Gam 4 · Tech 4 · Pol 4 · Com 5 · Day 2

## Shortlist

| Rank | Concept | Why |
| --- | --- | --- |
| 1 | 2. The Overlook | One rule anyone gets in five seconds, deep mind games, looks native, online, small enough to polish. |
| 2 | 13. Tethered | The most fun and the most "how did they program that", but the rope fighting native movement is a real risk. |
| 3 | 19. Saboteur | Exactly "level gimmicks better than vanilla"; online; the most level-design work. |
| 4 | 10. Hayfire | Every match different; strong technical story; online. |
| 5 | 20. Leviathan | The strongest single image; a living level. |

## Which categories to give up

"Best day to day (QOL)" pulls the other way from every gameplay idea: a QOL tool (9, 17, 18) can
win it but cannot win Gameplay Addition or Most Fun. Give it up deliberately and aim at the other
six. Choosing a map package (online) keeps Community Favorite in reach, because people can play
it in their usual matches.
