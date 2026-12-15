# Verified sword-duel techniques (EGGNOGG+)

Author: sword-duel agent, game instance 1. Every number below was measured in the real game through the lab
unless it is marked "code only".

- Scripts: `<scratch>/lab/swords/v2/vNN_*.lua`, with outputs `out_vNN_*@<env>.txt` next to them. The predecessor's
  s01..s06 are in `<scratch>/lab/swords/`. I re-measured everything they found and agree with it.
- Demo scripts (one per technique, all print `RESULT ... ok`): `<scratch>/lab/swords/tech/t01..t11_*.lua`.
  `tech_all.lua` runs all of them at once (output `tech/out_tech_all@flat.txt`).
- `<scratch>` = `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad`.

Conventions used throughout:
- t1 is the tick the first listed input is pressed. "Death tick" is the tick the victim's state becomes dead. The
  hit (HP to 0) lands one tick earlier.
- gap is the x distance between the two feet points at the press. Unless stated otherwise, p0 stands on the left
  facing right and p1 on the right facing left, both armed, on flat ground (ENV=flat).
- Guard heights:
  - high = hold up;
  - mid = hold nothing;
  - low = hold down.
- Outcome codes in tables:
  - K = defender (p1) died, with the death tick;
  - X = attacker (p0) died;
  - T a/b = both died (a trade);
  - b = blocked, nobody hurt;
  - u0 / u1 = p0 / p1 offbalanced (stunned);
  - d0 / d1 = p0 / p1 disarmed;
  - . = nothing happened.
- Words I coined:
  - **bind**: the blades are touching. It happens whenever both players are armed in stance, face each other and
    gap <= 26.
  - **press**: holding up or down while in a bind.
  - **offbalance**: the game's 30-tick stun state (0x427CA0).
  - **skewer**: a kill by a stance blade that is not attacking.

## 1. Summary table

| # | Technique | Effect | Input | Window (ticks / px) | Diff. | Use (fight/speedrun) | Status |
|---|---|---|---|---|---|---|---|
| 1 | Guard change | Moves the blade between high, mid and low. Blocks a stab only at the same height | hold up / nothing / down | full height 5 ticks after the press; decays x0.9/tick when released | 1 | 5/1 | confirmed |
| 2 | Standing stab | 3.0 px/tick lunge thrust | attack in stance | startup 1 tick (hit on t1 at gap <= 22); active t1-t16; 23 ticks total; kills up to gap 43 (41 unarmed) | 1 | 5/1 | confirmed |
| 3 | Stab chain | Next stab with no stance tick in between | re-press attack on stab tick 15-24 | 10-tick window; one stab every 23 ticks | 2 | 3/1 | confirmed |
| 4 | Fleche | Hopping stab out of a run, 3.2 px/tick | tap attack while running (or hold 1-14 ticks and release) | comes out on wind-up tick 7 (tap) or on the release tick (7-15); holding 15+ throws the sword | 2 | 4/2 | confirmed |
| 5 | Press offbalance | Opponent offbalanced 30 ticks and pushed about 36 px | in a bind, hold up/down, then attack | any time while pressing at a height the opponent is not at | 2 | 4/1 | confirmed |
| 6 | Press disarm | As 5, and the opponent loses the sword | attack 2..8 ticks after you START holding up/down in a bind | 7 ticks (attack on hold tick 2-8; tick 9+ offbalances only) | 3 | 5/1 | confirmed |
| 7 | Reversal | Disarms or offbalances a player who is pressing you | hold the direction OPPOSITE to their press, then attack | see table 3.6. Disarm for about 6 ticks after the reversal starts | 3 | 4/1 | confirmed |
| 8 | Self-offbalance (mistake) | Attacking from mid into a high/low bind stuns YOU | attack at mid while the bound opponent holds up/down | always | - | (to avoid) | confirmed |
| 9 | Left-side up/down bind | In a high-vs-low bind, only the LEFT player's stab offbalances | left player attacks | always | 2 | 3/1 | confirmed (asymmetry) |
| 10 | Mid skewer | Mid-guard stance tip kills a high- or low-guarded body on contact. High vs low kills both | walk into the opponent with mid guard while they hold up/down | any approach; also kills runners | 1 | 5/1 | confirmed |
| 11 | Low punish of offbalance | Low stab kills a self-offbalanced opponent | low guard, stab 5..33 ticks after their stun starts | about 29 ticks | 2 | 4/1 | confirmed |
| 12 | Whiff punish | Kill an opponent recovering from a missed stab | stab k ticks after their whiffed press | gap 46: k 12-22; gap 50: 8-14; gap 54: 6-12; gap 58: 2-10 | 3 | 4/1 | confirmed |
| 13 | Height-change block ("parry") | Block by moving into the attacker's height at the last moment | switch guard | latest switch: press+0 (gap 30), +2 (gap 40). Sweeping high->low through mid also blocks for 3-5 ticks | 3 | 4/1 | confirmed (no disarm) |
| 14 | Low jump-stab | Air stab aimed low beats a high guard | jump toward, hold down, tap attack in the air | gap 30-75, many timings (table 3.12) | 2 | 3/1 | confirmed |
| 15 | Round-start fleche kill | Kills a passive mid guard on tick 25 | hold right+up from t1, tap attack on t7..t14 | 8 ticks | 2 | 3/1 | confirmed |
| 16 | Turn-around stab | Stab out of facing away | hold toward + attack | same tick | 1 | 3/1 | confirmed |
| 17 | Pit / ledge push | A block, offbalance or disarm next to a pit sends the victim into it (death) | any of 5/6/blocked stab with a pit behind the victim | gap 20-30 | 2 | 4/1 | confirmed |
| 18 | Forced run in a duel | Run instead of walking although the opponent is within 57 px | down+direction+jump from stance | 1 tick | 2 | 3/2 | confirmed |
| 19 | Air-attack landing option select | Attack on the landing tick gives a ground stab; before it, an air wind-up | attack on the landing tick vs earlier | 1 tick | 3 | 2/1 | confirmed |

## 2. Frame data and constants

### 2.1 Guard (sword angle, struct offset 0xC0; v01 §A)

- Update rule each tick: angle = 0.9*angle + 10*yaxis, clamped to +-40 (yaxis is -1 up, +1 down). While
  offbalanced the rule is 0.95*angle + 1.25*yaxis (code only; measured: a guard change during the stun does
  happen, v12 §D).
- Holding up from mid gives -10, -19, -27.1, -34.4, -40 (full on tick 5). Down mirrors this.
- Released, the angle decays x0.9 per tick: 40, 36, 32.4, 29.2 ... 8.2 after 15 ticks.
- A one-tick tap only reaches +-10 and drifts back to mid. **The guard is held, not toggled.**
- Block rule: a stab is blocked when the two angles are within 32 units of each other (33 kills; predecessor
  s03, forced angles). From mid you therefore need 4 ticks of holding (34.4) before your height counts as
  "different".
- Tip position in stance: x = body + 9.8 (facing side). y = feet - 4.95 (high), + 0.05 (mid), + 5.05 (low).
  The hand is at body + 6. A stab keeps the guard's y.

### 2.2 Standing stab (v01 §B, v03)

| quantity | value |
|---|---|
| state | 0x4272F0. The lab "st" column (0x78) reads 1, the same as armed stance; use the sprite to tell them apart |
| total | 23 ticks (t1..t23), stance on t24 |
| lunge | vx 3.0 on t1, then x0.855/tick. Body +19 px by t16 |
| active (flag 0x10) | t1..t16; tip at body+16.5 on t1, max body+37.5 on t9 |
| retract | t17..t23, vx -2.76 kick back. Net displacement +6.4 px when stance returns |
| sprite | 3 while active, 1/0 while retracting |
| held direction / guard | no effect on reach or timing (only vx after the stab) |
| repeat | 23 ticks. A press on stab tick 15..24 chains a stab on tick 24; a press on ticks 2..14 is lost. Holding attack gives one stab only |
| hitstop on a kill | global freeze 6 ticks (0x542070 counts 6..1); the victim is dead from the tick after the hit. Presses during the freeze are lost |
| block (same height) | no freeze. Defender pushed vx 2.19 from t4, 14.6 px in total; attacker recoils about 6 px. Nothing else happens |

Kill reach of the standing stab (gap at the press -> death tick; v03 §B, predecessor s02):

| target | gap <= 22 | 23-27 | 28-31 | 32-34 | 35-37 | 38 | 39-40 | 41 | 42-43 | 44 |
|---|---|---|---|---|---|---|---|---|---|---|
| idle unarmed | 2 | 3 | 4 | 5 | 6-7 | 7 | 8-9 | 9 | miss | miss |
| armed, other height | 2 | 3 | 4 | 5 | 6 | 7 | 7 | 8 | 9 | miss |

From behind (target facing away, cannot block): kills to gap 43 if the target is armed, to 40 if unarmed
(v03 §D). Note that gap <= 26 against an armed opponent is a bind, where the stab resolves as a press (section 3.5), not as a
plain hit.

### 2.3 Fleche and air attacks (v01 §D, v06, v14 §C)

- Attack while running (or in the air) enters the THROW wind-up (state 0x427000, sprite 16, a 30-tick counter).
  The wind-up brakes the run from about 2.0 to 1.07 px/tick over 6 ticks.
- Release rule (measured):
  - attack not held on wind-up tick 7..15 -> fleche on that tick;
  - a tap, or any hold of 1-6 ticks -> fleche on wind-up tick 7 (6 ticks after the press);
  - release on wind-up tick r (7..15) -> fleche on tick r;
  - held through tick 15 -> the sword is thrown.
  - This matches the code: release at state timer > 5 -> stab(1000).
- Fleche motion:
  - vy -0.75, then a 9-tick hop at constant vx 3.17-3.20 (no drag);
  - then ground braking x0.9 per tick;
  - 23-tick stab (flags 0x92, sprite 5), then stance and back to run if the direction is still held;
  - about 60 px covered from the press to stance.
- Fleche kill range against an idle unarmed target: press at running gap 30..70 (hold 1-14). Gap 74 misses.
- Fleche against guards (v06 §A, v13 §C):
  - blocked by a guard at the fleche's own height;
  - a mid fleche kills a low guard from 30..74;
  - a mid fleche against a high guard kills only at <= 38 or 66-74. In between, the hopping blade binds with the
    high guard and is deflected.
  - With your guard held during the run, the fleche keeps that height: a high fleche kills a mid guard; high vs low
    trades.
- Pressing attack during the wind-up's first ticks within <= 20 px of an armed opponent: you die. The wind-up has no
  sword-out flag, so the opponent's stance tip skewers you (v06 §A G=30, v12 §C gap 14/20).
- Air attack (armed): also the wind-up, then an air stab. Seen from a running jump: about 100 px of travel.
- Landing option select (v14 §C):
  - attack pressed on the landing tick gives a ground stab at once;
  - 1-6 ticks before landing it gives an air wind-up, then an air stab;
  - after landing with a direction held you are running, so it gives a fleche wind-up.

### 2.4 Movement in a duel (v05 §C, §C3)

- Fencing walk: in stance, facing each other with |dx| <= 57 (and the opponent facing you), holding a direction walks.
  The speed converges to 1.39 px/tick forward and backward (0.67, 1.02, 1.20, 1.30 after 4, 8, 12, 16 ticks).
  Walking into the opponent stops at gap about 11, pushing at 0.69.
- At gap >= 58, or when the opponent faces away, the same input runs (state 0x428AB0, armed 2.0 px/tick).
- Backing away walks at 1.39 until the gap passes 57, then you are running.
- Forced run: down+direction+jump from stance gives a run on the same tick even at gap 40. Direction+jump jumps.
- The round-start positions (760 / 824, gap 64) are outside fencing range: holding right at round start RUNS.
- Pressing while holding forward pushes the bound opponent back about 0.87 px/tick, and their blade is dragged to
  your height (-36 vs your -40). Nobody dies (v12 §E).

## 3. Techniques

### 3.1 Guard change (#1)

What and why: the only defence against a stab is having your blade at the attacker's height. The guard also decides
binds (3.5) and skewers (3.9).

- Recipe: hold up for high, nothing for mid, down for low. Holding is required: a released guard drifts to mid
  (0.9 per tick).
- Window: 5 ticks to full height. "Different height" for blocking needs a 33-unit difference, which is 4 held ticks
  from mid. Coming from the opposite extreme, the guard passes through mid and blocks a mid stab on the way
  (see 3.13).
- Counterplay: watch the tip. Tip y feet-4.95 / +0.05 / +5.05 means high / mid / low.
- How a mod detects it: the sword angle is not in the official API list. Use the command bits (up 0x20 / down 0x10
  held, 5 ticks) or the sprite.
- Evidence: v01 §A; predecessor s03 (block tolerance); tech/t01.

### 3.2 Standing stab (#2)

What and why: the basic kill. It hits on t1 at close range and reaches gap 43.

- Recipe: in stance, press attack (one tick).
- Numbers: section 2.2. Same timing for every height and every held direction.
- Vs posture (v08 §A-C):
  - Ducking target: a high stab misses at every gap. A mid or low stab kills (armed ducker to gap 42, unarmed to 38).
  - Sliding target: only a low stab kills. High and mid pass over the slide.
  - Jumping target (gap 30, stab at t10, jump at t10+j): a high or low stab kills when the jump is 10-12 ticks before
    or 2+ ticks after the stab. The jump dodges everything for j = -8..-4. A mid stab is blocked by an armed jumper
    in most cells.
- Vs unarmed: the stab beats any punch or kick pressed on the same tick at gaps 8..40 (v08 §D).
- Counterplay: match the height (block), stay outside 43, duck (beats high), slide (beats high and mid).
- Mod detection: sprite 3 with vx 3.0 on the first tick; HP / death of the opponent.
- Evidence: v01 §B, v03 §B, v08; tech/t02.

### 3.3 Stab chain (#3)

- Recipe: stab; press attack again on stab tick 15..24.
- The next stab starts on tick 24 straight from the retract, with no stance tick and no chance to be "seen" in
  stance.
- Presses on ticks 2..14 are discarded: the stab clears the buffer. So mashing gives 1, 24, 47, 70...
- Counterplay: the chained stab has the same height, so a matched guard blocks both.
- Mod detection: sprite 3 again, with the state timer reset, without a stance frame in between.
- Evidence: v03 §A, v02; tech/t03.

### 3.4 Fleche (#4)

What and why: the long-range kill out of a run. The manual says "tap attack while running". It is really a
cancelled throw.

- Recipe: run toward the opponent (gap >= 58, or force a run with down+dir+jump), tap attack.
- Window: section 2.3. A tap gives the fleche 6 ticks after the press. Holding delays it by up to 8 more ticks
  (a feint: the stab comes out on the release tick, up to wind-up tick 15). Holding to 15 throws the sword
  (`thrown=1` in v01 §D).
- Numbers: speed 3.2 vs 3.0 for the standing lunge, and the hop lasts 9 ticks at constant speed. Startup is 6 ticks
  (vs 1 for the standing stab). Kill range is a gap of 30..70 at the press while running.
- What stops it:
  - a guard at the same height (blocked, attacker recoils);
  - an opponent stabbing first: v06 §B, the counter-stab at 38..62 px kills the flecher when the fleche starts from
    40..52;
  - being within 20 px during the wind-up (you get skewered).
- Counterplay: guard at the flecher's height (it keeps the height held during the run). A counter-stab timed at gap
  38-62 beats a fleche started from 40-52 px.
- Mod detection: sprite 16 (wind-up), then sprite 5 with vy -0.6 and vx about 3.2; the state timer.
- Evidence: v01 §D, v06, v07, v13 §C; tech/t04.

### 3.5 The bind, press offbalance and press disarm (#5, #6, #8)

What a press is: when both players are armed in stance and face each other at gap <= 26 (all guard pairs; v04 §A),
the blades are bound. Holding up or down in the bind is a press. The manual's "attack while doing a blade PRESS" means
attacking while bound at a different height from the opponent.

Outcome of one stab in a bind (old guards, attacker p0 on the left, gap 14/20/26, v04 §B):

| attacker \ defender | mid | high | low |
|---|---|---|---|
| mid | block | attacker offbalanced | attacker offbalanced |
| high | defender offbalanced | block | defender offbalanced (left attacker only, see 3.7) |
| low | defender offbalanced | defender offbalanced (left attacker only) | block |

- Offbalance: the victim gets a stun of exactly 30 ticks (state 0x427CA0, which is "stun" in the code), pushed vx
  3.0 (about 36 px). The attacker's stab freezes for 3 ticks.
- Disarm (#6): attack 2..8 ticks after you START holding up or down. The window is the same at every bind gap 8..24
  and for p0 or p1 (v13 §B, B2). From tick 9 on you only offbalance. Tick 1 (attack on the same tick as the first
  held tick) is a block.
  - The sword lands 26 px in front of the attacker's feet, the same over 60 seeds (v13 §D). So the attacker stands on
    it and the victim (pushed to about +57) is the farther one.
- Is it a guaranteed kill? No. v05 §A, cells = attacker follow-up x victim escape, 100 ticks:
  - After a press disarm (attack t3), a plain stab when your stab ends (t31) kills a victim who does nothing, ducks,
    attacks or holds a guard (death t38-39).
  - A victim who holds back (runs away: unarmed runs 2.52 > armed 2.0) or jumps back at the stun's end escapes every
    follow-up tried (chain, walk+stab, fleche).
  - After an offbalance without disarm (attack t10), the victim keeps the sword and blocks every mid follow-up.
    It dies only if it holds a different guard than your follow-up.
- Walls and pits:
  - A cornered victim (back to a wall) cannot be pushed (block push -3.7 instead of 14.6). The follow-up stab kills it
    on t32 (ENV=walls, v10 def_cornered).
  - With a pit behind it, the victim of a block (t31), an offbalance (t37) or a disarm (t30) falls in and dies
    (ENV=ledges, v10 def_back_to_pit).
  - On a 3-tile platform the press disarm knocks the victim off it (on_plat3).
- Self-offbalance (#8): attacking from mid while the bound opponent holds high or low stuns YOU for 30 ticks. On a
  pit edge you then slide into the pit (atk_back_to_pit X34).
- Counterplay:
  - Never attack from mid in a bind against a raised or lowered blade.
  - Against a presser: hold the same height (block), reverse (3.6), or step out of the bind (gap > 26).
  - Against a disarm: when stunned, hold back to run away, or buffer a jump (the jump press is kept and fires on the
    exit tick; attack presses are discarded; v12 §D).
- Mod detection: opponent has_sword 1 -> 0 while the bind holds (gap <= 26), plus the stun state id. The
  sub-state 0x78 should be 10 for stun (code only).
- Evidence: v04, v05 §A, v10, v12 §D, v13 §B-D; predecessor s04/s05; tech/t05.

### 3.6 Reversal (#7)

The manual says "your opponent can reverse the press and cause you to be offbalanced". Measured with p1 pressing up
(held from t1); p0 starts holding H on tick r and attacks on r+d (v04 §D, D2):

| p0 holds | result |
|---|---|
| nothing | p0 offbalanced (every r, d) |
| same direction as the presser (up) | block (d >= 1). Attacking on d = 0 offbalances yourself |
| opposite direction (down) | presser offbalanced for d >= 1-4. Presser disarmed when the attack lands on ABSOLUTE tick 7..12 and d >= 2 (r=2: d 5-10; r=3: d 4-9; r=5: d 2-5; r=8: d 1-2; r=12+: never) |

Mirror (presser low, reverser high): identical. So a reversal disarms only while the original press is still fresh,
up to about 11 ticks after it began. Later it offbalances only.

- Counterplay for the presser: attack inside your own press window (2-8 ticks) before the opponent can reverse;
  otherwise leave the bind (step back past gap 26). Releasing to mid does not help, because mid attacks into a
  high/low blade self-offbalance.
- Evidence: v04 §D/D2; tech/t06.

### 3.7 Up-vs-down bind side asymmetry (#9) -- surprising

In a high-vs-low bind:
- the LEFT player's stab offbalances the right player;
- the RIGHT player's stab is just blocked.

This holds whichever player index is on the left and whichever of them holds high (v05 §B, 8 combinations). In the
stab-vs-stab sweep, the right-hand player was offbalanced at every timing offset -8..+8 when both attack
(v03 §C, gap 20-24). High-vs-mid and low-vs-mid binds are symmetric. Probably a sign test on the angle that ignores
facing.

- Use: as the left player, high-vs-low binds are yours. As the right player, never attack into one; go to the same
  height or to mid... mid also loses to high or low (3.5), so leave the bind.
- Evidence: v05 §B, v03 §C; tech/t11.

### 3.8 Stab against stab, trades and update order (v03 §C)

- Same height: nobody ever dies at any gap (20-60) or offset (-8..+8).
- Different heights, gap >= 28 (no bind):
  - both presses within -2..+2 ticks give a trade (both die on the same tick, death applied the tick after the hit);
  - otherwise the earlier stab wins. The window widens at larger gaps: gap 44 trades for -2..+2, gap 52 for
    -6..+6 with holes.
  - At gap 60 the earlier press whiffs and the later one kills (k -8..-2 p1 wins, +2..+8 p0 wins: a whiff punish).
- Gap <= 26: the bind rules (3.5) instead.
- Swapping sides (p1 on the left) gave identical tables: no player-0 priority in stab-vs-stab.
- Evidence: v03 §C (both swaps), predecessor s03.

### 3.9 Mid skewer: stance blades are lethal (#10) -- surprising

A held sword's tip kills without any attack press (the iframes report found the same: verified_iframes t04).
Measured with walker W walking into idle I from gap 40 (v09 §A, corrected run; 4 configurations of player index and
side gave identical tables):

| walker \ idle | high | mid | low |
|---|---|---|---|
| high | bind, nothing | walker dies t23 | both die t25 |
| mid | idle dies t23 | bind, nothing | idle dies t23 |
| low | both die t25 | walker dies t23 | bind, nothing |

- Both walking in (v09 §A2): mid kills high or low on tick 15; high vs low trade on tick 16.
- The rule: **in stance, the mid tip kills a high- or low-guarded body on contact; high and low kill each other;
  equal heights bind.** It works on runners too: running in with up or down held into a mid guard dies (v09 §B
  "walk right+up" X33).
- An unarmed player walking or punching into any armed stance at 12-24 px dies (v08 §D/E).
- A copying defender who matches the walker's height within 18 ticks of it passing -20 is safe (v09 §A3).
- On a 1-tile step (16 px height difference) nothing touches: no skewer, no stab hits, no blocks (ENV=walls,
  atk_on_step1/def_on_step1).
- Use: walk forward in mid against anyone holding high or low. Never walk in holding high or low against a mid guard.
- Mod detection: a death with no attack press by the killer (cmd bit 0x01 absent).
- Evidence: v08 §E, v09; tech/t08.

### 3.10 Punishing an offbalanced (stunned) opponent (#11)

After p0 offbalances itself (mid stab into p1's high guard, gap 20, stunned t2..t31), p1 changes guard and stabs on
tick s (v12 §D2):

| p1 guard | s=2 | 6 | 10 | 14 | 18 | 22 | 26 | 30 | 34 |
|---|---|---|---|---|---|---|---|---|---|
| high | - | - | - | - | - | - | - | - | - |
| mid | - | - | kill 13 | 17 | 22 | 26 | 30 | - | - |
| low | - | kill 10 | 13 | 17 | 22 | 26 | 30 | 34 | 38 |

- Low is the punish: from stun tick 5 until 3 ticks after the stun ends.
- Walking in with mid or low (skewer) also kills, on t30 / t32.
- A stunned player can still move its guard, so a victim who goes low blocks it.
- Evidence: v12 §D2; tech/t07.

### 3.11 Whiff punish (#12)

p1 (high guard) whiffs a stab from gap W. p0 (mid) stabs k ticks after p1's press (v12 §A):

- gap 46: kills for k 12-22. k 0-2 and 10 trade; k 4-8 p0 lunges into the still-active blade and dies.
- gap 50: kills for k 8-14 (k 0-6 trade or die).
- gap 54: kills for k 6-12.
- gap 58: kills for k 2-10.
- Too late: the attacker has recovered and moved out of range ("." cells).
- Same height: always blocked.

So the safe window opens about 8-12 ticks after the opponent's press (their active part ends on stab tick 16) and lasts
6-10 ticks.

- Evidence: v12 §A; tech/t09.

### 3.12 Jump-in air stab (XG-SWD-1) (#14)

p0 jumps toward p1 from gap D, aim held for the whole jump, and taps attack on jump tick a. The press goes through the
wind-up, so the stab comes 6 ticks later (v14 §A):

- **Low aim vs a high guard kills** at D 30..75 for most a (death t12-48).
- Low aim vs mid: kills only at D 30 (a 4-8) or D 45 (a 16). Otherwise blocked or the attacker dies.
- High or mid aim jump-ins mostly whiff or are blocked, and the jumper often lands on the guard and dies (X33-X41).

Counterplay: a low guard blocks the low jump-stab.

### 3.13 Height-change block, "parry" (XG-SWD-2) (#13)

p1 stabs mid at t10. p0 starts high and switches on t10+k (v14 §B):

- Switching to mid blocks when k <= 0 (gap 30) or k <= +2 (gap 40).
- Switching to LOW also blocks for k -2..+2 (gap 30) or 0..+4 (gap 40): the sweep passes mid at the contact tick.
- No disarm from parrying in any cell.
- Inside the bind (gap 24) switching on or after the press offbalances the attacker: the switcher becomes the presser.

### 3.14 Round-start fastest kill vs a passive mid guard (#15)

From the reset positions (x 760 / 824, both armed). Holding right RUNS because the gap 64 is over 57 (v09 §B,
v13 §A):

- hold right+up from t1, tap attack on t7..t14 -> high fleche, kill on t25-27. Fastest: attack on t8..t11 -> t25.
- the same with right+down: t25 for attack t7-9. Later, the low fleche dies (X74+).
- hold right+up with no attack: you skewer yourself on the mid guard (X33). A mid fleche is blocked.
- Defences:
  - copy the attacker's height with a delay of up to 3 ticks: blocks every timing;
  - simply holding up: blocks the high fleche;
  - stabbing when the gap <= 50: mostly trades (T20-23).
- Evidence: v09 §B, v13 §A; tech/t10.

### 3.15 Facing and hits from behind (#16)

- A stab from behind uses the same reach (2.2) and cannot be blocked.
- Attack while facing away with the toward direction held: you turn and stab on the same tick (K4 at gap 30).
  With no direction or the away direction held, you stab away.
- Holding away while in a fencing stance does not turn you. Backing away and stabbing still stabs toward the opponent.
- Evidence: v03 §D, v12 §B/B2.

### 3.16 Armed vs unarmed at close range (v08 §D, v10)

- An armed player in stance kills an unarmed attacker who punches or kicks into a mid guard at 12-24 px (the
  attacker walks into the tip).
- Against a high or low guard, an unarmed punch or kick offbalances the armed player (16-32 px).
- A kick disarms a mid guard at 28-32 px and at 8 px.
- Armed stab vs unarmed attack pressed on the same tick: the stab wins everywhere at 8-40 px.
- A disarmed player who runs back to its own sword runs into the attacker's blade (v13 §E, killed t53).

### 3.17 Environments (v10, run with ENV=flat, walls, ledges, ceilings; attacker as p0 and as p1)

| placement | stab mid vs high @20/30/40 | block @30 push | press disarm + stab at t31 | walk high into mid | vs unarmed @30 |
|---|---|---|---|---|---|
| open floor | u-att / K4 / K7 | 14.6 px | K37-39 | walker dies 23 | K5 |
| attacker's back to a wall | same | 14.6 | K37-39 | dies 23 | K5 |
| defender's back to a wall | same | -3.7 (cannot be pushed) | K32 | dies 23 | K5 |
| defender's back to a pit | K37 (offbalanced into the pit) / K4 / K7 | victim falls in, dies t31 | victim falls in (K30); the attacker's later stab lunges into the pit (X59) | walker dies 23, corpse falls | K5 |
| attacker's back to a pit | attacker offbalanced into the pit X34 / K4 / K7 | 14.6 | K37-39 | dies 23 | K5 |
| both on a 3-tile platform | same as open | 14.6 | victim knocked off the platform, survives | dies 23 | K5 |
| inside tunnels 1, 2, 3 tiles high | same as open | 14.6 | K37-39 | dies 23 | K5 |
| attacker on a 1-tile step | nothing ever touches | 0 | nothing | walker steps down and dies 19 | nothing |
| defender on a 1-tile step | nothing | 0 | nothing | nothing | nothing |

Player index never changed an outcome (attacker as p0 and as p1 gave the same cells).

## 4. Myths and negative results

- "Tap attack while running = fleche, hold = throw" is right, but the fleche is a cancelled throw wind-up. It comes out
  6 ticks after the press, not at once, and you are defenceless (no sword flag) during those 6 ticks.
- A press is not a separate move and not a shove. Holding up/down in a bind only drags the other blade and slowly
  pushes. The effect comes from the attack.
- Offbalance does not lead to a guaranteed kill: the victim can still move its guard and can buffer a jump, and a
  disarmed victim outruns you.
- Parrying (changing height into the stab) never disarms. Disarms come only from attacking out of a fresh press or
  reversal (and from unarmed kicks).
- Holding a direction during a stab changes nothing about reach or timing. The guard height does not change the stab
  either.
- Attack presses during the stab's first 14 ticks or during the 6-tick kill hitstop are not buffered.
- Same-height stabs never trade or kill, at any gap or offset.
- Height differences of one tile make sword duels impossible: blades pass over or under.
- The disarmed sword's landing spot is not random (26 px ahead of the attacker over 60 seeds).

## 5. Challenge ideas (solo, scripted dummy)

1. Guard read: the dummy stabs at a random height every 40 ticks from gap 35. Block 10 in a row. Medal on reaction
   time (hold must start at least 4 ticks before contact).
2. Max range: the dummy holds high at a gap that grows by 1 px per success. Kill it with a mid stab. Gold = gap 43.
3. Chain: three stabs in 47 ticks against a dummy that blocks the first two (chain timing 15-24).
4. Fleche runner: the dummy guards low or mid, shown by its tip. Kill it with a fleche from at least 60 px, with the
   right height held during the run.
5. Feint fleche: the dummy counter-stabs at gap 50. Delay your fleche (hold 8-14 ticks) so its stab whiffs, then hit.
6. Press disarm: the dummy stands bound at gap 20 in mid. Disarm it (attack 2-8 ticks after starting the press) 5 times;
   attacks on tick 9+ do not count.
7. Reversal: the dummy presses up at a random moment. Reverse (hold down, attack) within the fresh window to disarm it.
8. Don't self-stun: the dummy switches between high and low in a bind. Attack only when you are at the other extreme.
9. Skewer walk: the dummy alternates high/low/mid every 30 ticks. Walk through it: only enter when it is high or low
   and you are mid.
10. Whiff punish: the dummy whiffs from 46-58 px. Kill it inside the window and avoid the trade ticks.
11. Ledge push: the dummy stands with a pit behind it. Make it fall with one blocked stab or one press.
12. Round start: kill a passive mid dummy from the start positions before tick 26. Hard mode: the dummy copies your
    height after 4 ticks.
13. Low jump-in: the dummy guards high forever. Kill it only with jump-stabs from 60+ px.

## 6. Coverage (what was swept)

- Guard: hold/tap/release timeline on flat ground; forced angles (predecessor). Not swept: guard during jump/run.
- Stab:
  - gaps 8-64 x 3 attacker heights x 4 targets (unarmed, high, mid, low);
  - held direction none/toward/away x heights;
  - chain press ticks 2-40, mash intervals 2-35, presses during hitstop.
  - Environments: open, wall each side, pit each side, 3-tile platform, tunnels 1-3 high, 1-tile step each way;
    attacker as p0 and p1.
  - Postures: duck (armed and unarmed, gaps 10-42), jump (offsets -12..+8), slide (7 slide distances).
  - Not swept: crawl, falling target, stunned target in the air, water/hazards.
- Stab vs stab: gaps 20-60 x offsets -8..+8 x 4 height pairs x both side assignments.
- Fleche:
  - hold length 1-40, release ticks;
  - press gap 30-80 x hold 1/7/10/14 x 4 targets; guard held during the run (3x3);
  - vs counter-stab (6x6); point blank 14-58; air attacks after a jump 1-25 ticks.
  - Flat ground only.
- Bind/press/reversal:
  - bind gaps 8-40 x 3x3 guards;
  - old-guard 3x3 at gaps 14/20/26;
  - fresh press attack ticks 1-16 x 3 opponent guards;
  - reversal 7 start ticks x 15 delays x 3 directions, both presser directions;
  - disarm window at gaps 8-28 for p0 and p1; side asymmetry 8 combinations;
  - environments: wall, pit, platform, tunnels (disarm + follow-up only).
  - Not swept: presses while walking or while the opponent is mid-stab; presses on a step.
- Follow-ups after a press: 6 follow-ups x 8 victim escapes, for disarm and offbalance. Flat ground plus walls and
  pits for one follow-up.
- Skewer: 3x3 heights x 4 index/side configurations; both walking; walk/run/wind-up/jump-in/duck-walk approaches x 4
  defender states x 3 gaps; reaction delays 0-20.
- Unarmed vs armed: gaps 8-40 x 3 guards, same tick and one-sided. Deeper unarmed data is in verified_unarmed.md.
- Not done:
  - stab vs a flying sword (thrown-swords area);
  - crawl / squashed targets;
  - built-in maps;
  - leader/room-border effects;
  - a 1-tile platform duel;
  - ceilings with jumps (the jump-stab in tunnels was mis-aimed: it whiffed in the open too).

## 7. Open questions and lab problems

- Why mid beats high and low in a skewer, and the left-side rule in high-vs-low binds: measured, not explained.
  Probably angle-sign tests that ignore facing (`update_sword_arm`, E:22300-22330).
- The Yule API's "state id" is probably sub-state 0x78. It reads 1 for both armed stance and stab. A mod must use the
  sprite (stab 3/1/0, fleche 5, wind-up 16) or the velocity to tell them apart.
- Lab note: Lua `cond and a or b` silently picks b when a is nil. This bit two of my sweeps (fixed: v09, v10). Anyone
  reusing the helpers should avoid that idiom for death ticks.
- Placement note: in ENV=walls, w4 and w6 are only 32 px apart. Use the right face of w6 (x = 966.5) for cornered tests.
