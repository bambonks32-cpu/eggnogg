
## 17. Player roles, update order, binds, trades, facing (session 2)

### 17.1 Player slot and side
- e02 ran every placement with player 0 attacking and with player 1 attacking. Player 0 on the left and on the right
  gives the same 133 rows on flat. Player 1 as attacker differs from player 0 in 15-21 of 133 rows per map; every
  difference is one of: the bind rule (17.2), an unarmed striker walking into an armed tip (R cells that move by one
  gap step), and a few jump-stab cells at the range edge (one step). No slot has a general advantage.
- Same-tick unlike trades (e05 B; stab vs punch / kick / hop / air kick, offsets -6..+6 ticks, gaps 12-44, both slots):
  the armed stab wins every cell where either side touches. Exceptions: an air kick that left the ground >= 0 ticks
  before a stab pressed at gap 30 is not hit (the jumper passes over the tip), and a mid stab vs a jump pressed
  1-3 ticks after it at gap 30 loses to the jumper's held tip on the way down.
- Same-height stab clash at equal ticks: no death for either slot (session 1 4.3, re-checked in e05 A both slots).

### 17.2 Bind side rule (e07, e07b) [corrects verified_swords #9]
- Setup: both armed, gap 16-26, one holds high, the other low; one stabs. Result per (who stabs, which side, room x).
- e07b output (left player at bx = 1240..1440, step 8; gap 20; S = the stabber offbalanced the other, B = blocked):

| left player x | player 0 left, stabs | player 1 right, stabs | player 1 left, stabs | player 0 right, stabs |
|---|---|---|---|---|
| 1240..1320 | **S** | B | **S** | B |
| 1328..1336 | B | B | **S** | B |
| 1344..1440 | B | **S** | **S** | B |

- Rule: in each bind at most one player's stab offbalances; the other's is blocked. With player 1 on the left, the
  left player (player 1) always wins. With player 0 on the left, player 0 wins while it stands at x <= 1320 (room
  centre), nobody wins at 1328-1336, and player 1 (right) wins from 1344 on. The winner's blade reads +27 in the guard
  field 0xC0 (the loser's -27/-40), which a mod can read before the stab. Camera x was logged; whether the switch
  follows the camera or the room is open (22).
- So "the left player wins the bind" (verified_swords #9) holds only in the left half of the room or when player 1
  is on the left. A mod drill should place the dummy so the rule is known, or detect who offbalanced whom.
- Mid stab into any bind is blocked (12.2 rows `stab M`). Offbalance follow-up: a stab after offbalancing the bound
  defender (e09 M4) did NOT kill in any timing tried (negative).

### 17.3 Facing away and cross-ups (e05 C)
- A victim facing away has no guard against the attacker: stabs kill at gap 8-42 at every guard, jump stabs 20-72,
  walking in with the tip out kills; unarmed blows against an armed back disarm everywhere and never kill the
  striker (the back has no tip toward it).
- Cross-up: a jump over the victim lands behind it; the victim turns to face on its next input and the guard flips
  the same tick (15: turning has no gap), so a cross-up only works if the attack lands before the victim presses
  toward. Not built into a drill.

## 18. Myths and negative results (session 2)
- "A one-step height difference is too small to matter": false; the lower player's ground attacks never reach (12.5).
- "Low ceilings make crouching necessary": false; 16 px tunnels fit a standing player and change only jumps (12.4).
- "Walls change nothing but pushes": almost; they also change short-range jump attacks (12.3) [corrects my summary
  draft].
- "The corner is an infinite": false (16.2).
- "A stunned player is invulnerable for some ticks": false; and it cannot block either (14).
- "Hitting a kicked victim again on open floor is a combo": false; the victim slides out of reach (14).
- "Stab pressed early into a respawning body waits for the first vulnerable tick": false on the ground (16.8).
- "Ducking dodges most thrown swords": only against throws pressed within ~100 px; farther flat throws drop into the
  duck box (19) [corrects session 1 item 14].
- "The left player wins binds": only in part of the room (17.2) [corrects verified_swords #9].
- "Offbalance then stab is a guaranteed kill": not observed (17.2).
- "An unarmed player can fight from below a step": no; it dies on the armed upper player's tip (12.5).

## 19. Thrown swords (e06d, flat; thrower runs from far left holding attack, release pressed at the listed gap)

Press gaps 42, 54, ..., 282 (21 steps of 12). Letters: K victim killed, B blocked, R thrower killed, . miss.

| aim | sA mid | sA high | sA low | sU | dA (duck) | dU | jump (unarmed) | jump (armed) |
|---|---|---|---|---|---|---|---|---|
| flat | `KKKKKKBBBKKBBBKKKK...` | `RRBBBBBKKKKKKKKKKK...` | `KKKKKKKKBBBBBBBBBB...` | `KKKKKKKKKKKKKKKKKK...` | `......KKKKKKKKKKKK...` | `......KKKKKKKKKKKK...` | `.......KKKKKKKKKKK...` | `.......KKKKBBBKKKK...` |
| up | `...........KBK.......` | `...........KKB.......` | `...........KBK.......` | `...........KKK.......` | `...........KK........` | `...........KK........` | `...........KKK.......` | `...........KBK.......` |
| down | `...........KKBBKKKB..` | `...........KBKBBBBB..` | `...........KKBKKKKK..` | `............KKKKKKK..` | (see raw) | (see raw) | (see raw) | (see raw) |

- A flat running throw kills a standing unarmed player from 42 to 246 px. Armed guards block in bands that depend on
  where the sword is in its arc: mid guard blocks at 114-138 and 174-198, high guard from 66-114 (inside it dies or
  the thrower runs onto its tip), low guard from 138 on.
- **Duck and jump dodge only near throws**: ducking dodges press gaps <= 102, a jump <= 114; beyond, the sword has
  dropped into the box. [corrected s2: session 1 item 14 said ducking dodges most throws]
- Up and down throws reach only 174-198 (up) and 174-258 (down) px.
- Not measured: the block advantage of a blocked thrown sword (the e03 setup failed).

## 20. Dummy drill designs with measured medal ticks

Each drill: setup -> what the player does -> how the mod detects success with the official API -> medal ticks.
All ticks are from the drill's first tick unless stated.

| # | drill (mode) | setup | success detection | gold / silver / bronze | evidence |
|---|---|---|---|---|---|
| D1 | **Corner kick-kick** (FISTS) | dummy unarmed, back to a wall, player 28 px away | dummy hp loss twice while its state stays stun between the hits | 2nd hit tick 27 (press h+10..h+19) / 28-30 / 31-33 | e09 M1, d02 |
| D2 | **Block and punish** (THE SALLE) | dummy stabs mid on t5 from gap 20 / 26 / 36; player holds mid | dummy dies by stab after a block | death 18 / 19 / 22 (gap 20 / 26 / 36) = gold; +1..+3 silver; +4..+12 bronze | e09 M2, d05 |
| D3 | **Step-down stab** (THE SALLE) | player on a 1-tile step 8 px from the edge, dummy below 24-46 px away | dummy death by stab | death tick 10 gold, 11 silver, any kill bronze | d01, e02 up1 |
| D4 | **Meaty respawn** (THE SALLE) | dummy respawns 30 px away | dummy death on R+16 | R+16 gold (press R+5..7 or R+11..12), R+17-19 silver, later bronze | d08 |
| D5 | **Air kick chain** (FISTS) | dummy holds up / down / toward at random, player 44 px away | dummy dead | tick 127 gold, <= 137 silver, any kill bronze | e08 M, d06 |
| D6 | **Jump the low stab** (THE SALLE) | dummy low-stabs on t5 from gap 16-24 | dummy death before tick 12 | death 7 gold (gap 16-20 jump t2), 8-9 silver, 10 bronze | e09 M3, d10 |
| D7 | **Duck the throw** (THE SALLE) | dummy runs in from 100 px and throws flat | player alive 60 ticks after the release with state duck at release | survive = pass; press duck <= 6 ticks before release = gold | d07, e06d |
| D8 | **Stairs duel** (THE SALLE) | player below a 1-tile step, dummy on top guarding mid | dummy death | only jump stabs work: kill by tick 30 gold | e02 up1 |
| D9 | **Wake-up guess** (FISTS, defence) | dummy punches the player (stun), then follows up at a random height or walks in | player survives / blocks | walk away or match height = pass (14 matrix) | e06 B |
| D10 | **Bind side** (THE SALLE) | player in a high/low bind on the room's left vs right half | player offbalances the dummy | pass/fail; teaches the rule in 17.2 | e07b, d04 |

## 21. Coverage

| area | covered | not covered |
|---|---|---|
| Invulnerability windows | respawn, room entry, death, win; hazards (s1); every other state scanned per tick (e04) | wall cling beyond 2 ticks |
| Hurtboxes | 23 postures (s1) + 21 animation timelines (e04) | crawl timeline in tunnels |
| Attack x posture | 19 attacks x 7 postures x gaps on 7 maps, both slots, both sides | pits / hazards maps, other rooms than the centre |
| Heights | 16 and 32 px steps, victim or attacker on top, 8 and 24 px from the edge | slopes (none in the tile set seen), drops of 3+ tiles |
| Walls | victim at 0 / 8 px, attacker at 0 px | both players in a 1-tile-wide pit |
| Ceilings | 1, 2, 3 tiles; both inside, mouth in/out | jump height under 1 tile measured directly |
| Frame data | 16 scenarios (13) | thrown sword blocked, fleche whiff, hop whiff |
| Stun | punch and kick stun, open floor and corner, 10 wake-up options x 5 follow-ups | stun from other sources (offbalance stun recovery measured in verified_swords) |
| Trades / order | same and unlike trades, both slots, facing away | three-way scenarios |
| Thrown swords | 3 aims x 8 postures x 21 ranges | standing (non-running) throws by range, throws at steps |

## 22. Open questions
- Jump height and air time under a 1-tile ceiling (inferred only from 12.4 cells).
- Wall cling longer than 2 ticks: is any tick protected (expected no).
- Block punish at gaps 30 and 40: is there any follow-up that reaches (walk + stab, fleche)?
- Bind side rule: does the x = 1328 switch move with the room (test in other rooms) and what code decides it.
- Advantage of a blocked thrown sword (e03 setup to be fixed: thrower must stop before the blocker's tip).
- Offbalance follow-up (17.2): why the stab after a bind offbalance never killed.
- Session 1 2.1 row "stab gap 16, presses R+1..R+9 kill on R+16" vs d08 (no kill at gap 16 on the ground): the two
  setups differ (t07 A placed the attacker in the air); one clean rerun with both on the ground would settle it.
