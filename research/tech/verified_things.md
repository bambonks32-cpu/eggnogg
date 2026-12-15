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

### 2.1 The throw rule (b1_rule@flat, both players)
- Press attack while running with the direction held ON the press tick (in the run state), or while airborne, and
  the wind-up starts (state 4). If attack is held on every tick from press+6 to press+14, the sword leaves exactly
  **15 ticks after the press**. This holds for every run length (1..30 ticks), every jump phase, and for p0 and p1 alike.
- Ticks press+1..+5 do not matter: a tap with a re-press by press+6 still throws (R2: re-press at +2..+6 throws, at
  +7 or later gives the fleche; R2b the same).
- Attack up on any tick r in 6..14 -> the fleche/stab (state 1) starts on tick max(6, r). Taps and holds of 1..6
  ticks all give it at press+6 (agrees with the swords report).
- Direction let go on the press tick itself -> no wind-up (stab); let go any time after the press -> still a throw.
- Facing is locked at the press: holding the other way during the wind-up changes nothing (R6).
- From stance: the direction must be held 1+ tick before attack; the same tick gives a stab (R4, both directions).
- Fencing range (R5): opponent facing you at gap <= 57 -> holding the direction walks, attack stabs, no throw;
  gap 58+ throws. Opponent facing away: only gap < 15 stops it.
- Facing away from the opponent (R7): the direction held at the press picks the side (run away + press = throw
  away; hold toward the opponent at the press = turn and throw at them).
- Air (R3): any press from the first airborne tick (jump tick + 1) to the tick before landing throws, with no
  direction. A throw started in the air and finished after landing still leaves at +15. A press on the jump tick
  of a running jump leaves at **+16** (R3b). A press on the landing tick gives a stab even with the direction
  held; one tick earlier (air) or later (run) throws (b2 land-1/0/+1).
- No throw from slide or duck (b2 slide*/duck: no sword; at most a later stab). The pickups agent saw the
  earliest throw after a slide at about slide tick 22.
- Walk-off/placed fall: a press in the first ticks of a fall released at +21/+17 (b2 fall1/fall5; the player was
  placed in the air): the attack waits in the buffer until the jump state accepts it. A natural walk-off is not
  tested yet (code: jump(1000) skips attacks while 0x89 > 0).
- Mod detection: state id 4 entered on the press tick; a new type-2 thing appears 15 ticks later; has_sword drops.

### 2.2 Aim and launch vector (b2_launch on the open-sky map `maps/sky`; predecessor t3)
- The sword appears at (+10.3, -1.0) from the feet for neutral (up: +9.4, -10.1; down: +9.4..10.3, +1.9..+13 in
  the air). Its first-tick velocity = the player's velocity at release + a base vector:

| aim (held ticks at the end of the wind-up) | base vx | base vy |
|---|---|---|
| N | 3.97 | -1.12 |
| U1 / U2 / U3 / U4 / U (5+) | 3.85 / 3.68 / 3.48 / 3.26 / 3.06 | -2.23 / -3.19 / -4.02 / -4.72 / -5.22 |
| D1 / D2 / D3 / D4 / D (5+) | 3.99 / 3.86 / 3.64 / 3.34 / 3.06 | 0.53 / 2.00 / 3.21 / 4.27 / 5.02 |

  (Logged first tick, gravity included; this fits the code formula 4 sin t, -8 cos t with t = 90 + a - 7.5(1-|a|/40),
  a = 0.9a + 10 per held tick, clamped at 40.) Only the last 5 wind-up ticks count: holding up early and letting
  go decays a x0.9 per tick (predecessor B1).
- Player velocity: run throws keep only 0.13..0.38 (full run, 15 braking ticks x0.9: release vx 0.38 from 1.86);
  backing (run away and turn at the press) -0.27; a running jump keeps 0.17..0.31; the jump's vy adds fully (rising
  j2 neutral vy -1.32, falling j20 +1.38, terminal fall +2.17); the wall-cling throw adds vx +0.52 and vy +2.4.
- **Ground lob:** on the ground D3, D4 and full D spawn on the floor line and bounce on their first tick, so they
  fly as a 45 deg lob (2.3..2.6, -1.7..-2.6) landing about 170 px away. D1 and D2 really go down (skip along the floor).
- p1 is not exactly mirrored: its neutral sword vy is -0.965 against -0.971 for p0 (b1 R1d). That flips edge cases
  (b4: neutral at 150 px vs a mid guard kills for p0, is blocked for p1).

### 2.3 Flight (b2 part B)
- vx constant in the air, vy +0.075 per tick, no drag. Floor bounce: vy x -0.5 (0 below 0.3), vx x0.75 on every
  floor-contact tick. The sword is lethal until |v| < 0.707 (threshold between 0.70 and 0.72, predecessor t5),
  then it lies flat (harmless).
- Standing neutral throw on flat ground: first landing +32 ticks at 137 px; lethal until +68 ticks (226 px); rests
  at 227 px. Run neutral: lands 151 px, lethal to about 250 px. Standing full up (no ceiling): apex 179 px above the
  feet at +67, lands +138 ticks at 432 px.
- Ceiling bounce (code: vy x -0.5, vx x0.75): b5 W5 is written, not run yet.

### 2.4 What a flying sword does to a target (b3_hit@flat: sword spawned without gravity, dy swept)
- Kill box: dy -9..+6 standing / running / jumping, -7..+6 during the stab lunge and the unarmed kick, -3..+6 ducking.
  Width: the sword's x within +-6 of the feet (armed), +-4 (unarmed). A sword sliding along the floor (dy +6) kills a
  standing player.
- Block (deflect) windows, armed, facing the sword: mid guard dy -4..+4; up guard (2+ held ticks) -9..-1 (1 tick:
  -8..-1); down guard (any) +1..+6. So dy -9..-5 only high blocks, 5..6 only low, 0 only mid.
- Never blocks: facing away, unarmed, ducking, in the throw wind-up (all die). Stabbing blocks with the mid window
  (any stab phase). A jumping armed player blocks (rising: -9..-2 relative to its feet when the sword was spawned 12 px
  out). Speed (0.8..7) does not change the windows. Corpses do not interact (the sword passes through).
- Punch or kick does not deflect (the kicker dies).
- After a block (predecessor t4): sword reverses at 0.35x speed (4 px/tick in -> 1.40 out), still lethal above 2 px/tick
  in; the blocker is pushed by +0.5 x the sword vx; the deflected sword rests 18..85 px behind the thrower side.
- Poking the invulnerability byte 0x7C (10 ticks) did NOT stop the kill and removed the block (b3 respawn-inv).
- **Real respawn invulnerability** (c2 R, box): a killed P1 came back on tick 120 in the air (648,128), armed, with
  0x7C = 15 counting down to 0. A lethal sword reaching it on respawn tick +2..+13 passes straight through (no kill,
  no block, the sword keeps going); from respawn +14 it kills. A sword that falls on the spawn and keeps bouncing
  at its feet kills it the moment the 15 ticks run out (from above: safe only when it arrives at +2..+5). So a
  throw into a fresh spawn is wasted unless it arrives on tick 14 or later or keeps lying lethal at its feet.

### 2.5 Real throws against real targets (b4_matrix@flat: ceiling 112 px above the floor)
Cells: K<t> = target killed t ticks after the press, B = blocked, . = survived, - = no throw (fencing range), X = thrower died.
Short-range K/S under 15 ticks are stabs or blade contact, not throws. Condensed:

| throw \ distance | 70 | 90 | 120 | 150 | 200 | 250 | 300 |
|---|---|---|---|---|---|---|---|
| stand N vs mid guard | K28 | K33 | B | K49 | K66 | . | . |
| stand N vs unarmed | K29 | K34 | K41 | K49 | K66 | . | . |
| stand N vs ducking | . | . | K41 | K49 | K66 | . | . |
| run N vs mid | K19 | K23 | K30 | B | K49 | K64 | . |
| stand D2 (skip) vs unarmed | K33 | K40 | K52 | K66 | . | . | . |
| stand U vs unarmed | . | . | . | . | . | K125 | K156 |
| jump j18 N vs unarmed | K31 | K38 | K48 | K60 | . | . | . |

- Ducking dodges a neutral throw at 70..90 px (the sword passes above) but not at 120..200 (falling in).
- A target running at the thrower usually kills the now-unarmed thrower with its blade (many X cells).
- Reflect kills happened: jump j18 N at 40 px vs mid (BX41), run N at 70/90 px vs up guard (BX45, BX56).
- Full tables (8 target states x 13 throws x 12 distances, plus p1 mirrored) in `v2/out/b4_matrix@flat.notes`.

### 2.6 Surfaces: what a flying sword does at each one (c1_surf on `maps/surf`, spawned lethal swords)
- **Contact point.** The sword collides with tiles at the point (x, y-6) (y = the sword's logged y). It lies at
  floor top + 6 (150 on a 144 floor), it bounces off a ceiling when y-6 reaches the ceiling, and it passes over a
  block whose top is at y-6 or below at contact. A neutral throw spawns at feet-1, so its contact point starts
  7 px above the thrower's feet.
- **Wall** (any solid side, including the side of a one-way `!` platform): vx x -0.5, vy unchanged. A 4 px/tick
  sword comes back at 2.0 (still lethal), a 1.5 one at 0.75 (just lethal), slower ones come back harmless.
- **Floor / spikes / pillar or block top / one-way top**: vy x -0.5 (set to 0 below 0.3), vx x 0.75 on each contact.
  Spikes behave exactly like floor (same numbers as B2); the sword lies on spikes.
- **Ceiling / underside of a block / hanging spikes from below / one-way platform from below**: vy x -0.5, vx x 0.75.
  A `!` platform is solid for swords from every side (it is one-way only for players).
- **Corner**: no special reflection. The point enters one face and only that component flips: aimed 4 px before the
  top-left corner -> wall bounce (vx -0.5); 2 px before or later -> lands on top. Same at the bottom-left corner.
- **Pillar 1 tile wide (3 high)**: horizontal shots with contact point inside the pillar bounce back (vx -0.5);
  shots 2-4 px above the top are lifted onto the top and skid over (vx x0.75, keep going); shots higher pass.
- **Water** (`w`): the sword is freed (vanishes) as soon as its y (not y-6) goes below the water surface; a sword
  skimming the floor at y 143 vanished at the water's edge. A sword lying next to water stays.
- **Mine** (`m`): any floor bounce on the mine tile with |vy| > 0.3 lights the fuse (a drop from 4 px, a skid over
  it at y 143, a slow drop); 44 ticks later it explodes. The blast throws the sword itself straight up at vy -3.56
  (lethal again) and it falls back onto the mine and re-arms it: **a sword dropped on a mine becomes a fountain that
  re-launches every 141-147 ticks forever**. Lying swords near the blast are thrown away from the mine: 12 px ->
  (4.47, -1.64), 20 px -> (3.29, -1.00), 30 px -> (2.15, -0.72), 40 px -> untouched; all lethal (timer 0): the 12 and
  20 px ones flew about 150 px and killed a standing player (mine launcher). A death freezes swords in mid-air (the
  hit-stop also stops things for about 14 ticks).
- **Other swords** (c1 H4, c2 H, clean air): two flying swords interact when their centres come within 8 px
  (dy 8 still touched, dy 10 missed) and at least one of them is fast (speed^2 >= 2, i.e. > 1.41 px/tick).
  | A vs B (px/tick, same height unless said) | A after | B after |
  |---|---|---|
  | 4 vs -4 | -1.99 (back) | +1.99 (back) |
  | 4 vs -4, B 2 / 4 / 6 px lower | (-1.20,-0.96) / (0,-1.36) / (0.77,-1.21) | (1.20,2.24) / (0,2.64) / (-0.77,2.48) |
  | 4 vs -3 | -1.50 | +2.00 (swap and halve) |
  | 4 vs -2 / -1.5 | 2.00 / 2.00 | -1.00 / -0.75 (both halved, keep going) |
  | 4 vs -1.4 / -1 / -0.5 (slow B) | -0.47 / -0.11 / 0.04 (fast one stops dead) | +1.77 / +0.86 / +0.83 (pushed back) |
  | 5 behind 2 (overtaking) | 1.0 then 0.5 | 2.5 |
  | 4 across a sword falling at 3.6 | 0.1..1.8 | deflected sideways 0.2..1.9 |
  A thrown sword can be shot down by another throw; the slower one is pushed, the faster one loses almost all speed.
- **Lying sword**: a flying sword passes over or through a lying one at any height (1.5..5 px/tick, y 136..146);
  neither moves (c2 H1).
- **Corpse**: passes through, no effect (I1, also b3).
- **Self-kill at point blank** (b5 W1): a throw with the wall 12 px in front kills the thrower on the release
  tick (X15) for every aim that hits the wall; full up (U) does not hit it.

### 2.7 Wall rebounds against the thrower (b5 on `maps/box`: walls 1040 / 544, ceiling 112 px above the floor)
Cell = tick (from the press) the idle thrower dies ("X") or survives ("."), and the first wall (W) or ceiling (C)
contact. d = distance from the thrower's feet to the wall.

| throw \ d | 12 | 20 | 30 | 50 | 80 | 120 | 160 | 200 | 250 |
|---|---|---|---|---|---|---|---|---|---|
| stand N | X15 | X23 | X32 | X47 | X78 | . | . | . | . |
| stand U1 | X15 | . | . | . | X71 | X110 | . | . | . |
| stand U2 | X15 | . | . | . | . | X109 | X151 | . | . |
| stand U3 | X15 | . | . | . | . | . | . | X205 | . |
| stand U | . (ceiling) | . | . | . | . | . | . | . | . |
| stand D1 | X15 | X23 | X35 | . | . | . | . | . | . |
| stand D2 | X15 | X27 | X36 | X61 | . | . | . | . | . |
| stand D | X15 | . | . | . | X115 | . | . | . | . |
| run N | . | . | X15 | X19 | X39 | X75 | . | . | . |
| jump j2 N | . | . | . | . | X72 | X116 | . | . | . |
| jump j18 N | X20 | X26 | X34 | X60 | . | . | . | . | . |

- Ducking (down + jump at +16) or turning away does not save the thrower at d 30/80 (the rebound is low).
- **Self-catch of the rebound ("wall return")** (c2 S, 1-tick sweep, standing neutral throw, nothing pressed until
  a jump at press+k; X = the thrower dies, C = re-armed in the air, otherwise the sword stops short or lands behind):

| d (feet to wall) | jump, no direction | jump + hold toward the wall |
|---|---|---|
| 30 | never (dies at +32 whatever you do) | never |
| 40 | C k33-36 (X k37+) | C k32-36 |
| 50 | C k46-47 | C k46-47 |
| 60 | C k53-54 | C k53-54 |
| 70 | **C k32-39** and k65-66 | C k65-66 |
| 80 | C k43-47 and k76-78 | C k76-78 |
| 90 | safe, no catch (stops short) | no catch |
| 100 | safe | **C k21-36** (walk into the rebound) |
| 110 | safe | C k45-47 |
| 120-160 | safe | no catch |

  Two bands again (as for enemy throws): an early jump that comes down onto the sword, and a late jump whose
  rising feet pass over it. Best: d 70 standing, jump at press+32..39 (8 ticks); d 100 walking at the wall,
  jump at +21..36 (16 ticks). b5 W2j (coarse) agrees.

### 2.8 Bank shots into a guard's back (c2 W, map box)
Target at gap g from the right wall, facing the thrower (guard mid / up / down, or unarmed); thrower D px away.
A lob that passes over the target's head, hits the wall and comes back at half speed kills the target **from
behind, whatever its guard** (all four target types give the same bank cells). Bank kills (tick from the press):

| D \ g | 6 | 16 | 32 | 48 |
|---|---|---|---|---|
| 100 | - | sU (71) | sU4 (80), sD (92), j2N (59) | sU1 (73), sU (125), sD (120), j2N (71), j10U2 (80), j18D (110) |
| 160 | j2N (59) | sU1 (67), sU4 (80), j2N (61) | sU1 (75), j2N (75), j10U2 (80), j18D (119) | sU1 (91), sU2 (94), sU4 (133), j2N (91), j10U2 (93), j18D (154) |
| 220 | j18D (110) | sU (125), j10U2 (82) | sU2 (94), sU4 (139), sU (162), j10U2 (97), j18D (154) | sU3 (117), sU4 (184), j10U2 (117), j18D (185) |

(sU1 = standing, up held on the last wind-up tick only; j2N = standing jump, attack pressed on jump tick 2, neutral;
j10U2 = attack on jump tick 10, up on the last 2 wind-up ticks; j18D = attack on jump tick 18, full down.)
- The most forgiving bank: **j2N from 160 px** kills a target 6..48 px from the wall (59..91 ticks), and **sU1 from
  160 px** for 16..48 px. Neither can be blocked.
- Many neighbouring cells are "X": the rebound reaches the thrower instead (mostly at D 100).
- Direct (no-wall) cells in the same tables repeat b4: guards block or not by height.

### 2.9 Target-practice tables (c3_traj on `maps/sky`, c4_kill on ENV=flat, `maps/sky`, `maps/lanes`)

How to read: the thrower faces right, stands at x0 at the press. h = height of the sword's logged y above the
thrower's floor feet line (up positive); a standing target on that floor dies when h is in -6..+9 and the sword is
within 6 px of its feet x (b3). "dx" counts from the thrower's feet at the PRESS. Times count from the press
(release = press+15). Run speed adds only about +0.4 px/tick (released vx 4.39 vs 3.97), so a run throw flies the
same arc ~12 px further and starts 12 px further ahead. A throw on jump tick 1 (the jump tick) does not happen (the
jump eats the press, R3b gives +16 with a running jump). Jump throws from tick 22 on are already back on the
ground at release and match the standing throw. Falling (placed 40 px up, attack on fall tick 1) releases at +21.

Key facts for level design:
- Highest reachable point: full up from a wall jump +2: 240 px above the floor (15 tiles, more than a room);
  standing full up 179 px; standing U2 66 px, U1 31 px. A 7-tile room (ceiling 112 px) caps U3..U at about 104 px
  and sends them back down off the ceiling (they then land at 156..330 px instead of 380..435).
- Range on flat ground (lethal end): standing N 227 px, D1 108, D2 160, D3 229, D4 265, D 280, U1 393, U2+ beyond
  a room (455+). Minimum range: every aim kills from 8 px (the release point) except full up (U) on open ground.
- Flat skimmers (N, D1, D2) kill everything from 8 px to their range: no gap. Lobs have a near band (8-24 px) and
  a far band; between them the sword is overhead.
- The ground lob (stand D, full down) is a 44 px-high arc landing at 175 px (86 ticks), lethal to 280.
- Ceilings: under a 1-tile ceiling (16 px) every up aim is pressed flat and kills along the floor from 8 to
  120..148 px; a jump throw is impossible there (no room to jump; the sword hits the wall at once: no kill). Under
  2 tiles the up aims bounce between floor and ceiling (2-band patterns). Under 3 tiles U1 behaves as in the open.


**standing** (h at dx = 32, 64, ... px; t = ticks from the press; '-' = before the release point; blank = already landed)

| aim | apex h@dx | land dx (t) | lethal to | 32 | 64 | 96 | 128 | 160 | 192 | 224 | 256 | 288 | 320 | 352 | 384 | 416 | 448 | 480 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| N | 7@61 | 140 (47) | 227 | 5 (20) | 7 (28) | 4 (36) | -3 (45) |  |  |  |  |  |  |  |  |  |  |  |
| U1 | 31@117 | 240 (74) | 393 | 13 (20) | 24 (29) | 30 (37) | 31 (45) | 27 (54) | 17 (62) | 3 (70) |  |  |  |  |  |  |  |  |
| U2 | 66@160 | 322 (99) | 455 | 20 (21) | 40 (29) | 54 (38) | 63 (47) | 66 (55) | 63 (64) | 54 (73) | 40 (82) | 21 (90) | -3 (99) |  |  |  |  |  |
| U3 | 105@190 | 381 (121) | 454 | 28 (21) | 56 (30) | 78 (39) | 93 (49) | 102 (58) | 105 (67) | 102 (76) | 92 (85) | 75 (95) | 53 (104) | 24 (113) |  |  |  |  |
| U4 | 146@208 | 419 (140) | 454 | 35 (22) | 71 (31) | 100 (41) | 122 (51) | 137 (61) | 145 (71) | 145 (80) | 138 (90) | 124 (100) | 102 (110) | 73 (120) | 37 (130) | -6 (139) |  |  |
| U | 179@217 | 435 (153) | 455 | 41 (22) | 85 (32) | 120 (43) | 147 (53) | 166 (64) | 176 (74) | 179 (85) | 173 (95) | 159 (106) | 137 (116) | 107 (126) | 68 (137) | 22 (147) |  |  |
| D1 | -2@13 | 33 (20) | 108 | -5 (20) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D2 | 3@57 | 17 (16) | 160 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D3 | 19@73 | 144 (63) | 229 | 10 (23) | 18 (34) | 16 (46) | 3 (58) |  |  |  |  |  |  |  |  |  |  |  |
| D4 | 32@85 | 168 (77) | 265 | 15 (23) | 29 (36) | 32 (49) | 22 (62) | -1 (74) |  |  |  |  |  |  |  |  |  |  |
| D | 44@90 | 175 (86) | 280 | 19 (24) | 39 (38) | 44 (52) | 34 (66) | 10 (80) |  |  |  |  |  |  |  |  |  |  |

**full run (40 ticks)** (h at dx = 32, 64, ... px; t = ticks from the press; '-' = before the release point; blank = already landed)

| aim | apex h@dx | land dx (t) | lethal to | 32 | 64 | 96 | 128 | 160 | 192 | 224 | 256 | 288 | 320 | 352 | 384 | 416 | 448 | 480 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| N | 7@78 | 166 (47) | 264 | 2 (17) | 6 (24) | 6 (32) | 2 (39) | -6 (46) |  |  |  |  |  |  |  |  |  |  |
| U1 | 31@141 | 278 (74) | 390 | 6 (17) | 19 (25) | 27 (32) | 31 (39) | 31 (47) | 26 (54) | 17 (62) | 5 (69) |  |  |  |  |  |  |  |
| U2 | 66@190 | 371 (99) | 389 | 10 (17) | 30 (25) | 46 (33) | 57 (41) | 64 (48) | 66 (56) | 63 (64) | 56 (72) | 44 (79) | 28 (87) | 7 (95) |  |  |  |  |
| U3 | 105@224 | beyond | 388 | 14 (17) | 42 (25) | 64 (34) | 82 (42) | 95 (50) | 102 (58) | 105 (66) | 103 (75) | 95 (83) | 83 (91) | 65 (99) | 43 (107) |  |  |  |
| U4 | 146@246 | beyond | 390 | 18 (17) | 53 (26) | 82 (35) | 106 (44) | 125 (52) | 137 (61) | 144 (70) | 145 (78) | 141 (87) | 131 (96) | 115 (104) | 94 (113) |  |  |  |
| U | 179@258 | beyond | 388 | 21 (18) | 62 (27) | 97 (36) | 126 (45) | 149 (54) | 165 (63) | 175 (73) | 179 (82) | 176 (91) | 167 (100) | 152 (109) | 131 (118) |  |  |  |
| D1 | -2@26 | 48 (20) | 130 | -3 (17) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D2 | 3@75 | 30 (16) | 190 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D3 | 19@92 | 171 (63) | 269 | 4 (18) | 15 (28) | 19 (39) | 14 (49) | 0 (60) |  |  |  |  |  |  |  |  |  |  |
| D4 | 32@107 | 200 (77) | 309 | 5 (18) | 23 (29) | 32 (41) | 30 (52) | 19 (63) | -1 (75) |  |  |  |  |  |  |  |  |  |
| D | 44@114 | 211 (86) | 330 | 7 (18) | 30 (31) | 42 (43) | 43 (55) | 33 (67) | 11 (79) |  |  |  |  |  |  |  |  |  |

**standing jump, attack on jump tick 2 (rising)** (h at dx = 32, 64, ... px; t = ticks from the press; '-' = before the release point; blank = already landed)

| aim | apex h@dx | land dx (t) | lethal to | 32 | 64 | 96 | 128 | 160 | 192 | 224 | 256 | 288 | 320 | 352 | 384 | 416 | 448 | 480 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| N | 36@78 | 213 (66) | 378 | 31 (21) | 35 (29) | 35 (37) | 30 (45) | 20 (53) | 5 (61) |  |  |  |  |  |  |  |  |  |
| U1 | 66@133 | 303 (91) | 454 | 40 (21) | 53 (29) | 62 (38) | 65 (46) | 64 (54) | 57 (63) | 45 (71) | 27 (79) | 5 (88) |  |  |  |  |  |  |
| U2 | 104@176 | 378 (115) | 456 | 48 (21) | 70 (30) | 87 (39) | 98 (48) | 104 (56) | 104 (65) | 98 (74) | 86 (82) | 69 (91) | 46 (100) | 18 (108) |  |  |  |  |
| U3 | 148@205 | 427 (135) | 454 | 56 (22) | 87 (31) | 112 (40) | 130 (49) | 142 (59) | 147 (68) | 146 (77) | 139 (86) | 126 (95) | 106 (105) | 80 (114) | 47 (123) | 8 (132) |  |  |
| U4 | 192@221 | beyond | 456 | 65 (22) | 104 (32) | 136 (42) | 161 (52) | 178 (62) | 188 (71) | 191 (81) | 187 (91) | 176 (101) | 157 (111) | 131 (121) | 98 (130) | 58 (140) | 10 (150) |  |
| U | 227@230 | beyond | 453 | 72 (23) | 118 (33) | 156 (44) | 186 (54) | 208 (65) | 222 (75) | 227 (86) | 224 (96) | 213 (106) | 194 (117) | 167 (127) | 131 (138) | 88 (148) | 36 (159) |  |
| D1 | 22@10 | 102 (38) | 244 | 19 (21) | 10 (29) | -3 (37) |  |  |  |  |  |  |  |  |  |  |  |  |
| D2 | 19@10 | 57 (27) | 225 | 8 (21) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D3 | 18@98 | 35 (22) | 253 | -3 (22) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D4 | 30@99 | 26 (20) | 276 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D | 42@100 | 22 (19) | 284 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

**jump tick 10 (rising)** (h at dx = 32, 64, ... px; t = ticks from the press; '-' = before the release point; blank = already landed)

| aim | apex h@dx | land dx (t) | lethal to | 32 | 64 | 96 | 128 | 160 | 192 | 224 | 256 | 288 | 320 | 352 | 384 | 416 | 448 | 480 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| N | 21@14 | 125 (44) | 256 | 20 (21) | 15 (29) | 5 (37) |  |  |  |  |  |  |  |  |  |  |  |  |
| U1 | 33@72 | 199 (64) | 351 | 29 (21) | 33 (29) | 31 (38) | 25 (46) | 13 (54) | -4 (63) |  |  |  |  |  |  |  |  |  |
| U2 | 57@117 | 268 (85) | 452 | 37 (21) | 49 (30) | 55 (39) | 56 (48) | 51 (56) | 41 (65) | 24 (74) | 2 (82) |  |  |  |  |  |  |  |
| U3 | 87@149 | 323 (105) | 456 | 45 (22) | 65 (31) | 78 (40) | 85 (49) | 86 (59) | 81 (68) | 69 (77) | 51 (86) | 26 (95) | -4 (105) |  |  |  |  |  |
| U4 | 119@169 | 358 (122) | 456 | 53 (22) | 80 (32) | 100 (42) | 113 (52) | 119 (62) | 117 (71) | 109 (81) | 93 (91) | 70 (101) | 39 (111) | 1 (121) |  |  |  |  |
| U | 147@181 | 377 (135) | 455 | 59 (23) | 93 (33) | 119 (44) | 136 (54) | 145 (65) | 146 (75) | 139 (86) | 124 (96) | 100 (106) | 69 (117) | 29 (127) |  |  |  |  |
| D1 | 18@10 | 62 (28) | 222 | 9 (21) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D2 | 16@104 | 37 (22) | 262 | -3 (21) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D3 | 30@110 | 28 (20) | 301 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D4 | 46@116 | 23 (19) | 324 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D | 62@113 | 19 (18) | 330 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

**jump tick 14 (near apex)** (h at dx = 32, 64, ... px; t = ticks from the press; '-' = before the release point; blank = already landed)

| aim | apex h@dx | land dx (t) | lethal to | 32 | 64 | 96 | 128 | 160 | 192 | 224 | 256 | 288 | 320 | 352 | 384 | 416 | 448 | 480 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| N | 16@10 | 86 (34) | 208 | 12 (21) | 2 (29) |  |  |  |  |  |  |  |  |  |  |  |  |  |
| U1 | 20@41 | 145 (50) | 273 | 20 (21) | 19 (29) | 13 (38) | 1 (46) |  |  |  |  |  |  |  |  |  |  |  |
| U2 | 36@87 | 213 (70) | 364 | 28 (21) | 35 (30) | 36 (39) | 31 (48) | 21 (56) | 5 (65) |  |  |  |  |  |  |  |  |  |
| U3 | 60@121 | 267 (89) | 445 | 36 (22) | 50 (31) | 58 (40) | 60 (49) | 55 (59) | 44 (68) | 26 (77) | 3 (86) |  |  |  |  |  |  |  |
| U4 | 87@143 | 306 (106) | 454 | 43 (22) | 64 (32) | 79 (42) | 86 (52) | 86 (62) | 78 (71) | 64 (81) | 42 (91) | 13 (101) |  |  |  |  |  |  |
| U | 110@156 | 328 (119) | 454 | 49 (23) | 77 (33) | 96 (44) | 107 (54) | 110 (65) | 105 (75) | 92 (86) | 70 (96) | 40 (106) | 2 (117) |  |  |  |  |  |
| D1 | 13@10 | 42 (23) | 225 | 0 (21) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D2 | 20@105 | 29 (20) | 278 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D3 | 40@111 | 21 (18) | 326 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D4 | 60@117 | 16 (17) | 351 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D | 73@119 | 16 (17) | 353 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

**jump tick 18 (apex)** (h at dx = 32, 64, ... px; t = ticks from the press; '-' = before the release point; blank = already landed)

| aim | apex h@dx | land dx (t) | lethal to | 32 | 64 | 96 | 128 | 160 | 192 | 224 | 256 | 288 | 320 | 352 | 384 | 416 | 448 | 480 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| N | 8@10 | 50 (25) | 166 | 0 (21) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| U1 | 10@10 | 91 (36) | 191 | 9 (21) | 3 (29) |  |  |  |  |  |  |  |  |  |  |  |  |  |
| U2 | 18@58 | 154 (54) | 267 | 17 (21) | 18 (30) | 14 (39) | 4 (48) |  |  |  |  |  |  |  |  |  |  |  |
| U3 | 35@93 | 208 (72) | 354 | 24 (22) | 33 (31) | 35 (40) | 31 (49) | 21 (59) | 4 (68) |  |  |  |  |  |  |  |  |  |
| U4 | 57@117 | 251 (89) | 418 | 31 (22) | 47 (32) | 55 (42) | 56 (52) | 50 (62) | 37 (71) | 16 (81) |  |  |  |  |  |  |  |  |
| U | 76@132 | 276 (102) | 452 | 37 (23) | 58 (33) | 71 (44) | 76 (54) | 73 (65) | 61 (75) | 42 (86) | 14 (96) |  |  |  |  |  |  |  |
| D1 | 11@86 | 26 (19) | 230 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D2 | 28@99 | 18 (17) | 299 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D3 | 46@118 | 17 (17) | 342 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D4 | 69@121 | 13 (16) | 370 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D | 85@123 | 12 (16) | 374 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

**running jump tick 2** (h at dx = 32, 64, ... px; t = ticks from the press; '-' = before the release point; blank = already landed)

| aim | apex h@dx | land dx (t) | lethal to | 32 | 64 | 96 | 128 | 160 | 192 | 224 | 256 | 288 | 320 | 352 | 384 | 416 | 448 | 480 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| N | 36@88 | 230 (66) | 404 | 29 (19) | 35 (27) | 36 (34) | 33 (42) | 25 (50) | 13 (57) | -4 (65) |  |  |  |  |  |  |  |  |
| U1 | 66@147 | 325 (91) | 410 | 35 (19) | 50 (27) | 60 (35) | 65 (43) | 65 (51) | 61 (59) | 52 (67) | 38 (74) | 20 (82) | -3 (90) |  |  |  |  |  |
| U2 | 104@192 | 405 (115) | 408 | 41 (19) | 64 (28) | 82 (36) | 95 (44) | 102 (52) | 104 (61) | 102 (69) | 94 (77) | 81 (85) | 63 (94) | 40 (102) | 11 (110) |  |  |  |
| U3 | 148@223 | beyond | 406 | 47 (20) | 78 (28) | 104 (37) | 123 (46) | 137 (54) | 145 (63) | 148 (72) | 144 (81) | 136 (89) | 121 (98) | 101 (107) | 75 (115) |  |  |  |
| U4 | 192@241 | beyond | 407 | 53 (20) | 92 (29) | 125 (38) | 151 (48) | 171 (57) | 184 (66) | 191 (76) | 191 (85) | 185 (94) | 172 (103) | 153 (113) | 127 (122) |  |  |  |
| U | 227@251 | beyond | 407 | 58 (20) | 104 (30) | 143 (40) | 174 (50) | 198 (59) | 215 (69) | 225 (79) | 227 (89) | 222 (99) | 210 (109) | 191 (119) | 164 (128) |  |  |  |
| D1 | 22@18 | 114 (38) | 263 | 20 (19) | 13 (27) | 2 (34) |  |  |  |  |  |  |  |  |  |  |  |  |
| D2 | 19@18 | 66 (27) | 245 | 12 (19) | -5 (27) |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D3 | 18@110 | 44 (22) | 273 | 5 (19) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D4 | 30@112 | 35 (20) | 299 | -2 (20) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D | 42@113 | 30 (19) | 309 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

**running jump tick 10** (h at dx = 32, 64, ... px; t = ticks from the press; '-' = before the release point; blank = already landed)

| aim | apex h@dx | land dx (t) | lethal to | 32 | 64 | 96 | 128 | 160 | 192 | 224 | 256 | 288 | 320 | 352 | 384 | 416 | 448 | 480 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| N | 21@25 | 143 (44) | 283 | 21 (18) | 18 (26) | 11 (33) | -1 (41) |  |  |  |  |  |  |  |  |  |  |  |
| U1 | 33@86 | 221 (64) | 384 | 27 (18) | 32 (26) | 33 (34) | 29 (42) | 21 (50) | 8 (57) |  |  |  |  |  |  |  |  |  |
| U2 | 57@134 | 296 (85) | 399 | 32 (19) | 45 (27) | 53 (35) | 56 (43) | 55 (51) | 48 (59) | 37 (67) | 20 (75) | -1 (84) |  |  |  |  |  |  |
| U3 | 87@169 | 356 (105) | 398 | 37 (19) | 57 (27) | 73 (36) | 82 (44) | 86 (53) | 85 (62) | 78 (70) | 66 (79) | 48 (87) | 25 (96) | -4 (104) |  |  |  |  |
| U4 | 119@192 | 395 (122) | 398 | 42 (19) | 70 (28) | 91 (37) | 107 (46) | 116 (55) | 119 (65) | 116 (74) | 107 (83) | 91 (92) | 69 (101) | 41 (110) | 7 (119) |  |  |  |
| U | 147@205 | beyond | 398 | 46 (19) | 80 (29) | 107 (39) | 127 (48) | 140 (58) | 146 (68) | 146 (77) | 138 (87) | 123 (96) | 101 (106) | 73 (116) | 37 (125) |  |  |  |
| D1 | 18@20 | 75 (28) | 246 | 14 (18) | -2 (26) |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D2 | 16@120 | 49 (22) | 290 | 7 (18) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D3 | 30@127 | 39 (20) | 331 | 0 (19) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D4 | 46@134 | 34 (19) | 358 | -5 (19) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D | 62@131 | 29 (18) | 367 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

**running jump tick 18** (h at dx = 32, 64, ... px; t = ticks from the press; '-' = before the release point; blank = already landed)

| aim | apex h@dx | land dx (t) | lethal to | 32 | 64 | 96 | 128 | 160 | 192 | 224 | 256 | 288 | 320 | 352 | 384 | 416 | 448 | 480 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| N | 8@21 | 64 (25) | 189 | 5 (18) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| U1 | 10@21 | 108 (36) | 216 | 10 (18) | 6 (26) | -2 (34) |  |  |  |  |  |  |  |  |  |  |  |  |
| U2 | 18@73 | 176 (54) | 297 | 15 (18) | 18 (26) | 17 (34) | 11 (42) | 0 (51) |  |  |  |  |  |  |  |  |  |  |
| U3 | 35@111 | 235 (72) | 386 | 19 (18) | 30 (27) | 35 (35) | 34 (44) | 29 (53) | 17 (61) | 1 (70) |  |  |  |  |  |  |  |  |
| U4 | 57@137 | 282 (89) | 386 | 23 (19) | 40 (28) | 51 (37) | 56 (46) | 55 (55) | 48 (64) | 34 (73) | 15 (82) |  |  |  |  |  |  |  |
| U | 76@154 | 311 (102) | 386 | 27 (19) | 49 (29) | 65 (38) | 74 (48) | 76 (57) | 71 (67) | 59 (76) | 41 (86) | 15 (96) |  |  |  |  |  |  |
| D1 | 11@102 | 38 (19) | 256 | -2 (18) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D2 | 28@116 | 29 (17) | 332 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D3 | 46@137 | 29 (17) | 379 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D4 | 69@141 | 24 (16) | 387 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D | 85@144 | 24 (16) | 386 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

**wall jump, attack 2 ticks after** (h at dx = 32, 64, ... px; t = ticks from the press; '-' = before the release point; blank = already landed)

| aim | apex h@dx | land dx (t) | lethal to | 32 | 64 | 96 | 128 | 160 | 192 | 224 | 256 | 288 | 320 | 352 | 384 | 416 | 448 | 480 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| N | 55@88 | 264 (71) | 484 | 49 (18) | 54 (25) | 55 (32) | 52 (40) | 45 (47) | 34 (55) | 19 (62) | -1 (70) |  |  |  |  |  |  |  |
| U1 | 83@149 | 358 (95) | 508 | 54 (18) | 67 (25) | 77 (33) | 82 (41) | 83 (48) | 79 (56) | 71 (64) | 59 (71) | 42 (79) | 21 (86) | -5 (94) |  |  |  |  |
| U2 | 120@196 | 433 (117) | 508 | 58 (18) | 80 (26) | 97 (34) | 110 (42) | 117 (50) | 120 (58) | 119 (66) | 112 (74) | 101 (81) | 85 (89) | 64 (97) | 38 (105) | 8 (113) |  |  |
| U3 | 162@229 | 488 (137) | 508 | 62 (18) | 92 (26) | 117 (35) | 136 (43) | 150 (51) | 159 (60) | 162 (68) | 160 (77) | 153 (85) | 141 (93) | 123 (102) | 100 (110) | 72 (119) | 38 (127) | -1 (135) |
| U4 | 205@249 | beyond | 507 | 67 (18) | 104 (27) | 136 (36) | 162 (45) | 181 (54) | 195 (63) | 203 (72) | 205 (81) | 201 (89) | 191 (98) | 175 (107) | 153 (116) | 125 (125) | 91 (134) | 51 (143) |
| U | 240@260 | beyond | 508 | 70 (18) | 114 (28) | 152 (37) | 183 (47) | 207 (56) | 225 (65) | 235 (75) | 240 (84) | 237 (94) | 228 (103) | 212 (113) | 190 (122) | 161 (131) | 125 (141) | 82 (150) |
| D1 | 44@23 | 157 (46) | 355 | 43 (18) | 36 (25) | 25 (32) | 10 (40) |  |  |  |  |  |  |  |  |  |  |  |
| D2 | 41@23 | 99 (33) | 329 | 37 (18) | 18 (25) | -3 (33) |  |  |  |  |  |  |  |  |  |  |  |  |
| D3 | 39@23 | 75 (28) | 342 | 31 (18) | 1 (26) |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D4 | 37@23 | 59 (25) | 352 | 26 (18) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D | 49@144 | 50 (23) | 360 | 21 (18) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

**wall jump +8** (h at dx = 32, 64, ... px; t = ticks from the press; '-' = before the release point; blank = already landed)

| aim | apex h@dx | land dx (t) | lethal to | 32 | 64 | 96 | 128 | 160 | 192 | 224 | 256 | 288 | 320 | 352 | 384 | 416 | 448 | 480 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| N | 42@31 | 189 (54) | 377 | 42 (18) | 40 (25) | 34 (33) | 23 (40) | 9 (48) |  |  |  |  |  |  |  |  |  |  |
| U1 | 55@93 | 263 (73) | 473 | 47 (18) | 53 (26) | 55 (33) | 53 (41) | 46 (49) | 34 (56) | 18 (64) | -2 (72) |  |  |  |  |  |  |  |
| U2 | 80@142 | 333 (93) | 498 | 52 (18) | 66 (26) | 75 (34) | 80 (42) | 79 (50) | 74 (58) | 64 (66) | 49 (74) | 29 (82) | 5 (90) |  |  |  |  |  |
| U3 | 111@177 | 389 (112) | 497 | 56 (18) | 78 (27) | 94 (35) | 105 (44) | 110 (52) | 110 (60) | 105 (69) | 95 (77) | 79 (86) | 57 (94) | 31 (103) | -1 (111) |  |  |  |
| U4 | 145@200 | 428 (129) | 497 | 61 (18) | 89 (27) | 112 (36) | 129 (45) | 140 (54) | 144 (63) | 143 (72) | 135 (81) | 122 (90) | 103 (99) | 77 (108) | 45 (117) | 8 (126) |  |  |
| U | 173@213 | 449 (142) | 497 | 64 (19) | 99 (28) | 127 (38) | 149 (47) | 163 (57) | 171 (66) | 172 (76) | 167 (85) | 154 (95) | 135 (104) | 109 (114) | 77 (123) | 37 (133) | -6 (142) |  |
| D1 | 39@22 | 113 (36) | 322 | 36 (18) | 21 (25) | 3 (33) |  |  |  |  |  |  |  |  |  |  |  |  |
| D2 | 37@22 | 76 (28) | 341 | 29 (18) | 3 (26) |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D3 | 36@152 | 57 (24) | 373 | 23 (18) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D4 | 53@151 | 47 (22) | 394 | 17 (18) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D | 67@148 | 42 (21) | 396 | 12 (19) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

**wall jump +16** (h at dx = 32, 64, ... px; t = ticks from the press; '-' = before the release point; blank = already landed)

| aim | apex h@dx | land dx (t) | lethal to | 32 | 64 | 96 | 128 | 160 | 192 | 224 | 256 | 288 | 320 | 352 | 384 | 416 | 448 | 480 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| N | 29@22 | 107 (35) | 288 | 27 (18) | 16 (25) | 0 (33) |  |  |  |  |  |  |  |  |  |  |  |  |
| U1 | 32@26 | 159 (48) | 326 | 32 (18) | 29 (26) | 21 (33) | 9 (41) |  |  |  |  |  |  |  |  |  |  |  |
| U2 | 41@78 | 221 (65) | 396 | 36 (18) | 41 (26) | 40 (34) | 35 (42) | 25 (50) | 10 (58) |  |  |  |  |  |  |  |  |  |
| U3 | 59@116 | 275 (82) | 469 | 40 (18) | 52 (27) | 58 (35) | 59 (44) | 54 (52) | 44 (61) | 28 (69) | 7 (78) |  |  |  |  |  |  |  |
| U4 | 81@142 | 317 (98) | 483 | 45 (18) | 63 (27) | 75 (36) | 80 (45) | 80 (54) | 74 (63) | 62 (72) | 43 (81) | 19 (90) |  |  |  |  |  |  |
| U | 101@159 | 341 (110) | 483 | 48 (19) | 71 (28) | 88 (38) | 98 (47) | 101 (57) | 98 (66) | 87 (76) | 70 (85) | 46 (95) | 15 (104) |  |  |  |  |  |
| D1 | 26@22 | 69 (26) | 314 | 20 (18) | -3 (25) |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D2 | 32@145 | 51 (22) | 372 | 14 (18) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D3 | 53@154 | 41 (20) | 415 | 7 (18) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D4 | 74@156 | 36 (19) | 436 | 1 (18) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D | 87@158 | 35 (19) | 439 | -4 (19) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

**wall cling** (h at dx = 32, 64, ... px; t = ticks from the press; '-' = before the release point; blank = already landed)

| aim | apex h@dx | land dx (t) | lethal to | 32 | 64 | 96 | 128 | 160 | 192 | 224 | 256 | 288 | 320 | 352 | 384 | 416 | 448 | 480 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| N | 4@33 | 65 (22) | 207 | - | -5 (22) |  |  |  |  |  |  |  |  |  |  |  |  |  |
| U1 | 7@33 | 104 (31) | 213 | - | 4 (22) | -4 (30) |  |  |  |  |  |  |  |  |  |  |  |  |
| U2 | 13@76 | 174 (48) | 292 | - | 12 (23) | 12 (30) | 7 (38) | -2 (45) |  |  |  |  |  |  |  |  |  |  |
| U3 | 27@118 | 240 (66) | 395 | - | 21 (23) | 26 (31) | 27 (39) | 23 (47) | 15 (55) | 2 (62) |  |  |  |  |  |  |  |  |
| U4 | 47@148 | 294 (83) | 474 | - | 28 (24) | 40 (32) | 46 (40) | 47 (49) | 42 (57) | 33 (65) | 18 (74) | -2 (82) |  |  |  |  |  |  |
| U | 65@168 | 328 (96) | 511 | - | 35 (24) | 51 (33) | 61 (42) | 65 (50) | 63 (59) | 56 (68) | 43 (77) | 25 (86) | 0 (94) |  |  |  |  |  |
| D1 | 11@119 | 47 (18) | 282 | - |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D2 | 28@142 | 42 (17) | 366 | - |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D3 | 50@158 | 37 (16) | 433 | - |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D4 | 70@169 | 37 (16) | 465 | - |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D | 97@167 | 312 (117) | 486 | - | 43 (27) | 71 (39) | 89 (50) | 96 (62) | 94 (74) | 81 (85) | 57 (97) | 24 (109) |  |  |  |  |  |  |

**falling (placed 40 px up, attack on fall tick 1; release +21)** (h at dx = 32, 64, ... px; t = ticks from the press; '-' = before the release point; blank = already landed)

| aim | apex h@dx | land dx (t) | lethal to | 32 | 64 | 96 | 128 | 160 | 192 | 224 | 256 | 288 | 320 | 352 | 384 | 416 | 448 | 480 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| N | 6@74 | 26 (25) | 195 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| U1 | 4@10 | 34 (27) | 169 | -5 (27) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| U2 | 6@10 | 45 (30) | 152 | -2 (27) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| U3 | 7@10 | 55 (33) | 152 | 2 (27) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| U4 | 7@10 | 73 (38) | 160 | 5 (27) | -4 (36) |  |  |  |  |  |  |  |  |  |  |  |  |  |
| U | 8@14 | 86 (42) | 180 | 7 (28) | 1 (36) |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D1 | 12@85 | 22 (24) | 236 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D2 | 22@96 | 18 (23) | 282 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D3 | 30@110 | 18 (23) | 317 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D4 | 43@116 | 14 (22) | 348 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| D | 50@123 | 14 (22) | 369 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

#### 7-tile room (ENV=flat: ceiling 112 px above the floor, open sides)

Cell: target feet x distance from the thrower's feet at the press (px) where a standing target is killed; '+16/+32/+48': target standing on a ledge that much higher (ledge not drawn, sword path unobstructed).

| throw | aim | apex h | same floor | +16 | +32 | +48 |
|---|---|---|---|---|---|---|
| stand | N | 7 | 8-224 | none | none | none |
| stand | U1 | 31 | 8-24,208-392 | 24-72,168-212 | 72-168 | none |
| stand | U2 | 66 | 8-20,300-352,408-460 | 16-44,276-304,352-408 | 40-68,252-280 | 64-104,216-256 |
| stand | U3 | 105 | 8-16,364-404 | 12-32,348-368,400-460 | 28-48,332-352 | 48-68,312-336 |
| stand | U4 | 104 | 8-16,188-216,288-372 | 12-28,176-192,212-244,256-292 | 20-40,168-184,248-256 | 36-52,156-172 |
| stand | U | 103 | 156-180,248-332 | 8-24,144-156,172-204,228-256 | 20-36,132-148,200-228 | 28-48,124-140 |
| stand | D1 | -2 | 8-104 | none | none | none |
| stand | D2 | 3 | 8-164 | none | none | none |
| stand | D3 | 19 | 8-32,116-232 | 32-116 | none | none |
| stand | D4 | 32 | 8-28,148-268 | 20-52,120-148 | 52-120 | none |
| stand | D | 44 | 8-24,156-284 | 20-40,140-164 | 36-72,108-144 | 72-112 |
| run | N | 7 | 20-260 | none | none | none |
| run | U1 | 31 | 20-36,244-396 | 40-88,196-248 | 88-196 | none |
| run | U2 | 66 | 20-32,344-392 | 28-60,320-348 | 56-88,292-324 | 84-128,252-296 |
| run | U3 | 105 | 20-28 | 24-44 | 44-64,384-392 | 64-88,360-388 |
| run | U4 | 104 | 20-28,228-256,340-392 | 24-40,212-228,252-288,304-344 | 36-56,200-216,292-300 | 52-68,188-208 |
| run | U | 103 | 188-216,296-388 | 20-40,176-188,208-244,268-300 | 36-48,164-180,240-272 | 44-64,152-168 |
| run | D1 | -2 | 20-128 | none | none | none |
| run | D2 | 3 | 20-192 | none | none | none |
| run | D3 | 19 | 20-48,140-272 | 44-140 | none | none |
| run | D4 | 32 | 20-40,176-312 | 36-72,144-180 | 68-148 | none |
| run | D | 44 | 20-36,192-332 | 32-56,168-196 | 56-96,136-176 | 92-136 |
| jump t2 | N | 36 | 180-380 | 8-16,144-184 | 12-144 | none |
| jump t2 | U1 | 66 | 280-340,392-456 | 256-284,336-392 | 8-36,228-260 | 32-76,192-228 |
| jump t2 | U2 | 104 | 360-404 | 340-360,400-460 | 8-24,324-344 | 20-48,304-328 |
| jump t2 | U3 | 105 | 184-208,288-380 | 172-188,204-236,260-296 | 4-20,160-176,236-260 | 16-36,144-164 |
| jump t2 | U4 | 105 | 144-172,248-336 | 132-148,168-196,220-252 | 4-16,124-140,196-228 | 12-28,112-128 |
| jump t2 | U | 102 | 116-140,220-304 | 108-124,136-160,200-224 | 4-16,100-116,156-204 | 12-24,92-104 |
| jump t2 | D1 | 22 | 68-244 | 8-68 | none | none |
| jump t2 | D2 | 19 | 28-228 | 8-28 | none | none |
| jump t2 | D3 | 18 | 16-60,136-256 | 4-20,60-140 | none | none |
| jump t2 | D4 | 30 | 12-44,156-280 | 4-16,40-72,128-160 | 72-132 | none |
| jump t2 | D | 42 | 8-36,164-288 | 4-12,28-52,148-172 | 48-92,108-148 | none |
| jump t10 | N | 21 | 84-256 | 8-84 | none | none |
| jump t10 | U1 | 33 | 168-352 | 8-20,124-168 | 16-124 | none |
| jump t10 | U2 | 57 | 244-308,340-456 | 220-248,308-336 | 8-44,192-224 | 44-192 |
| jump t10 | U3 | 87 | 304-348,424-460 | 288-308,344-428 | 4-28,268-288 | 28-52,244-272 |
| jump t10 | U4 | 106 | 208-236,308-392 | 200-216,232-312 | 4-24,188-204 | 20-40,176-192 |
| jump t10 | U | 104 | 160-188,252-332 | 148-164,180-212,224-260 | 4-20,140-156 | 16-32,128-144 |
| jump t10 | D1 | 18 | 32-220 | 8-32 | none | none |
| jump t10 | D2 | 16 | 16-68,140-264 | 8-20,64-144 | none | none |
| jump t10 | D3 | 30 | 12-48,176-304 | 4-12,44-80,140-176 | 80-144 | none |
| jump t10 | D4 | 46 | 8-40,192-328 | 4-12,36-60,172-196 | 56-88,140-176 | 88-144 |
| jump t10 | D | 62 | 8-28,200-244,260-332 | 28-44,184-200,240-260 | 40-60,168-188 | 60-88,136-168 |
| jump t18 (apex) | N | 8 | 8-164 | none | none | none |
| jump t18 (apex) | U1 | 10 | 28-188 | 8-20 | none | none |
| jump t18 (apex) | U2 | 18 | 112-268 | 8-112 | none | none |
| jump t18 (apex) | U3 | 35 | 184-356 | 4-40,148-184 | 36-148 | none |
| jump t18 (apex) | U4 | 57 | 232-280,316-416 | 4-28,212-236,280-316 | 20-52,180-212 | 52-184 |
| jump t18 (apex) | U | 76 | 260-300,356-456 | 4-20,240-260,296-360 | 16-40,224-248 | 36-64,200-224 |
| jump t18 (apex) | D1 | 11 | 8-68,104-232 | 72-104 | none | none |
| jump t18 (apex) | D2 | 28 | 8-36,164-300 | 36-76,128-168 | 76-128 | none |
| jump t18 (apex) | D3 | 46 | 4-36,200-344 | 32-56,180-204 | 56-88,144-184 | 88-148 |
| jump t18 (apex) | D4 | 69 | 4-24,220-264,292-372 | 20-40,204-224,260-296 | 36-56,188-212 | 52-80,164-192 |
| jump t18 (apex) | D | 85 | 4-24,224-256,304-376 | 16-36,212-232,252-308 | 28-48,200-216 | 44-64,184-204 |
| run-jump t2 | N | 36 | 196-404 | 12-20,160-200 | 16-160 | none |
| run-jump t2 | U1 | 66 | 300-364 | 276-304,360-412 | 12-44,248-280 | 40-88,208-248 |
| run-jump t2 | U2 | 104 | 384-412 | 368-384 | 12-32,348-372 | 28-56,328-352 |
| run-jump t2 | U3 | 105 | 200-228,312-408 | 188-204,224-256,280-316 | 12-28,176-192,256-280 | 24-44,160-180 |
| run-jump t2 | U4 | 105 | 156-188,268-360 | 148-164,184-216,240-276 | 12-24,136-152,212-248 | 20-40,124-144 |
| run-jump t2 | U | 102 | 132-156,240-328 | 124-136,152-176,220-244 | 12-24,112-128,172-224 | 20-32,104-120 |
| run-jump t2 | D1 | 22 | 76-264 | 12-76 | none | none |
| run-jump t2 | D2 | 19 | 40-244 | 12-36 | none | none |
| run-jump t2 | D3 | 18 | 24-72,152-276 | 12-28,68-156 | none | none |
| run-jump t2 | D4 | 30 | 20-52,172-300 | 12-24,48-84,144-176 | 80-144 | none |
| run-jump t2 | D | 42 | 16-44,184-312 | 12-20,40-64,164-188 | 60-104,120-164 | none |
| run-jump t18 | N | 8 | 16-188 | none | none | none |
| run-jump t18 | U1 | 10 | 40-212 | 16-28 | none | none |
| run-jump t18 | U2 | 18 | 132-296 | 16-132 | none | none |
| run-jump t18 | U3 | 35 | 208-392 | 16-52,172-208 | 52-172 | none |
| run-jump t18 | U4 | 57 | 260-316,352-388 | 16-40,240-264,316-352 | 36-68,208-240 | 68-208 |
| run-jump t18 | U | 76 | 292-336 | 16-32,272-296,336-392 | 28-56,252-280 | 48-80,228-256 |
| run-jump t18 | D1 | 11 | 16-80,120-256 | 84-120 | none | none |
| run-jump t18 | D2 | 28 | 16-48,188-332 | 48-88,148-188 | 92-144 | none |
| run-jump t18 | D3 | 46 | 16-48,228-380 | 44-72,204-228 | 68-108,164-208 | 108-168 |
| run-jump t18 | D4 | 69 | 16-36,248-296,328-392 | 32-52,232-252,292-332 | 48-72,212-236 | 68-96,188-220 |
| run-jump t18 | D | 85 | 16-36,256-288,340-392 | 28-48,244-260,284-344 | 44-64,228-244 | 56-80,212-232 |

#### Ceilings of 1, 2 and 3 tiles (maps/lanes; tunnel open to the right, thrower 16 px from its back wall)

| throw | aim | 1 tile (16 px): kills at | 2 tiles (32 px) | 3 tiles (48 px) |
|---|---|---|---|---|
| stand | N | 8-224 | 8-224 | 8-224 |
| stand | U1 | 8-148 | 8-24,116-252 | 8-24,208-392 |
| stand | U2 | 8-140 | 8-20,64-204 | 8-20,116-264 |
| stand | U3 | 8-140 | 8-16,52-192 | 8-16,88-136,156-240 |
| stand | U4 | 8-144 | 8-16,36-80,96-176 | 8-16,68-104,136-216 |
| stand | U | 8-124 | 36-72,100-176 | 56-88,128-204 |
| stand | D1 | 8-104 | 8-104 | 8-104 |
| stand | D2 | 8-164 | 8-164 | 8-164 |
| stand | D3 | 8-120 | 8-32,116-232 | 8-32,116-232 |
| stand | D4 | 8-100 | 8-28,80-168 | 8-28,148-268 |
| stand | D | 8-96 | 8-24,60-144 | 8-24,116-204 |
| run | N | 20-260 | 20-260 | 20-260 |
| run | U1 | 20-176 | 20-36,140-292 | 20-36,244-432 |
| run | U2 | 20-168 | 20-32,84-236 | 20-32,140-308 |
| run | U3 | 20-164 | 20-28,72-228 | 20-28,112-164,188-280 |
| run | U4 | 20-176 | 20-28,52-100,120-208 | 20-28,88-124,164-252 |
| run | U | 20-152 | 52-92,128-212 | 72-112,156-240 |
| run | D1 | 20-128 | 20-128 | 20-128 |
| run | D2 | 20-192 | 20-192 | 20-192 |
| run | D3 | 20-144 | 20-48,140-272 | 20-48,140-272 |
| run | D4 | 20-124 | 20-40,104-200 | 20-40,176-312 |
| run | D | 20-120 | 20-36,80-176 | 20-36,144-244 |
| jump t2 | N | none | 52-192 | 180-380 |
| jump t2 | U1 | none | 36-176 | 88-244 |
| jump t2 | U2 | none | 0-12 | 64-112,128-220 |
| jump t2 | U3 | none | 0-12 | 52-96,124-208 |
| jump t2 | U4 | none | 0-12 | 40-72,116-196 |
| jump t2 | U | none | 0-12 | 36-68,116-192 |
| jump t2 | D1 | none | 68-244 | 68-244 |
| jump t2 | D2 | none | 28-228 | 28-228 |
| jump t2 | D3 | none | 16-60,136-256 | 16-60,136-256 |
| jump t2 | D4 | none | 12-44,100-188 | 12-44,156-280 |
| jump t2 | D | none | 8-36,72-156 | 8-36,144-236 |
| jump t10 | N | 8-224 | 84-256 | 84-256 |
| jump t10 | U1 | 8-144 | 64-200 | 168-352 |
| jump t10 | U2 | 8-140 | 40-180 | 96-244 |
| jump t10 | U3 | 4-136 | 24-156 | 72-216 |
| jump t10 | U4 | 4-140 | 20-152 | 52-92,120-196 |
| jump t10 | U | 4-120 | 0-12 | 44-80,112-184 |
| jump t10 | D1 | 8-104 | 32-220 | 32-220 |
| jump t10 | D2 | 8-160 | 16-68,140-264 | 16-68,140-264 |
| jump t10 | D3 | 4-120 | 12-48,112-208 | 12-48,176-304 |
| jump t10 | D4 | 4-100 | 8-40,76-168 | 8-40,132-232 |
| jump t10 | D | 4-96 | 8-28,60-144 | 8-28,92-188 |
| jump t18 (apex) | N | 8-224 | 8-164 | 8-164 |
| jump t18 (apex) | U1 | 8-144 | 28-188 | 28-188 |
| jump t18 (apex) | U2 | 8-140 | 112-268 | 112-268 |
| jump t18 (apex) | U3 | 4-136 | 72-192 | 184-356 |
| jump t18 (apex) | U4 | 4-140 | 48-172 | 104-236 |
| jump t18 (apex) | U | 4-120 | 40-160 | 76-120,128-204 |
| jump t18 (apex) | D1 | 8-104 | 8-68,104-232 | 8-68,104-232 |
| jump t18 (apex) | D2 | 8-160 | 8-36,112-216 | 8-36,164-300 |
| jump t18 (apex) | D3 | 4-120 | 4-36,80-180 | 4-36,140-248 |
| jump t18 (apex) | D4 | 4-100 | 4-24,52-148 | 4-24,88-188 |
| jump t18 (apex) | D | 4-96 | 4-24,44-132 | 4-24,72-168 |
| run-jump t2 | N | none | 60-208 | 196-404 |
| run-jump t2 | U1 | none | 44-192 | 100-264 |
| run-jump t2 | U2 | none | 8-20 | 72-124,144-236 |
| run-jump t2 | U3 | none | 8-20 | 60-108,136-224 |
| run-jump t2 | U4 | none | 8-20 | 48-84,132-212 |
| run-jump t2 | U | none | 8-16 | 44-80,128-208 |
| run-jump t2 | D1 | none | 76-264 | 76-264 |
| run-jump t2 | D2 | none | 40-244 | 40-244 |
| run-jump t2 | D3 | none | 24-72,152-276 | 24-72,152-276 |
| run-jump t2 | D4 | none | 20-52,112-208 | 20-52,172-300 |
| run-jump t2 | D | none | 16-44,84-172 | 16-44,160-256 |
| run-jump t18 | N | 16-244 | 16-188 | 16-188 |
| run-jump t18 | U1 | 16-164 | 40-212 | 40-212 |
| run-jump t18 | U2 | 16-156 | 132-296 | 132-296 |
| run-jump t18 | U3 | 16-156 | 88-220 | 208-392 |
| run-jump t18 | U4 | 16-160 | 64-196 | 120-268 |
| run-jump t18 | U | 16-140 | 56-184 | 96-140,152-236 |
| run-jump t18 | D1 | 16-116 | 16-80,120-256 | 16-80,120-256 |
| run-jump t18 | D2 | 16-180 | 16-48,132-244 | 16-48,188-332 |
| run-jump t18 | D3 | 16-136 | 16-48,96-204 | 16-48,164-280 |
| run-jump t18 | D4 | 16-116 | 16-36,68-168 | 16-36,104-216 |
| run-jump t18 | D | 16-112 | 16-36,56-152 | 16-36,88-192 |

#### Ticks from the press until a standing target at distance d dies (7-tile room, same floor; blank = not killed there)

| throw | aim | 32 | 64 | 96 | 128 | 160 | 192 | 224 | 256 | 288 | 320 | 352 | 384 | 416 | 448 | 480 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| stand | N | 19 | 27 | 35 | 43 | 52 | 63 | 76 |  |  |  |  |  |  |  |  |
| stand | U1 |  |  |  |  |  |  | 69 | 78 | 89 | 100 | 113 | 128 |  |  |  |
| stand | U2 |  |  |  |  |  |  |  |  |  | 97 | 108 |  | 132 | 145 |  |
| stand | U3 |  |  |  |  |  |  |  |  |  |  |  | 121 |  |  |  |
| stand | U4 |  |  |  |  |  | 80 |  |  | 133 | 146 | 170 |  |  |  |  |
| stand | U |  |  |  |  | 71 |  |  | 125 | 145 | 172 |  |  |  |  |  |
| stand | D1 | 19 | 29 | 41 |  |  |  |  |  |  |  |  |  |  |  |  |
| stand | D2 | 20 | 31 | 42 | 55 | 71 |  |  |  |  |  |  |  |  |  |  |
| stand | D3 | 20 |  |  | 56 | 69 | 84 | 103 |  |  |  |  |  |  |  |  |
| stand | D4 |  |  |  |  | 72 | 87 | 104 | 125 |  |  |  |  |  |  |  |
| stand | D |  |  |  |  | 80 | 93 | 111 | 132 |  |  |  |  |  |  |  |
| run | N | 16 | 23 | 30 | 37 | 45 | 54 | 63 | 75 |  |  |  |  |  |  |  |
| run | U1 | 16 |  |  |  |  |  |  | 68 | 76 | 86 | 96 | 106 |  |  |  |
| run | U2 | 16 |  |  |  |  |  |  |  |  |  | 94 | 102 |  |  |  |
| run | U3 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| run | U4 |  |  |  |  |  |  |  | 89 |  |  | 135 | 154 |  |  |  |
| run | U |  |  |  |  |  | 71 |  |  |  | 133 | 155 | 180 |  |  |  |
| run | D1 | 16 | 24 | 33 | 46 |  |  |  |  |  |  |  |  |  |  |  |
| run | D2 | 16 | 25 | 35 | 45 | 58 | 74 |  |  |  |  |  |  |  |  |  |
| run | D3 | 16 |  |  |  | 58 | 70 | 84 | 100 |  |  |  |  |  |  |  |
| run | D4 | 16 |  |  |  |  | 72 | 86 | 101 | 118 |  |  |  |  |  |  |
| run | D | 16 |  |  |  |  | 80 | 90 | 107 | 123 | 145 |  |  |  |  |  |
| jump t2 | N |  |  |  |  |  | 60 | 68 | 79 | 90 | 101 | 115 |  |  |  |  |
| jump t2 | U1 |  |  |  |  |  |  |  |  | 86 | 95 |  |  | 129 | 141 |  |
| jump t2 | U2 |  |  |  |  |  |  |  |  |  |  |  | 115 |  |  |  |
| jump t2 | U3 |  |  |  |  |  | 75 |  |  | 128 | 141 | 163 |  |  |  |  |
| jump t2 | U4 |  |  |  |  | 69 |  |  | 121 | 141 | 166 |  |  |  |  |  |
| jump t2 | U |  |  |  | 60 |  |  | 117 | 136 | 162 |  |  |  |  |  |  |
| jump t2 | D1 |  |  | 35 | 45 | 56 | 67 | 81 |  |  |  |  |  |  |  |  |
| jump t2 | D2 | 21 | 28 | 39 | 50 | 61 | 75 | 93 |  |  |  |  |  |  |  |  |
| jump t2 | D3 | 20 |  |  |  | 66 | 80 | 95 | 117 |  |  |  |  |  |  |  |
| jump t2 | D4 | 20 |  |  |  | 74 | 85 | 102 | 121 |  |  |  |  |  |  |  |
| jump t2 | D | 21 |  |  |  |  | 92 | 110 | 130 | 158 |  |  |  |  |  |  |
| jump t10 | N |  |  | 36 | 44 | 54 | 65 | 77 | 94 |  |  |  |  |  |  |  |
| jump t10 | U1 |  |  |  |  |  | 61 | 71 | 82 | 93 | 107 | 125 |  |  |  |  |
| jump t10 | U2 |  |  |  |  |  |  |  | 81 | 91 |  | 114 | 125 | 140 | 158 |  |
| jump t10 | U3 |  |  |  |  |  |  |  |  |  | 103 |  |  |  | 151 |  |
| jump t10 | U4 |  |  |  |  |  |  | 90 |  |  | 142 | 163 | 190 |  |  |  |
| jump t10 | U |  |  |  |  | 75 |  |  | 128 | 145 | 171 |  |  |  |  |  |
| jump t10 | D1 | 21 | 29 | 38 | 49 | 59 | 73 |  |  |  |  |  |  |  |  |  |
| jump t10 | D2 | 20 | 30 |  |  | 63 | 75 | 90 | 108 |  |  |  |  |  |  |  |
| jump t10 | D3 | 20 |  |  |  |  | 78 | 93 | 108 | 127 |  |  |  |  |  |  |
| jump t10 | D4 | 21 |  |  |  |  | 88 | 98 | 115 | 132 | 156 |  |  |  |  |  |
| jump t10 | D |  |  |  |  |  |  | 106 |  | 143 | 167 |  |  |  |  |  |
| jump t18 | N | 19 | 28 | 39 | 50 | 64 |  |  |  |  |  |  |  |  |  |  |
| jump t18 | U1 | 21 | 28 | 36 | 47 | 59 |  |  |  |  |  |  |  |  |  |  |
| jump t18 | U2 |  |  |  | 46 | 55 | 66 | 78 | 92 |  |  |  |  |  |  |  |
| jump t18 | U3 |  |  |  |  |  | 66 | 76 | 89 | 101 | 115 | 134 |  |  |  |  |
| jump t18 | U4 |  |  |  |  |  |  |  | 89 |  | 117 | 129 | 145 | 166 |  |  |
| jump t18 | U |  |  |  |  |  |  |  |  | 105 |  |  | 147 | 165 | 186 |  |
| jump t18 | D1 | 19 | 30 |  | 52 | 63 | 77 | 94 |  |  |  |  |  |  |  |  |
| jump t18 | D2 | 20 |  |  |  |  | 76 | 90 | 105 | 123 |  |  |  |  |  |  |
| jump t18 | D3 | 21 |  |  |  |  |  | 93 | 106 | 122 | 140 |  |  |  |  |  |
| jump t18 | D4 |  |  |  |  |  |  | 100 | 113 |  | 147 | 168 |  |  |  |  |
| jump t18 | D |  |  |  |  |  |  | 110 | 122 |  | 159 | 182 |  |  |  |  |
| run-jump t2 | N |  |  |  |  |  |  | 64 | 73 | 83 | 94 | 105 | 119 |  |  |  |
| run-jump t2 | U1 |  |  |  |  |  |  |  |  |  | 89 | 98 |  |  |  |  |
| run-jump t2 | U2 |  |  |  |  |  |  |  |  |  |  |  | 111 |  |  |  |
| run-jump t2 | U3 |  |  |  |  |  |  | 81 |  |  | 128 | 146 | 166 |  |  |  |
| run-jump t2 | U4 |  |  |  |  | 65 |  |  |  | 126 | 147 | 172 |  |  |  |  |
| run-jump t2 | U |  |  |  |  |  |  |  | 121 | 143 | 169 |  |  |  |  |  |
| run-jump t2 | D1 |  |  | 33 | 41 | 51 | 61 | 73 | 88 |  |  |  |  |  |  |  |
| run-jump t2 | D2 |  | 25 | 35 | 46 | 56 | 68 | 83 |  |  |  |  |  |  |  |  |
| run-jump t2 | D3 | 18 | 27 |  |  | 61 | 72 | 87 | 103 |  |  |  |  |  |  |  |
| run-jump t2 | D4 | 18 |  |  |  |  | 78 | 92 | 108 | 128 |  |  |  |  |  |  |
| run-jump t2 | D | 18 |  |  |  |  | 83 | 99 | 116 | 137 |  |  |  |  |  |  |
| run-jump t18 | N | 17 | 24 | 34 | 44 | 55 |  |  |  |  |  |  |  |  |  |  |
| run-jump t18 | U1 |  | 24 | 32 | 41 | 51 | 63 |  |  |  |  |  |  |  |  |  |
| run-jump t18 | U2 |  |  |  |  | 49 | 58 | 69 | 80 | 94 |  |  |  |  |  |  |
| run-jump t18 | U3 |  |  |  |  |  |  | 68 | 78 | 89 | 100 | 114 | 130 |  |  |  |
| run-jump t18 | U4 |  |  |  |  |  |  |  |  | 89 |  | 117 | 126 |  |  |  |
| run-jump t18 | U |  |  |  |  |  |  |  |  |  | 104 |  |  |  |  |  |
| run-jump t18 | D1 | 17 | 26 |  | 46 | 56 | 67 | 81 | 99 |  |  |  |  |  |  |  |
| run-jump t18 | D2 | 17 |  |  |  |  | 69 | 79 | 92 | 106 | 124 |  |  |  |  |  |
| run-jump t18 | D3 | 17 |  |  |  |  |  |  | 93 | 107 | 122 | 139 |  |  |  |  |
| run-jump t18 | D4 | 17 |  |  |  |  |  |  | 100 | 113 |  | 145 | 164 |  |  |  |
| run-jump t18 | D | 17 |  |  |  |  |  |  | 110 | 121 |  | 155 | 175 |  |  |  |

### 2.10 Armed defender against a real throw, by response and timing (c5 R1, map box)
P0 armed, mid guard, at x 600; P1 runs 1 tick and throws at it from D px (P1 press = tick 2, release = tick 17,
the sword arrives about tick 33 at D 80, 43 at D 120, 54 at D 160, 70-77 at D 220). P0 starts its response on tick k.
Codes: B = deflected and P0 lives; R = deflected and then P1 died (reflect kill or P0's blade); K = P1 killed with no
deflection (P0 reached it during the wind-up); x = P0 died; . = sword missed. "idle" = P0 does nothing.

| D, aim (idle result) | best responses (k ranges) | everything else |
|---|---|---|
| 80 N (dies t33) | guard up k1-32; duck k1-33; stab up k1-70 (R15-16); jump B5-27; **jump forward R5-25** | stab mid/down, guard down, back off die |
| 80 D2 (lives) | guard up any; stab mid/up mostly B; jump forward R20-70 | duck/back off/guard down before k38 die |
| 80 U1 (dies t74) | back off k1-52; jump forward R25-68; jump B47-70 | all guards, stabs and duck die |
| 120 N (lives) | stab mid k1-38 B; jump forward R5-40; duck/back off from k44 B | guard up/down before k41 die |
| 120 D2 (dies t53) | stab down B1-50; guard down B1-53; back off k1-43 (miss); jump k23-51 (miss) | guard up, duck die |
| 120 U1 (dies t89) | duck k1-70 B (!); back off B1-39; jump forward R1-10, R31-70 | guards and stabs die |
| 160 N (lives) | guard down any; stab down B1-47; jump forward R11-52 | guard up before k55 dies |
| 160 D2 (dies t73) | guard down / stab down any k; back off k1-69 (miss); jump k43-70 (miss) | others die |
| 160 U1 (dies t101) | jump forward R1-23, R47-63 | guards, stabs, duck die |
| 220 N (dies t77) | guard down / stab down any; back off any (miss); jump k48-70 | mid/up die |
| 220 D2 (lives, stops short) | anything | - |
| 220 U1 (dies t70) | guard up k1-69; stab up B1-46; jump forward R1-29 | others die |

- The guard that blocks is the one whose window matches the sword's height on arrival (b3: high -9..-1, mid -4..+4,
  low +1..+6), not the aim name: a neutral throw arrives mid-high at 80 px (up blocks), low at 160-220 (down blocks).
- **Jump forward is the universal answer**: an armed jump toward the thrower deflects almost every throw at almost
  every distance and then kills the (now unarmed) thrower: R ranges of 20-60 ticks. Jumping in place only blocks.
- A stab blocks with the mid window during all its phases (b3); stab up/down use the high/low windows.
- Ducking only saves against throws arriving above its 9 px box (N at 80, U1 descending at 120).

### 2.11 Throw exchanges (c5 X, both press on the same tick, P0 right, P1 left)
| P0 vs P1 | 80 | 100 | 120 | 160 | 200 | 260 | 320 |
|---|---|---|---|---|---|---|---|
| N vs N | both die (t39) | P1 dies | both die | P0 dies | both live | both live | both live |
| N vs U1 | P1 dies t33 | P1 | P1 | P1 t54 | P1 t67 | P0 t81 | P0 t102 |
| U1 vs U1 | both live | P0 t71 | P0 t112 | both t73 | both live | P1 t121 | both live |
| D2 vs N | both live (the swords meet and stop each other) at every distance |
| N vs D (lob) | P1 dies t33 ... t67 up to 200 px | | | | | P0 t136 at 260 | both live |
- Same-tick N vs N is decided by the p0/p1 vy asymmetry (2.2) and by the swords colliding (2.6): unpredictable for
  a designer, avoid it. At 160 px, a throw pressed 1 to 12 ticks earlier always wins (c5 X2).
- A flat throw beats a lob up to 200 px (it arrives first, the lobber is still in wind-up/recovery).

### 2.12 What a blocked sword does next (c5 B)
- After a mid-guard block the sword reverses at 0.35x and comes to rest **between the two players**, 24..53 px in
  front of the blocker (N at 120 px: rests 53 px in front; N at 160: 24 px; D2 at 80: 47; D2 at 100: 28).
- It does not reach the thrower at these distances (reflect kills need the blocker to be close or jumping, 2.10).
- The unarmed thrower cannot air-catch it: jumping in place or backward never takes it; running/jumping toward it
  runs onto the blocker's blade (X) except one case: D2 blocked at 80 px, jump toward at press+23..37 catches it.
  The re-arm route is a slide pickup once it lies (2.13), but the blocker stands next to it.

### 2.13 Throwing twice: re-arm loops (c6 L, ENV=flat; first press tick 2, release 17)
| route to the 2nd sword | re-armed (tick) | 2nd release (tick) | gap between releases |
|---|---|---|---|
| spare lying sword 16 px ahead, slide pickup | 38 | 72 | **55** |
| 16 px, walk + duck pickup | 45 | 76 | 59 |
| 30 px slide / duck | 48 / 49 | 75 / 83 | 58 / 66 |
| 40 px slide / duck | 52 / 53 | 81 / 87 | 64 / 70 |
| 60 px | 60 / 67 | 91 / 98 | 74 / 81 |
| 80 px | 68 / 75 | 99 / 106 | 82 / 89 |
| 120 px | 85 / 91 | 115 / 122 | 98 / 105 |
| 160 px | 100 / 107 | 131 / 138 | 114 / 121 |
| your own sword (stand N, wait until it lies, ~226 px) | 183 / 185 | ~213 (2nd press 198 / 204) | ~196 |
- The slide always beats walk+duck by 6-8 ticks; after the pickup the next throw needs the run state (slide lock
  ends, then direction, then attack): about 15 ticks from pickup to the 2nd press.
- Fastest possible double throw on flat ground: 55 ticks between releases (sword 16 px ahead). Catching the
  opponent's throw in the air and throwing it back (volley, verified_pickups 3.3) is faster: 1 + 15 ticks.
- Wall return (c5 L): with the wall 70 px ahead the late band catches the rebound on the jump's landing tick
  (press+67..73); the catch then counts as a ground pickup, so the next throw needs a run start (not an air throw).
- After a stab (tap on tick 1), right held: attack presses on ticks 2..25 give no throw at all (they are eaten by
  the stab); a press on tick 26 or later starts the wind-up that same tick (c5 S1).

### 2.14 Room border, clinging targets (c7, c5 C)
- A flying sword is freed the moment its x leaves the active room (x < 528 or >= 1056 here), with no leader, P0
  leader or P1 leader alike (c7). A throw can never cross into the next room, and a sword thrown at the border is
  lost (the thrower must re-arm elsewhere).
- Clinging target (right wall, feet 24 px above the floor): from 100 px only U1 kills (t39 from the press); U2
  rebounds off the wall and kills the thrower; N, U3, D2, D pass under or over it. From 160 and 220 px nothing
  standard hits it (U2/U3 kill the thrower at 160). A clinging player is a hard target.

### 2.15 One-tile window (c8, map `maps/window`: wall x 880..896, hole 16..32 px above the floor)
Unarmed target at x 920 (24 px behind the wall) / 960 (64 px). Thrower x ranges that kill (kill tick from press):
- target 920: stand U1 684..708 (67-72); stand D3 764..804 (54-71); jump t10 N 812..832 (35-39, fastest);
  jump t2 N 712..732 (59-64); jump t14 U1 792..812 (41-45); run U1 660..684 (67-71); stand U2/U3 at 840..860 (30-36,
  the lob drops just past the hole).
- target 960: stand D3 764..844 (80 px wide, 54-93); jump t10 N 796..860 (37-60); jump t14 U1 776..852 (41-66);
  jump t18 U2 768..844 (44-71); stand U1 668..712 and 808..820.
- Full lists: `v2/out/c8_window.notes`.

### 2.16 Demo scripts (`<scratch>/lab/things/tech/`, all PASS)
`run_flat.lua` (ENV=flat): ground_throw, air_throw, throw_feint, ground_lob, guard_block, jump_reflect, rearm_double,
respawn_immune, ref1_far_lob. `run_box.lua` (MAP=maps/box): self_ricochet, wall_return, ref3_bank.
`run_window.lua` (MAP=maps/window): ref2_window. Each prints `PASS|FAIL <name>: <detail>`; helpers in `tk.lua`.

### 2.17 How a mod can tell
Throw start: state 4 on the press tick; release: a new type-2 thing 15 ticks later near the hand and has_sword 0.
Bounce: sign change of the sword's vx (wall) or vy (floor/ceiling) with |v| scaled by 0.5 / 0.75. Block: the sword's
velocity reverses at 0.35x while the target stays alive. Self-catch / pickup: has_sword 0->1 and the loose sword
disappears. Bank kill: the victim dies with the sword's vx pointing toward the thrower. Lethal: speed^2 >= 0.5.

## 3. Frame data and constants
| item | value |
|---|---|
| release | press + 15 (+16 for a press on a running jump's jump tick) |
| hold needed | attack held on press+6..+14 |
| thrower state | 4 for 30 ticks from the press (code: 14 recovery ticks after the release) |
| sword gravity | 0.075 px/tick^2; no air drag |
| floor bounce | vy x -0.5 (0 if < 0.3), vx x0.75 per contact tick |
| lethal speed | >= 0.707 px/tick |
| kill box | x +-6 armed / +-4 unarmed; dy -9..+6 (duck -3..+6, lunge -7..+6) |
| block windows | mid -4..+4, high -9..-1, low +1..+6 |
| deflect | 0.35 x speed, blocker pushed +0.5 x sword vx |
| tile contact point | (x, y-6) of the sword; lies at floor top + 6 |
| wall bounce | vx x -0.5, vy kept |
| sword-sword | contact within 8 px, needs one speed^2 >= 2; velocities swapped and halved |
| room border | sword freed on leaving the active room |
| respawn immunity | respawn +2..+13 |
| mine | fuse 44 ticks; relaunch vy -3.56; blast: 12 px 4.8, 20 px 3.4, 30 px 2.3 px/tick, 40 px none |
| fastest double throw | 55 ticks between releases |
| highest point | 240 px (wall jump +2, full up); standing full up 179 px |

## 4. Myths and negative results
- "Holding attack while running throws" is incomplete: it needs the direction on the press tick, and fencing range
  stops it from stance. Releasing the direction after the press does not cancel.
- Run speed barely matters (+0.42 px/tick at most: a run throw flies the same arc about 12-25 px further).
- A ground full-down throw does not go down: it lobs (45 deg, apex 44 px, lands 175 px).
- Ducking does not block, and it only dodges throws that pass over its 9 px box.
- Punch/kick do not deflect swords.
- **Swords never stick** in walls, floors or ceilings: every surface bounces them (walls x-0.5, floors/ceilings
  y-0.5 and x0.75). There is no "pick a sword out of a wall": a sword that hits a wall falls to the floor below it
  and is picked up there like any lying sword (duck or slide, verified_pickups).
- A one-way `!` platform is solid for swords from below and from the side.
- A sword cannot be thrown into the next room: it is freed at the active room's edge (c7).
- A flying sword does not move a lying sword, and a lying sword does not stop a flying one.
- Respawn invulnerability does protect from swords (unlike poking 0x7C by hand): 13 ticks.
- A blocked sword is rarely a reflect kill when you stand still; the kill comes from jumping forward (2.10).
- Self-catch on flat ground: impossible (pickups); off a wall: possible (2.7).

## 5. Challenge ideas (room sizes in tiles of 16 px; times in ticks at 60/s; "press" = first attack press)
1. **Three-target gallery** (flat 33x7 room): unarmed dummies at 8, 14 and 21 tiles from the start mark; a spare
   sword lies 1 tile ahead of each throwing mark. Aims: N (kills 8-224 px: tile 8 = 128 px, dies press+41..45),
   then slide-pickup and D (ground lob) or U1 for tile 21 (336 px, U1 band 208-392). Best time about
   17 + 55 + 55 + 95 = ~220 ticks (two re-arm loops at 55 ticks, last flight ~95).
2. **Far lob** (= reference shot 1, flat 33x7): one dummy 300 px (19 tiles) away, one sword, one throw. Only U1
   (up on the LAST wind-up tick) or U2+ from a jump hit it; par press+94. Medal: gold = first try.
3. **Window shot** (= reference shot 2, map `maps/window`): wall at tile 22 with a one-tile hole 1 tile above the
   floor, dummy 2.5 tiles behind it. Solutions: stand at x 684..708 and aim U1 (24 px wide, press+67..72); stand
   at x 780..804 and lob D3 (down on the last 3 wind-up ticks, press+54..61); jump tick 10 neutral from 812..832
   (press+35..39, fastest). Gold = under 45 ticks from the first press (needs the jump shot).
4. **Bank shot** (= reference shot 3, map `maps/box`, 33x7 closed): a guarding dummy 1 tile from the right wall
   blocks every direct throw. From 10 tiles: jump, attack on jump tick 2, neutral: kills from behind at press+61.
   Alternatives: stand U1 from 160 px (press+67). Gold under 65 ticks.
5. **Wall return** (map box): throw at the wall from 70 px, jump on press+32..39, catch your own sword; or walk at
   the wall from 100 px and jump on press+21..36 (16-tick window). Chain: catch, run, throw at a dummy behind you.
6. **Deflect drill** (flat): an AI throws neutral from 80/120/160/220 px at random; the player must survive using
   the guard that matches the arrival height (up at 80, mid-stab at 120, down at 160-220), 5 in a row.
7. **Jump-forward punish** (flat): the AI throws from 80-160 px; kill it with an armed jump forward started in the
   R band (80 px: tick 5-25 after its press; 120 px: 5-40; 160 px: 11-52).
8. **Low ceiling alley** (lanes map, 1-tile tunnel 20 tiles long): every aim becomes a floor skimmer that kills
   8-148 px; dummies at 5 and 9 tiles: one throw each with a re-arm between.
9. **Mine fountain** (hazards): drop a sword on a mine (any floor bounce > 0.3 on it); 44 ticks later it is launched
   straight up (vy -3.56, lethal) and repeats every 141-147 ticks. A lying sword 12-20 px from the mine is fired
   sideways at 3.3-4.5 px/tick and kills a dummy about 150 px away (mine launcher).
10. **Shoot it down** (flat): the AI lobs (U1) from 260 px; throw neutral to hit its sword in the air (swords collide
    within 8 px: the faster one stops dead, 2.6).

## 6. Coverage (what was swept, with ranges, and what was not)
| mechanic | swept | not swept |
|---|---|---|
| throw rule / inputs | run length 1-30, press tick vs jump phase 1-36, release tick 1-15, re-press gap, direction on/after press, stance lead, fencing gap 12-400, facing, p0 and p1 (b1) | throws out of hitstop, out of a parry/clash |
| aim | all 11 aims x 75 performer states (stand, run 1-40, back, standing/running jump ticks 1-36, fall, cling, wall jump, slide, duck, landing -1..+2) (b2, c3) | aim changes mid wind-up beyond "last 5 ticks count" (predecessor B1) |
| trajectories / kill ranges | 14 performer states x 11 aims, positions every 16 px, kill bands for targets on the floor and on ledges +16/+32/+48, in open sky, a 7-tile room, and 1/2/3-tile ceilings (c3, c4) | ledges drawn as real tiles (computed from the free trajectory), targets below the thrower (pits) |
| surfaces | wall speeds 0.8-8, floor vy 0.3-6, ceilings, block corners +-4 px, pillar heights, one-way platform each side, water, spikes, mine (drop, skid, low drop, launcher 12-40 px), corpse, other swords (head-on, offsets 0-10 px, speeds 0.5-5, crossing, overtaking), lying sword (c1, c2) | spike ball vs sword, chandeliers, `E` tiles, goal tiles, high water `W` |
| target response | 9 armed responses x response tick 1-70 x 4 distances x 3 aims (c5 R1); hit box dy -12..+12 x target state (b3); 8 target states x 13 throws x 12 distances, p0 and p1 (b4) | slide under a throw (armed slide = no slide), responses of an unarmed target other than catch (pickups) |
| bounces vs thrower | 13 throws x 11 wall distances; self-catch k 16-110 x 13 distances x 2 holds (b5, c2) | ceiling rebounds onto the thrower |
| bank shots | 17 throws x 4 gaps x 3 distances x 4 target guards (c2) | bank off a ceiling, off a pillar |
| exchange | 6 aim pairs x 7 distances, offsets 0..+12 (c5 X) | negative offsets (script bug), jump vs ground exchanges |
| re-arm | spare sword 16-160 px, slide vs duck, own sword, wall return (c6, c5) | pickup tiles in ENV=swords, catch-and-return (in verified_pickups) |
| border / respawn | border both sides x 3 leader states (c7); respawn front/back/above x arrival -2..+30 (c2 R) | throwing from inside the end room |
| environments run | flat (ENV), box, sky, surf, lanes, window maps | ENV walls/shafts/ledges/pits/hazards as such (their features are covered by surf/lanes/window), built-in maps |

## 7. Cross-game hypotheses (projectiles)
- XG-SWD-7 (stab deflects a throw): **confirmed**, stab blocks with the mid window in all phases; a stab is not
  better than a held guard of the right height (2.10).
- XG-THR-2 (glide toss / momentum throw): **partly**: player velocity adds to the sword (2.2), but brakes during the
  wind-up leave at most +0.42 from a run; the fastest swords come from wall-jump and falling down-throws
  (vy up to +7.3, speed ~8 px/tick) (c3).
- XG-THR-4 (catch-return): see verified_pickups 3.3 (volley: air throw starts the tick after the catch). A catch on
  the landing tick (wall return late band) is a ground pickup and needs a run start for the next throw (2.13).
- XG-THR-5 (Z-drop / plant a sword): full down from a jump at the apex lands the sword 12-16 px ahead on release+1
  and it stays lethal to 350-370 px of skidding (c3 sjump18 D); from the ground it lobs instead. Not a drop.
- XG-THR-6 (two-shot vs catcher): the fastest second throw is 55 ticks later on the ground (2.13), so two-shot
  pressure is not possible without the catch-volley.

## 8. Open questions and lab problems
- Negative offsets of the throw exchange (P1 earlier) were mis-scripted (c5 X2): the o > 0 half is valid.
- Throws as P1 for every aim (p0/p1 vy asymmetry measured only for neutral): edge cells flip (b4).
- `lab.place` followed by only 5 settle ticks left a player still falling at x 1000 in ENV=flat (dbg_border): use
  10+ ticks.
- Not measured: spike ball vs sword, throwing down a shaft or across a pit (code: a sword below the map is freed),
  ceilings bouncing a sword back onto the thrower, the natural walk-off throw (ledge), throws during hitstop.
- Lab: b5's front/back detection and W5 setup were wrong (replaced by c2); H1-H3 in c1 hit the map (redone in c2).
