# Verified sword-duel techniques (EGGNOGG+): fighting manual

Session 1 was written by the sword-duel agent on game instance 1. Session 2 ("s2") was written by the sword-duel
agent on game instance 3. Every number was measured in the real game through the lab with scripted inputs. A claim
that was not run is marked **not tested**.

- `<scratch>` = `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad`.
- s2 scripts are in `<scratch>/lab/swords/s2_*.lua`, with outputs in `<scratch>/lab/swords/out/<script>@<env>.txt`.
  Run one with `./s2_run.sh <script> <ENV|-> [timeout]` from `lab/swords/`. It uses instance 3 only.
- s2 demos are in `<scratch>/lab/swords/tech/s2_*.lua`. `tech/run_all.sh` runs all 13 on instance 3, one after
  another. Last run: 13 of 13 print WORKS.
- Session-1 demos t01..t11 are unchanged.
- Part 2 of this file is the full session-1 report, kept word for word. Where s2 changes a session-1 statement, the
  change is listed in section S10 ("Corrections").

Conventions (same as session 1):
- t1 is the tick of the first listed input. A K/X number is the tick the victim's state becomes dead.
- gap = x distance between the two feet points. p0 starts on the left facing right; p1 starts on the right.
- Guards: high = hold up, mid = hold nothing, low = hold down.
- Outcome codes:
  - K = p1 died; X = p0 died; T a/b = both died;
  - b = blocked; u0/u1 = that player offbalanced (30-tick stun); d0/d1 = that player lost the sword;
  - . = nothing happened.
- "Contact" = the first tick of a block, stun, disarm or death.
- Difficulty 1-5 (5 = frame perfect). Usefulness 0-5 in a real fight.

---

## S1. Session-2 summary table (new or changed material)

| # | Technique | Effect | Input | Window (ticks / px) | Diff. | Use | Status |
|---|---|---|---|---|---|---|---|
| s2-1 | **Latch stab** | Full-height stab that beats a mid guard 3 ticks sooner than a 4-tick hold | hold up (or down) for 1 tick, attack on the next tick; the direction may then be released or reversed | 1 tick of hold is enough; kills mid at gap 40 on t8 (1 tick held), t9 (2), t10 (3), t11 (4) | 2 | 5 | confirmed (M3, demo) |
| s2-2 | Stab height is set at the press | Changing height after the press never changes the stab | - | all post-press switches k 0..10, gaps 30/36/40, p0 and p1 | - | 4 (knowledge) | confirmed (F1, F3b, M3) |
| s2-3 | **Glide-stab opener** | Running stab that is only visible 7 ticks before the hit | from gap 60: hold toward t1-14 with the height held from t1, attack on t15 with toward released | kills on t23 at gap 60, t33 at gap 80 (attack t26) | 2 | 5 | confirmed (A1, demo) |
| s2-4 | Opener table by gap | Fastest kill per gap and defender | table S3 | gaps 40-240 | 1-3 | 5 | confirmed (A1) |
| s2-5 | **Frame advantage table** | Who acts first after each event | table S4 | blocked stab: blocker +26..+31; both guards locked until contact+11 | - | 5 | confirmed (B2, B3) |
| s2-6 | **Guaranteed whiff punish** | Kills against all 8 tested escapes | opponent whiffs at gap 50: high or low stab at contact+9..+13 (or low jump-stab at +1); at gap 56: +3..+11 | 5 ticks (gap 50) | 3 | 4 | confirmed (B1, demo) |
| s2-7 | **Disarm into running attack** | Unarmed victim dies whatever it does | press disarm at gap 20 (up, attack t4), then run toward and mash attack from contact+39..+43 | 3 odd ticks tested (+39, +41, +43); kill t49-t111 | 3 | 5 | confirmed (B1, demo) |
| s2-8 | Self-offbalance punish, full window | Guaranteed against 8 escapes | low stab +5..+27, mid stab +11..+27, low jump-stab +1..+19, walk-in +1..+13 after their stun starts | 23 ticks (low stab) | 2 | 4 | confirmed (B1, demo) |
| s2-9 | Blocked-stab mixup | The blocker's high/low stab after a block is a 50/50 | high or low stab at contact+13..+29 | kills unless the stabber holds the same height | 3 | 3 | confirmed (B1) |
| s2-10 | **Throw reflect** | A high stab into a flat throw from gap 60 sends the sword back and kills the thrower | hold up from k-4, stab at k (k = ticks after the thrower's first input) | gap 60: k 2-11 (10 of 10); must be started before the throw is released (t17) | 3 | 3 | confirmed (C1, demo) |
| s2-11 | Slide under a flat throw | Survive a flat throw at 60-100 px | run toward from k-6, slide (down+jump) at k | gap 60: k 7-14; 80: 7-32; 100: 7-37 | 2 | 3 | confirmed (C1, demo) |
| s2-12 | Fleche against a lob | A runner always kills a player who throws aimed up (U1) | run toward, tap attack | every k tested (9..80), every gap 60-200 | 1 | 3 | confirmed (C1, demo) |
| s2-13 | Throw-block pickup | After the throw is blocked, the thrower can slide to pick the bounced sword up | slide at m ticks after its first input | gap 80: m 30-46; 100: m 30-58; 120: m 42+; 160: m 58+ | 3 | 2 | confirmed (C4) |
| s2-14 | **Full flip against a copier** | Beats a defender that copies your height with no delay | hold high 4+ ticks, switch to low, stab 1-5 ticks later (gap 30) or 1-2 ticks later (gap 40); or the mirror | gap 40: kill t14-t21 | 4 | 3 | confirmed (F3, demo) |
| s2-15 | Parry windows by start height | Latest guard switch that still blocks | table S8 | from mid into H/L: press+2 (gap 30), +5 (gap 40) | 3 | 4 | confirmed (F2) |
| s2-16 | **Block ring-out** | A blocked stab pushes the defender about 18 px; with a drop 4-19 px behind them they fall and die | stab at gap 30 into their mid guard | death t35; on flat ground the same stab is only blocked | 1 | 4 | confirmed (E, demo); extends session-1 #17 |
| s2-17 | **Press ring-out spot, map 2** | A press near the map-2 hole staggers the victim into it | left player x 2192, right 2212, hold up + attack t12 (offbalance) or t4 (disarm) | death t54 / t46; at x 2552 only a stun | 2 | 4 | confirmed (G2, demo) |
| s2-18 | **Step-down trap, map 0** | Stabbing down off a one-tile step into a lower high guard kills the attacker | defender stands about 10 px beyond the step edge (x 2750) holding high; attacker at 2720 stabs mid | attacker dies t18; on level ground the same stab kills the defender t4 | 1 | 3 | confirmed (G2, demo) |
| s2-19 | Built-in CPU | Copies guard height, never attacks; blocks every stab, fleche and throw tried | - | 0/20 for 17 of 18 openers | - | - | confirmed (G1) |
| s2-20 | **CPU killer** | Press disarm, keep up, switch low, stab when the stun ends | walk in to gap <= 20, hold up, attack 3 ticks later, down from +28, attack +33 | 20 of 20 start gaps 30-68; kill t52-t70 | 2 | 2 (CPU only) | confirmed (G1, demo) |
| s2-21 | Bind push off a ledge | Holding forward in a mid-mid bind pushes the other player off a ledge | hold toward | idle victim falls t44-113 by distance; victim who pushes back holds | 1 | 3 | confirmed (H2) |
| s2-22 | Room-half bind rule | Who wins binds and presses near the room centre depends on the room half, not on the player index | - | p0 on the left wins at left x <= 760; p1 on the right wins at left x >= 800 (centre about 792) | - | 4 | confirmed (F6, E); corrects session-1 #9 |
| s2-23 | Lunge reach while walking | Walking forward adds about 2.5 px of stab reach; walking back loses up to 4.6 px | walk, then stab with the direction released | 43.0 still, 45.2-45.8 walking forward 4-16 ticks, 39.8 / 38.4 walking back 4 / 8 ticks | 2 | 3 | confirmed (D1) |
| s2-24 | Back-turned block | Turning around in time still blocks a stab | turn by n5 (gap 20), n7 (30), n10 (40) against a stab pressed at t5 | - | 2 | 2 | confirmed (D7) |

---

## S2. Method notes (s2)

- `s2_common.lua` adds `duel2` (players symmetric about x 792), `trial` (stops 3 ticks after the first death and
  records death, disarm, first stun and block-flag ticks), `sched` (input schedules) and `first_act` (earliest tick
  on which a fresh jump press turns into a jump state).
- **Lab trap 1:** right after `lab.place` a player is in the air for about 6 ticks. A duck pressed on settle tick 3
  became a jump. Press posture inputs on settle tick 10 or later.
- **Lab trap 2:** "jump on tick 1 while holding toward" from stance gives a run, not a jump. Rows labelled JI j1 in
  the A1 output are really fleches.
- **Lab trap 3:** a throw input pressed at gap 56 or less gives a stab (fencing range).
- **Lab trap 4 (my bug, found and removed):** B2a' first showed p1's blocked stab recovering at t24 instead of t33.
  The probe ran from the state after the trial, not from the start. B3 re-measured 84 cells (slot x side x 7 room
  positions x 3 gaps): always t33. **There is no p0/p1 asymmetry in blocked-stab recovery.**
- **Lab trap 5:** the G2 map battery cell "stab mid vs high" did not pre-hold the guard, so the high guard was still
  rising and the stab was blocked. With the guard held 20 ticks first, a mid stab kills a high or low guard at every
  room position (B4: 46 positions x 6 gaps, both slots, both guards).

---

## S3. Block A: openers by distance

Defenders: H/M/L = holds that guard; U = unarmed; D = armed duck; F = walks forward; B = walks back. Kill ticks
count from the attacker's first input. The best opener for each cell was found by searching every family:
- ST = stand stab; WS = hold toward + stab (fleche when running); GL = glide stab; FF = forced-run fleche;
- JI = jump-in; SL = slide; TH = throws N (flat), U1 (aimed up), D2/D5 (aimed down).

| gap | vs H | vs M | vs L | vs U | vs D (duck) | vs F | vs B |
|---|---|---|---|---|---|---|---|
| 40 | mid stab t1, K7 | latch stab (up/down t1, attack t2), K8 | mid stab t1, K7 | stab t1, K9 | stab t1, K7 | glide/stand stab t2, K7 | only forced-run high fleche (attack t9), K25 |
| 60 | low fleche (tap t6) or low glide t15, K23 | fleche or glide t15, K23 | mid/high glide t15, K23 | glide t16, K24 | fleche/glide, K23 | glide t5, K15 | flat throw, K47 |
| 80 | fleche t16 or glide t26, K33 | same, or flat throw t2, K33 | same, or flat throw, K33 | flat throw, K33 | fleche/glide, K33 | glide t12 / fleche t4, K21 | flat throw t3, K63 |
| 100 | fleche/glide, K43 | flat throw t2, K38 | flat throw, K38 | flat throw, K38 | flat throw, K40 | K27 | U1 throw, K70 |
| 120 | flat throw, K43 | flat throw, K45 | flat throw, K43 | flat throw, K43 | flat throw, K43 | K32 | K82 |
| 160 | flat throw t3, K53 | flat throw, K53 | flat throw, K59 | flat throw, K53 | flat throw, K53 | K38 | K103 |
| 200 | flat throw, K66 | flat throw, K66 | flat throw, K77 | flat throw, K66 | flat throw, K66 | K47 | K110 |
| 240 | U1 throw t3, K74 | U1, K74 | U1, K74 | U1, K74 | U1, K74 | K51 | K116 |

Reading the table:
- Up to 40 px the stand stab is fastest. Against a mid guard you need a height, and the **latch stab** (s2-1) costs
  only 1 extra tick.
- From 60 to 80 px the running stabs win.
- From 100 px a thrown sword is the fastest kill against every passive defender. A long fleche or glide at 200-240
  only kills on t91-t110.

**Which openers can be reacted to** (reaction about 12 ticks; "visible" = the tick the attack state starts, compared
with the hit):

| opener | visible before the hit | reactable? |
|---|---|---|
| stand stab at 40 | 6 ticks (t1 to K7) | no |
| glide stab at 60-80 | 6-7 ticks | no: the defender must guess the height before the press |
| fleche at 60-80 | 16 ticks after the tap | yes, just (guard by 16 ticks after the tap) |
| flat throw at 60-120 | wind-up from t2, sword arrives t28-t43 | yes (24-40 ticks) |
| throw at 160-240 | 50-70 ticks | easily |

**Defender answers (A2)**, n = tick the answer starts:
- Gap 40, stand high stab: hold up by n7. Forced-run high fleche: up by n11.
- Jump-in low: low guard by n17, or a mid/high stab at n1-13 wins.
- Fleche at 60: the matching guard by n22 (16 ticks after the tap). A mid stab at n1-18 beats a low fleche.
- Glide at 60: guard by n22, which is only 7 ticks after the press, so it must be guessed.
- Flat throw at 60-120: a high stab or high guard blocks it (s2-10 for the reflect). A forward jump also wins.
- Throw at 160: a low guard blocks it and the bounce kills the thrower.
- U1 throw at 240: a high guard blocks it.

Scripts: `s2_a1_lib.lua` (+ `s2_a1a/b/c.lua`), `s2_a2_answers.lua`, summariser `sumA.py`.

---

## S4. Block B: frame advantage, punishes, frame traps

### S4.1 Frame advantage (B2, B3)

"Acts" = the first tick a jump press becomes a jump state. Advantage = attacker's first tick minus the other
player's first tick; positive = the other player is ahead.

| event | attacker can act | other player can act | advantage to the other player |
|---|---|---|---|
| blocked stab, any height, gap 16-20 | t33 | contact+1 | +31 |
| blocked stab gap 24 / 28 / 32 / 36 / 40 | t33 | contact+1 | +30 / +29 / +28 / +27..+25 / +26 |
| whiffed stab (gap 46-58) | t24 | t2 | +22 |
| press offbalance (attack t12) | presser t37 | victim t43 | presser +6 |
| press disarm (attack t4) | presser t31 | victim t35 | presser +4 |
| self-offbalance (mid stab into a high bind) | - | - | +30 to the opponent |
| same-height clash (both stab, gap 30) | t33 | t33 | 0 |
| parry high->mid at the press | - | - | +29 to the parrier |
| blocked fleche (run from 120, tap t32) | t70 | t60 | +10 to the blocker |
| blocked jump-in (mid, gap 40, attack t24) | t62 | t37 | +25 to the blocker |

- After any blocked stab **both guards are frozen until contact+11**. The blocker can jump at contact+1, but cannot
  change guard height before contact+11.
- B3: the blocked-stab numbers are the same for p0 and p1, on the left or the right, at room positions 620-960.

### S4.2 Punishes (B1)

Method: the punisher answers at contact+k (k = 1..43, odd). The victim tries 8 escapes from contact+1:
- pas (nothing); hold H; hold M; hold L;
- jb (jump back); sa (mash stab); du (duck); wb (walk back).

"Guaranteed" = all 8 escapes die and the punisher never dies.

| after | guaranteed punish | not guaranteed |
|---|---|---|
| whiff at gap 50 | high or low stab at +9..+13; low jump-stab at +1 | - |
| whiff at gap 56 | high or low stab at +3..+11 | - |
| self-offbalance (opponent stabbed mid into your high guard, gap 20) | low stab +5..+27; mid stab +11..+27; low jump-stab +1..+19 (jump at +1..+15 with attack 10 later also works); walk-in +1..+13; running attack +11 | - |
| press disarm (gap 20, attack t4) | running attack (run toward, mash attack) at +39..+43 | earlier answers: the unarmed victim outruns you |
| blocked stab at gap 20/26 (you blocked) | none | high or low stab at +13..+29 kills unless the stabber holds that same height; low jump-stab kills unless it holds low: a 50/50 |
| blocked stab at gap 30/40 | none | none found |
| press offbalance | none | - |
| blocked jump-in | none | H/L mixup at +19..+23 |
| flat throw blocked by your low guard (gap 130) | none | walk-in or throw kills unless the thrower runs or jumps away |

### S4.3 Frame traps, safe pressure, option selects

- **The stab chain is not a frame trap (H3).** After a blocked stab, switch height from tick 17 and press again at
  t20. Results by defender:
  - passive, copying, jump-back and back-walking defenders all blocked it;
  - a defender who stabs at t20 kills the chainer (X23-26), except a low stab against a chain to low (blocked);
  - at gap 36 a jump-back defender was killed (K6).
- **No safe pressure exists with the stand stab.** A blocked stab leaves you -26..-31, which is more than the whole
  next stab (23 ticks). The only "safe" approach is staying out of range.
- **Bind option selects (B2b, gap 20, 9 attacker sequences x 9 defender choices, lag 0 and 3, both sides):** results
  follow the room-half rule (s2-22). No attacker sequence beat all 9 defender choices on both sides.
- **Press bait fails (H4).** Holding up 1-6 ticks then going mid, to bait a reversal (down + attack 2 later): the
  baiter is disarmed (d0) for any bait of 1-2 ticks or more.
- **Stun inputs (H6), during a 30-tick offbalance:**
  - held or late attack: nothing;
  - toward + attack held: a run on exit;
  - late down+jump: a duck 5 ticks after exit;
  - a late jump: a jump on the exit tick (t43). Buffer the jump.

Scripts: `s2_b1_lib.lua` (+ `s2_b1a.lua`, `s2_b1b.lua`), `s2_b2_frames.lua`, `s2_b3_side.lua`, `s2_b4_mvh.lua`,
`s2_b4b_mvh_px.lua`, `s2_h1_invent.lua`.

---

## S5. Block C: the sword against flying swords (C0-C4, rerun with the thrower stopping at release)

Throw used: run toward t1-17, attack t2-18. The sword leaves at t17. Defender p1 at gap g.

**C0, passive guards** (B = blocked, y = defender died after a bounce, K = thrower died):

| gap | flat throw N: M / H / L | aimed down D2 | aimed up U1 |
|---|---|---|---|
| 60 | dies t28 / **blocks** / dies | blocks (M, H) / dies (L) | never hits a standing player |
| 80 | dies / **blocks** / dies t33 | blocks (M, H) / dies | never hits |
| 100 | dies / **blocks** / dies t38 | blocks (M, L), H dies | never hits |
| 120 | **blocks** / dies / dies t43 | L blocks | never hits |
| 160 | **blocks** / dies / **blocks** | L blocks (M/H die t73) | never hits |
| 200 | dies / dies / **blocks** t68 | does not arrive | never hits |

- Unarmed targets die to every flat or D2 throw (t28-t75).
- **C1, stabbing into the throw at tick k** (height held from k-4):
  - gap 60 high stab: reflect kill (thrower dies) for most k 2-26, block otherwise;
  - gap 80 high: block k1-36 (reflect at k15-16);
  - gap 100 high: block k1-42;
  - gap 160 low: block k1-47;
  - gap 200 low: block k1-62;
  - a stab at the wrong height always dies.
- **Slide under a flat throw:** see s2-11. Sliding into a D2 throw dies before k 29 and blocks after.
- **Fleche:** see s2-12. A fleche also reflects a flat throw at 120 (k43+) and 160 (k57+).
- **C2, two throws:** a throw against a throw from 100-220 px mostly trades or passes. The data has a slot asymmetry
  that is my own artefact (p1 keeps running after its throw). **Not trusted.**
- **C3, close-range throws:**
  - a forced-run throw at 16-24 px gets the thrower killed;
  - against a low guard at 28-60 px a forced-run throw kills (K20-28); against mid or high the thrower dies;
  - an air throw out of a jump always got the thrower killed.
- **C4, after a blocked throw:**
  - the thrower can slide-pick the bounced sword (s2-13);
  - a thrower who runs in and attacks dies;
  - at 120/160 the blocker's mid stab kills the thrower at n22-50.
- **H9:** running in to stab against a throw from 100 gets the runner killed at every timing (X27-33).

Script: `s2_c1_flying.lua`.

---

## S6. Block D: the duel and movement

- **Reach (D1)**, versus a still high guard, toward released before the press: 43.0 px standing; 45.2 / 45.6 / 45.8
  after walking forward 4 / 8 / 16 ticks; 39.8 / 38.4 after walking back 4 / 8 ticks.
  - Keeping toward held gives a fleche from gap 58 up (64 px from stance). That is a different move.
- **Back-walk escape (D2):** walking back survives a stand stab only when started at press-8 (gap 30), -3 (36) or
  +1 (40).
- **Cross-up (D3), armed jump over from 16-32 px** (lands behind on t37):
  - the idle defender does not turn;
  - the jumper's turn-stabs were blocked at gaps 16/24, and at gap 32 the jumper died (X62);
  - a defender that turns at the right tick kills the jumper.
  - Result: no free kill. Why a blade facing away still blocks is **not explained**.
- **Slide (D4):**
  - armed slide, then attack 16-24 ticks later, kills a high guard (K56-71; it trades if the slide starts early);
  - it kills a mid guard only with a late slide (s >= 38-42);
  - a low guard blocks or kills the slider;
  - a low stab at n >= 44 kills a slider who slid at t30 from 120 px.
- **Leaving fencing range from gap 40 (D5):** walking back gets out by t20, a back jump by t19, a forced run back
  by t17.
- **Runner against a still guard (D6):**
  - a mid-guard runner kills high and low guards (K60);
  - a high or low runner dies to a mid guard;
  - high against low trades.
- **Back turned (D7):** see s2-24.
- **Turn-stab after running away (H5):** no extra reach. It only kills from 20-35 px after 6 ticks.
- **Re-tap fleche (H12):** a second fleche starts only after the first ends (re-tap at +30..+40 gives a second
  wind-up about 2 ticks after stance).

Scripts: `s2_d1_move.lua`, `s2_h1_invent.lua`.

---

## S7. Block E: the duel in environments (tile edits; attacker as p0 and as p1)

Battery of 12 situations x 13 geometries x 2 attacker sides (`s2_e1_env.lua`). The left player stands at
776 - gap/2.

| geometry | what changes |
|---|---|
| pit 4-19 px behind the right player (pitR4), or 0-15 px (pitR0) | p0 attacking: a blocked stab, a mid stab into high, a self-offbalance, a high-low bind, a blocked fleche and a flat throw all end with p1 falling and dying (t32-t51). **s2-16** |
| pit behind the left player (pitL0) | p1 attacking: the same ring-outs on p0 (t35-t76). p0 attacking: p0's own blocked stab at 30 sent p0 back into its own pit (X35) |
| drops behind both (plateau) | both ring-outs; a blocked mid stab at 30 killed both (T35/35) |
| wall right behind the defender | push reduced to 1-8 px; a blocked fleche from 100 then kills (K51), and a flat throw kills sooner (K35 instead of K41) |
| corridor (walls both sides) | as the wall case |
| ceilings 2 or 3 tiles high | no change in any of the 12 situations |
| water pool behind the defender (waterR) | p0 attacking: a blocked stab, mid stab into high, self-offbalance or high-low bind killed p1 on t8-t10. Why the water kills so fast was **not checked** |
| right player one tile up (stepR) | almost nothing connects: blocks only, or nothing |
| left player one tile up (stepL) | almost nothing connects |
| either step | a flat throw from 100 got the thrower killed on t17 (stepR with p0 throwing, stepL with p1 throwing) |

- **E2, across a pit of 1-3 tiles** (both at the edges, p1 holding high):
  - every p0 action ends with p0 falling in (f0), except a fleche over a 3-tile pit, which killed p1 (K22);
  - flat throws traded (T42-45).
- **E3, defender alone on a 1-3 tile platform:**
  - a 1-tile platform: a mid stab into an up/down guard killed (K4) with both falling;
  - most other actions made the attacker fall (X29-X42).
- Suspect cell: the flat p0 cell "mid stab into high at 30" read "b". B4 (clean sweep) says K4 at every position.
  Treat that E cell as a harness error.
- **H1:** a stab off a 1-tile drop does not shorten recovery (first jump t24 in every case).
- **H2:** see s2-21.
- **Not tested:** spikes and other hazard tiles (ENV hazards); moving platforms; ENV ledges in s2.

---

## S8. Block F: height games

- **F1 / F3b / M3, height is set at the press.** After the press the direction does nothing. Before the press, 1 tick
  of holding is enough for a full stab height (s2-1):

| ticks of up held before the press | angle at press, +3, +6 | vs mid guard | vs high guard | vs low guard |
|---|---|---|---|---|
| 0 | 0 / 0 / -1 | blocked | K7 | K7 |
| 1 | -19 / -40 / -40 | K8 | blocked | K8 |
| 2 | -27 / -40 / -40 | K9 | blocked | K9 |
| 3 | -34 / -40 / -40 | K10 | blocked | K10 |
| 4 | -40 / -40 / -40 | K11 | blocked | K11 |

  Releasing up or pressing down after the press gave identical rows. Down mirrors up.

- **F2, parry (latest switch that still blocks):**

| defender switch | against | gap 30 | gap 40 |
|---|---|---|---|
| mid -> high or low | stab at that height | press+2 | press+5 |
| opposite extreme -> that height | stab at that height | press-1 | press+2 |
| high or low -> mid | mid stab | press+0 | press+3 |
| high -> low sweeping through mid | mid stab | blocks for k -3..+2 | 0..+5 |

  Never blocks: a mid<->low switch against a high stab, or a mid<->high switch against a low stab.

- **F3, against a copying defender** (copies your guard sign N ticks late):
  - N = 0 (perfect copier): only a full flip wins (s2-14). Gap 30: 46 of 441 sequences kill. Gap 40: 16 of 441.
  - N = 4-8: any switch wins, for example mid then high with the stab 2-3 ticks later (gap 30: 102-172 of 441).
- **F5, fleche and air stab:**
  - the fleche height is locked at the tap (switching during the wind-up or hop did nothing; the flecher then walked
    into the mid guard and died, X70);
  - an air stab out of a jump (attack at a = 16) can still be switched to low until press+6 (K33 against mid).
- **F6, room-half bind rule** (s2-22): see S10, correction 1.
- **M1:** with up held from t1 and the stab at t2, the stab angle keeps rising to -40 during the lunge.

Scripts: `s2_f1_height.lua`, `s2_m1_misc.lua`, `s2_m3_latch.lua`.

---

## S9. Block G: the built-in CPU and built-in maps

### S9.1 The CPU (poke 0x55A184 = 1 after `lab.reset`; p1 is the CPU)

- **G0:** the CPU copies the opponent's guard height with a delay of about 2-3 ticks (guard -23 one tick after up,
  -40 from the next; returns to +40 within 3-4 ticks of a switch to down). It never attacked in any test.
- **G1, 18 openers x 20 start gaps** (success = CPU dead and p0 alive):

| opener | kills / 20 | note |
|---|---|---|
| high fleche, low fleche, fleche with mid->low or mid->high switch after the tap | 0 | blocked or nothing |
| glide stab high; glide mid then low | 0 | all blocked |
| stand stab mid with a switch 2 ticks after | 0 | blocked at 28-43; nothing beyond |
| run throw flat; run throw down (wind-up 14-15) | 0 | **the thrower dies** (t59-t142) |
| run throw down from t22 (map-runs method) | 2 | only at gaps 58 and 62 (K38, K40); thrower dies at 66+ |
| jump-in low (jump t1, attack t10) | 0 | blocked |
| empty jump then low stab on landing | 0 | jumper dies at gaps 42-56 |
| cross-up then turn-stab | 0 | jumper dies at 14-18 |
| press disarm | 0 | disarms (d1) every time but does not kill |
| **press disarm then low stab when the stun ends** | **20** | K52-K70 (s2-20) |
| walk-in mid (skewer) | 0 | nothing |
| slide under then stab back | 0 | slider dies |

### S9.2 Terrain spots on built-in maps (centre room; coordinates are feet x)

The battery (stab, block, presses, fleche, jump-in, throw, walk-in) was run every 40 px across the starting room.
- Map 0: room 5, x 2640-3168, starts at p0 2872, p1 2936.
- Map 2: room 4, x 2112-2640, starts at p0 2344, p1 2408.
- Map 3: room 5, starts at p0 2872, p1 2936.

| map | x | terrain | what happens |
|---|---|---|---|
| 0 | 2640-2739 | upper floor (top y 96) | normal duel |
| 0 | 2740 | one-tile step down to y 112 | **step-down trap (s2-18):** attacker at 2720, defender at 2750 holding high: the attacker's mid stab gets the attacker killed (t18) |
| 0 | 2760-3000 | flat floor (y 112) | normal duel: high fleche at 64 kills t25; flat throw at 100 kills t38 |
| 0 | 3040 | the right player one tile higher | the fleche and jump-in are blocked; the flat throw kills the thrower (X34) |
| 0 | 3120 | near the right wall | high fleche from 64 kills sooner (t12); the flat throw is blocked |
| 2 | 2244-2275 | **lethal hole** (no floor) | a player placed over it dies on t7 |
| 2 | 2192 / 2212 | 32 px left of the hole | **press ring-out (s2-17):** press offbalance kills t54, press disarm kills t46 |
| 2 | 2232 | right player (x 2262) placed over the hole | it falls and dies t7; an attacker who stabs follows it in (T33/7) |
| 2 | 2472 | right player placed over the second hole | same pattern: T33/7, K7 |
| 2 | 2512 | flat | a mid stab into high killed the attacker (X44): not explained |
| 2 | 2592 | near the right wall | high fleche kills t12 |
| 3 | 2640-2770 | stepped floors (y 64, 80, 96) | normal at 2680-2720; at 2760 (one tile above the defender) a mid stab kills the attacker (X12), and so does a walk-in (X60) |
| 3 | 2800-2960 | broken terrain (y 96-144) | most actions never connect |
| 3 | 3040-3080 | flat (y 80) | normal duel |

Scripts: `s2_g1_cpu.lua`, `s2_g2_maps.lua` (+ `s2_g2_m0/m2/m3.lua`). Map 4 and map 1 were **not tested**.

---

## S10. Corrections to session 1 and to other reports

1. **Session-1 #9 / §3.7, "left-side up/down bind":** the real rule is a room-half rule.
   - With p0 on the left, p0 wins at left x <= 760 and p1 wins at left x >= 800 (room centre about 792).
   - With p1 on the left, p1 always won in my sweep (F6).
   - This agrees with the iframes report's half-room correction.
   - The same rule decides presses: in the E battery at left x 766 (gap 20), p0's presses were blocked while p1's
     presses offbalanced or disarmed p0.
2. **Session-1 §3.17, "Player index never changed an outcome":** false near the room centre, for the reason in 1.
   The E battery (attacker p0 vs p1 at the same spot) differs in every bind cell.
3. **Session-1 §2.1, "from mid you need 4 ticks of holding":** that is true for the guard (block rule). A stab
   latches its height after 1 tick of holding (s2-1). The stab angle then keeps rising to -40 during the lunge.
4. **Session-1 §4, "height differences of one tile make sword duels impossible":** mostly true on tile edits, but on
   map 0 (x 2740) and map 3 (x 2760) a mid stab from the upper floor lunges off the edge onto a lower high guard and
   the attacker dies (s2-18).
5. **Session-1 #13 / §3.13, parry windows:** the latest switch depends on the starting height (table S8 / F2). From
   mid it is later (press+2 at gap 30, +5 at 40) than session 1's high-start numbers.
6. **Iframes report, frame table:** its blocked-stab numbers (-30/-28/-25 by gap) agree with B2 (+31..+26). Add:
   - both guards are frozen until contact+11;
   - p0 and p1 recover identically (B3). My own earlier "p1 recovers at t24" was a probe bug, not a game fact.
7. **Iframes report, "thrown sword blocked: NOT MEASURED":** now measured (S5). The blocker is ahead. The thrower can
   slide-pick its sword at m 30-58. A thrower who follows in with a stab dies.
8. **Map-runs report, fleche height switch after the tap:** does not work on flat ground (F5). Against the CPU it
   was 0/20.
9. **Map-runs report, run throw down from t22 against the CPU:** works only from gaps 58-62 (2/20). The thrower dies
   at every other gap tested (66-126).
10. **Things report, guard block windows against thrown swords:** consistent with C0 (high blocks 60-100, mid 120,
    low 160-200). No change.

---

## S11. Myths and negative results (s2)

- "Switch height after you press attack to fool the guard": never works (F1, F3b, F5). Only an air stab can be
  re-aimed (until press+6).
- "A stab chain is a frame trap": it is not (H3). Any defender who stabs on the re-press tick wins.
- "Bait the reversal with a short press": the baiter gets disarmed (H4).
- "A slide pickup goes straight into a stab": the slider dies (H8, X70+).
- "Running in beats a throw": it does not (H9, X27-33).
- "Dropping off a ledge while stabbing recovers faster": no (H1, first jump t24 every time).
- "Same-tick mirror actions favour one slot": no (H7). Fleche vs fleche blocked; H vs L fleche trade T32; M vs H
  stab at 43 trade T11; walk-in H vs L trade T16.
- "Empty jump-in baits a whiff": a high stab at n1-8 or n31-40 kills the jumper; mid/low only at n33 (H10).
- "The CPU can be beaten by any mixup": it copies height in 2-3 ticks. Only the press disarm route wins.
- "A cross-up gives a free stab": no (D3).

---

## S12. Coverage (s2)

| block | swept | not tested |
|---|---|---|
| A openers | 8 gaps x 7 defenders x 9 families x every press tick 1-60 (`s2_a1*`); 25 openers x 11 answers x answer tick n 1-60 (`s2_a2`) | gaps between the listed ones; p1 as the attacker in A (mirror covered by H7 / B3) |
| B frames / punish | 10 events x first-act probes; 7 events x 8 responses x k 1-43 x 8 escapes x both punishers (`s2_b1*`); bind OS 9x9 x 2 lags x 2 sides; side/slot/position recovery (84 cells); mid vs held guard over 46 positions x 6 gaps x 2 slots x 2 guards | punishes on built-in maps |
| C flying swords | 6 gaps x 3 aims x 3 guards; stab/slide/fleche at k 1-80; two throws; close throws 16-60; 4 follow-ups x m | throws against a ducking or jumping defender; throws in tunnels |
| D movement | walk 0-16 ticks both ways; back-walk starts -12..+12; cross-up 4 gaps x stab and turn ticks; slide timings; range exits; runners 3x3; back turned | crawl; falling targets |
| E environments | 13 geometries x 12 situations x 2 sides; pits 1-3 tiles; platforms 1-3 tiles | spikes and hazards; moving parts; slopes |
| F height | post-press switch k 0-10; parry 4 switch types x k -10..+10; copier N 0-8 x 441 sequences; fleche/air switch; latch j 0-4 x 3 after-inputs x 3 guards | latch while running (fleche) |
| G CPU / maps | CPU guard trace; 18 openers x 20 gaps; maps 0, 2, 3 centre rooms, 12 spots x 8 tests | maps 1 and 4; rooms other than the start room |
| H inventions | 11 ideas (H1-H10, H12) plus M1/M3 | H11 (skipped) |
| I drills | 12 drills designed from measured lines (S13) | the drills are not built as a mod |

---

## S13. Block I: solo drills against a scripted dummy

Times are in ticks (60 per second). A mod detects success using only per-player x, y, vx, vy, grounded, facing,
state, has-sword, dead and sprite. "Dummy" = the scripted opponent.

| # | drill | dummy script | success | relaxed / good / best | mod detection |
|---|---|---|---|---|---|
| I1 | Latch stab | Stands at gap 40 in mid guard | kill with one stab | kill by t11 (4-tick hold) / t9 / t8 (1-tick latch) | dummy.dead becomes true; ticks counted from the player's first direction input; player state = stab at the hit; player not dead |
| I2 | Glide opener | Gap 60, guards high or low at random (its tip sprite shows which) | kill on the first approach | by t35 / t28 / t23 | dummy.dead; player vx > 4 within 8 ticks before the hit (glide), not a fleche (no wind-up sprite) |
| I3 | Whiff punish | Whiffs a stab from gap 50 at a random moment, then picks one of 8 escapes | kill it | stab within contact+3..+22 / +9..+13 / +9 with no wasted input | dummy state = stab with no contact; then dummy.dead and player alive; record the tick of the player's press relative to the dummy's stab start |
| I4 | Disarm and finish | Bound at gap 20, mid; after a disarm it escapes at random | disarm, then kill the unarmed dummy | kill by disarm+110 / +70 / +50 | dummy has-sword goes false while the player's stays true; then dummy.dead |
| I5 | Self-offbalance punish | At gap 20 the dummy stabs mid into your high guard at a random time | low stab punish | stab at stun+5..+27 (any kill) / within +5..+15 / +5 | dummy state = stun; then dummy.dead within 30 ticks of the stun start; player alive |
| I6 | Parry from mid | From gap 40 the dummy stabs high or low after a random delay, holding the direction only 1 tick before | block it by switching from mid | survive 10 / survive 10 in a row / survive 10 with every switch at press+3..+5 | player not dead; dummy state stab then stance; player guard sprite at the dummy's height on contact |
| I7 | Beat the copier | Copies your guard height with no delay, gap 40 | kill it | kill by t21 / t17 / t14 | dummy.dead; player alive |
| I8 | Throw reflect | Runs and throws flat from 60 px at a random tick | survive; best is to send the sword back into it | survive (high block) / reflect kill / reflect kill with the stab started within 6 ticks of the dummy's first run tick | player not dead; a sword thing reverses vx; dummy.dead with player has-sword true |
| I9 | Slide under | Throws flat from 100 px at random | survive by sliding | slide within the window (k 7-37) / slide k 20-37 (late, reactive) / slide, then pick the sword up and kill | player not dead; player sprite = slide during the sword's pass; optional: player has-sword false then true |
| I10 | Punish the lob | Throws aimed up from 100-200 px at random | kill it with a fleche | kill by t110 / t80 / t60 | dummy.dead; player state run or fleche sprite before the hit |
| I11 | Ring-out | Stands at gap 30 with a drop 4-19 px behind it, mid guard | make it fall | dummy dead within 3 stabs / 1 stab / 1 stab with death by t35 | dummy.y passes the floor; dummy.dead; the player's stab count from state changes |
| I12 | CPU slayer | The built-in CPU from a random gap 30-68 | kill it | kill by t100 / t75 / the measured line (t52 from gap 30 to t70 from gap 56) | CPU.dead; player alive; CPU has-sword goes false first |

---

## S14. Open questions (s2)

- Why a mid stab into a held high or low guard kills from gap 27 up but self-offbalances at 26 and below. This is the
  bind range, but the exact test is **not explained from code**.
- The room-half bind rule: the boundary between left x 760 and 800 was not swept per pixel.
- The waterR kills on t8-t10 (E): is the water lethal, or is something else killing the player?
- Map 2 x 2512: a mid stab into high killed the attacker (X44) on what looks like flat floor.
- Cross-up blocks with the blade facing away (D3).
- C2 (two throws) needs a rerun with both throwers stopping at release.
- Latch while running: does 1 tick of height before a fleche tap set the fleche height? **Not tested.**
- Drills I1-I12 are designs; they were not built as a mod.

---

## S15. Session-2 files

- Scripts (`<scratch>/lab/swords/`):
  - `s2_common.lua`, `s2_run.sh`, `sumA.py`, `s2_00_sanity.lua`, `s2_00b_duck.lua`;
  - `s2_a1_lib.lua`, `s2_a1a.lua`, `s2_a1b.lua`, `s2_a1c.lua`, `s2_a2_answers.lua`;
  - `s2_b1_lib.lua`, `s2_b1a.lua`, `s2_b1b.lua`, `s2_b2_frames.lua`, `s2_b3_side.lua`, `s2_b4_mvh.lua`, `s2_b4b_mvh_px.lua`;
  - `s2_c1_flying.lua`, `s2_d1_move.lua`, `s2_e1_env.lua`, `s2_f1_height.lua`;
  - `s2_g1_cpu.lua`, `s2_g2_maps.lua`, `s2_g2_m0.lua`, `s2_g2_m2.lua`, `s2_g2_m3.lua`;
  - `s2_h1_invent.lua`, `s2_m1_misc.lua`, `s2_m3_latch.lua`.
- Outputs: `<scratch>/lab/swords/out/*.txt`.
- Demos (`<scratch>/lab/swords/tech/`):
  - `s2c.lua` (helper copy), `run_all.sh`;
  - `s2_latch_stab.lua`, `s2_glide_opener60.lua`, `s2_whiff_punish50.lua`, `s2_disarm_runthrow.lua`, `s2_selfoff_lowpunish.lua`;
  - `s2_throw_reflect60.lua`, `s2_slide_under_throw.lua`, `s2_fleche_vs_lobber.lua`, `s2_flip_vs_copier.lua`;
  - `s2_block_ringout.lua`, `s2_press_ringout_map2.lua`, `s2_lowground_spear_map0.lua`, `s2_cpu_disarm_kill.lua`.

---
---

# Part 2: Session-1 report (kept word for word; see S10 for corrections)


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
