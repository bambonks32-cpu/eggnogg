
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
