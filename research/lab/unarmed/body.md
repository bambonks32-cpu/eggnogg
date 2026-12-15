
## 4. Stun, knock and the exit tick (c3, c3b, c3c; karate arena)

### 4.1 Stun lengths and knock (victim passive, standing)
| hit | stun state | knock vx (first tick), decay | slide during stun | total slide | damage front/behind |
|---|---|---|---|---|---|
| punch | 12 ticks | 1.00, 1.27, then x0.925 | 10.2 px | 13.7-14.5 px | 12 / 24 |
| standing / run kick | 27 ticks | 2.17, x0.925 | 25.1 px | 25-27 px | 25 / 50 |
| hop kick | 27 ticks | 2.43, x0.925 | 28.2 px | 28-30 px | 25 / 50 |
| air kick | 27 ticks | 1.82, x0.925 | 21.1 px | 21-23 px | 25 / 50 |
| head bounce (aerial agent) | squash 15 (duck state) | 0 | 0 | 0 | 0 |
| killing blow (corpse) | - | - | - | kick: 40.8 px | - |
- **No influence during the stun**: whatever the victim holds after the hit (toward, away, up, down, jump, toward+jump)
  the slide during the stun is identical to the tenth of a pixel (c3b STUNDX).
- **The knock is added to the victim's velocity at the hit**: a victim walking toward the kicker (vx -1.02) gets 1.50
  instead of 2.17 (c3c). Walking into the attacker before a hit is the only "DI".
- **Player slot**: when p1 is the attacker the victim slides about 2 px less (kick 24.9 vs 26.7 px, hop 27.9 vs 29.9)
  with the same placement and facing (c1). Every edge-kill range is 2 px shorter for p1.

### 4.2 Earliest action after a stun (c3 EXIT; the hit tick = h)
| hit | stun ends | jump: buffered presses that fire | jump leaves on | attack (cannot be buffered) | walking/running starts |
|---|---|---|---|---|---|
| punch | h+12 | pressed h+4..h+13 | h+13 | earliest h+14 (press on that tick) | h+13 if the direction is held |
| kick, hop, air kick | h+27 | pressed h+19..h+28 | h+28 | earliest h+29 | h+28 if held |
- The jump buffer (10 ticks) survives the stun; attack presses during the stun are discarded every tick. So the exit
  options are: jump (or down+jump = duck) exactly on the exit tick, attack one tick later. Demo `tech/t05`.
- Presses on the hit tick itself act before the hit is applied (the victim starts its own action on h); this is the
  trade case of 3.7.

## 5. Hop kick and the lock (b5, c7)

### 5.1 Entry and reach (b5, c5)
- From stance only down+toward+jump+attack gives it in one tick (the down+direction jump enters run, the attack runs
  in the same tick). From run (3+ ticks of walking): toward+attack (or down+toward+attack). Run + attack without a
  direction = ground kick (sprite 36, vx 3.0, same reach as the hop from run). Run + jump+attack = jump then air kick.
  Run + down+jump = slide.
- Vs an unarmed victim (front): mid guard hit at 24-36 px (blocked closer), down guard 14-36, up guard never, ducker
  14-22. Behind: 50 damage at 14-36 px at any guard.
- The strike height of the hop from run follows the aim held at the press, like a standing strike (c5: from run,
  T+attack = mid, up+T+attack = up, down+T+attack = down). The hop from stance rises during its active part: against
  armed guards it behaves as mid at close range and as up farther away (c5 table, section 6).

### 5.2 The chain
- A new hop starts on the landing tick (hop tick 21) or any later press; presses before landing are lost. Period 22
  ticks < stun 27: the victim never leaves the stun. From 28 px, passive mid guard: hits at t8, 28, 57, 78, dead t79
  (`tech/t03`). The chain carries the victim ~28 px per hit, so it is also a ring-out tool (8.4).

### 5.3 Escapes from the chain and the answers (c7 LOCK, victim inputs start at t11; relaunch = input pressed on odd ticks)
| victim does | standard relaunch (down+toward+jump+attack) | relaunch toward+jump+attack / toward+attack (mid punches) |
|---|---|---|
| nothing (mid) | K79 | 3 hits, then blocked |
| holds up | hits 8, 28, then blocked until 135; K158 | **K135** (punch every 11-26 ticks) |
| holds down | K79 | K135 |
| mashes up+jump | K90 | 4 hits, then escapes |
| runs away | **K58** (third hit lands in its back, 50) | K85 |
| walks in holding up | K72 | K112 |
| mashes down+jump (duck) | K79 | K123 |
Reading: the defender's best answer is to hold up (it blocks every hop after the second); the attacker answers by
switching to mid punches (`tech/t10`). Running away is the worst answer (it turns its back). No input found that
escapes both relaunch styles; mashing up+jump escapes the punch relaunch but not the hop.

## 6. Unarmed against an armed opponent (e7, c5, c10, c11; ENV=flat)

### 6.1 Standing and running strikes into a held guard (c5; p1 armed, holding its guard; gap 6..80)
Rule found everywhere: **same height as the guard -> the sword is knocked loose (disarm, no damage); other height ->
damage, no disarm; gap 12-20 -> the unarmed attacker dies on the tip** (it walks into the blade). Gaps 6-10 are inside
the tip: safe hits. Kick range ends at 32 (standing) / 36 (from run).
| attack | vs up guard | vs mid guard | vs low guard |
|---|---|---|---|
| punch/kick aim up | d 6-10, X 12-14, d 16-32 | h 6-10, X 12-24, h 26-32 | h 6-10, X 12-16, h 18-32 |
| aim mid | h, X 12-16, h | d 6-10, X 12-20, d 22-32 | h, X 12-16, h |
| aim down | h, X 12-16, h | h, X 12-24, h | d 6-10, X 12-14, d 16-32 |
| hop from stance | d 6-10, X 12-16, d 18-38, X 40-44 | d 6-10, X 12-18, d 20-24, h 26-38, X 40-48 | d 6-10, X 12-18, h 20-38, X 40-44 |
| hop / run kick from run, aim = guard | d 6-12, X 14-16, d 18-36 | d (X band 14-20) | d (X 14-16) |
| hop / run kick from run, other aim | h, X 14-20, h to 36 | h, X 14-28, h to 36 | h, X 14-20, h to 36 |
| air kick (pressed 15-25 ticks after the jump) | X 6-16 (body), d at 32-36 and 46-56, **X 38-44** | X 6-16, **E 32-52** | X 6-10, **E 32-52** |
| slide (from a run) | passes, nothing | passes, nothing | **X at every distance to 50** |
| walk in | X from 14 | X from 14 | X from 14 |
- The **air kick** is the safe disarm: against mid and low guards it disarms AND deals 25 at 32-52 px (`tech/t08`);
  against the high guard the kicker is killed at 38-44 px (the anti-air of verified_aerial.md).
- From behind every strike damages (24/50) and disarms at any height (predecessor e7).

### 6.2 The armed player's counters (c10; the armed defender stabs at tick s after the unarmed one starts)
| unarmed approach | defender passive | stab s = 0..4 | s = 6..32 | s >= 34 |
|---|---|---|---|---|
| hop from stance, 28 px, vs mid / low guard | h (25) | **X** | h | X (follow-up stab) |
| hop from stance vs up guard | d (disarm) | X | d | d |
| air kick k15, 44 px, vs mid / low | E | E (stab whiffs early) | 14..24: nothing (blocked), 26-28 E, 30-32 **X** | E |
| air kick vs up guard | X | X | 6..12 d, then X | X |
| jump over, 28 px | nothing (lands behind) | **X at s=0** (and s=2 vs up) | nothing | nothing |
| slide from 90 px | nothing (vs mid/up), X vs low | same | same | same |
- So the armed player's answers: a high guard beats every jump-in; a low guard beats every slide; a stab within 4
  ticks of the hop's start beats the hop; nothing reliable beats a well-timed jump over except stabbing on its first
  tick. From the swords report: an armed stab beats any punch or kick pressed on the same tick at 8-40 px, and kills an
  idle unarmed player up to 41 px (t2..t9); a fleche from 30-70 px.
- Fastest armed kill of an unarmed player: the standing stab, death at t2 (gap <= 22) to t9 (41 px), nothing to block
  it (fists cannot block a blade). The unarmed player survives only by being airborne >= 4 ticks before (jump), ducking
  a high stab, sliding under mid/high, or staying beyond 43 px.

### 6.3 Punishing a whiffed stab (c5 B: armed stabs at t1 from gap G and misses; unarmed acts at tick k)
- G = 50: **air kick (jump at k, kick 14 ticks later) disarms + 25 for every k = 1..40**; a hop or standing kick at
  k = 1..6 dies on the lunging blade, k = 7..10 hits (25), later too far.
- G = 60: nothing reaches.

### 6.4 Unarmed kills armed (c11)
Jump over an armed player 24-32 px away (toward+jump, hold toward), land behind it on t38, then hop-kick its back on
the landing tick and again on the next landing: 50 + 50, **dead at t63-66 whatever guard it holds** (mid, up, low;
the defender does not turn). At 36 px the jump lands on its head instead (bounce) and the kill comes at t118.

## 7. Kill routes (b4, c8 beam search; karate arena, attacker p0; times are the victim's death tick)
| start | dummy behaviour | fastest found | route |
|---|---|---|---|
| front 28 px | passive mid | **65** | jump over, hop its back (50), hop again (50) |
| front 28 px | holds up | 65 | same (behind hits are unblockable) |
| front 28 px | copies the attacker's aim (1-tick delay) | 65 | same |
| front 28 px | mashes attack | 126 | hop, jump over + hop, up punch, up punch |
| front 28 px | jumps all the time | 103 | air kick, hop, jump over + hop |
| front 28 px | runs away | none | an equal-speed runner is never caught on open ground |
| front 60 px | passive / up / copy | 96-104 | run 24 + up strike, then jump over + hop... |
| behind 28 px | passive / up / copy / masher | **30** | hop (50) on t1, hop again on landing |
| behind 12 px | passive | 33 | step back 4, hop, kick (b4) |
| front 28 px | passive, hop chain only | 79 | 4 hops (`tech/t03`) |
| front 12 px | passive | 80 | back 5, hop chain (b4) |
- The front hop chain (79) is beaten by the jump-over route (65, `tech/t04`), which also beats every guard.
- Height mixups from the front are only needed against a dummy that blocks the cross-up (none of ours did).

## 8. Environment kills (c1, c2, c4, c9; ENV=pits, maps uhzA/uhzB)

### 8.1 The rule
A knocked victim dies when the hazard is closer than its slide (4.1). Pit edge (pits env, edge x=880): standing feet
x <= 879 stays, 880 falls (exact). Kill ranges (d = feet-to-edge distance; p0 attacking, p1 2 px shorter):
| hit | pit (fall, death ~34 ticks later) | spike pit 16 px deep | water | spike ball (kill |dx|<=7) | mine (tile, wall or not) |
|---|---|---|---|---|---|
| punch (up aim vs mid, or behind) | d <= 12 | <= 12 | <= 12 | <= 14 | 12 (closer: both die, the puncher is within 22 px) |
| kick (up aim, or behind) | <= 26 | <= 26 | <= 26 | <= 20+ (water behind the attacker limited the sweep) | <= 26 |
| hop kick | 6..30 (d < 6: the hopper follows into the pit) | 6..30 | 6..30 | 8..20 | 20..30 (closer: both die in the blast) |
| air kick (jump, kick 14 later) | <= 22 | <= 22 | <= 24 | - | <= 22 |
| walking push | any d (release on the drop tick) | any | any | any (to 34) | pusher dies too unless it leaves |
Front (victim guarding mid, attacker aiming up) and behind give the same ranges (behind doubles the damage only).
Demos: `tech/t01` (pit), `t06` (spike pit), `t07` (mine).

### 8.2 The victim's escapes
- During the stun nothing helps (4.1). After it: a victim who buffers jump toward the kicker in the last 10 stun ticks
  jumps on the exit tick; near a spike pit this saves d 20-22 (kick): press window hit+19..hit+29 (d 20), hit+19..hit+31
  (d 22); d <= 18 always dies, d >= 24 is saved by simply holding toward (c9 D7). Over a real pit (pits env, wall below the edge) holding
  toward from the stun's end saves d 20-26: the victim drifts back to the pit wall and **clings to it at y 187.5,
  4.5 px above the y=192 death line** (c12 trace: x 880.05, wall contact, vy 0), from where it can wall-jump out
  (verified_crossgame.md pit recovery). d <= 18 always dies: it is below y 187 before it reaches the wall. Holding
  toward must start by hit+31 (c9 D7: k >= 32 dies).
- Mine: a victim knocked onto the mine survives by jumping toward the kicker as soon as the stun ends (lit at about
  hit+3..+20, blast at lit+44, stun ends at hit+27); every d survived in c4 "esc". Running away toward the wall dies.
- Walking into the attacker before the hit cuts the knock (kick pit range d<=26 -> d<=6, c2 ESC holdT).

### 8.3 Pushing into hazards (c2)
- Walk push from contact (gap 13): hold toward k ticks, then nothing (pits env, passive victim):
  | k | 5 | 10 | 15 | 20 | 25 | 30 | 35 | 40 | 50 | 60 | 70 | 80 |
  |---|---|---|---|---|---|---|---|---|---|---|---|---|
  | kills at d | 0-2 | 2-6 | 2-8 | 6-12 | 8-16 | 12-20 | 16-22 | 18-26 | 26-34 | 32-40 | 40-48 | 46-54 |
  Closer than the band, the pusher walks in after the victim (both die); farther, the victim stays.
- Run in from 80 px: the first 30 ticks only close the distance; the push then works like a walk push.
- A victim that walks back into you: stalemate, nobody moves. A victim that jumps as you arrive lets you walk under
  it and you get shoved off instead (c2 ESC jumpE: attacker died at d 2-14).
- Jumping into a body, backing into it, a missed hop kick (it pushes 2..16 px), crawling into it: see c2 PUSHOTHER.
- Fastest ring-out from 100 px away (dummy passive, mid guard, 20 px from the edge; c9 D1): hop from run (run 37
  ticks, then toward+attack) pit death t80 (spike pit t69); run kick with up (run 38, up+attack) t81 / t70; run and
  push t94 / t83; walk up and standing up-kick t97 / t86. 28 of 60 run lengths work for the hop.

### 8.4 Hop chain into a pit (c2 D)
From d = 10 the victim falls at t39 (1 hit), d = 50 at t67 (2 hits), d = 90-130 the 4th hit kills by damage at t79.
The hopping attacker follows the victim into the pit unless it stops one hop early (my scripted stop at "victim at the
edge" was too late: B in most cells).

### 8.5 Mine kicks (c4, c11; uhzB, mine tile 832..848)
Kick (up held 2 ticks, then up+attack) a passive dummy standing dv px left of the mine tile: lit / dead ticks
dv 4: 11 / 55; 10: 15 / 59; 16: 20 / 64; 22: 28 / 72 (holding up 3 ticks: +1; 6 ticks: +4). The kicker at 28 px
behind it is outside the blast. A wall behind the mine did not change any cell.

## 9. Pushing and body collision (c2)
- Bodies are circles of radius 6 at the feet (code); contact gap 11.86 when walking in. Walking into a standing
  body moves both at the walker's full stance walk speed (0.69 px/tick); the pushed body stays in stance.
- Running into it: on the contact tick both get half the runner's speed (2.46 -> 1.23), the runner drops to stance
  walking the next tick, then both decay to the 0.69-0.71 walk push.
- Sliders and crawlers pass through bodies (momentum report); corpses never collide (10).
- Two bodies at exactly the same x are not separated (c7: placed at the same x they stay together).

## 10. Corpses and overlapping bodies (c7)
- A corpse does not block: walking, running and sliding pass through it; walking does not push it; kicks and hops do
  not move it (no hit). (Mines are lit by corpses, see verified_hazards.md.)
- **A killing kick slides the corpse 40.8 px** (a surviving victim slides 26.9): kill near an edge and the corpse goes
  over even when a living victim would not (`tech/t09`).
- Simultaneous presses at close range (both attack on t1): facing each other at 2-16 px both punches land (12 each, t7);
  at 24-28 px both kicks land (25 each, t9). Back to back with bodies crossed (-6/-2): both hit (12 each).
  Both facing the same way: the one behind hits the other's back (24, or 50 with a kick at 24-28); at exactly the same
  x, a lone attack never hits, but when both attack on the same tick both take 24 (each is "behind" the other).

## 11. Duck, slide and air attacks against unarmed players (c6)
- **Duck attack**: attack in duck (after the 15-tick lock) gives a punch or kick by distance with the aim of the held
  direction (down if still held): hits mid and up guards at 8-34 px, is blocked by a down guard; behind 24 / 50.
  Presses during the duck lock are lost (unlike the slide).
- **Slide attack**: attack during a slide (buffered from slide tick 6, fires on tick 16) kicks out of the slide:
  25 vs mid and up guards, 50 behind, blocked by a down guard.
- **Air kick vs unarmed**: kick pressed 15-30 ticks after a toward jump hits mid and down guards and duckers for 25
  at about 34-50 px, 50 behind; **an up guard blocks every air kick**. Earlier kicks (5-10) touch nothing.
- **Head bounce**: squash 15 ticks, no damage (aerial agent). In c6 E a kick pressed before the landing on the head
  replaced the bounce (no squash), dealing 25 only at gap 24.
- **Jump-over cross-up** (c6 C): jumping over a passive victim and hopping back kills in 66 (from 20 px), 78 (30),
  90 (40); plain back+attack after landing is slower (97-207).

## 12. Karate maps vs swords maps, HP (c7 D, e6)
- Damage, stun and knock are identical on the karate arena and a swords map. The only difference seen: a killed
  player respawns **unarmed** on a karate map and **armed** on a swords map (respawn at t120 after `lab.kill`, HP 100).
- No regeneration (50 HP stays 50 for 1200 ticks). The leader entering a new room gets +25 HP (50 -> 75 -> 100).
- Punches and kicks do no damage at all during respawn invulnerability (verified_iframes.md).
