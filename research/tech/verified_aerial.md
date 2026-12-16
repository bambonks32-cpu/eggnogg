# Verified aerial combat (EGGNOGG+): COMPLETE (session 2 of the aerial agent, instance 9; sections 7-14, 21 new summary rows, demos 24/24 WORK)

Author: aerial agent, instance 14. Scripts: `lab/aerial/aNN_*.lua`, outputs `lab/aerial/out_aNN_*.txt`,
extracted tables `a04_tables.txt`, `a08_tables.txt`, `a10_tables.txt` (a10 may be incomplete). Helpers: `common.lua`
(copied from the sword agent), `common2.lua` (trial classifier `A.trial`, defender behaviours `A.def`).
Everything below was measured in the real game through the lab unless it is marked "code only". Tick 1 is the jump
press tick. A standing jump from flat floor is airborne on ticks 1..36 and lands on tick 37; the apex is at ticks
18-19, with the feet 23.85 px up. "gap" means p1.x - p0.x at the jump press; p0 jumps right toward p1, who faces left.
Cell codes in the tables: K = p1 dies, X = p0 dies, T = both die on the same tick, k/x = both die (the first letter is
who died first), a digit = HP lost by p1 / 12.5 (2 = one 25-damage kick), - = p0 lost HP, t = both lost HP, S = p1
squashed by a head bounce, s = p0 squashed, b = block, d = p1 disarmed, D = p0 disarmed, ' = the outcome came after p0 landed,
. = nothing happened.

## 1. Summary table

| Technique | Effect | Input | Window | Diff | Use (fight) | Status |
|---|---|---|---|---|---|---|
| Air fleche (armed air attack) | 23-tick stab from the air | tap attack while airborne (hold <=6) | stab starts at press+6; tap must come >=7 ticks before landing | 2 | 5 | confirmed |
| Air throw | throws the sword from the air | hold attack 15+ ticks | released at press+15 | 2 | 3 | confirmed (frame data); close-range kill table not finished |
| Air kick (unarmed) | hit active until landing, 25 dmg, **disarms an armed target** | attack while airborne | hit flag from press+1 to landing | 1 | 5 | confirmed |
| Kick-hop | 33 px forward hop | air kick <=4 ticks before landing | landing 1-4 ticks after press | 3 | 2 | confirmed |
| Passive blade jump-in | a held sword kills on contact with no press | jump toward armed/unarmed with the sword out | gap 50-56 (standing jump vs mid guard) | 2 | 4 | confirmed |
| Head bounce / squash | vy -2.0, victim locked 15 ticks | fall onto the head | abs(dx) <= 8 px, feet >= 12 px above | 2 | 4 | confirmed |
| Pogo lock | infinite re-squash, victim locked 60% of the time | stay over the head (steer, 4 px tolerance is enough) | period 25 ticks | 3 | 4 | confirmed |
| Pogo kill (armed) | air fleche on a squashed victim | bounce 4-6 px in front, fleche 13..21 ticks after the bounce | see 2.4 | 4 | 4 | confirmed |
| Anti-air: high guard | blocks the air fleche, kills an unarmed kicker | hold up before the hit | up held by tick ~28-30 of the enemy jump | 1 | 5 | confirmed |
| Air vs air | the earlier jumper wins | jump earlier | d >= 4 ticks earlier at gap 30-50 | 2 | 4 | confirmed (flat ground only) |
| Bounce window | the head bounce needs the feet to cross a band 12 px above the victim's feet at dx 0, narrowing to ~9.7 px at dx 7; at fast falls the 3.14 px/tick step can skip it | fall onto the head | dx 0-2: ~90% of drop heights bounce, dx 4: ~75%, dx 6: ~45%, dx 7: ~28%, dx 8: only drops < 20 px | 2 | 3 | confirmed (s2 7.1) |
| Fall height does not matter | bounce vy -1.85 (after the tick), kick 25 dmg + stun 27/30, kill or not: same from 14 to 160 px | - | - | - | - | confirmed (s2 7.1) |
| Kick dive | the air kick has no fall-speed cap (+0.15/tick to 7.5) and no air control (vx x0.975) | attack in a long fall | hits while contact speed <= ~6 px/t; pressed earlier it passes through the target | 2 | 3 | confirmed (s2 7.2) |
| Bounce resets wall jumps | a head bounce sets the wall-jump count to 0 | bounce | always | 1 | 2 | confirmed (s2 7.3) |
| Head-step climb | bounce off a partner/opponent who is jumping next to a wall, then 3 wall jumps: feet 92 px up (one wall alone: 72) | see 7.3 | partner jumps 0-12 ticks before the bounce | 4 | 1 (speed/co-op 4) | confirmed (height); landing on a 5-tile top not yet run |
| Mid-air bounce | you can bounce off a jumping opponent's head in the air (he is not squashed by it) | fall onto a rising/falling head | his jump 1..33 ticks before contact | 3 | 2 | confirmed (s2 7.4, demo d12) |
| Kick ring-out | an air kick pushes the victim 22-37 px: a victim within 20 px (28 for late kicks) of a pit or water edge dies | air kick toward the hazard | gap 40-56, kick k 13-25 | 2 | 5 | confirmed (s2 9.1) |
| Kick onto a mine | the push lights a mine behind the victim; blast kills him (and you if he was within ~8 px of it) | air kick toward the mine | victim 8-28 px from the mine | 2 | 4 | confirmed (s2 9.1) |
| Air attacks kill your momentum | an air fleche or air kick stops air control: a running jump with an attack falls short (48 px pit: always falls with the fleche) | - | - | - | - | confirmed (trap, s2 9.3) |
| Cling throw | holding attack 16+ while hanging throws from the wall: kills a HIGH guard 56-112 px away | hang, hold attack | D 24 and 56-112 | 2 | 4 | confirmed (s2 8.1) |
| Wall-launch attacks | after wall jump 1/2/3 the kill bands shift (later launches are lower and shorter) | wj, then attack | see 8.2 | 3 | 3 | confirmed |
| 1-tile ceiling | jump capped at 15.7 px, lands t25; air stabs near the ceiling recoil off it; kick still works | jump under a 16 px ceiling | - | 2 | 2 | confirmed (s2 8.3) |
| Pinned double kick | in a 1-tile shaft a falling air kick hits twice (50 dmg) | kick into a pinned victim | k 13-31 of an 80 px drop | 3 | 2 | confirmed (s2 8.4) |
| Landing stab / landing buffers | armed: stab on the landing tick; jump buffered 9 ticks -> airborne L+1; after an air attack the attack press is lost, the jump kept | see 10.1 | attack: exactly L; jump: L-9..L | 3 | 4 | confirmed (s2 10.1) |
| Kick loop | air kick, buffered re-jump on landing, kick 12-15 ticks later: true combo, 4 kicks kill an idle unarmed victim | 10.2 | re-jump L-9..L, kick q 12-15 | 3 | 4 | confirmed (escapable by punch / up) |
| Air steal | kick disarms, the kicker re-jumps, catches the sword in the air 12 ticks later and his tip kills | 10.2 | as the kick loop | 3 | 5 | confirmed |
| Empty jump low | jump without attacking, low stab on landing: kills a high guard 30-40 px away | 10.4 | landing -2..+10 | 2 | 4 | confirmed |
| Air cross-up | jump over, hold back, tap attack: the air stab turns and kills mid/unarmed | 10.5 | back from jump+18..26, attack jump+18..28 | 3 | 3 | confirmed (session 1 data a10) |
| Bounce on the invulnerable | a just-respawned opponent can be squashed (no damage) | fall on the head | his 15 invulnerable ticks | 2 | 2 | confirmed (poked 0x7C) |
| Same-tick jump: armed wins | both jump and attack on the same tick: armed beats unarmed 96/112, armed vs armed never kills | - | - | - | 3 | confirmed |
| Late jump over a long throw | at 200 px a standing player dies to a mid jump-throw; jumping 12-16 ticks after the release catches it (unarmed), 17+ clears it | jump | release+12..+30 | 3 | 3 | confirmed |

## 2. Techniques

### 2.1 What comes out in the air (a01_trace, a02_frames, a02b_frames)
- **Armed: attack in the air = throw wind-up** (state 0x427000, sprite 16). A tap, or a hold of 1..6 ticks, becomes a
  stab on wind-up tick 7 (press+6). A hold of r = 7..14 ticks gives the stab at press+r. A hold of 15 or more throws the sword at press+15.
  The stab lasts exactly 23 ticks (flag 0x10 the whole time, retract flag 0x04 on the last 7). It does not change
  velocity: vx keeps decaying x0.975 if you were moving, and gravity is unchanged. **Landing does not end it**. If the stab would
  start on or after the landing tick, it becomes a ground lunge stab (~39 px). The tip sits 13-23 px ahead of the feet at
  feet height (+-5 px with up/down aim held).
- **Unarmed: attack in the air = air kick** (state 0x424680, sprite 18). Flags 0x82 on the press tick; the hit flag 0x20 is on from
  press+1 until landing; retract 0x04 from press+21. The kick ends on the landing tick, going straight to stance with no landing lag.
  Kick-hop: landing 1..4 ticks after the press gives a 33 px forward hop, and the kick lasts until press+23.
- **The held direction never changes which move comes out.** Forward/back only drift; up/down only aim the blade. Facing away
  and holding toward the opponent turns you through air control. Holding down on the jump tick ducks instead of jumping.
- The passive-blade flag 0x400 is on in stance and in jump, and **off during the throw wind-up** (the first 6 ticks of every armed air attack).

### 2.2 Passive blade (a04, a06)
A held sword kills the opponent whose body touches its tip, with no press and with no attack state needed (check_hits flag 0x400;
the radius is 6 when the holder is airborne and 4 when grounded, code only). Standing jump with no attack vs an armed mid guard: S (head
bounce) at gap 38-44, **defender dies at gap 50-56** (the jumper's falling tip), **jumper dies at gap 62** (the defender's tip). A high
guard kills a jumper falling onto it at gap 50. Falling exactly onto the head never touches the tip.

### 2.3 Jump-ins vs a grounded opponent (a04_jumpin; full tables in `lab/aerial/a04_tables.txt`)
Standing jump, toward-drift, armed jumper, air fleche tapped at jump tick k:
- vs **mid guard**: kills at k 17-27 from gap 44-62 (the stab starts while falling, at ticks 23-33). The same press from 20-38 px
  is blocked. Rising stabs (k 9-15) at gap 26-38 get the **jumper** killed by the defender's tip (no passive blade during the wind-up).
- vs **high guard**: almost never kills; mostly blocks or X. **The high guard is the best defence against armed jump-ins.**
- vs **low guard / duck / unarmed**: kills across most of the range (k 17-31, gap 44-74; k 1-5 at gap 14-26).
- Running jump (gap at the jump = row + 9.3 armed / + 12.3 unarmed): similar pattern, shifted.
Unarmed jumper, air kick:
- vs an armed opponent at any guard: **kick at k 13-31 from gap 32-62 deals 25 and disarms the defender, who is then stunned (U)**.
  Early kicks (k 1-11) meet the blade at body height and the kicker dies. With no attack you die to mid/hi guards above gap 50.
- vs unarmed: 25 damage band at k 13-31. Late kicks into an idle unarmed opponent's front come out "b" (blocked; no damage, push).

### 2.4 Head bounce and pogo (a05_bounce, a07_pogo)
- Needs abs(dx) <= 8 and feet >= 12 px above the victim's feet. Bouncer vy = -2.0 (vx kept). Victim: duck state, sprite 35, 15 ticks, no
  damage, armed or not, any guard.
- Pogo: dx = 0, or steering toward the victim while in the air (4 px tolerance is enough): bounces forever, period 25, victim squashed
  345/600 ticks. Without steering at dx 4-8: one bounce only.
- Victim: presses on squash ticks 6..15 fire on the exit tick (buffer); presses on ticks 1..5 are lost. Escapes: hold any direction (out
  after 2 bounces), a buffered punch (after 1), a buffered jump (after 3). Ducking keeps you locked.
- Unarmed kick 6..25 ticks after a bounce on the victim below: 25 damage + disarm (vs a high guard: disarm only).
- Armed pogo kill: bounce at dx -4..-6 (on the victim's front side). An air fleche 13..21 ticks after the bounce kills a mid guard (23..26 vs high).
  Straight above, the forward stab misses.

### 2.5 Anti-air (a08_antiair; tables in `a08_tables.txt`; s = the defender's reaction tick relative to the enemy's jump press)
- vs air fleche (standing jump, gap 50, k19): the defender survives by **guard high held from s <= 30** (block), **duck by s <= 32**,
  **walk back by s <= 24**. The defender kills by **high stab at s 26-32** or **jump forward at s 4-14** (passive tip in the air).
  A low guard or doing nothing dies.
- vs unarmed air kick (gap 44, k15): **guard high from s <= 28 kills the kicker**. High stab s <= 6 kills, jump forward s <= 2 kills,
  jump+fleche s 0-12 kills. Otherwise the kick lands and disarms (2d).
- vs head-bounce jump-in (unarmed, gap 40): a high or mid stab s ~ -4..4, or a jump at s <= 24, kills the jumper.

### 2.6 Air vs air (a09_airair, both jumping toward each other, p1 jumps d ticks after p0)
- Armed, both fleche k8: at gap 30-50 **the earlier jumper wins** (d >= 4: p0 wins; d <= -8: p1 wins). d = 0 is a block (symmetric:
  no player-order bias seen). Gap >= 60: nothing.
- Unarmed, both kick k8: the earlier jumper scores 25; trades near d = 0.
- Unarmed kick vs armed in the air: the kicker wins (25 + disarm) when the armed player jumps later (d >= 4) at gap 30-50.
- Mid-air head bounces happen at gap 90-100 (one jumper lands on the other in the air).

## 3. Frame data
| move | startup | active | total | ends on |
|---|---|---|---|---|
| air fleche | 6 (wind-up, no passive blade) | 23 (0x10), last 7 retract | 29 from press | timer only (not landing) |
| air throw | release at 15 | - | 30 | lands -> run |
| air kick | 1 | until landing or 44 | - | landing (no lag) |
| kick-hop | landing <= 4 after press | to press+23 | - | timer |
| head bounce | - | - | victim locked 15 | - |

## 4. Myths / negative results
- Up/down/forward/back in the air do not change which attack comes out.
- The air fleche does not dive or stall.
- The passive blade never kills from directly above; the pogo victim is safe from a forward stab at dx 0.

## 5. Challenge ideas
- Pogo 10: keep a walking dummy squashed for 10 bounces (steer).
- High-guard wall: survive 5 scripted jump-ins (fleche and kick) using only guard height.
- Disarm from above: unarmed vs an armed dummy, take its sword with an air kick and kill it.
- Earlier jumper: dummy jumps at a random time; out-jump it and win the air exchange.

## 6. Session 1 coverage (see section 13 for what session 2 added)
Tested: flat ground only, p0 as the jumper (p1 only in the mirrored air-vs-air test), standing and running jumps.
Not tested yet: close-range air throws (a10_airthrow.lua was written and was running when stopped; results in
`out_a10_airthrow.txt` if the run finished), wall jump / wall cling attacks, drops from ledges/platforms, ceilings, pits
(ENV runs), landing follow-ups / buffering a ground attack through the landing, p1 as the jumper in a04/a08, defenders
mid-stab / mid-throw / running in a04, short-hop / fast-fall ideas, juggling.

# Part B: session 2 (instance 9)

Scripts `lab/aerial/a11..a19*.lua`, outputs `lab/aerial/out_<script>[@<map>].txt`. Helpers: `common3.lua` (runtime tiles on
`maps/blank24`, a 33x24 blank armed room, floor top y = 352, room x 528..1056; `G.trial` = the session-1 classifier with the
**RNG guard**: generator 0x496DA0 is put back before every tick, because frames drawn between ticks draw from it). Single-hazard
maps `maps/hzpit|hzwater|hzspikes|hzmine` (12 rows, hazard at x 656..704, mine at 672..688). `py/tsum.py` prints a table summary.
Same cell codes as Part A, plus: h = the victim died over the hazard, H = the attacker did, f/F = fell into a pit, m = a mine lit.
"k" in a column header = the tick of the attack press counted from the jump (or from leaving the ledge / from the launch).

## 7. Height and fall speed

### 7.1 Fall height changes nothing except whether the bounce happens (a11 A, a12 A)
- Dropped from 14 to 160 px onto a standing victim (unarmed, armed mid / high, ducking): **bounce vy is -1.85 after the bounce
  tick at every fall speed** (code sets -2.0, then gravity; session 1's -2.0 and the hazards agent's -1.85 are the same thing).
  The bounce top is 22-23 px above the victim's feet, a little below a plain jump's 23.85.
- **Air kick damage 25 at any height; stun 27 ticks (unarmed victim) or 30 (armed victim, who is also disarmed).** A high guard
  takes no damage but is still disarmed (bd). A kick straight down on an idle **unarmed** victim (dx 0) from 48 px or more is
  only a push (b); at dx 6 it hits. A forward air fleche from straight above (dx 0) never touches anyone; at dx 6 it is blocked
  by mid/high guards. Nothing (kill, damage, squash length 15) depends on fall height.
- **Bounce window (a12 A; 189 drop heights x 7 offsets):** the bounce fires on the first tick the feet are inside a band whose top
  is 12.0 px above the victim's feet at dx 0, 11.8 at dx 2, 11.3 at dx 4, 10.3 at dx 6, 9.7 at dx 7, and whose bottom is about
  9.15 px. At terminal speed (3.14 px/tick) the feet can step over a band this thin, so some drop heights miss:
  dx 0: misses at h = 50, 53, 72, 75, 94, 97 ... (period 22 px, about 1 height in 10); dx 4: about 1 in 4; dx 6: about 1 in 2;
  dx 7: 3 in 4; dx 8: only drops under 20 px bounce. A miss = the faller lands on the floor overlapping the victim, nothing happens.
- Slow falls (short hops, the top of a jump) never skip the band, so "fall onto the head" is reliable from a jump and unreliable
  from a long drop when not centred.
- Mod detection: attacker vy jumps from > 0 to exactly -1.85 while airborne; victim state duck with byte 0x88 = 2.
- Challenge: "Drop zone": fall from a 6-tile ledge onto a walking dummy's head; medal for a bounce.

### 7.2 Kick dive (a12 D, a13 A)
- In the air kick **gravity keeps adding 0.15/tick with no 3.14 cap** (free fall caps at 3.14): vy 4.35 after a 64 px fall,
  6.15 after 128 px, capped at 7.5 from about 190 px. The kick also has **no air control**: vx only decays x0.975 per tick, held
  directions do nothing. A kick pressed at the top of a 128 px fall lands at t42 instead of ~52.
- **Tunnelling:** the kick hits while its speed at contact is up to about 6 px/tick (hits seen at 3.2-6.0). Pressed too early in a
  long fall it passes through the target with no effect: from 80 px, kicks pressed 24+ ticks before reaching head height miss;
  from 120-200 px, 32+ ticks before. Ledge drops (a11 B): from a 2-tile ledge every kick timing works; from 8 tiles, walking off,
  kicks pressed 21-45 ticks after leaving hit and earlier ones miss; jumping off an 8-tile ledge, no kick timing hit at all.
- Use: a faster way down (lands ~20% sooner from high ledges) and a falling kick that arrives sooner than expected.
- Counterplay: an armed defender's high guard kills or disarms the kicker the same way as on flat ground (a11 B tables).
- Mod detection: state kick (sprite 18) with vy > 3.14.
- Challenge: "Dive": from the top of a tower, kick a dummy below; medal = the kick lands (press late enough).

### 7.3 Bounce resets wall jumps; head-step climb (a12 F, a13 C)
- A head bounce sets the wall-jump count (byte 0x90) to 0 (poked to 3 before the bounce, 0 right after).
- Victim standing next to a wall (7 px from its face), attacker dropped on the head, then 3 wall jumps (best of 770 timing combos):
  top 70.4 px (dropped from 30 px), 67.3 (from 60): no better than a plain jump + 3 wall jumps (72, walls report).
- **Victim jumping next to the wall:** jump 1 tick into the attacker's fall from 60 px: **top 92.3 px**; jump 12 ticks: 86.1.
  The bounce happens high (on the rising head) and gives 3 fresh wall jumps. One wall alone tops out at 72 px, so this reaches a
  5-tile (80 px) ledge height that no single player can climb on one wall. Best timings found: first wall jump 13 ticks after the
  bounce, then 18 and 14 ticks apart (hold toward the wall throughout). Whether the player can stand on a 5-tile top this way is
  not yet run (needs the top corner, see walls 2.12).
- Use: co-op or speedrun with a partner; in a fight, a jumping opponent next to a wall is a step.
- Mod detection: bounce (7.1) then byte 0x90 = 0 and new wall jumps (vx exactly +-2.0) in the same airtime.
- Challenge: "Stepladder": with a scripted jumping dummy at a wall, reach a ledge 5 tiles up.

### 7.4 Other things to bounce on (a12 C, a13 B)
- **Corpses: no bounce.** A dead player stays in its player slot (no separate thing) and its body is never a bounce target (drops
  of 16-48 px at dx -8..8, after a game-routine kill and after a stab kill).
- **Loose swords: no bounce**, and an unarmed player falling onto one does not pick it up.
- **Jumping opponent: bounce in mid-air.** p0 dropped from 80 px over p1, p1 jumps on tick j: for j 1-33 p0 bounces off p1's
  head while p1 is still airborne (vy -1.85 as usual). **This mid-air bounce does not squash the airborne p1** (demo d12: bounce
  t27, no squash); the S codes in a12 C for j 1-24 come from a second bounce after p1 has landed (pogo). In some cells (j 7-9,
  15, 19, 22, 25, 27, 30) the classifier saw p0 squashed instead (not traced). Armed or unarmed p1: identical.
- No bounce-jump: jump, up+jump or down pressed from 12 ticks before to 4 after the bounce changes nothing (vy -1.85, top 22.1).
  Attack pressed before the bounce turns it into a kick (no bounce: the kick hits instead).

## 8. Walls, ceilings, shafts, ledges

### 8.1 Attacks straight from a hang (a14 A, launch=cling; wall face at x 720, hang 23.7 px up, D = victim x - face)
| attack from the hang | kills / hits | attacker dies |
|---|---|---|
| tap attack, armed (throw state -> stab) | mid and low guard, unarmed: D 32-48 | high guard D 24-32 |
| down + tap, armed | same as tap | same |
| attack, unarmed (cling kick) | 25 + disarm at D 32-48 (any guard but high: high = disarm only) | mid guard at D 56 |
| **hold attack 16+, armed (cling throw)** | **high guard at D 24 and 56-112**; mid D 56+; unarmed 16-112 | D 32 and 48 vs high/mid |
The press tick does not matter (the hang waits). The cling throw is the long-range answer to a high guard parked under a wall.
Sliding (count 2, 10 ticks into the slide) gives the same pattern with more reach for the stab (D 16-48) and a throw that kills
mid guards at D 56-112 but kills the thrower at D 16-48.

### 8.2 Attacks after wall jump 1, 2 and 3 (a14 A, launch=wj1/wj2/wj3; hold away from the wall; k from the wall-jump tick)
- wj1 (vy -2.6): air fleche kills a low guard / unarmed at D 48-56 for k 1-11; vs mid it trades (T) at D 48; vs high it dies or
  is blocked. Air kick: 25 + disarm vs mid at D 64-80 for k 21-25 only; earlier kicks die to the tip (X at D 64-72).
- wj2 (vy -2.05) and wj3 (vy -1.68): the same bands move closer and later: wj3 kick hits mid guards at D 48-72 for k 11-25 (22
  cells, vs 8 for wj1); wj3 fleche kills low/unarmed at D 40-64. **A weaker (later) wall jump is the better attacking launch.**
- Head bounce off a wall jump: wj1 at D 32-40, wj2/wj3 at D 24-48. The passive tip kills at D 48-56 (wj1).
- Air throw after a wall jump kills most guards at D 64-112 (thrower dies at D 32-48).
Coverage: guards mid/high/low/unarmed, D 16-112 step 8, k 1-25 step 2; armed jumper only for fleche/throw, unarmed for kick.

### 8.3 Ceilings (a14b B)
- Ceilings 2 and 3 tiles high: every jump-in table (none / fleche / kick / throw vs mid / high / unarmed, gap 20-80, k 1-27) is
  **identical** to open floor. A jump never reaches 32 px.
- 1-tile ceiling (16 px clearance, as in walls 2.13): the jump is cut at 15.7 px, lands t25 (open: t37), covers ~ 2/3 the distance.
  - Passive blade / bounce: S at gap 20, **kill at gap 26-32** (open: 50-56), jumper dies at 38 (open: 62).
  - **Air fleche pressed k 3-13 recoils off the ceiling** (blade in the ceiling tile: block flag, no kill) at every gap. Only k
    13-15 kills a mid guard at gap 20-38; later presses land and become ground stabs.
  - Air kick: 25 + disarm vs mid at gap 20-38 for k 3-19 (35 cells, open: 30) and the kicker dies at 38+ late.
  - Air throw: the sword bounces off the ceiling; kills both ways (K55 X57 vs mid).
- "Faster overhead"? The cut jump lands 12 ticks sooner but at much shorter range; the kick band is about the same; the fleche
  is worse. No lower air stab exists (the stab height is fixed relative to the feet).
- Challenge: "Low roof": in a 1-tile tunnel, kill a mid-guard dummy with a jump-in (only the passive tip or the kick works).

### 8.4 Shafts (a14 C; victim at the bottom, attacker dropped 80 px into the shaft at dx)
- Width 1: no bounce-free spot: every drop with no attack squashes the victim (S at all dx). Air fleche is blocked by any guard
  except at a few cells (K 9 of 77 vs mid). **Air kick k 13-31 hits twice for 50 damage when dropping at dx 0..12 (victim pinned
  against the wall)**, 25 from the other side; early kicks (k 1-10) tunnel through (7.2).
- Width 2-3: fleche kills about half the cells; kick: 25 or 50 damage cells (2-tile: 49 double hits), high guard only disarmed.
- Shafts give the victim no escape from a pogo: in width 1 every landing is a bounce.

### 8.5 Ledges and platforms (a11 B; platform 2/4/8 tiles high, edge x 784, victim on the floor dx px past the edge)
- **The landing point decides everything.** Walking off (0.9 px/t glide) a 4-tile ledge lands 40-48 px out: bounce at dx 40-48,
  passive-tip kill at dx 56, the defender's tip kills you at 64 - the same bands as a flat jump-in, moved to where you land.
  Running off moves them out; jumping off from 8 tiles lands ~90 px out (bounce at dx 88-96).
- Air fleche timing follows the fall: from 4 tiles walking off, kill cells k 13-21 at dx 48-64 vs mid; vs high guard the late
  presses that land first become ground stabs and kill at dx 80-96 (the ground stab is mid height).
- Air throw from a ledge kills low/unarmed almost everywhere in reach (K62-84 of 143 cells), mid/high about 20 cells.
- Coyote jump off a 4-tile ledge (jump on leave+3): halves speed; fewer kill cells (fleche 7 vs mid).
- Fleche aimed up or down from a ledge: same tables as no aim (+-1 cell).

## 9. Hazards

### 9.1 Ring-outs from the air (a15b R; victim e px from the hazard edge, attacker jumps in from the safe side)
| hazard | air kick (unarmed attacker) | air fleche | head bounce |
|---|---|---|---|
| pit | **victim falls in for e 0-20** (gap 40-56, k 13-25); up to e 28 with late kicks (k 21-25); 25 dmg beyond | kills directly; no push | no push |
| water | same as pit: **e 0-20 drowns** (k 21-25: e 28) | same | same |
| spikes | **no kill**: the knocked victim lands softly (25 dmg only); the kicker dies on the spikes if he lands on them | - | - |
| mine | victim pushed onto the mine lights it: **victim dies e 8-28**; e 0-8 both die (T) | - | bounce at e 8-28 also lights it (S + T) |
- Push numbers (a15b P, flat): an air kick hit pushes the victim **22-37 px** (victim vx 1.8-2.7; later kicks push more); the same on
  a high guard (bd). A blocked air fleche pushes 3-9 px; a head bounce 0-12 px.
- Counterplay: do not stand within ~30 px of a pit or water edge against an unarmed jumper; a high guard (armed) kills the kicker.
- Mod detection: victim death tick with the victim inside a hazard tile, within 40 ticks of a kick hit (stun state).
- Challenges: "Edge kick": knock a dummy into the water with one air kick; "Mine push": light the mine with the dummy on it.

### 9.2 Spikes and mines under the attacker
- A short jump-in that lands on ground spikes kills the attacker (landing vy > 0.45, as in the hazards report): kicks at gap
  24-32 land on the spikes (XH).
- A head bounce near a mine lights it if either player's feet touch the mine tile on the ground.

### 9.3 Attacking across a pit (a15b O; 48 px pit, running jump from 716 or 708 px, victim on the far side)
- **Any air fleche during the jump drops the attacker into the pit (XF, 40 of 40 cells)**: the attack removes air control, the
  run speed decays x0.975 and the jump falls short. Air kick: falls in unless pressed at k 17-21 from the later jump point.
- With no attack the jump clears the pit and the passive tip kills a mid guard standing at the far edge (644); a high guard
  standing there kills the jumper.
- Lesson for level design: a pit between two fighters makes air attacks suicidal; only the plain jump with the passive tip works.

## 10. Landing follow-ups (a16, a17)

### 10.1 What comes out, and when, around the landing (a17 F2; opponent parked; L = landing tick = 37 for a standing jump)
Each cell: the press tick relative to L -> the first NEW action and its first tick relative to L (T stab, W throw wind-up,
K kick, J airborne again, Ddk duck, Dsl slide, - nothing new within 45 ticks).
| before landing | attack | jump | down+jump (down only on the press tick) | toward+down+jump (held) |
|---|---|---|---|---|
| plain jump, armed | L-10..L-1: air throw wind-up starts at the press (stab 6 later); **L+0: ground stab at once** (landing stab); later: at the press | L-9..L+0: J at L+1; L-10 lost | L-9..L-1: J at L+1; L+0..+4: J at press+2; L+5+: duck at once | L-4..L-2: **slide at L+5** (L-1, L+0: duck at L+5) |
| plain jump, unarmed | kick at the press, in the air or on the ground (no landing lag) | L-9..L+0: J at L+1 | same as armed | L-4..L+0: slide at L+5 |
| air fleche ending on landing (k 9) | presses L-10..L+1 lost; **first new stab: press at L+2** | L-8..L+1: J at L+2 | L-8..L+0: J at L+2; duck from L+6 | nothing |
| air fleche still running after landing (k 25, stab to L+16) | presses during the stab lost | L+8..L+12: J at L+18 (buffered to the stab end) | same | nothing |
| air kick ending on landing (k 9) | presses L-10..L+0 lost; **first new kick: press at L+1** | **L-9..L+0: J at L+1** | J at L+1 | nothing |
| kick-hop (k 35, kick to L+19) | lost until the hop ends | L+11..: J at L+21 | | |
- Readings: armed, nothing beats the **landing stab** (attack exactly on L) for speed; one tick early it is the slow air wind-up.
  Jump is buffered 9 ticks and comes out on L+1 after any landing that is not inside an attack. After an air attack the attack
  buffer is lost (press again after landing), the jump buffer is kept.
- Mod detection: state changes on the ticks given; "landing stab" = stab state on the first grounded tick.
- Challenge: "Land and strike": a dummy walks in; land a jump and stab on the landing tick (frame-perfect medal).

### 10.2 Kick loop and air steal (a16 K, a17 K2, a18b C)
- **Air kick -> buffered re-jump -> air kick is a true combo**: after a kick hit at t33 the victim is stunned 27 ticks; jump
  pressed up to 9 ticks before landing leaves at L+1, and a kick 12-15 ticks after the re-jump hits at t72 while the victim
  (if idle) is still within reach. The stun is renewed by each hit. Against an **idle unarmed victim, 4 kicks (25 each) kill**
  (hits t33, 72, 111, 150, kill t151). With q (kick delay after the re-jump) 6 or 9 the second kick whiffs.
- Escapes for an unarmed victim between kicks (it has about 12 free ticks per cycle: kick cycle 39 ticks, stun 27): holding
  up, punching, or attacking all stop the loop at the second kick; walking away does not (the kicker drifts with him);
  mashing jump gets hit twice as hard (two 50s: the double hit).
- **Air steal (kick disarm + catch):** against an armed victim the first kick disarms; the sword pops up and the kicker, re-jumping
  toward it, **catches it in the air 12 ticks after the kick (t45)** and his held tip then kills the victim at t81-88 (46-55
  ticks after the kick) if the victim stays (idle or holding high: killed; walking or jumping away: escapes mostly).
- Recipe (from a17 K2 / a18b C, victim armed 40 px away): t1 jump+right, hold right, t15 attack (hit t33); on the landing tick
  press jump+right, hold right, attack 12 ticks later; repeat. The catch happens on the way.
- Mod detection: kick hit (victim HP -25 and stun), then the attacker's has_sword turns true while airborne within ~15 ticks.
- Challenges: "Juggle 4": kill an idle unarmed dummy with 4 air kicks without landing more than 1 tick each time.
  "Pickpocket": take an armed dummy's sword with an air kick and catch it before it lands.

### 10.3 After a blocked air fleche (a16 B; standing jump k19 into a high guard at gap 50)
- The attacker's stab runs to L+10. Anything the attacker presses from L-6 to L+10 (stab at any height, jump) is punished by a
  **high stab from the defender at landing+18..20** (X). The defender stabbing earlier (L-4..L+16) is blocked again.
  Walking back (hold away from the landing) is safe in every cell. Attacker stabs at L+12..14 beat a defender stab at L-2.
- So a blocked air fleche is roughly even; the attacker's correct follow-up is to back off, the defender's is to wait ~18 ticks.

### 10.4 Empty jump into a low stab (a16 E; jump with no attack, down+attack at L-2..L+10)
| defender | low stab kills | blocked / nothing | jumper dies |
|---|---|---|---|
| high guard | gap 76-88 (landing ~30-40 px in front) at any P | gap 58-70 | gap 46-52 (his passive tip as you land) |
| mid guard | gap 52-58 | gap 64-88 blocked | - |
| low guard / duck / unarmed | gap 52-88 | gap 40-46: head bounce instead | - |
The timing does not matter (L-2..L+10 all the same): the low stab beats the anti-air high guard from 30-40 px. Mod detection: a
jump with no attack state, then a stab with down held on landing.

### 10.5 Cross-up (a17 X2, Part A a10)
- Landing behind and turning on the ground never kills (0 of 98 cells: the turn plus the stab is too slow, and a defender turning
  and stabbing at landing+0..10 kills the attacker, a16 X).
- The working cross-up is in the air (session 1 a10, never reported): run 12 ticks, jump over (gap ~60 at the run start),
  **hold back toward the opponent from jump+18..26 and tap attack at jump+18..28**: the air attack turns you to face him
  (walls 2.6) and the stab kills a mid guard or unarmed opponent (16 of 60 cells); a high guard blocks or kills you.

## 11. The opponent and the player order (a17 M, S; a18b I; a12 C)
- **Player 1 as the jumper** (a17 M; mirrored setups, 9 tables x 110 cells): identical outcomes except one spacing: gap 44
  against a high guard with no attack: p0 jumping gets a head bounce, p1 jumping is killed (11 cells; one sub-pixel case each
  for fleche vs high and kick vs high). Treat the exchange as symmetric, with this one exception.
- **Both jump on the same tick** (toward each other, same attack tick, gap 20-110, attack tick 0-18): both armed: never a kill
  (blocks or nothing, 43/112 blocks); both unarmed: trades of 25 (t, 47 cells); **armed vs unarmed: the armed player wins
  96 of 112 cells** whichever slot he is in (session 1: the kicker wins only when the armed player jumps 4+ ticks later).
- **Invulnerable target** (0x7C held > 0): the air fleche and the air kick do nothing; **the head bounce still happens** (S at gap
  40-44). So a just-respawned opponent can still be pogoed but not hurt (see verified_iframes.md for the 15-tick window).
- **Jumping target**: mid-air squash (7.4).
- **Corpse**: not a bounce target (7.4).
- Not measured this session: a stunned target hit from the air (the kick loop only shows that a re-stunned victim is hit
  again), a target in each attack phase beyond session 1's anti-air tables.

## 12. Other systems (a18, a18b, a18c)

### 12.1 A sword in flight meets a jumper (a18 W; sword spawned flying at 4 px/t toward a player jumping on tick 1)
- Swords that reach the jumper at body height (26-38 px above the floor on its tick 15) kill him; an **armed jumper's held blade
  deflects** those at blade height (32 px: D15; 38 px later: D21); pressing an air fleche changes nothing (the wind-up even
  removes the blade: one more death cell). **An air kick never stops a sword** (all X). **An unarmed jumper catches** swords in
  the lower part of his box (C at 14-26 px early, 38 px late, and 2 px at the very end).

### 12.2 Jumping over a thrown sword (a18c J; p1 does a jump-throw, release t18; p0 jumps on release+j)
- Middle aim, 96 px: standing still is safe (the arc passes overhead); jumping on release+1..+8 jumps INTO it (dies).
- Middle aim, 128 px: jumping on release+2..+22 dies (armed: +2..+6 and +16..+24); standing is safe.
- Middle aim, 160 px: an unarmed jumper dies on release+4..+9, **catches it on release+10..+28**; armed: dies in three
  3-tick windows, safe between (blade deflects).
- Middle aim, 200 px: **standing still dies**; jumping on release+12..+16 catches (unarmed) and from release+17 on clears it
  (armed from +15); jumping earlier lands before it arrives (dies). The latest working jump was not reached (+30 still clears).
- Up aim: never hits a standing or jumping player at 64-200 px. Down aim: 64 px: jumping on release+0..+6 (unarmed) or -3..+8
  (armed) dies; 200 px: an unarmed player dies at every jump timing, an armed one survives at every timing.
- Rule: against a jump-throw, do not jump early at mid range (96-160): you rise into the arc. At long range jump late.

### 12.3 Air throw lights a mine (a18 T; jump, hold attack 16 from k, mine 24-200 px away)
- No aim: 13 of 72 cells light the mine (D 24-200, lit 40-89 ticks after the jump), in narrow cells only (bounce point inside the
  16 px tile, as for ground throws in verified_hazards.md). Down aim: 2 cells (184-200 px); up aim: 3 cells (136-200 px).

### 12.4 Room border (a18 B; arena, victim 0-24 px from the right border x 1048, air kick from the left)
- The kicked victim stops at x 1048 and takes one 25 hit; leader p0, p1 or none (leader pointer poked every tick) all the same;
  no double hit (unlike the 1-tile shaft) and no push across. Not tested: the attacker as non-leader crossing the border in the air.

### 12.5 A ground stab carried off a ledge (a19 L; armed, run to the edge of a 2- or 4-tile platform, release the direction and press attack rel px before the edge; unarmed victim dx px past the edge on the floor)
- Started 2-20 px before the edge, the stab keeps running in the air (state "stab" while not grounded, every cell). It rarely
  hits the victim below: kills only at rel 20 with the victim 16-32 px past the edge (2 tiles: K at 20/32 and 2/32, S at 20/16;
  4 tiles: S at 20/16 only). Started 30 px before the edge it ends on the platform. Verdict: a curiosity, not a technique
  (no summary row). Code only beyond these cells.

### 12.6 Head-step onto a 5-tile wall top (a19 H) -- NOT FOUND
- Searched 1620 bounce-then-3-wall-jump timings (victim jump t1/3/6, drop 50/60/70, gaps 9-22) and 980 solo climbs: none ends
  standing on an 80 px wall top. The 92 px head-step peak (7.3) is beside the wall; wall jumps push away from the face, so the
  climber never gets over the lip with this input pattern. Open: holding toward the wall after the last apex was not searched.

## 14. Demos (`lab/aerial/tech/`, run with `tech/run_all.sh 9`)
- One script per confirmed technique, session 1 and 2: d01 air fleche, d02 air kick disarm, d03 kick hop, d04 passive blade,
  d05 head bounce, d06 pogo, d07 high guard anti-air, d08 earlier jumper, d09 kick dive, d10 bounce resets wall jumps,
  d11 head-step climb, d12 mid-air bounce, d13 kick ring-out (map hzpit), d14 kick onto mine (map hzmine), d15 cling throw,
  d16 kick loop, d17 air steal, d18 empty jump low, d19 landing stab, d20 air cross-up, d21 low-roof tip, d22 shaft double
  kick, d23 bounce on the invulnerable, d24 late jump over a long throw. Helpers in `tech/dlib.lua`.
- Each prints `DEMO NN name: WORKS|FAILS | numbers`. `run_all.sh` runs `run_all.lua` on blank24 (22 demos), hzpit (d13) and
  hzmine (d14) and writes `tech/out_run_all@<map>.txt`. Last run (2026-12-16): 22/22, 1/1, 1/1 WORKS.
- RNG guard: every demo and every session-2 trial (G.trial, G.run, D.run) puts 0x496DA0 back before each tick, so results do
  not depend on machine speed (no respawn is involved in any demo, but the guard is on anyway).


## 13. Session 2 coverage, myths, open questions
- Coverage (session 2): fall heights 14-160 px x 4 victims x 4 attack modes; bounce window 189 heights x 7 offsets;
  ledge drops 2/4/8 tiles x walk/run/jump (coyote at 4) x none/fleche/kick/throw x 4 guards x dx 0-96 x k 1-45;
  wall launches cling/wj1/wj2/wj3/slide x 5 attacks x 4 guards x D 16-112 x k 1-25; ceilings 1/2/3 x 4 attacks x 3 guards x
  gap 20-80 x k 1-27; shafts 1/2/3 x 4 attacks x 3 guards; ring-outs on pit/water/spikes/mine x 3 attacks x 3 victims x e 0-40;
  landing frames after jump/fleche/kick x press offsets L-12..L+12 (a16/a17); kick loop, air steal, blocked fleche punish,
  empty jump low, ground/air cross-up (a17); player 1 mirror, same-tick jumps, invulnerable targets (a18/a18b); sword in
  flight, jump over jump-throws, air throw onto mine, room border (a18/a18c); ledge stab, 5-tile head-step (a19).
  Player 0 attacks unless stated; RNG guard on in every trial.
- Myths: "higher drop = harder hit" (no); "bounce off a corpse" (no); "jump on the bounce tick for a higher bounce" (no);
  "air attack over a pit" (falls in); "bounce on an airborne opponent squashes him" (no, only on landing); "kick pins on the
  room border" (single hit, unlike the 1-tile shaft).
- Open (not measured, code only where stated):
  1. Head-step onto a 5-tile top with the direction held toward the wall after the last apex (12.6).
  2. Jump over a jump-throw: latest safe jump beyond release+30 (12.2).
  3. Aerial attacks on a stunned target, on an opponent mid-attack by phase, on a ducking/sliding opponent beyond session 1.
  4. Mine blast tick vs an airborne player (only kick-onto-mine measured).
  5. Non-leader attacker crossing the room border in the air.
  6. The few `s` cells in the mid-air bounce runs (untraced).
  7. Player-order exception at gap 44 vs high guard (p1 jumper gets no attack; unexplained).
  8. Wall-launch table cell ranges are approximate (coarse D/k steps).
