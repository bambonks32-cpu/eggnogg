# Verified aerial combat (EGGNOGG+): PARTIAL (session stopped)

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

## 6. Coverage and open (NOT TESTED YET)
Tested: flat ground only, p0 as the jumper (p1 only in the mirrored air-vs-air test), standing and running jumps.
Not tested yet: close-range air throws (a10_airthrow.lua was written and was running when stopped; results in
`out_a10_airthrow.txt` if the run finished), wall jump / wall cling attacks, drops from ledges/platforms, ceilings, pits
(ENV runs), landing follow-ups / buffering a ground attack through the landing, p1 as the jumper in a04/a08, defenders
mid-stab / mid-throw / running in a04, short-hop / fast-fall ideas, juggling.
