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

