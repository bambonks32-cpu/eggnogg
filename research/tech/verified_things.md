# Verified: thrown swords (EGGNOGG+) -- PARTIAL (session stopped; continue from lab/things/NOTES.md)

Author: thrown-swords agent, instance 4. Scripts: `<scratch>/lab/things/v2/` (helpers `tl.lua`, wrapper `run.sh`,
outputs `v2/out/*.notes`). The predecessor's scripts are `<scratch>/lab/things/build/t2..t5` (their notes sit next to them).
Everything below was measured in the real game unless marked "code only" or "not tested yet".
Coordinates: x points right, y points DOWN (screen). "dy" = sword y minus target feet y (negative = higher).
The thrower faces right unless said. "Press" = the tick attack is pressed.

## 1. Summary table

| Technique | Effect | Input | Window (ticks) | Diff | Use (fight/speedrun) | Status |
|---|---|---|---|---|---|---|
| Ground throw | sword leaves 15 ticks after the press | run (direction held on the press tick), attack held | attack held press+6..+14 | 1 | 5/1 | confirmed |
| Air throw | the same, from any airborne tick | attack while airborne, held | the same; no direction needed | 1 | 5/1 | confirmed |
| Throw feint (fleche) | wind-up becomes the fleche/stab | let go of attack on press+6..+14 (or tap) | fleche starts on tick max(6, release tick) | 1 | 4/1 | confirmed |
| Late re-press | tap, let go, press again: still a throw | re-press by press+6 | gap ends by +6 | 2 | 2/1 | confirmed |
| Throw from stance | needs the direction held 1+ tick before attack | dir, then attack | dir lead >= 1 tick | 1 | 4/1 | confirmed |
| Fencing-range lock | no throw from stance near a facing opponent | - | opponent facing you within 57 px | - | 3/0 | confirmed |
| Turn-around throw | facing away from the opponent, the held direction picks the throw side | dir + attack | press tick | 2 | 3/1 | confirmed |
| Aim | 11 discrete angles; only the last 5 wind-up ticks count | up/down held on press+10..+14 | 1 held tick per aim step | 2 | 5/1 | confirmed |
| Ground lob (full down) | full down on the ground bounces at once: a 45 deg lob | down held 3+ of the last ticks | - | 2 | 3/1 | confirmed |
| Wall-cling throw | thrower kicks off the wall at vx 3.0 | attack while clinging | - | 3 | 3/2 | confirmed (launch only) |
| Throw block | a guard at the right height deflects the sword at 0.35x speed | face the sword, guard height | see section 3 | 3 | 5/0 | confirmed |
| Reflect kill | the deflected sword kills the thrower | - | seen at 40-90 px | 4 | 3/0 | seen in matrix, not swept |
| Self-ricochet kill | your own sword kills you off a wall | throw at a wall | script ready (b5), not run | - | - | code + predecessor (A3c, A7) |
| Air catch | an unarmed jumper catches a flying sword | jump; vx 0 or moving toward it | see crossgame report | 3 | 4/1 | partly (neighbour) |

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

## 4. Myths and negative results
- "Holding attack while running throws" is incomplete: it needs the direction on the press tick, and fencing range
  stops it from stance. Releasing the direction after the press does not cancel.
- Run speed barely matters (at most +0.42 px/tick).
- A ground full-down throw does not go down: it lobs.
- Ducking does not block, and it only dodges throws that pass over its 9 px box.
- Punch/kick do not deflect swords.

## 5. Challenge ideas
- Target shooting: dummies at 70 / 150 / 300 px, one throw each (neutral / D2 skip / up lob).
- Guard drill: block 5 incoming swords at random heights by matching the guard (high / mid / low).
- Duck the throw: survive 3 neutral throws from 80 px by ducking.
- Feint: make the dummy block high with a feint stab, then throw low.
- Lob over the guard: hit a guarding dummy that blocks every flat throw.

## 6. Open questions / not tested yet
- Wall bounces, self-ricochet, catching your own rebound, ricochets into a guard's back, ceiling and corner bounces:
  script `v2/b5_bounce.lua` (map `maps/box`) is written but was NOT run.
- Room borders (swords freed on leaving the active room), sword vs sword, sword vs spike ball, sword onto a mine,
  ENV=walls/ceilings/shafts/ledges/pits/hazards runs, the natural walk-off throw, the slide-pickup loop: not tested yet.
- Real respawn invulnerability vs thrown swords; the reflect-kill window sweep; the p0/p1 vy asymmetry at every aim.
- Target-practice table (distance 50..400 x height -64..+64): not built yet. Plan: record trajectories on `maps/sky`
  with the launch table above and apply the kill box; spot-check in game.
- Coverage so far: rule sweeps on flat ground (both players); launch vectors from 75 performer states x 11 aims on
  the open map; hit box on flat ground; the real-throw matrix on flat ground only.
