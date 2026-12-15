# Verified: unarmed and body combat (EGGNOGG+)

Agent: unarmed (lab instance 2). Status: PARTIAL (session stopped). Flat-ground karate results only; see section 8 for what is not tested.
Scripts: `<scratch>/lab/unarmed/` (`b1.lua`, `b2.lua`, ...; helpers `H.lua`, `H2.lua`; runner `go2.sh <script> [k|s|env:NAME]`,
k = karate arena `tools/cloud/test_arena`). Outputs: `/home/user/eggnogg/.game/inst/2/out/<script>[@ENV].txt` and copies
`<scratch>/lab/unarmed/<script>.out`. `<scratch>` = `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad`.
Predecessor scripts e1..e7 (same folder) are cited where used.

Tick numbering: "t1" is the tick on which the button is pressed (the strike state starts on that tick).
"gap" = victim x - attacker x at the press (feet, px). Victim "behind" = victim faces the same way as the attacker
(the attacker hits its back). "front" = they face each other.

## 1. Summary table (filled as results come in; see sections)

| Technique / fact | Effect | Input | Window | Diff | Use (fight/speed) | Status |
|---|---|---|---|---|---|---|
| Punch / kick selection | punch if gap <= 22 px, kick if >= 23 (standing, grounded opponent) | attack | 22/23 px boundary exact | 1 | 5/1 | confirmed |
| Height block (bare fists) | a standing opponent blocks a strike if its guard hand is within 4 px of the fist height chosen at the press | hold up/none/down | see 3.3 | 3 | 5/1 | confirmed |
| Strike height locked at press | changing aim after the press never changes the strike | - | - | - | - | confirmed |
| Blocked punch is punishable | victim counter-attacks at k = 3..17 after the attacker's press and hits | attack after block | 15 ticks | 2 | 5/1 | confirmed |
| Running kick reach | from RUN, attack gives a kick; with 8 ticks of run first it lands at 36 px (standing kick: 31) | run toward, attack | gap <= 36 | 1 | 4/1 | confirmed |
| Hop kick (sprite 60) | a hopping kick: rises 6.8 px, lasts 20 ticks, travels 33-43 px, 25 front / 50 behind | in RUN: toward+attack (or down+toward+attack); from stance in one tick: down+toward+jump+attack | any tick in run | 2 | 5/2 | confirmed |
| Hop-kick chain (stun lock) | re-pressing down+toward+jump+attack on the landing tick starts the next hop at once; 22-tick period < 27-tick stun: victim never acts; kills a mid-guard opponent from 28 px in 78 ticks (4 hits) | down+toward+jump+attack every landing | press on landing tick or later (earlier presses are lost) | 3 | 5/1 | confirmed vs mid/down guard; BLOCKED by up guard |
| Height mixup reaction window | attacker changing height 2 ticks before the press: defender must copy within 3 ticks (punch) / 7 ticks (kick) | - | see 3.6 | 5 (defence) | 5/1 | confirmed |
| Duck dodges high | ducking makes up-aimed punches/kicks whiff; mid and down still hit; a ducker cannot block | down+jump in stance | - | 1 | 3/1 | confirmed |
| Jump dodges strikes | a victim airborne >= 4 ticks before the press is not hit by punch or standing kick (any aim) | jump | jump at press-4 or earlier | 2 | 3/1 | confirmed (front, gaps 14-30) |
| Simultaneous strikes trade | same-tick presses: both are hit; first striker vs mid-mid loses (blocked then punished) | - | offsets in 3.7 | 2 | 4/1 | confirmed |
| Fastest kill from behind | from 28 px: 2 hits (run 1 tick + strike, then strike) kill at tick 30; from 12 px: punch 24 then kick 50... dead at tick 45 | see 4 | - | 3 | 5/1 | confirmed (search) |

## 3. Punch and kick

### 3.1 Selection and reach (b1 §A, §D)
- Standing in stance, no direction held: **punch at gap <= 22 px, kick at gap >= 23 px** (exact, swept 6..40 by 1 px, both
  facings).
- Holding **toward** the opponent (or toward+up/down, or left+right) at the press: a kick comes out at every gap tested
  (14..50), because the press makes you run and the run state's attack is always a kick. Holding **away** turns you
  round and you kick the other way (whiff). Holding up or down alone: punch/kick by distance as above.
- Reach (standing press, opponent standing): punch connects up to gap 22 (hit tick t2 at gap <= 14, t3 at 15..17, t4 at
  18..20, t5 at 21..22). Kick connects up to gap 31 (t5 at 23..25, t6 26..28, t7 29, t8 30, t10 31); at 32 it whiffs.
  With 8 ticks of running first (toward held), the kick lands at gap 36 (t16); at 50 it whiffs.
- Measured from the attacker's position on the contact tick (teleport probe, b1 §B), both strikes reach about 16-19 px:
  the long reach of the kick comes from its lunge (vx +3 on entry), the punch's from its +2 lunge.

### 3.2 Frame data (b1 §B, §C)
| | punch | kick (standing) |
|---|---|---|
| state length, miss | 19 ticks (t1..t19) | 22 ticks (t1..t22), ~24 on hit/block |
| state length, hit | 14 ticks (t1..t14) | 24 ticks (t1..t24) |
| state length, blocked | 19 ticks (timer restarts at 11 when blocked) | 24 ticks |
| first tick that can hit | t2 | t3 |
| last tick that can hit | t7 (at 8-12 px), t8 (at 16 px) | t11 |
| entry lunge | vx = +2.00 | vx = +2.56 (3 then brakes) |
| hitstop on attacker (0x0D) | 1 tick | 2 ticks |
| hitstop on victim | 0 | 0 |
| damage front / behind | 12 / 24 | 25 / 50 |
| victim stun | 12 ticks (stun state) | 27 ticks |
| victim knockback vx | 1.00 then x0.925/tick (about 12-20 px total) | 2.17 then x0.925 (about 20-30 px total) |
| attacker advantage after hit | victim back in stance 1 tick after the attacker | victim back in stance 8-9 ticks after the attacker |

### 3.3 Guard heights and blocking (b2 §A, §B; predecessor e2)
- Unarmed aim (0xC0) moves 10 units per tick toward -40 (up held), 0 (nothing) or +40 (down held); the guard hand y
  (0x58) is 138.9 (up), about 143.6 (mid), 148.8 (down) on flat floor. Full swing mid->up takes 4 ticks, up->down 8.
- The strike height is the attacker's aim **at the press**; changing the direction afterwards changes nothing
  (b2 §B: 0 hits in 108 trials where the attacker switched to the victim's open height after the press).
- The victim blocks when it is in stance (not ducking, running, striking, stunned) and its guard hand is within 4 px of the
  fist. Because mid and up/down differ by about 5 px, **one tick of movement from mid toward the right height already
  blocks**; coming from the opposite extreme takes 3 ticks.
- Neutral vs neutral (both mid): every punch and kick is blocked. To hit a standing opponent from the front you must
  strike at a height it is not guarding.
- Latest guard change that still blocks (victim switch tick relative to the press; b2 §A):
  - punch at 14 px (contact t2): from mid to the right height at press+0... the table shows block when the switch is at
    or before press-1 for mid->up/down vs an up/down punch... see table below.

  Table (one char per victim switch tick -6..+8 relative to the press; H = hit, . = blocked):

  | strike | attacker aim | victim from->to | -6 ........ +8 |
  |---|---|---|---|
  | punch 14 px | mid | mid->up | HHHHH.......... |
  | punch | mid | up->mid | ......HHHHHHHHH |
  | punch | mid | up->down | HH......HHHHHHH |
  | punch | up | mid->up | .........HHHHHH |
  | punch | up | down->up | ......HHHHHHHHH |
  | punch | up | up->down | HHHHHHH........ |
  | kick 28 px | mid | mid->up | HHHHHHHHH...... |
  | kick | mid | up->mid | ..........HHHHH |
  | kick | up | mid->up | ............HHH |
  | kick | up | down->up | .........HHHHHH |
  | kick | up | up->down | HHHHHHHHHH..... |
  (down mirrors up exactly.) Reading: against an up punch at 14 px, a defender at mid blocks if it starts pressing up
  by press+2 (contact t2..t3); against an up kick at 28 px (contact t6) by press+5. From the opposite extreme it needs
  3 more ticks.

### 3.4 What a block does (b1 §C, b2 §C)
- Blocked punch: attacker hitstop 1 tick, its punch timer restarts (state lasts 19 ticks, recoil vx -0.54 at t9);
  victim pushed to vx +0.60 (about 6 px), gets a -10 recoil counter (0x99) that stops it walking forward for 10 ticks but
  does not stop attacks. **The victim can punish**: counter-attack pressed at k = 3..17 ticks after the attacker's press
  hits the attacker (12 dmg; it is in punch recovery and cannot block). k = 1 trades (both hit); k = 2 the victim is hit
  (it left stance into its own strike while the punch was still active).
- Blocked kick: attacker hitstop 2, victim pushed vx 2.17 (about 12 px). Counter: k = 1-2 trade, 3-6 victim hit,
  7-9 whiff (too far), 10-11 counter-kick hits (25), later nothing. A blocked kick is much safer than a blocked punch.

### 3.5 Follow-ups after a hit (b2 §D)
- The victim's guard keeps following its held direction during stun. A victim that holds the attacker's height during
  the stun blocks the follow-up: there is no unblockable loop from the front. The attacker must change height
  (a guessing game), see section 4.
- Mashing attack while stunned does nothing during the stun (attack presses are discarded) and then trades badly.

### 3.6 Height mixups (b3 §A)
- Against a static mid guard the attacker must hold up (or down) at least 2 ticks before the press (j = 0, 1 are blocked;
  j >= 2 hit), punch and kick alike.
- Reacting defender that copies the attacker's direction after a delay of r ticks (attacker starts holding up j ticks
  before the press): punch, j=2: blocks for r <= 3; j=3: r <= 4; j=4: r <= 5; j=6: r <= 8; j=10: always blocks.
  Kick (28 px): j=2: r <= 7; j=3: r <= 8; j=4: r <= 9; j=6: r <= 11; j=10: always. So a late height change before a punch
  is effectively unreactable (50-80 ms); kicks give 120-180 ms.

### 3.7 Postures and trades (b3 §B, §C)
- Victim postures vs strikes (aims mid, up, down; H hit, . miss/block; behind all three hit unless noted):
  - stance mid: `.HH`; guard up: `H.H`; guard down: `HH.` (front). Behind: hit at every guard.
  - duck / crawl toward: `H.H` front and `B.B` behind: up strikes whiff over a ducker, mid and down hit, no block.
  - walking in (front): same as stance (a walking unarmed player still blocks). Walking away: escapes the punch at 20 px
    and the kick at 26-30 px; at 14 px up/down punches still hit.
  - jump: pressed 4+ ticks before the press -> all strikes miss; on the press tick -> all hit; 2-4 ticks after -> hit
    unless the strike height matches (mid often misses at 20+ px).
- Trades (both press, offset -4..+4, both update orders): same tick = both hit (T) in every case tested (gaps 14-31).
  Mid vs mid, the one who presses 2+ ticks first loses at close range (blocked then counter-punched). With different
  aims the earlier striker wins. Update order changes single cells (e.g. gap 14 mid/mid offset -1: T with P0 on the
  left, right player wins with P1 on the left): the frame-perfect outcome depends on player slot.

## 4. Fastest kills (b4 search, predecessor e3/e4/e5)
- Behind (victim passive, facing away): from 28 px kill at tick 30 (toward 1 tick then strike = kick 50, then a second
  strike when free). From 12 px: tick 45 (punch 24 at t2, then toward 1 tick + kick 50 at ~t17, then kick). At a wall
  (victim cornered): tick 57.
- Front, passive mid guard: hop-kick chain from 28 px kills at tick 79 (hits at 8, 28, 57, 78; predecessor pattern A,
  b4 trace). Predecessor policy search: 86 (gap 28), 106 (gap 12), 138 at a wall (wall stops knockback so only punches
  fit). Front searches with the new macro set were running when the session stopped (not finished).
- Stun-lock: punches at a wall (victim stance 1 tick between hits) and the hop-kick chain (victim never leaves stun)
  are both locks vs a passive victim; the punch loop is broken by guarding the right height during stun (b2 §D), the hop
  chain by holding up during stun (b5 §D: after 2 hits the chain is blocked).

## 5. Hop kick details (b5)
- Entry table (b5 §A): from stance only down+toward+jump+attack gives it (the jump with down+direction puts you in run,
  the attack runs in the same tick). From run (even 3 ticks of walking): toward+attack or down+toward+attack.
  Run + attack without a direction = ground kick (sprite 36, vx 3.0). Run + jump+attack = jump then air kick
  (rises 23.9, lasts 36 ticks). Run + down+jump(+attack) = slide (duck state), the attack is not used.
- vs victim (front): mid guard hit at 24-36 px (blocked closer), down guard hit 14-36, up guard never hit (blocked),
  ducker hit 14-22. Behind: 50 damage at 14-36 px at any guard.
- Chain: new hop starts on the landing tick (t21) or any later press; presses before landing are lost.

## 6. Unarmed vs armed (predecessor e7, flat floor, gaps 16 and 28)
- Punch into an armed player in stance at the SAME height as its sword: the puncher DIES (mid vs mid). Up vs up / down
  vs down: the armed player is disarmed (sword knocked loose), no damage. Different heights: 12 damage, no disarm; for
  up-vs-down the puncher still died at t12 after hitting.
- Kick vs armed: same height -> disarm, no damage; different height -> 25 damage, no disarm. From behind: damage (24/50)
  AND disarm at every height.
- Armed stabs vs unarmed defender (e7 B): duck dodges only the UP stab (gaps 20-40); jumping at press-6/-3 (i.e. airborne
  early) dodges mid, up and down stabs; a jump on the press tick is killed. Standing guard does nothing (no block for
  fists vs sword).

## 7. HP (predecessor e6/e6b)
- No regeneration (50 HP stays 50 for 1200 ticks). Respawned player has 100. Leader entering a new room: +25
  (50 -> 75), later 75 -> 100 at the next room entry. Visible low-HP sign: not tested yet.

## 8. Not tested yet
Air attacks/head bounce damage (see verified_crossgame.md 2.1-2.2 for squash), slide as an attack, stun from other
sources and exit-tick jump, body pushing/ledges/hazards (ENV runs), corpses, karate rule differences, respawn
invulnerability hits, juggling, ENV walls/ledges/hazards/ceilings coverage. Coverage so far: flat karate arena only,
plus one wall (room border at x~1048) in predecessor runs.

## 9. Challenge ideas
- "Read the hand": dummy changes height 2-6 ticks before striking; block 10 in a row (teaches 3.6).
- "Punish the block": dummy punches mid into your mid guard; counter within the 3..17 window.
- "Hop lock": kill a mid-guard dummy with the hop-kick chain without letting it act; then a dummy that guards up after
  2 hits forces a mixup.
- "Back attack": kill a dummy from behind in under 45 ticks.

## 10. Predecessor data kept (e1-e7, same instance)
- e3/e4/e5: kill-time searches vs passive victims; e6/e6b: regen (none in 1200 ticks), leader HP +25 on room entry;
  e7: unarmed vs armed tables (see section 6 when written).

(work in progress)

## 4b. Kill search results (b4 rerun, finished after the stop; beam search, passive victim at mid guard, attacker aim up)
Macro notation: `bk5.hop@6` = hold away 5 ticks, then hop kick (down+toward+jump+attack) pressed at tick 6; `w0.std` = plain attack at once.
| start | kill tick | sequence |
|---|---|---|
| front 12 px | 80 | bk5.hop@6, hop@29, hop@52, hop |
| front 28 px | 77 | hop@1, tw1.hop@25, hop@48, std |
| behind 12 px | 33 | bk4.hop@5, std (step back 4 ticks, hop kick 50, kick 50) |
| behind 28 px | 30 | tw1.hop@2, std |
| round start 760 vs 824, front | 111 | tw22.std@23, tw10.hop@58, w2.std@83, hop |
| front 12 px, victim against the right room border | 93 | bk4.hop@5, hop@28, bk8.hop@59, bk8.hop |
| behind 12 px at the border | 31 | bk4.hop@5, hop |
Every fastest front kill uses the hop kick; backing off 4-5 ticks first sets up hop range at close distance.

## 11. Environment kills and pushing (session 2; c1-c4; being merged into the main sections)
Setup: victim unarmed and passive at distance d from a hazard edge, attacker on the far side (front = victim faces the
attacker and guards mid, attacker aims up; behind = victim faces the hazard). ENV=pits (pit edge x=880; a standing
player falls when feet x >= 880.0, exact) and own maps `lab/unarmed/maps/uhzA` (spike pit 16 px deep, mine against a
wall, spike ball, 2-tile water) and `uhzB` (same, no wall). d swept 0..70 step 2, attacker p0 and p1.
- **Knock distance is fixed and decides everything**: the victim dies iff d < the distance it slides. Measured slide
  (flat, passive victim): punch 13.7-14.5 px (10.2 during the 12-tick stun), kick 25-27 (25.1 during the 27-tick stun),
  hop kick 28-30 (28.2 in stun), air kick 21-23 (21.1 in stun). Kill ranges (d, px): punch <=12, kick <=26, hop 6..30
  (d<6 the attacker hops in after it), air kick <=22. Identical for pit, spike pit (16 px drop), water and mine; spike
  ball <=20 for the kick (|dx|<=7 kill zone). Behind = front (same knockback, double damage).
- **Player-slot asymmetry**: with p1 attacking, every kill range is 2 px shorter (kick <=24, hop <=28, air kick <=20),
  because the victim slides ~2 px less (kick 24.9 vs 26.7 px). Reproducible in c1, c4.
- **No influence during stun**: input held by the victim after the hit changes nothing until the stun ends (c3b: knock
  distance identical for none/toward/away/up/down/jump). But **knockback is added to the victim's current velocity**:
  a victim walking toward the attacker (vx -1.02) is knocked with vx 1.50 instead of 2.17 (c3c), and walking away
  increases it. Pit range for the kick falls from d<=26 to d<=6 when the victim walks in.
- **Escape after the hit**: a victim who buffers a jump toward the attacker during the stun (jump fires on the stun's
  exit tick) survives from d 20-26 (kick: kill range shrinks to d<=18 on the spike pit, <=24 at water: it is already
  over the edge when the stun ends unless it was near the far end of the slide). Punch: d<=4 (spike pit).
- **Pushing**: bodies are circles of radius 6 at the feet; walking into a standing body pushes it at your full walk
  speed (0.69 px/tick, gap locked at 11.86, the victim's state stays stance). Running into it halves both speeds
  (2.46 -> 1.23) and the runner drops to stance-walk at once; then it is a walk push. Pushing a passive body off any
  edge always works (pit, spike pit, water, spike ball: every d tested to 40); the pusher must release on the tick the
  victim leaves the ground or it walks in after it (code B). Push-and-stop table (walk from 13 px, hold toward k ticks):
  k=10 kills d 2..6, 20: 6..12, 30: 12..20, 40: 18..26, 60: 32..40, 80: 46..54; more ticks -> the pusher falls too.
- **A victim that walks toward you cannot be pushed** (equal walk speeds: stalemate). A victim that jumps when the
  pusher arrives lets the pusher walk under it, and the pusher is shoved into the pit (c2 ESC walk10/20 jumpE: X).
- Mine (fuse 44 ticks, kill radius 22-24 px): a kick that knocks the victim across or onto the mine tile lights it
  (victim grounded in the tile). Passive victim dies for d<=26 (kick), the punch kills both (the puncher stands within
  22 px). A victim that buffers a jump toward the attacker escapes every time; one that runs away toward the wall dies.
  The wall behind the mine (uhzA) changed nothing at these distances (uhzA = uhzB cell for cell).
- The run kick with up held (run 8 ticks toward+up, then up+attack) did not hit a mid-guard victim in these setups
  (gap 40-60): see section on run kicks.
- Hop chain into a pit: hits every 22 ticks carry the victim ~28 px each; from d=10 the victim falls at t39 (1 hit),
  d=50 at t67 (2 hits); the hopping attacker follows it into the pit unless it stops hopping 1 hop early.
