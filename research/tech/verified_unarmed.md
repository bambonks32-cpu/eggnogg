# Verified: unarmed and body combat (EGGNOGG+)

Agent: unarmed (lab instance 2), two sessions. Status: COMPLETE for the listed scope (see Coverage, section 15, for what
is not swept). Every number was measured in the real game through the lab unless marked "code only".

- Scripts: `<scratch>/lab/unarmed/` — session 1: `b1..b5.lua` (helpers `H.lua`, `H2.lua`, runner `go2.sh`),
  predecessor `e1..e7.lua`; session 2: `c1..c11.lua` (extra helper `H3.lua`, runner `go3.sh <script> [k|s|env:NAME|map:DIR]`;
  k = karate arena `tools/cloud/test_arena`). Raw outputs: `/home/user/eggnogg/.game/inst/2/out/<script>[@ENV].txt`, copies
  `<scratch>/lab/unarmed/<script>[@ENV].out` (c4 on both own maps: `c4_uhzA.out`, `c4_uhzB.out`; c7 karate: `c7_k.out`).
- Own maps: `<scratch>/lab/unarmed/maps/uhzA` (centre room: 3-tile spike pit 16 px deep at x 624..672, a mine at
  x 832..848 with a 3-tile wall right behind it, a spike ball at x 904, 2-tile water at x 960..992) and `uhzB` (same
  without the wall). Swords mode; players are placed unarmed.
- Demo scripts (one per confirmed technique, all print `... WORKS`): `<scratch>/lab/unarmed/tech/t01..t10_*.lua`,
  run all with `tech/run_all.sh` (it prepends `tech/_pre.lua` and picks each demo's map).
- `<scratch>` = `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad`.

Conventions. "t1" is the tick the first input is pressed (the strike state starts on that tick). gap = victim x -
attacker x at the press (feet, px). Victim "front" = faces the attacker (and, if unarmed, guards mid unless stated);
"behind" = faces away. "d" = distance from the victim's feet to a hazard edge. Codes in tables: P victim died by falling
(pit), D victim died (spikes/water/ball), M victim died in a mine blast, B both died, X attacker died, h victim hurt
(12/25), H hurt 24/50 (from behind), K armed defender killed, E armed defender disarmed + hurt, d/Dd disarmed only,
. nothing. Words coined: **hop kick** = the hopping running kick (sprite 60); **knock** = the slide a hit gives the
victim; **push** = moving a body by walking into it; **exit tick** = first tick after a stun.

## 1. Summary table

| Technique / fact | Effect | Input | Window | Diff | Use (fight/speed) | Status |
|---|---|---|---|---|---|---|
| Punch / kick selection | punch at gap <= 22, kick at >= 23 (standing) | attack | 22/23 px exact | 1 | 5/1 | confirmed |
| Height block (fists) | a standing unarmed player blocks a strike at its guard height | hold up / none / down | guard within 4 px of the fist (1 tick from mid) | 3 | 5/1 | confirmed |
| Strike height locked at press | changing aim after the press changes nothing | - | - | - | - | confirmed |
| Punish a blocked punch | counter at k = 3..17 after the attacker's press hits | attack | 15 ticks | 2 | 5/1 | confirmed |
| Height mixup | change aim >= 2 ticks before the press; punch is effectively unreactable | up/down then attack | defender must copy within 3 (punch) / 7 (kick) ticks | 3 (5 to defend) | 5/1 | confirmed |
| Hop kick | 20-tick hopping kick, 25 / 50, reach 24-36 vs mid guard | stance: down+toward+jump+attack; run: toward+attack | any run tick | 2 | 5/2 | confirmed |
| Hop-kick chain (lock) | victim never leaves stun; passive mid guard dies at t79 | re-press on each landing tick | press on landing tick or later | 3 | 5/1 | confirmed |
| Lock breaker: up guard | holding up during the chain blocks hop 3+ | hold up | from hit 2 | 1 | 4/1 | confirmed |
| Lock breaker breaker | relaunch with toward+jump+attack (mid punches) kills the up-holder at t135 | see 5.3 | - | 3 | 4/1 | confirmed |
| Jump-over cross-up | jump over, hop-kick the back twice: kill at t64-65 vs ANY guard, armed or not | toward+jump, then hop toward on landing | landing tick | 2 | 5/1 | confirmed |
| Ring-out kick | the victim slides a fixed distance; it dies if the edge is closer | strike near an edge | d < 14 (punch), 26 (kick), 30 (hop), 22 (air kick) | 2 | 5/1 | confirmed |
| Push off an edge | walking into a body pushes it at 0.69 px/tick; release when it drops | hold toward, release | release on the drop tick (else you follow) | 2 | 4/1 | confirmed |
| Mine kick | knock the victim across a mine: it lights while stunned and dies at lit+44 | kick toward the mine | d <= 26 from the tile | 2 | 4/1 | confirmed |
| Stun exit jump | a jump pressed in the last 10 stun ticks fires on the exit tick | jump | punch hit+4..+13, kick hit+19..+28 | 2 | 4/1 | confirmed |
| Edge save | after a kick near a spike pit, a buffered jump toward the kicker saves d 20-22 | jump toward | hit+19..+29/31 | 3 | 3/1 | confirmed |
| Momentum vs knock | knock is added to your velocity: walking in cuts it (kick d<=26 -> d<=6) | walk toward the attacker | before the hit | 2 | 3/1 | confirmed |
| Air kick vs armed | 25 damage + disarm vs mid / low guard, gap 32-52 | jump toward, attack 13-31 ticks later | see 6 | 2 | 5/1 | confirmed |
| Jump over / slide under a sword | passes a sword guard; only a stab on tick 0-2 (jump) or a low guard (slide) kills you | jump / slide | - | 2 | 5/1 | confirmed |
| Unarmed kills armed | jump over + 2 hop kicks from behind: armed dummy dead at t63-66, any guard | see 6.4 | - | 3 | 5/1 | confirmed |
| Corpse slide | a killing blow slides the corpse 41 px (alive 27); corpses never collide | - | - | - | 2/1 | confirmed |
| Player-slot knock asymmetry | knock 2 px shorter when p1 hits p0 | - | - | - | 1/1 | confirmed |
| Runner cannot be caught | an unarmed player running away is never caught on open ground | hold away | - | 1 | 3/1 | confirmed (search) |
| Duck dodges high | up-aimed strikes whiff over a ducker | down+jump | - | 1 | 3/1 | confirmed |
| Jump dodges strikes | airborne >= 4 ticks before the press: every standing strike misses | jump | - | 2 | 3/1 | confirmed |
| Simultaneous strikes trade | same-tick presses both hit | - | - | 2 | 4/1 | confirmed |

## 2. Surprises (session 2)
1. **The knock is fixed and adds to your own velocity** (4.1): nothing during the stun changes it, but walking into
   the attacker before the hit shortens a kick's slide from 27 to a few px. Every edge kill is "is the edge closer
   than 14 / 27 / 30 / 22 px".
2. **Player slot changes the knock**: p1 knocks p0 about 2 px less than p0 knocks p1 from the same placement.
3. **Pit-wall cling save** (8.2, c12): a victim kicked over a pit edge from 20-26 px that holds toward the edge after
   its stun drifts back and clings to the pit wall 4.5 px above the death line, then can wall-jump out.
4. **Corpses slide 41 px** after a killing kick (alive: 27) and never collide with anything.
5. **Jump over beats every guard**: jump over + two hop kicks in the back kills any guarding dummy, armed or unarmed,
   in 63-66 ticks, faster than the front hop-kick lock (79). The armed defender must stab on the jump's first 1-3
   ticks or it cannot touch you.
6. **The hop lock has an escape (hold up) and that escape has an answer (mid punches, K135)**.
7. **Pushing a body costs nothing** (full walk speed), and a victim that jumps when you push makes you walk under it
   and shoves you into the pit instead.
8. **Same x, same tick**: two players stacked at exactly the same x, facing the same way, both take 24 when both
   punch; alone neither can hit the other.
9. **Stun exit**: jump buffers through a stun (fires on the exit tick), attack never does (one tick later at best).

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
- Latest guard change that still blocks (victim switch tick relative to the press; b2 §A): see the table.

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
| hop / run kick from run, aim = guard | d 6-12, X 14-16, d 18-36 | d 6-12, X 14-20 and 24, d to 36 | d 6-12, X 14-16, d to 36 |
| hop / run kick from run, other aim | h, X 14-20, h to 36 | h, X 14-28, h to 36 | h, X 14-20, h to 36 |
| air kick (pressed 15-25 ticks after the jump) | X 6-16 (body); then d, **an X band (38-44 for kick+15, 44-50 for kick+25)**, d again | X 6-16, **E 32-52** (34-56 for later kicks) | X 12-16, **E 32-52** |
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
| air kick vs up guard | X | X (s 0-6) | s 8-12 d, 14-24 nothing, 26-28 E, 30-32 X | X |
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

## 13. Frame data and constants (unarmed)
| move | startup (first hit tick) | active | total (miss / hit / blocked) | lunge | damage F/B | victim stun | slide | attacker hitstop |
|---|---|---|---|---|---|---|---|---|
| punch | t2 | to t7-t8 | 19 / 14 / 19 | vx +2.0 | 12 / 24 | 12 | 13.7-14.5 | 1 |
| standing kick | t3 (t5-t10 by distance) | to t11 | 22 / 24 / 24 | vx +2.56 | 25 / 50 | 27 | 25-27 | 2 |
| run kick / hop from run | ~t4-t8 | - | ~20 | vx 3.0 | 25 / 50 | 27 | 28-30 | 2 |
| hop kick (stance entry) | t8 at 28 px | until landing (t20) | 20, chain on t21 | rises 6.8, travels 33-43 | 25 / 50 | 27 | 28-30 | 2 |
| air kick | press+1 | until landing | ends on landing | none | 25 / 50 | 27 | 21-23 | - |
| duck attack | as punch/kick | | | | 12-25 / 24-50 | | | |
| slide kick | slide tick 16 (buffer 6..15) | | | vx 2.70 | 25 / 50 | 27 | | |
| walk push | contact | while held | - | 0.69 px/tick | 0 | none | - | - |

| constant | value |
|---|---|
| punch/kick switch | gap 22 / 23 px |
| kick reach | 31 standing, 36 from run, hop 24-36 vs mid guard |
| guard hand y (up / mid / down) | 138.9 / 143.6 / 148.8; block tolerance 4 px; aim moves 10 units/tick |
| knock decay | x0.925 per tick; no input influence during stun |
| corpse slide after a killing kick | 40.8 px |
| body radius / contact gap | 6 / 11.86 px |
| walk push speed | 0.69 px/tick; runner into body: speed halved on contact |
| unarmed run speed | 2.52 px/tick (armed 2.0) |
| stun exit | jump buffered from stun end-9, fires on the exit tick; attack only from exit+1 |
| pit fall | feet x past the edge tile boundary; death at y > 192, ~25-34 ticks after leaving |

## 14. Myths and negative results
- "Hold back to reduce knockback" (Smash DI): no influence at all during the stun; only the velocity you had at the
  hit counts.
- "Push a body by running into it hard": the run is halved and turns into a walk push; no burst.
- "A corpse blocks a doorway / can be kicked": corpses do not collide and cannot be hit.
- "Mashing attack breaks a stun": attack presses during a stun are discarded every tick.
- "Ducking or sliding attacks are special moves": the duck attack is an ordinary punch/kick aimed by the held
  direction; the slide attack is an ordinary kick.
- "A wall behind a mine pins the victim": at the distances a kick reaches, the wall changed nothing (uhzA = uhzB).
- "The hop chain is inescapable": holding up blocks it after two hits (answer: switch to mid punches).
- "You can catch a runner with hop kicks": no; the hop travels ~2 px/tick, a runner does 2.52.
- The run kick with up aim from 40-60 px did not connect in c1/c4: it only reaches 36 px (it needs closer starts).
- "Same tick at the same x, the first player (p0) wins": no, both get hit (10).
- The slide cross-up in c6 C failed only because the slide stopped short of the victim (setup error); verified_crossgame
  2.5 measures it working (24 per punch).

## 15. Coverage
| mechanic | swept | not swept |
|---|---|---|
| punch/kick selection, reach, frame data | gap 6..50 by 1, both facings, 4 directions (b1) | ceilings, platforms |
| guard / block / mixups | switch tick -6..+8, 3x3 heights, reaction delay 0..12 (b2, b3) | p1 as defender in mixups |
| trades | offset -4..+4, gaps 14-31, both slots (b3); same-x overlap, back-to-back (c7) | trades in the air |
| hop kick | entry 10 inputs x 4 start states, chain press tick 8..30, gap 10..60 x 6 postures x front/behind (b5); armed guards (c5) | hop on slopes/steps |
| lock escapes | 7 victim behaviours x 6 relaunch inputs (c7) | mixed relaunch policies |
| stun / exits | 5 hit types x 5 actions x press tick -4..+32 (c3); held input x 7 (c3b) | squash exits (aerial agent has them) |
| knock into hazards | d 0..70 by 2 x 14 methods x p0/p1 (pit); d 0..40 x 7 methods x 3 victim behaviours x p0/p1 x 4 hazards x 2 maps (c4) | ledge drops that survive (plat3), hanging spikes, ceilings, the room border |
| pushing | walk/run x hold length 5..80 x d 0..60 (c2); 4 other contacts; 5 victim answers | pushing an armed player (blade), pushing up/down steps |
| unarmed vs armed | 18 approaches x 3 guards x gap 6..80 by 2 (c5); 6 approaches x 3 guards x stab tick 0..36 (c10); whiff punish k 1..40 x 2 gaps | p1 as the unarmed attacker; armed dummy that turns |
| kill routes | 6 dummy behaviours x 3 starts, beam search depth 6 width 8, 157 macros (c8) | random dummies, starts at walls/edges |
| corpses | slide, walk/run/slide/kick/hop through (c7) | corpse vs thrown sword, corpse on pickups |
| modes | karate arena vs swords map: damage, respawn (c7) | built-in maps 0-4 |
| environments | flat (karate arena, ENV=flat), pits, own hazard maps | walls/ceilings/shafts ENVs for strikes (only the room border at x~1048 in session 1) |
Slot (p0/p1) was swapped for every hazard sweep; all other tables use p0 as the attacker.

## 16. For the mod: solo drills against a scripted dummy
All ticks count from the first tick the player can act; "dies" ticks are the dummy's death tick in the lab (the mod can
detect the ring-out earlier by the dummy leaving the floor over a pit). Dummy "passive" = holds nothing (mid guard).
| # | drill | start | dummy | goal | bronze | gold | perfect (measured) |
|---|---|---|---|---|---|---|---|
| 1 | **Ring-out** (teaches knock distance) | pits map; dummy 20 px from the pit edge facing the player, player 100 px from the dummy | passive | knock it into the pit without falling in | any method, dies by t110 (walk-push t94) | t85 (needs a run kick or hop) | **t80**: run 37 ticks, toward+attack (hop from run); 28 of 60 run lengths work |
| 1b | Ring-out, spike pit | uhzA; same distances, 16 px spike pit | passive | onto the spikes | t100 | t74 | **t69** |
| 2 | **Edge geometry** | dummy at d = 12, 20, 26, 30 from a pit edge (4 rounds), player 28 px away | passive | pick the strike that reaches: punch (d<=12), kick (<=26), hop (<=30) | 2 rounds | 4 rounds | 4 rounds with no wasted strike |
| 3 | **Mine kick** | uhzB; dummy 10 px left of a mine, player 28 px behind it | passive | kick it across the mine and stay alive | dies by t70 | t62 | **t59** (up held 2 ticks, up+attack on t3; lit t15) |
| 4 | **Push, don't follow** | pits; dummy 20 px from the edge, player touching it (13 px) | passive | push it off and stay on the ledge | done | release within 3 ticks of the drop | release on the drop tick (t38 in `tech/t02`) |
| 5 | **Hop lock** | flat; dummy 28 px away, facing you | passive | kill without it ever leaving stun | dies by t100 | t79 (4 chained hops) | t79 |
| 6 | **Guard breaker** | flat; dummy 28 px away | holds up during the stun (or copies your aim) | kill it | t160 (hop + up punches) | t135 (hop, then mid punches) | **t64-65** (jump over, 2 hops in the back) |
| 7 | **Back stab, fists** | dummy 28 px away facing away | passive | kill | t45 | t33 | **t30** (hop on t1, hop on landing) |
| 8 | **Get out of the hole** (defence) | uhzA; player 20-22 px from the spike pit; dummy kicks (up aim) from 28 px | kicks once | survive | press jump toward the dummy in hit+19..+29 (11-tick window) | d 20 (window 11) | d 22 with the press on hit+19..+31 |
| 9 | **Read the hand** (defence) | dummy 14 px away changes height 2-6 ticks before punching | random heights (seeded) | block 10 in a row | 5 | 10 | 10 vs 2-tick changes (copy within 3 ticks) |
| 10 | **Punish the block** | dummy punches mid into your mid guard | punches every 40 ticks | counter-hit 5 times | counter in 3..17 after its press | 5 | 5 hits each within 4 ticks of the window start |
| 11 | **Swordless** | flat; armed dummy guarding mid (or up/low) 28 px away, player unarmed | holds its guard | kill it | disarm by air kick (gap 32-52, kick 15-25 ticks after the jump) | kill by t80 | **t63-64** (jump over, 2 hops in the back) |
| 12 | **Whiff punish** | armed dummy 50 px away stabs once on t1 | one stab | punish it | any hit without dying (hop/kick at k 7..10 after its press: 25) | disarm: air kick (jump at any k 1..40, kick 14 later) | disarm + kill before it re-arms (route not timed) |
| 13 | **Run for it** (defence) | player unarmed 60 px from an armed dummy | chases and stabs | survive 300 ticks | survive | survive without being within 43 px after t30 | (running away always works on open floor: 2.52 vs 2.0 px/tick; needs room) |
Design notes: drills 1-4 are the requested environment kills (easy to understand: "put it in the hole"; hard to
master: the run length or the press tick decides). The dummy can be placed anywhere and scripted tick by tick; no
randomness is involved in any of these numbers (seeded RNG not used by unarmed combat). For p1 as the player, knock
ranges are 2 px shorter: place the dummy 2 px closer or always make the player p0.

How a mod can tell (Yule API): victim HP drop and state (stun = state id of 0x427CA0; the lab sees it as "stun"),
sprite 60 for the hop kick, sprite 18 for the air kick, has_sword going 1 -> 0 for disarms, who died and the death y
(> 180 = pit), a mine fuse thing appearing (type 4), positions for push distances, command bits for the buffered jump.

## 17. Open questions and lab notes
- Ledges that the victim survives (falls onto a lower floor): not swept (ENV=ledges plat3/stairs); ceilings and walls
  ENVs not run for strikes. Hanging spikes and the room border as a "wall" for knock not measured.
- Why the knock is ~2 px shorter when p1 attacks (update order: the victim updates before/after the hit) is not traced.
- Hop chain into a pit with an attacker that survives: needs a "last hit = standing kick" policy; not searched.
- Unarmed vs armed with p1 as the unarmed attacker, and against an armed dummy that turns around after a cross-up.
- Same-x stacked bodies (10): can it happen in play (landing exactly on the same x)? Not tested.
- Lab: `lab.place` in the pits env with x inside the 4-tile wall at 672..704 puts the player in the wall (c2 D cells
  d >= 150 invalid). Run kick "not connecting" in c1/c4 was range, not a bug.

## 18. Evidence index (session 2)
c1 pit sweep (p0/p1, 14 methods); c2 push trace, push-and-stop, victim escapes, chain into pit; c3/c3b/c3c stun exits
and knock; c4 hazards on uhzA/uhzB; c5 unarmed vs armed guard table and stab-whiff punish; c6 duck/slide/air attacks,
cross-ups, head bounce; c7 corpses, overlap, lock escapes, modes (karate and swords); c8 kill-route search; c9 drill
numbers (ring-out, edge save); c10 armed counters; c11 mine drill and unarmed-kills-armed; c12 pit-wall cling trace.
