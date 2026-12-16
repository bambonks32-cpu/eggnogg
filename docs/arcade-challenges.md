# The Arcade: challenges and speedruns

The design of the content, written from the technique catalogue (`docs/eggnogg-tech.md`).
Every number below is a measured one from that catalogue unless a line says "to measure".
Nothing here is final until the rooms are built and their developer runs are found: the
solver (`tools/arcade/solve.py`) is the judge of whether a room's intended technique really
is its fastest line.

Built today: eggs (popped by the body, the held sword and thrown swords), the cup, the
clock, the five medals, ghosts, runs stored as their buttons, the solver, the hall with its
doors, the twelve rooms of FOOTWORK and WALLS and the first three of THE RANGE and DANGER
(swords lying in a room, mines whose blast pops eggs), each with a developer run found by
the solver (section 4 gives their times). Everything else in this document is design.

## 1. The rules, all of them

A room is one small place with one idea. You stand still, the clock is at zero, and it
starts with your first button.

- **Eggs.** Pop every egg. An egg pops when your body touches it, when the sword in your
  hand touches it, or when a sword you threw flies through it (a sword pops every egg on
  its way). A mine's blast pops the eggs its flame touches: the ball of fire around the
  mine and the column that stands on it (58 px high, so an egg two tiles over a mine goes
  and one three tiles over it stays).
- **The cup.** Each egg sends its drops to the cup. When the last egg is popped the cup is
  full: touch it and the clock stops.
- **The dummy.** Some rooms have an opponent: the second player, driven by the room's
  script. In those rooms the cup fills with kills instead of eggs (or with both).
- **Death** puts you back at the start at once. So does the menu button. A retry takes
  less than half a second and never shows a countdown.
- **Medals** are five swords: bronze, silver, gold, platinum, developer. They are set from
  the best run of the room that a search can find: the developer medal is that time plus
  4%, platinum is 1.1 times the developer medal's time, gold 1.3, silver 1.75, bronze 2.6.
  Bronze asks only that you know the way. Gold asks for the room's technique. Developer
  asks for the best line.
- **Ghosts.** Your best run races you as a ghost; or the developer's run does, or nobody.
  The choice is made after a run, with left and right, and holds for every room. The
  ghost just chosen runs the room once more while you watch, so the developer's line can
  be studied as soon as a room was finished once.
- **Same room, same run.** Nothing is random: the same buttons give the same run, in every
  session. A run is stored as its buttons (a few dozen characters), so a run can be
  shared as a short code and checked by anyone.

Two things are deliberately missing. There are no score attacks ("as many as you can in
60 seconds"): every challenge is a race, so every challenge has one number, one ghost and
one kind of medal. And there is no pause inside a run.

## 2. How a room teaches

Show, try, test, in the room itself and without a menu.

1. **The card.** On entering, the room's card comes in over the cover: a bar above with the
   room's name (its letters drop in one by one) and the goal as pictures (the eggs, then
   the cup), a panel below with the five medal swords and their times (the ones already won
   are lit, with your best time under them). Between the two the room is seen, the view
   moved so that your character stands in the open band, at the start.
2. **The teacher.** After a moment the card draws back to two thin strips, as in a film, so
   that nothing of the room is hidden, and your own character plays the room: live, with
   every egg, sound and particle of a real run. Over its head are the buttons it holds: a
   cross for the directions and the game's own pictures for jump and attack. A pressed
   button jumps a pixel outward and glows on for a moment after it is let go (a jump is
   often held for two ticks only). Where the teacher pressed jump or attack, the buttons of
   that moment stay hanging in the air: at the end of its run the way through the room can
   be read off the marks. The upper strip holds the room's tip, a few words with the
   buttons as pictures ("RUN OFF THE EDGE, THEN JUMP"); the lower one says how to begin.
   Card and teacher take turns until you press.
3. **Your run.** Any button and the room is yours, from its first tick. Your best run runs
   along as a ghost.
4. **The medal.** The sword falls and sticks in the floor. Under it: your time, and how far
   the next medal is ("GOLD IN 0.42").

The teacher's run is the first route in the room's file that finishes the room (so the
intended technique is written first there), the same route the solver starts from. So
every room has two demonstrations for free: the readable one (the teacher) and the perfect
one (the developer's run, found by the solver from that route).

## 3. The hall

A place you walk through, as in Duck Game: a house of floors, each a wall of doors, **one
door for every room**, in bays of three under a hanging sign with the set's name. The first
room of a set is the skill alone ("101"), the second puts it under pressure, the third
mixes it with what came before. Over each door a plate holds the medal won behind it (a
grey sword until then).

- UP at a door goes in. Standing at a door shows the room's name and your best time.
- A floor is one screen high and holds one or two wings: FOOTWORK and WALLS on the ground
  floor, THE RANGE and DANGER above them, then THE SALLE and FISTS, then THE CAMP, THE LONG
  RUN and SPARRING. A **stairwell** stands at the left end of every floor, an open arch
  with a flight of steps in it: UP there leads a floor up, DOWN a floor down. Its plate
  shows the arrows that lead somewhere; standing at it shows what the floors above and
  below hold. You are on the other floor at once and the view sweeps after you.
- Leaving a room brings you back out of its door. A new medal is thrown up onto its plate
  in front of you; a better one knocks the old one off.
- All three rooms of an open set are open: nobody is stuck behind one room. (The first
  plan opened them in order; with the doors side by side that only got in the way.)
- The first two sets are open. Each further set is chained and padlocked until a number
  of medals of any colour is won: 3, 6, and so on (about two rooms in three of what came
  before). A door of a shut set says how many are missing. The chains break in front of
  you the first time you walk up with enough. Wings further in also ask for golds.
- Most sets have a **dare**: a fourth room, a harder twist on one of the three, offered
  when all three have silver. (Duck Game's Chancy challenges.)
- Every set has a **hat-trick**: its three rooms in a row on one clock, no retry in
  between. One medal for the three together.
- The **cellar** (down the stairwell from the ground floor) holds the rooms that need a
  window of one or two ticks. It opens with ten golds.

Built: two floors and the stairwell; the doors, plates, signs and chains of sets 1 to 5,
8 and 9 (a door for every room that exists; sets 5, 8 and 9 ask for 8 medals for now); dares,
hat-tricks and the cellar are design. The doors, plates and signs are tiles of the hall's own map with a
sheet of their own (`tools/arcade/build_art.py`), so the game draws them behind the
player; the mod draws only what changes (medals, chains, writing).

| Wing | Sets | What it trains |
| --- | --- | --- |
| FOOTWORK | First steps, Edges | running, jumping, buffers, turning |
| WALLS | Wall jump, High places | wall jumps, climbs, hangs, kicks off walls |
| THE RANGE | Throw 101, Trick shots, Out of hand | throwing, re-arming, aiming, catching |
| DANGER | Spikes, Mines | what kills and what does not, mine jumps |
| THE SALLE | Guard, The bind, Timing | sword against sword, against a scripted dummy |
| FISTS | Karate, In the air | unarmed fighting, disarms, head bounces |
| THE CAMP | Spawns | where a dead opponent comes back, and when |
| THE LONG RUN | one door per built-in map | whole matches against the clock |
| SPARRING | one door | practice matches against bots of five strengths |

Fifteen sets of three, their dares, the cellar, the long runs: about sixty rooms.

## 4. The rooms

Names are working titles. "Tight part" is the window that separates gold from the medals
above it. Sketches use the room files' letters: `@` rock, `o` egg, `g` cup, `>` start,
`X` spikes, `m` mine, `w` water, `*` a sword lying there, `d` the dummy.

A room whose idea has to be seen at a glance is one screen: at most 16 cells wide and 11
high with its ring of rock (12 high when nobody can stand on its bottom row). The view then
shows all of it and never moves. Larger rooms are courses: the view follows the player.
In a one-screen room nothing to pop hangs under the writing at the top of the picture: the
clock and the medal under it take the top 34 px between columns 5 and 9, the count of eggs
and the best time the top corners (the builder names every egg that does).

### FOOTWORK (no sword): built

"Best" is the fastest run the solver found, in ticks (60 a second); the developer medal
is that plus 4%.

**Set 1: FIRST STEPS** (open from the start)

| Room | The idea | The room | Tight part | Best |
| --- | --- | --- | --- | --- |
| THE LINE | eggs and the cup; a jump is always the same height | one screen: two eggs overhead, one on the floor between them, the cup | each jump costs 9 to 16 ticks against running, so the best line jumps exactly twice | 91 |
| HURDLES | the landing buffer: a jump pressed just before landing comes out on the landing tick | a flat sprint with six low blocks, an egg over each | hopping from block to block without ever running on one | 252 |
| FIRST STEPS | steps up; a wall can be jumped off | a low block, then two steps too tall for a jump, the cup on top | the wall jump up each step's face, pressed as late as it still clears the top | 202 |

**Set 2: EDGES** (open from the start)

| Room | The idea | The room | Tight part | Best |
| --- | --- | --- | --- | --- |
| LEAP OF FAITH | the coyote jump: you can still jump for a few ticks after running off | pits of 2, 3 and 4 tiles, two deep (a fall costs time, not the run), eggs in an arc over each | the 4-tile pit is wider than a jump: only a jump made 6 to 10 px past the edge lands on the far side (3 ticks) | 258 |
| DOWNHILL | falling is free, jumping is not | stairs down, an egg under every lip where a run off the edge passes and a jump does not | never jumping but for the one hop at the bottom | 190 |
| THERE AND BACK | turning at a wall | a corridor, an egg high on each end wall, the cup in the middle where you start | the level kick off the end wall (down held on the jump press) instead of landing and turning | 224 |

The eggs over the widest pit of LEAP OF FAITH leave its first tile free: an egg there would
have to be touched before the jump and would cut the window from 3 ticks to 2.

Dare: **ALL BACKWARDS** (FIRST STEPS from the cup down to the start, facing left).

### WALLS (no sword): built

**Set 3: WALL JUMP** (3 medals)

| Room | The idea | The room | Tight part | Best |
| --- | --- | --- | --- | --- |
| WALL JUMP 101 | up a wall: jump at it, then jump again against it | a wall 3 tiles high, an egg at the height of each kick, the cup on top | the two wall jumps as late as each can be | 111 |
| THE WELL | falling in is not the end: wall jumps bring you back | two dry wells, then a pit with spikes at the bottom; an egg low on a wall of each | dropping to the egg and kicking out without touching the floor; in the last one there is no floor to touch | 307 |
| THE TOWER | a climb with turns | a shaft two tiles wide, ledges left and right in turn, six stages | every stage: across to the next wall and one kick up it, started from the right spot on the ledge | 367 |

**Set 4: HIGH PLACES** (6 medals)

| Room | The idea | The room | Tight part | Best |
| --- | --- | --- | --- | --- |
| THE DROP | down a wall: falling along it is free, and a kick off it saves you | a wall with four eggs down its face and spikes at its foot, the cup beside the spikes | leaving the wall with a level kick at the last egg, low enough to land at the cup | 131 |
| FOUR TILES | the highest wall there is a way up | a wall 4 tiles high, an egg at every tile, the cup on top | three wall jumps, each as late as it can be (72.3 px is all a wall gives) | 131 |
| UP AND OVER | everything so far on one clock | up a 3-tile wall, across the top, over a shaft to the far wall, down it and off before the spikes | the jump from the top's edge that reaches the far wall high enough for its first egg | 216 |

Dropped: **LEDGE KICK** (measured: a kick off the ledge just left does not reach further
than a jump from its edge) and with it **THE LIP**, which ended on one; **LOW ROAD** (the
level kick became the tight part of THERE AND BACK, THE DROP and UP AND OVER instead).
Candidate for a dare: **UPSTAIRS** (DOWNHILL from the bottom up).

Dare: **THE TOWER, DOWNWARD** (start on top, eggs on the way down, the cup at the
bottom: hangs and drops instead of climbs). Cellar: **THE CHIMNEY** (armed; a shaft one
tile wide, 8 tiles up: wall jump, attack one tick later, buffered jump at the other wall,
again and again).

Measured room designs from the second movement session (`research/tech/verified_movement.md`,
section 8 has the geometry, the recipe and the times of each; section 9 what every
technique needs from a room). Candidates for the sets above or for a set of their own.
The times are ticks in the research lab's test room, slowest working way / a good one /
the best found:

| Room | The idea | The room | Tight part | Measured |
| --- | --- | --- | --- | --- |
| THE FAR WALL | a pit wider than any jump: reach the far wall below its lip and kick up it | a dry pit of 5 tiles | the takeoff, in coyote time or within 4 px before the edge (6 ticks); 6 tiles is impossible | 215 / 181 / 180 |
| LOOK BEFORE YOU LEAP | the coyote turn-back: run off an edge and come back | an egg hanging out over nothing | back and jump 1 to 5 ticks after leaving, back held 16 ticks or more | 124 / 121 / 121 |
| THE PERCH | the same on a platform one tile wide | perches with an egg off the side of each | back held 4 to 12 ticks and then let go, or you fly over your own perch | not run as a room |
| EXPRESS | the kick dive, the only fast fall | a drop of 6 tiles or more against the clock | the kick in the first 20 ticks of the fall: 5 ticks gained over 6 tiles, 15 over 10 | 51 / 48 / 46 |
| STEP SPRINT | steps at full speed | four steps of one tile, three tiles deep | every jump 16 to 42 px before its face | 293 / 251 / 251 |
| TWO-TILE STEP | a step too tall for a jump, taken at speed | one step of two tiles | the jump 10 to 14 px before the face and the wall jump at first touch | 232 / 216 / 212 |
| LOW DOOR | jump too early before a tunnel and you hang on its roof | a hurdle, then a tunnel one tile high | the hurdle taken 16 to 30 px before it | 211 / 201 / 201 |
| SHOVE (dummy) | a body can be walked off a ledge | a dummy standing 10 px from an edge | letting go 3 to 16 ticks after contact: later, you go down with it | 71 / 59 / 58 |
| HURDLE THE DUMMY (dummy) | over a body without moving it, or off its head | a dummy on a flat floor | the jump 20 to 44 px before it; from 48 to 60 px you bounce off its head and land 90 to 105 px out | 168 / 161 / 160 |

Smaller drills, measured: the fleche leap (armed: a landing 50 to 62 px beyond a drop of
one tile, which a run-off never reaches), the kick edge cancel (7 ticks), the hang step
(a hang lowered to marked heights without touching the floor).

### THE RANGE (sword in hand): first rooms built

Swords pop eggs. A thrown sword leaves 15 ticks after the press and pops everything on its
way; the sword is then gone until you pick one up. A throw from the ground needs a run:
the direction first, attack a tick later, held.

In a throwing room the eggs hang over a pit whose only floor is water. Anywhere else the
body is faster than the sword: a jump pops whatever it can reach.

**Set 5: THROW 101**

| Room | The idea | The room | Tight part | Best |
| --- | --- | --- | --- | --- |
| SKEWER | the throw: run and hold attack | one screen: three eggs in a row over water, the cup behind you | attack on the second tick, and turning for the cup while the sword is still on its way (a flat throw pops eggs from 18 to 93 px out, then it dips) | 49 |
| RELOAD | picking up: down and jump over a sword (standing: a duck; running: a slide that loses no speed) | one screen: two floors beside a pit of water, an egg across the pit from each, one sword lying downstairs | the slide over the sword instead of the duck, and the second throw from as near the cup as the egg allows | 178 |
| HIGH AND LOW | aiming: up or down held through the wind-up (up: steep, 96 px high at 62 px out; down: a lob that peaks 44 px up at 80 px out) | one screen: a ledge over water with one more sword at your feet, and two throws drawn in eggs: the lob's arc (6) and the steep diagonal (4) | the order (the lob first: 96 ticks by the taught way, 109 the other way round), the pickup pressed early and held (it happens 20 ticks after a sword leaves, 52 ticks from throw to throw), and reaching the cup on the tick the last egg pops | 90 |

**Set 6: TRICK SHOTS**

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| OVER THE WALL | the lob clears a wall | eggs behind a wall two or three tiles high | the distance: the lob is 39 px up at 64 px out and 44 at 96 |
| THE WINDOW | a throw through a hole one tile high | a wall with a window, the egg behind it | the band 24 px wide from which the angle fits |
| THE BANK | swords bounce off walls (and come back at half speed) | an egg behind a pillar, a wall beyond it | the lob that comes back off the wall |

**Set 7: OUT OF HAND**

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| BOOMERANG | catching your own sword: throw at a near wall, jump, take it out of the air and throw again | one sword, eggs for two throws, a wall 3 tiles ahead under a ceiling 7 tiles up | measured: thrown straight up from 48 px, it comes back 60 px high and is caught by a jump 43 to 60 ticks after the press (18 ticks of room). The fast line: a flat throw on jump tick 10 from 32 px, the next jump 30 ticks after the press, 35 ticks from one release to the next |
| THROW IT AWAY | the sword slows you: 2.10 px a tick armed, 2.52 without | a long hall, the first eggs in a line ahead, the rest for the body | throwing at the first step and sprinting on (it pays beyond 400 px) |
| THE FUSE | a sword that lands on a mine lights it | eggs over a mine across water, marks on the floor to throw from | one spot per aim, 8 px wide: the lob from 168 to 178 px (lit 86 ticks after the press), a flat throw on jump tick 10 from 106 to 108 px (41 ticks) |

Measured and corrected against the first plan (`research/tech/verified_pickups.md`): the
aims between flat and full (one step for every tick of up or down, 11 angles) need
tick-exact holds, so the 101 rooms only ask for flat, full up and full down. A sword
picked up takes a new press of attack to throw: a held one does nothing. The reload cycle
of 55 ticks from throw to throw holds for swords lying 16 to 24 px apart. A boomerang at
70 px is caught but too low to throw again from the same jump.

Found while building HIGH AND LOW (`research/lab/aim/NOTES.md`): a flat throw made straight
after a duck pickup is not the flat throw. The duck leaves the aim low, and the sword
leaves dead level (4.00 px a tick, no rise) instead of rising a pixel a tick: it flies 5
to 7 px lower and misses a row of eggs the usual throw pops. That is why the room has two
fans and not a third, flat one, and it is a trick shot of its own for set 6 (one tick of
up on the ninth tick of the wind-up gives the usual flight back). The full aims are not
touched by it.

Dare: **ONE SWORD** (HIGH AND LOW with no spares and a wall behind the eggs: every
throw must come back). Dropped: **THE FOUNTAIN** (a sword on a mine is thrown up again
and again, but never at the same interval, and it cannot be caught in the air: 0 of 15,000
tries).

### DANGER (no sword unless said)

**Set 8: SPIKES** (built)

Spikes kill what comes down on them, and nothing else: you run and slide over them, you
take off from them, and their sides are walls like any other.

| Room | The idea | The room | Tight part | Best |
| --- | --- | --- | --- | --- |
| SPIKE CARPET | run over spikes, never land on them | a carpet too long to jump, with eggs lying on it; then eggs at jump height over spikes, with single stones to come down on | every stone can be flown over: the row of four eggs falls to one jump taken from the last 6 px before its spikes (4 ticks of room) instead of two hops; the last stone is a springboard only on its last 6 px | 264 |
| THE JAWS | teeth overhead: under them you run, and you jump only where they end | four low tunnels with teeth above and spikes below; three gaps between them (4, 4 and 3 tiles) with eggs at jump height, the middle one a row of four | the row of four in one jump: only from the first 3 px after the teeth (2 ticks); the 3-tile gap without slowing down: the jump leaves under the last 12 px of teeth with a one-tick tap back | 304 |
| IRON MAIDEN | the side of a spike is a wall | teeth, a single stone to come down on, more teeth, then a pit of spikes with a spiked post behind it: off the post, off the back of the teeth, over the post | both kicks at full speed: the first 5 ticks into the jump, the second 10 ticks after it (the taught way hangs on each wall first) | 234 |

The medals: in SPIKE CARPET the taught way (five jumps, each from stone to stone) is 279
ticks played without a fault, which is platinum; the developer medal (275) needs the row
of four in one jump. In THE JAWS the taught way (three eggs of the row, then stop and jump
straight up for the fourth; the 3-tile gap by letting go of the direction) is 366, which
is gold; the developer medal is 317. In IRON MAIDEN the taught way is 260, which is
platinum; the developer medal is 244. A jump under the teeth dies in all of them, and a
jump too late in a gap ends hanging on the next tooth, over spikes: the way out is a kick
off it, back to where you came from.

Water gets a set of its own, after the mines: **DEEP WATER** (pools of 2 and 3 tiles:
water kills at a touch and gives no coyote time, so 3 tiles is the limit of a running
jump, with 4 ticks of room), **STEPPING STONES** (single tiles in water every 3 tiles: a
hop out of the landing buffer is always 54.4 px, so every third one has to be trimmed in
the air) and a third room still open. Dropped: **LOW CEILING** (teeth two tiles up change
nothing for a plain jump; one tile up is THE JAWS) and a wall of spikes to vault (worked
out from the wall-jump numbers, not run to the end: a kick sends you away from the wall
for 16 ticks, too long to get over its top from its own face).

**Set 9: MINES** (first room built)

A mine lights when you stand on it, beeps five times and blows 44 ticks after it lit. Its
blast kills within 24 px and throws whatever is in the air above it.

| Room | The idea | The room | Tight part | Best |
| --- | --- | --- | --- | --- |
| FIFTH BEEP | the mine jump: twice the height | one screen: a mine in the floor, three eggs in a column over it; the flame takes the lower two, the top one hangs where only the blast carries you (a jump reaches 24 px, the blast 52) | the jump 7 to 14 ticks before the blast, best 11 (jump at the fifth beep and you are 8 before it; 6 or less kills), from the middle of the mine: off centre, the blast throws you out of the column | 129 |
| WATER FOUR | the mine long jump | four tiles of water after a mine, eggs along the arc, the cup on the far shore | the direction held from the jump press on (lower, but it lands up to 84 px out); held only from the blast on, the jump is higher and 20 px short | design |
| WALL OF FIRE | mine and wall jumps together: the only way up a wall of 5 tiles | a mine at the foot of the wall, eggs up its face, the cup on top | three wall jumps after the blast (the fastest line is on top 48 ticks after it) | design |

Dare: **ON THE BEAT** (WATER FOUR with the mine already lit when the room starts: you
have to arrive on its fifth beep). Cellar: **FIVE TILES** (a pit of 5: run over a lit
mine at the edge and coyote-jump 5 or 6 ticks before the blast), **SIX TILES UP** (the
6-tile wall: one timing in the whole table).

### THE SALLE (sword against a dummy)

The dummy is the second player, placed and steered by the room. It does one thing, the
same way every time, so its room is a small lock with one best key. There is only ever
one dummy: "three dummies" means the one dummy three times, back at once at its next
mark after each death, with a short flash while it cannot be hurt.

**Set 10: GUARD**

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| HIGH, MID, LOW | a stab is stopped only by a guard at its own height | three dummies one after the other, guarding high, mid, low | stabbing at the right height without stopping: each stab chained into the next (ticks 15 to 24 of the stab) |
| THE OPENER | the fastest kill there is: the fleche from the first tick | the two of you at a match's starting distance, the dummy at mid guard | toward and up from tick 1, tap attack on ticks 7 to 14: dead on tick 25 |
| STILL STEEL | a sword held still kills: mid beats high and low on contact | dummies that walk at you with their guard up or down | meeting each at mid, never stabbing |

**Set 11: THE BIND**

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| THE PRESS | blades touching: up or down where the dummy is not, then attack; it staggers 36 px back for 30 ticks | a dummy at mid guard that walks into your blade | the kill inside its 30 ticks of stagger |
| DISARM | the press that takes the sword | the same dummy; the cup fills when its sword is out of its hand and it is dead | attack 2 to 8 ticks after you start holding up or down |
| OVER THE EDGE | a block, a press or a disarm sends the victim back: into the pit, if there is one | a dummy with its back to a pit | the gap: 20 to 30 px |

**Set 12: TIMING**

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| WHIFF | a missed stab leaves its owner open | a dummy that stabs on a beat | at 46 px: your stab 12 to 22 ticks after its press |
| LAST MOMENT | changing guard as the stab arrives | a dummy that stabs high, low, high; you may only kill after three blocks | the switch on its press tick, or up to 2 ticks later from 40 px |
| LOW BLOW | under a guard: the slide, the low jump stab | dummies guarding high and mid behind low blocks | the armed slide that kills in passing at 14 to 20 px |

Dare: **BLINDFOLD** (HIGH, MID, LOW with the dummies' guards changing on a beat you have
to count).

Measured since, each with its medal ticks (`research/tech/verified_iframes.md`, section
20); candidates for the sets above or for a set of their own, HEIGHT:

- **BLOCK, THEN STAB**: the dummy stabs at mid on tick 5. Block it, then stab at another
  height while it recoils (32 ticks): dead on tick 18 from 20 px, 19 from 26, 22 from 36
  (the stab pressed 12, 11, 10 ticks after the block). From 30 and 40 px the block
  pushes it out of reach, so the room chooses its distance.
- **THE STEP**: you on a step one tile high, the dummy below. A low stab from within
  8 px of the edge carries you off it and kills on tick 10; from 24 px back nothing ever
  connects.
- **FROM BELOW**: the dummy on the step, at mid guard. No stab, fleche or fist reaches
  up a tile: only the jump stab does (attack on air ticks 6 to 18, from 20 to 56 px).
  With two tiles nothing reaches at all, which is worth one picture in the room.
- **JUMP THE LOW STAB**: the dummy stabs low on tick 5 from 16 to 24 px. A jump toward
  it 1 to 3 ticks before kills on tick 7; on the same tick or later it does not. A read
  on a beat, not a reaction.

### FISTS (no sword)

**Set 13: KARATE**

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| PUNCH, KICK | a punch at 22 px or less, a kick beyond; from behind they count double | an unarmed dummy | the cross-up: over its head and two hop kicks into its back: dead on tick 64 |
| RING OUT | a struck body slides a fixed way: 12 px from a punch, 26 from a kick, 30 from a hop kick | dummies standing near edges, nearer and further | choosing the strike whose slide reaches the edge |
| STEAL | a punch at 10 to 30 px knocks the sword out of an idle hand | an armed dummy at rest; eggs high up that only a thrown sword reaches | punch, jump for the sword (ticks 6 to 45), throw from the same jump |

Measured since: **CORNERED**. The dummy stands with its back to a wall, 28 px away. An up
kick, then a second strike pressed 10 to 19 ticks after the hit lands on tick 27, whatever
the dummy does: the one true combo in the game (on open floor a kicked body slides 55 px,
out of reach, and walking away beats every follow-up). Gold is the second hit on tick 27,
silver 28 to 30, bronze 31 to 33.

**Set 14: IN THE AIR**

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| HEAD BOUNCE | landing on a head squashes it for 15 ticks, in which it cannot block | an armed dummy at guard, a ledge to drop from | drift 2 to 6 px past its head and tap attack 12 to 14 ticks after the bounce |
| AIR KICK | a kick from the air disarms a mid or low guard | an armed dummy on a ledge | attack 13 to 31 ticks after the jump, from 32 to 52 px |
| THE CATCH | a thrown sword can be taken out of the air, and thrown back | a dummy that throws at you on a beat; you start unarmed | feet just above the sword (2 to 6 ticks), attack one tick after the catch |

### THE CAMP

A dead player is back 120 ticks later, 64 to 96 px in front of the leader, safe for 15
ticks. The arcade fixes the dice, so the place is the same on every attempt: it can be
learnt.

**Set 15: SPAWNS**

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| FIRST TICK | killing on the first tick the spawn can be hurt | kill the dummy three times | from 30 px, a stab 5 to 7 or 11 to 12 ticks after it appears: dead 16 ticks after it appeared. A stab pressed earlier pushes the safe body away and misses, and from 16 px no press kills |
| BEHIND YOU | near a room's exit the spawn lands behind you | kill once, then be within 72 px of the exit when it returns, and leave | arriving neither early nor late |
| THE CROSSING | entering a room puts the opponent 160 px ahead, frozen 30 ticks, safe 15 more | three short rooms in a row, a dummy in each | the throw started on the crossing tick (it kills on tick 46) and the hop over the body |

Measured drill candidates from the glitch hunt (`research/tech/verified_glitches.md`):
**THE LEDGE** (a spawn that appears 8 px from a drop is pushed off it by one strike
while it is still safe; a stab 8 ticks or more after it appears, a punch or kick from 4
on; the room the karate map starts in has such a spot, so the drill can be that room) and
its other side, **HOLD ON** (you are the spawn: walk toward the leader from the first
tick, or jump as you land, and you are never pushed in). For THE SALLE: **NO TRADES**
(a dummy that answers every stab with a stab at another height one or two ticks later:
both die and the GO is gone, so the lead is kept only by matching its height or stepping
back; the cup fills when the GO has been held long enough).

### THE LONG RUN

Whole matches on the game's own maps against the clock: from the first tick the buttons
count to the tick the end pool is touched. One door per map; behind each door the same
map against an opponent that only stands there, against the game's own CPU, and without
a sword. The measuring of all five maps is in progress
(`research/tech/verified_mapruns.md` when it is done); the rooms of THE CAMP are the
drills for it.

### SPARRING

Practice matches against bots of five strengths on a small arena, first to five kills.
Not for medals at first: a duel against a bot is a poor measure, a scripted dummy a fair
one. Bot 1 is the game's own behaviour (it turns and matches your blade's height, and
never attacks); each further bot adds one answer from the catalogue (it punishes a missed
stab; it stabs when you come into range; it throws; it presses in a bind).

Bot 1 can carry a room with medals after all: **THE PERFECT GUARD**. No standing stab
ever kills the game's own CPU, at any height or with any late change of height (0 of
119 tries). Five things do: a jump attack (attack let go 20 ticks after the jump, from
40 to 56 px), a jump over it with a stab on landing, a stab in the back from 20 px, a
push into a pit, and fists that take its sword first. The room asks for all five.

## 5. Speedruns

Every room is a speedrun already. On top of that:

| Category | What is timed | Notes |
| --- | --- | --- |
| A room | first button to the cup | the unit of everything; its tape is its proof |
| Hat-trick | a set's three rooms on one clock | the clock runs through the two changes of room; a death ends the attempt |
| Wing | every room of a wing in order | the "any%" of the arcade's parts |
| All rooms | the whole arcade | the long category for a community board |
| A map | a whole match on a built-in map | per opponent: idle, CPU; with and without a sword |

For the eye while running: at each egg and each kill the difference to your best run is
shown for a moment where it happened (white when ahead, grey when behind); the sum of your
best splits is shown on the card.

Sharing: a run is its buttons, a short line of text. The mod can write it to a file and
read others' files from a folder, and plays any of them as a ghost after checking that
it really finishes the room. An online board needs a server and a way for the mod to send
(the mod API can only fetch); that is an open question, not part of this plan.

## 6. Where every technique lives

| Technique (catalogue) | Room |
| --- | --- |
| landing buffer | HURDLES |
| coyote jump, coyote pit jump | LEAP OF FAITH, DEEP WATER |
| coyote turn-back, platform save | LOOK BEFORE YOU LEAP, THE PERCH (candidates) |
| far-wall jump | THE FAR WALL (candidate) |
| kick dive | EXPRESS (candidate) |
| step hop, step kick | FIRST STEPS; STEP SPRINT, TWO-TILE STEP (candidates) |
| shove, bounce jump | SHOVE, HURDLE THE DUMMY (candidates, with the dummy) |
| flat wall kick | THERE AND BACK, THE DROP, UP AND OVER |
| wall jump, wall climb (3 and 4 tiles) | WALL JUMP 101, FIRST STEPS, THE TOWER, FOUR TILES |
| pit recovery, falling along a wall | THE WELL, THE DROP, THE TOWER DOWNWARD |
| chimney climb | THE CHIMNEY (cellar) |
| throw, aim, far lob | SKEWER, HIGH AND LOW, OVER THE WALL |
| window shot, bank shot | THE WINDOW, THE BANK |
| wall return, air catch, volley | BOOMERANG, THE CATCH |
| duck pickup, slide pickup, double throw | RELOAD |
| throw-away sprint | THROW IT AWAY |
| sword on a mine, thrown fuse | THE FUSE |
| spikes, spike take-off | SPIKE CARPET |
| spike ceiling | THE JAWS |
| spike sides | IRON MAIDEN |
| water | DEEP WATER, STEPPING STONES |
| mine high jump, long jump, wall climb | FIFTH BEEP, WATER FOUR, WALL OF FIRE |
| boosted coyote jump | FIVE TILES (cellar) |
| guard height, stab chain | HIGH, MID, LOW |
| round-start fleche | THE OPENER |
| mid skewer | STILL STEEL |
| press, low punish, press disarm, pit push | THE PRESS, DISARM, OVER THE EDGE |
| whiff punish, last-moment block | WHIFF, LAST MOMENT |
| slide under a guard, low jump stab | LOW BLOW |
| punch and kick ranges, hop kick, cross-up | PUNCH, KICK |
| ring-out | RING OUT |
| punch disarm, steal | STEAL |
| head bounce, bounce stab | HEAD BOUNCE |
| air kick | AIR KICK |
| catch a throw, volley | THE CATCH |
| respawn place, first-tick kill | FIRST TICK |
| respawn behind, room entry | BEHIND YOU, THE CROSSING |

Not given a room: the reversal and the height block and mixup of unarmed play (they need
an opponent that reacts, which is the bots' business), the glide stab and the landing
stab (they will show up as the developer's line in sword rooms wherever they win time),
the jump turn and the neutral-tick turn (THERE AND BACK turned out to be about the kick
off the wall; they wait for a room with a turn on open floor).

## 7. Feel

The base game's look and nothing else: white things on the game's own colours, the
medals' swords the only colour, one art pixel per game pixel. What is felt, per moment:

- **An egg pops**: the shell splits in two halves that fly along with whatever hit it,
  a ring, drops that fly to the cup, a one-pixel shake. Its shell cracks and it sounds a
  note one step further up a scale than the egg before; the last egg of a room is always
  the same note, the top of the scale, and two more notes answer it: the cup is open.
- **A skewer** (two or more eggs on one throw): the eggs' notes run up the scale one
  after another; the sword leaves a short trail.
- **The cup fills**: it hops with each drop and each drop rings in it, quietly; full, it
  rings out and spills a little.
- **The clock passes a medal's time**: the medal drops off the clock with one low note.
- **The finish**: the game's own freeze of a kill (6 ticks), a thud and two rising notes
  (two falling ones for a run too slow for any medal), the time written large, the medal
  sword falling from above and sticking in the floor with dust and a ring of steel, then
  the medal's own notes: more of them, and higher, the better its colour. A new best
  repeats the top note an octave up; the two best medals glitter after it.
- **Dying**: the game's own death, one beat, and the start again: no words.
- **A better time**: the old medal sword is knocked out of the floor by the new one.
- **The hall's doors**: walking past them, each door ticks like an entry of the game's
  menu, three notes to a set, a shut set an octave lower. A shut door that is tried
  rattles its chain. Going through a door is the ring of the game's menu button.
- **The stairs**: dust at your feet, four steps up a chord (down it on the way down), each
  a foot on stone and its note; the view sweeps a floor in a quarter of a second and
  settles softly; dust again where you arrive.
- **A new medal**: back in the hall the sword is thrown from your hand up onto the plate
  over the room's door, with a ring and sparks and the medal's notes; a better one knocks
  the old one off.
- **A set opens**: once the medals are enough, the hall says NEW DOORS OPEN (the three
  door notes, an octave up; with an arrow if the set is on another floor) whenever you come in; the first time you walk up to the set,
  its chains shake and break, one door after the other, and its sign lights up.
- **The card**: its bars slide, its letters and medal swords drop into place with a small
  bounce, the letters as quick rising ticks, the swords as five small rings (the medals
  already won ring brighter); taking a room over is a short white flash, a ring, and the
  bars leaving.
- **The result**: a shade comes down over the upper part of the picture and the view
  settles so that you stand under it, with the cup and the medal's sword; what can be
  pressed is written with the game's own pictures of its buttons.
- **Choosing a ghost**: each step is a note of the menu's cursor and the line drops into
  its place; the result makes way, the view travels to the room's start, and the chosen
  ghost runs the room under its own clock, then the result is back.
- **Holding the button that leads back to the hall**: three rising ticks while the cover
  that will close over the room leans in from its corner, then the door. Let go early and
  it falls back.
- The ghosts are drawn by the game itself, as a second player; the teacher is the player's
  own character.

**Sound.** The mod has no sound files. Everything is played on the game's own synth, in
the voices the game makes its own sounds with (`mod.audio.play_sfx` with the built-in ids;
measured in `docs/yule-api.md`, 6.9): the tone of its jump (`pip`), the hiss of its slide
(`noise`), the thud of its landing (`thump`), the ring of its swords (`ching`). So the
Arcade cannot sound foreign to the game; what is its own is the tune (`lib/sound.lua`).
Three facts about the synth shape it: voices that sound together add up and clip, so
notes are played one after another and never as a chord; only the sword's ring can be
made quiet, so it is used for everything small (a drop in the cup, a medal's glitter);
and there are twelve voices, shared with the game's own sounds, so every sound is short.
The player's SFX volume in the framework's options covers all of it.

## 8. Order of building

1. FOOTWORK and WALLS (eggs and the cup only: everything they need exists), with the
   card's teacher and its button display, the hall's doors and medals on show, sounds.
2. THE RANGE (swords lying in rooms, re-arming) and DANGER (blasts pop eggs).
3. The dummy: placing, scripting, bringing it back; then THE SALLE, FISTS, THE CAMP.
4. Dares, hat-tricks, the cellar.
5. THE LONG RUN, then SPARRING.

Each step ends with every room solved, traced and played by hand.
