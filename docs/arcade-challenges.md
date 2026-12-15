# The Arcade: challenges and speedruns

The design of the content, written from the technique catalogue (`docs/eggnogg-tech.md`).
Every number below is a measured one from that catalogue unless a line says "to measure".
Nothing here is final until the rooms are built and their developer runs are found: the
solver (`tools/arcade/solve.py`) is the judge of whether a room's intended technique really
is its fastest line.

Built today: eggs (popped by the body, the held sword and thrown swords), the cup, the
clock, the five medals, ghosts, runs stored as their buttons, the solver, and three test
rooms. Everything else in this document is design.

## 1. The rules, all of them

A room is one small place with one idea. You stand still, the clock is at zero, and it
starts with your first button.

- **Eggs.** Pop every egg. An egg pops when your body touches it, when the sword in your
  hand touches it, or when a sword you threw flies through it (a sword pops every egg on
  its way). A mine's blast pops the eggs it reaches.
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
- **Ghosts.** Your best run races you as a ghost. The developer's run can be raced once
  you hold gold.
- **Same room, same run.** Nothing is random: the same buttons give the same run, in every
  session. A run is stored as its buttons (a few dozen characters), so a run can be
  shared as a short code and checked by anyone.

Two things are deliberately missing. There are no score attacks ("as many as you can in
60 seconds"): every challenge is a race, so every challenge has one number, one ghost and
one kind of medal. And there is no pause inside a run.

## 2. How a room teaches

Show, try, test, in the room itself and without a menu.

1. **The card.** First time in, the room is shown behind its card: the name, one line of
   words, the three visible medal times. Behind the card the **teacher** plays the room:
   a ghost doing the intended technique at an unhurried pace, with the buttons it holds
   drawn next to it (the same small pad the game's own key hints use). It loops until you
   press.
2. **Your run.** The teacher stays as a ghost on the first attempts and steps aside once
   you have finished the room once (your own best takes its place).
3. **The medal.** The sword falls and sticks in the floor. Under it: your time, and how far
   the next medal is ("GOLD IN 0.42").

The teacher's run is the route written in the room's file, the same one the solver starts
from. So every room has two demonstrations for free: the readable one (teacher) and the
perfect one (developer).

## 3. The hall

A place you walk through, as in Duck Game: doors in a wall, each door a **set of three
rooms** about one skill. The first room of a set is the skill alone ("101"), the second
puts it under pressure, the third mixes it with what came before. Above each door hang
the medals won behind it.

- A set opens its rooms in order: room 2 when room 1 has any medal.
- The first two doors are open. Each further door opens at a number of medals of any
  colour (1, 3, 5, 8, 11 and so on: about two rooms in three of what came before). Wings
  further in also ask for a number of golds.
- Most sets have a **dare**: a fourth room behind the same door, a harder twist on one of
  the three, offered when all three have silver. (Duck Game's Chancy challenges.)
- Every set has a **hat-trick**: its three rooms in a row on one clock, no retry in
  between. One medal for the three together.
- The **cellar** (stairs down at the end of the hall) holds the rooms that need a window
  of one or two ticks. It opens with ten golds.

| Wing | Sets | What it trains |
| --- | --- | --- |
| FOOTWORK | First steps, Edges | running, jumping, buffers, turning |
| WALLS | Wall jump, High places | wall jumps, climbs, kicks off ledges and walls |
| THE RANGE | Throw 101, Trick shots, Rapid fire | throwing, aiming, catching, re-arming |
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

### FOOTWORK (no sword)

**Set 1: FIRST STEPS** (open from the start)

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| THE LINE | eggs and the cup; a jump is always the same height | one screen: two eggs overhead, one on the floor, the cup | each jump costs about 9 ticks, so the best line jumps exactly twice |
| FIRST STEPS | steps up; a wall can be jumped off | a low block, two tall steps, the cup on top | the wall jump up each step's face instead of a second jump |
| HURDLES | the landing buffer: a jump pressed up to 9 ticks before landing fires on the landing tick | a flat sprint with six low blocks and an egg over every gap | every jump on its landing tick, six times |

**Set 2: EDGES**

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| LEAP OF FAITH | the coyote jump: you can still jump for 6 ticks after running off | pits of 2, 3 and 4 tiles, an arc of eggs over each; the 4-tile pit has a low road around it | the 4-tile pit only falls to a jump made 6 to 10 px past the edge (3 ticks) |
| DOWNHILL | falling is free, jumping is not | a staircase down, eggs at the lip of every step | never jumping: running off each step and buffering the one hop that is needed |
| THERE AND BACK | turning: the jump turn, the one-tick neutral turn, the kick off a wall | a corridor, an egg at each end, the cup in the middle where you start | the level kick off the end wall (down held on the jump press) instead of stopping and turning |

Dare: **ALL BACKWARDS** (FIRST STEPS from the cup down to the start, facing left).

### WALLS (no sword)

**Set 3: WALL JUMP**

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| WALL JUMP 101 | up a wall: hold toward it, jump, then jump again against it | a wall 3 tiles high, eggs up its face at the height of each kick, the cup on top | the two wall jumps on ticks 6 and 22 (41 ticks from the floor to the top) |
| THE WELL | falling in is not the end: wall jumps bring you back | two dry wells with eggs on their walls, one bottomless pit with an egg one tile below the rim | the first jump within 38 px below the rim, or you are gone |
| THE TOWER | reading a climb | ledges left and right, three tiles apart; one step of four tiles skips a whole ledge | the 4-tile wall: a climb of 64 ticks with little room for error |

**Set 4: HIGH PLACES**

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| LEDGE KICK | a wall jump off the side of the ledge you just left: forward and up | a gap one tile wider than any jump | jump 6 ticks or more after leaving, feet still within 6 px of the edge |
| LOW ROAD | the level wall kick: a wall jump with no height | a spike ceiling over a pit: a normal wall jump rises into the spikes | down on the very tick of the jump press |
| THE LIP | a one-tile lip on top of a wall stops every climb: find the wall without one | a cliff with three ways up, two of them lipped | the route, then a 3-tile climb and a ledge kick at full speed |

Dare: **THE TOWER, DOWNWARD** (start on top, eggs on the way down, the cup at the
bottom: hangs and drops instead of climbs). Cellar: **THE CHIMNEY** (armed; a shaft one
tile wide, 8 tiles up: wall jump, attack one tick later, buffered jump at the other wall,
again and again).

### THE RANGE (sword in hand)

Swords pop eggs. A thrown sword leaves 15 ticks after the press and pops everything on its
way; the sword is then gone until you pick one up.

**Set 5: THROW 101**

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| SKEWER | the throw: hold attack | three eggs in a row across water; the cup beside you | starting the throw on the first tick and walking to the cup during the wind-up |
| HIGH AND LOW | aiming: up or down in the last 5 ticks of the wind-up, one step a tick (11 angles) | eggs at three heights across the water, two spare swords on your island | two throws instead of three: one diagonal takes two eggs |
| OVER THE WALL | the lob: up on the last tick only | eggs behind a wall, far away | the one-tick lob from the right distance (it lands 208 to 392 px out) |

**Set 6: TRICK SHOTS**

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| THE WINDOW | a throw through a hole one tile high | a wall with a window, the egg behind it | the band 24 px wide from which the angle fits |
| THE BANK | swords bounce off walls | an egg behind a pillar, a wall beyond it | the lob that comes back off the wall |
| BOOMERANG | catching your own sword: throw at a wall, jump, take it out of the air | one sword, three eggs, no spares | jump 32 to 39 ticks after the press (wall 70 px away), throw again from the same jump |

**Set 7: RAPID FIRE**

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| RELOAD | picking up: duck over a sword, or slide over it without stopping | four swords in the floor, four eggs high across a pit | slide pickups: 55 ticks from one throw to the next |
| THROW IT AWAY | the sword slows you: 2.10 px a tick armed, 2.52 without | a long hall, the first eggs in a line ahead, the rest for the body | throwing at the first step and sprinting on (it pays beyond 400 px) |
| THE FUSE | a sword that bounces onto a mine lights it | eggs around a mine across water | the distance: the bounce must land on the mine's tile (bands of 10 to 20 px) |

Dare: **ONE SWORD** (HIGH AND LOW with no spares and a wall behind the eggs: every
throw must come back). Cellar: **THE FOUNTAIN** (a sword on a mine is thrown up again
every 144 ticks: catch it in the air, throw it before you land).

### DANGER (no sword unless said)

**Set 8: SPIKES**

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| SPIKE CARPET | spikes kill only what lands on them: running over them is safe | two carpets; eggs hang over them at jump height | the eggs: a jump that starts before a carpet and lands behind it (a carpet of 3 tiles is the limit) |
| LOW CEILING | spikes overhead: only the feet count | a tunnel under spikes two tiles up, three low blocks in it | each hop taken 10 to 30 px before its block: 8 ticks of room |
| DEEP WATER | water kills at a touch and gives no coyote time | pools of 2 and 3 tiles, then one pit of 4 | 3 tiles of water is the limit of a running jump (4 ticks of room); the pit takes the coyote jump |

**Set 9: MINES**

A mine lights when you stand on it, beeps five times and blows 44 ticks after it lit.

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| FIFTH BEEP | the mine jump: twice the height | a platform three tiles up with no wall to climb, a mine under it | the jump 32 to 37 ticks after the mine lit, with no direction held |
| WATER FOUR | the mine long jump | four tiles of water after a mine | the direction only from the blast on (held earlier, the jump is lower) |
| WALL OF FIRE | mine and wall jumps together: the only way up a wall of 5 tiles | a mine at the foot of the wall | three early wall jumps after the blast |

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

### FISTS (no sword)

**Set 13: KARATE**

| Room | The idea | The room | Tight part |
| --- | --- | --- | --- |
| PUNCH, KICK | a punch at 22 px or less, a kick beyond; from behind they count double | an unarmed dummy | the cross-up: over its head and two hop kicks into its back: dead on tick 64 |
| RING OUT | a struck body slides a fixed way: 12 px from a punch, 26 from a kick, 30 from a hop kick | dummies standing near edges, nearer and further | choosing the strike whose slide reaches the edge |
| STEAL | a punch at 10 to 30 px knocks the sword out of an idle hand | an armed dummy at rest; eggs high up that only a thrown sword reaches | punch, jump for the sword (ticks 6 to 45), throw from the same jump |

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
| FIRST TICK | killing on the first tick the spawn can be hurt | kill the dummy three times | a stab 1 to 9 ticks after it appears, from 16 px |
| BEHIND YOU | near a room's exit the spawn lands behind you | kill once, then be within 72 px of the exit when it returns, and leave | arriving neither early nor late |
| THE CROSSING | entering a room puts the opponent 160 px ahead, frozen 30 ticks, safe 15 more | three short rooms in a row, a dummy in each | the throw started on the crossing tick (it kills on tick 46) and the hop over the body |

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
| jump turn, neutral-tick turn, flat wall kick | THERE AND BACK, LOW ROAD |
| wall jump, wall climb (3 and 4 tiles) | WALL JUMP 101, THE TOWER |
| pit recovery, wall hang | THE WELL, THE TOWER DOWNWARD |
| ledge kick | LEDGE KICK, THE LIP |
| chimney climb | THE CHIMNEY (cellar) |
| throw, aim, far lob | SKEWER, HIGH AND LOW, OVER THE WALL |
| window shot, bank shot | THE WINDOW, THE BANK |
| wall return, air catch, volley | BOOMERANG, THE CATCH, THE FOUNTAIN |
| duck pickup, slide pickup, double throw | RELOAD |
| throw-away sprint | THROW IT AWAY |
| sword on a mine, thrown fuse | THE FUSE, THE FOUNTAIN |
| spikes, spike ceiling, water | SPIKE CARPET, LOW CEILING, DEEP WATER |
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
stab (they will show up as the developer's line in sword rooms wherever they win time).

## 7. Feel

The base game's look and nothing else: white things on the game's own colours, the
medals' swords the only colour, one art pixel per game pixel. What is felt, per moment:

- **An egg pops**: the shell splits in two halves that fly along with whatever hit it,
  a ring, drops that fly to the cup, a pop whose pitch rises with every egg popped within
  a second of the last, a one-pixel shake.
- **A skewer** (two or more eggs on one throw): the pops are one chord; the sword leaves a
  short trail.
- **The cup fills**: it hops with each drop; full, it rings and spills a little.
- **The finish**: the game's own freeze of a kill (6 ticks), the time written large, the
  medal sword falling from above and sticking in the floor with dust.
- **Dying**: the game's own death, one beat, and the start again: no words.
- **A better time**: the old medal sword is knocked out of the floor by the new one.
- **A door opens**: the camera goes to it once; its lamp comes on; the wall above it is
  where its medals hang from then on.
- The teacher and the ghosts are drawn by the game itself, as a second player.

## 8. Order of building

1. FOOTWORK and WALLS (eggs and the cup only: everything they need exists), with the
   card's teacher and its button display, the hall's doors and medals on show, sounds.
2. THE RANGE (swords lying in rooms, re-arming) and DANGER (blasts pop eggs).
3. The dummy: placing, scripting, bringing it back; then THE SALLE, FISTS, THE CAMP.
4. Dares, hat-tricks, the cellar.
5. THE LONG RUN, then SPARRING.

Each step ends with every room solved, traced and played by hand.
