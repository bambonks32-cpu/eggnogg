
## 12. Environments (session 2; e02_geo on 7 maps, both player slots)

### 12.1 Method
Maps `maps/geo_*` are 5-room maps whose centre room (x 1056..1584) holds one feature; everything else is flat:
`flat`; `up1` / `up2` (floor raised 1 / 2 tiles from x 1392); `wall` (solid wall, face at x 1472, full height);
`t1` / `t2` / `t3` (ceiling 1 / 2 / 3 tiles above the floor from x 1376 to the room's end). For each map and each
placement (below) the script ran 19 attacks x 7 victim postures x the gap sweep (stabs 8-60 step 2, runs and jumps
16-80 step 4, fists 6-40 step 2), with player 0 as attacker in every placement and player 1 as attacker in every
placement (flat, wall, tunnels) or the first placement (steps): about 60,000 trials. Each victim faced the attacker
and held its guard; each attacker held its aim 22 ticks before the press. Placements: flat `L`/`R` (attacker left /
right); steps: victim on top 8 or 24 px from the edge and attacker below (`vic up e8/e24`), or the reverse
(`att up e8/e24`); wall: victim's back on the wall (`vic wall w0`), 8 px off it (`w8`), attacker's back on it
(`att wall w0`); tunnels: both inside, victim inside 8 px from the mouth and attacker outside, and the reverse.
Raw rows: `out/e02_geo@<map>.txt` (one line per attack x victim with one letter per gap); tables below were made with
`summ.py`, differences with `cmp.py`.

### 12.2 Flat reference (attacker player 0 on the left; player 1 and the right side give the same table, 17.1)

| attack | sA mid | sA high | sA low | sU | sU up | dA | dU |
|---|---|---|---|---|---|---|---|
| stab M | B | B | B | K8-40 | K8-40 | K8-42 | K8-40 |
| stab H | S8-26 K28-42 | B | B8-26 K28-42 | K8-40 | K8-40 | . | . |
| stab L | S8-26 K28-42 | B8-26 K28-42 | B | K8-40 | K8-40 | K8-42 | K8-40 |
| fleche M | B, R24-28 | K16-72 | K16-72 | K16-80 | K16-80 | K16-80 | K16-80 |
| fleche H | K32-72 R16-28 | B | K28-72 | K16-80 | K16-80 | . | . |
| fleche L | K32-72 R16-64 | K28-72 | B | K16-80 | K16-80 | . | . |
| jstab k6 | . | K44-72 | K32-72 | K20-72 | K20-72 | K20-64 | K20-60 |
| jstab k12 | B, R36-40 | K56-68 R28-36 | K44-68 | K24-64 | K24-64 | K20-60 | K20-56 |
| jstab k18 | K40-56 B | K64-68 R36-44 | K32-68 | K32-68 | K32-68 | K28-64 | K28-60 |
| jstabL k12 | R56-64 B | K64-68 X48-60 | B | K24-64 | K24-64 | K20-80 | K20-80 |
| walk M | B | K42-62 | K42-62 | K14-62 | K14-62 | K14-62 | K14-62 |
| walk H | R30-62 | B | X30-62 | K14-62 | K14-62 | . | . |
| walk L | R30-62 | X30-62 | B | K14-62 | K14-62 | K14-62 | K14-62 |
| fist M | D, R12-20 | D, R12 | D, R12 | B | B | H | H |
| fist U | H, R12-24 | D, R12 | H, R12-16 | H | B | H | . |
| fist D | H, R12-24 | H, R12-16 | D, R12 | H | H | H | H |
| hop | D/H, R16-64 | D, R16-64 | H, R16-64 | B/H | B | H | H |
| akick k8 | R32-72 | R32-72 | R32-72 | . | . | . | . |
| akick k14 | D, R56-72 | D, R40-72 | D, R56-72 | H | B | . | . |

Reading: in the bind range (gap 8-26) a stab at another height offbalances (S) or is blocked (B) depending on the
bind rule (17.2); beyond it, it kills to gap 42. A high stab and a high fleche never touch a ducker. Kill ticks per
cell are in the raw rows (field "K a..b").

### 12.3 Walls and corners
A wall right behind the victim (0 or 8 px) or right behind the attacker changes **no ground stab, walk-in or fist
cell**. What changes (35 of 133 rows with the victim's back on the wall, 20 at 8 px): jump stabs and air kicks at short
gaps (the attacker cannot sail past a cornered victim, so it lands on its blade or hits it: e.g. jstab k6 vs sA low
`...KKK` becomes `KK.KKK`, akick k14 vs sU hits from gap 20 instead of 32), a few hop-kick cells, fleche cells at long
range, and the block letter (a cornered victim cannot be pushed, so the recoil flag is not set). Knockback against a
wall is what matters: it keeps an unarmed victim in reach and creates the corner combo (16.1). A blocked stab against a
cornered defender: push -3.7 px instead of 14.6 (verified_swords 3.17, not re-measured).
Ring-outs: no pit maps in this session; see verified_unarmed 8 and verified_swords 3.17 (edge kill distances).

### 12.4 Low ceilings (tunnels 1, 2 and 3 tiles high)
- Players are 16 px tall, so **a 1-tile (16 px) tunnel fits a standing player**: nobody is forced to duck or crawl.
- t2 and t3: all 133 rows identical to flat (a standing jump rises about 23 px and fits under 32 px).
- t1: every ground row identical to flat; only jump stabs and air kicks change (the jump hits the ceiling at once):

| attack (t1, both inside) | sA mid | sA high | sA low | sU | sU up | dA | dU |
|---|---|---|---|---|---|---|---|
| jstab k6 | . | K20-24 | K20-24 | K20-24 | K20-24 | K20-24 | K20 |
| jstab k12 | K20-32 | R20-24 B | K20-32 | K24-32 | . | K20 | . |
| jstab k18 | R32-36 B | K40-76 R20-36 | K32-76 X20-28 | K20-72 | K20-72 | K20-52 | K20-52 |
| jstabL k12 | K20-24 B | R20-24 B | K20-32 | K24-32 | K24-32 | K20-80 | K20-80 |
| akick k8 | R32-72 D | R20-68 D | R32-68 D | H | B | D | H |
| akick k14 | R40-72 D | R20-72 D | R40-72 D | H | B | D | H |
- So in a 1-tile tunnel a jump stab on air tick 6 reaches only 20-24 px (flat 20-72), and air kicks hit an unarmed
  standing player at all gaps (they come out low and fast). Attacker inside / victim outside and the reverse: same
  as flat for ground attacks; jump stabs from outside into the mouth reach only the first tiles.
- Not measured: the jump height and duration under a 1-tile ceiling (inferred from the cells only).

### 12.5 Height differences (steps of 1 and 2 tiles)
One step (16 px), attacker player 0; `vic up e8` = victim on top 8 px from the edge, attacker on the floor; `att up e8`
= attacker on top 8 px from the edge, victim on the floor:

| attack | lower attacks upper (vic up e8): sA mid / sU | upper attacks lower (att up e8): sA mid / sA low / sU / dU |
|---|---|---|
| stab M / H / L | . / . (never, any gap, any guard) | M: K34-46 / K24-46 / K34-52 / K34-50; L: K24-46 / K24-46 / K26-48 / K34-48; H: mostly R or . |
| fleche M/H/L | . / . | kills from 20-48 (M/L), 20-80 vs unarmed |
| walk-in tip | . / . | walk off the edge into the lower: M K34-38 vs sA mid, K34-62 vs sU |
| jump stab k6..k18 | K24-48 vs sA mid/low, K20-56 vs sU (the only way up) | K24-72 |
| fists, hop | . (never) | unarmed upper walks off into the armed lower's tip: R; vs unarmed lower: nothing |
| air kick | disarms the armed upper (D), hits the unarmed upper (H), often dies on the blade (R) | upper unarmed dies on the armed lower's tip (R36-72) |

- The upper player's ground stab only touches the lower one when the lunge carries it **off the edge**: from 24 px
  back from the edge no ground stab ever connects (all cells "."), from 8 px it kills on tick 10-26 (step-down stab,
  16.7). The same holds at 2 steps (32 px), with smaller windows (stab only K48-52 from 8 px).
- Two steps (32 px, `up2`): **the lower player cannot touch the upper player with anything** (every lower-attacker
  cell is "." or R: the lower jumper dies on the upper blade). The upper player kills with fleche (K24-80), jump stabs
  (K28-72) and walking off with the sword out (K34-62).
- Full tables: `out/tab_up1.md`, `out/tab_up2.md` (generated from `out/e02_geo@up1.txt`, `@up2.txt`).

**Stairs-duel table** (who can kill whom, armed / unarmed):

| height difference | lower armed | lower unarmed | upper armed | upper unarmed |
|---|---|---|---|---|
| 0 (flat) | everything (12.2) | | | |
| 16 px (1 step) | jump stabs only (k6-k18, 20-56 px) | air kick: disarm / 25 dmg, often dies on the upper blade | step-down stab (<= 8 px from the edge, gap 24-46), fleche, jump stab, walk off | nothing safe vs an armed lower (walks into its tip) |
| 32 px (2 steps) | nothing | nothing | fleche 24-80, jump stab 28-72, walk off 34-62 | nothing vs armed lower |
Advantage: the **upper** player, always; the lower player's only answer to one step is the jump stab.

## 13. Frame data (session 2 e03 measured unless cited; flat; ticks from the press = tick 1)

First actionable = first tick on which a fresh jump (or attack) press by that player acts on the same tick, searched
from the tick after contact. Contact = first tick the victim was touched (hp drop, stun, block recoil, disarm).

| attack | first hit tick (startup) | active ticks | whiff: attacker first actionable | on hit | on block | evidence |
|---|---|---|---|---|---|---|
| stab (M/H/L, standing) | t2 at gap <= 22 ... t9 at gap 41 | t1-t16 (verified_swords 2.2) | 24 (jump) / 25 (attack) | kill (death on hit+1) | attacker 33, blocker contact+1: **-30** (gap 20), **-28** (30), **-25** (40); H/L at 30: -26/-27 | e03, swords 2.2 |
| stab into an opposite-height bind (offbalances) | t2 | - | - | **+6** (attacker 26, victim 32) | - | e03 |
| stab into a bind that offbalances YOU | - | - | - | **-29** (attacker 32, victim 3) | - | e03 |
| press disarm (up 4 ticks, then attack, gap 20) | contact t6 | - | - | **+4** and the victim is unarmed | - | e03 |
| fleche (run tap) | wind-up 6 ticks, then stab; kills 16-80 px | stab ticks 7-29 | 30 (verified_cancels 2.5) | kill | **-28** (attacker contact+29, blocker contact+1) | e03, cancels |
| jump stab (air tick 12) | lands t37 | air stab | landing tick (jump on landing) | kill | **-13** (attacker 51, blocker 38) | e03 |
| punch | t2-t5 by gap | t2-t8 (verified_unarmed 3.2) | 14 (vs a ducker) | **+1** (attacker 15, victim 16) | **-16** | e03 |
| standing kick | t3-t10 by gap | t3-t11 | 23 | **+9** (25 vs 34), but the victim slides to ~55 px | **-17** | e03 |
| hop kick | ~5 ticks after the press | - | not measured | **+10** | **-16** | e03 |
| air kick (jump toward, kick on air tick 14, gap 44) | contact t33-34 | until landing (t39) | landing | **+22** (39 vs 61) | **-4** (39 vs 35) | e03 |
| kick into an armed mid guard (gap 30) | t7 | - | - | disarm, **+12** | - | e03 |
| air kick into an armed mid guard | t33 | - | - | disarm, **+25** | - | e03 |
| punch into an armed high guard (gap 16) | t2 | - | - | 0 (both act on 15) | - | e03 |
| thrown sword blocked | - | - | throw ends 31 (cancels) | kill | NOT MEASURED (the e03 setup failed: the thrower ran onto the blocker's blade) | - |

Derived (all measured in the sections cited):
- **True combos**: only where the victim stays in reach while stunned: corner kick -> strike (16.1). On open floor a
  kick's +9 is wasted by the 55 px slide (e06 A: no follow-up ever reached, 216 trials); a punch's +1 gives nothing
  guaranteed (the victim can block the next strike by holding its height, e06 A/B).
- **Locks**: the hop-kick chain (verified_unarmed 5) and the air kick -> hop chain (16.3) beat most but not all victim
  strategies; mashing jump escapes both.
- **Punishes**: blocked stab -> other-height stab from contact+10..+12 (16.4, 15+ tick window); blocked punch ->
  counter on k = 3..17 (verified_unarmed 3.4); blocked kick -> counter-kick k = 10-11 (verified_unarmed 3.4); whiffed stab
  -> stab windows by gap (verified_swords 3.11); self-offbalanced stabber -> low stab 5..33 ticks into its stun
  (verified_swords 3.10).

## 14. Stun in depth (session 2; real unblocked hits)

Opener used: unarmed up-aimed punch at gap 14 (hit tick h = 3, stun from 4) or kick at gap 28 (h = 6, stun from 7),
victim unarmed with a mid guard. This replaces session 1's invalid stun test (its punch had been blocked).

- **Hittable on every tick**: yes. The hurtbox during stun is the normal standing box (sprites 53, then 54 with the top
  at y-7) and no tick of the stun is invulnerable (e04 "U kicked"). A strike that lands during the stun **cannot be
  blocked** even at the guarded height (e06 wall A: follow-ups at the victim's own held height hit for presses
  h+10..h+25 and are blocked from h+26 on, when they land after the stun).
- **Buffers in stun** (agrees with verified_cancels 8.1 and verified_unarmed 4.2): jump pressed in the last 10 stun
  ticks fires on the exit tick; attack is dropped during the stun and on the exit tick; the guard follows the held
  direction during the stun.
- **Wake-up tick** (first actionable, e03): punch hit -> victim jumps on 16 = h+13, attacks on 17 = h+14; kick hit ->
  34 = h+28 / 35 = h+29.
- **Wake-up matrix, open floor after a punch** (e06 B; follow-up pressed at h+4..h+24 step 2; A = follow-up hits,
  V = victim hits first, T = trade, . = nothing hits):

| victim's wake-up option | punch U | punch D | kick-distance U | hop kick | air kick |
|---|---|---|---|---|---|
| keep mid guard | AAAAAAAAAAA | AAAAAAAAAAA | AAAAAAAAAAA | AAAA....... | ........... |
| hold up | ........... | AAAAAAAAAAA | ........... | ........... | ........... |
| hold down | AAAAAAAAAAA | ........... | AAAAAAAAAAA | AAAAAAAAAAA | ........... |
| jump (buffered to exit) | AAAAAA..... | ........... | AAAAAA..... | AAAA....... | .AAAAAAAAAA |
| jump away | .....A..... | ........... | ........... | ........... | ........... |
| jump toward | AAAAAA..... | ........... | AAAAAA..... | AAAA....... | AAAAAAAAAAA |
| walk away | ........... | ........... | ........... | ........... | ........... |
| attack up at exit+1 | TTTTTTTVAAA | TTTTTTTVVVA | TTTTTTVVAA. | TTTTTTVVAAA | .....VVV... |
| attack mid at exit+1 | TTTTTTTVVVV | TTTTTTTVAAA | TTTTTTVVVVV | TTTTTTVVAAA | ......VVVVV |
| duck | ........... | AAAAAAAAAAA | ........... | ....AAAAAAA | ........... |

  Reading: after a punch nothing is guaranteed on open floor. **Walking away beats every follow-up**; jumping away is
  almost as good; holding the follow-up's height blocks it; attacking out of the stun trades with early follow-ups.
  After a **kick** on open floor no follow-up reaches at all (every cell "." except air kicks against jumpers and the
  victim's own counter-attacks when the attacker walks in, e06 B kick rows).
- **Wake-up matrix in the corner after a kick** (e06 wall B): punch U, punch D, kick U and hop kick pressed between
  h+10 and h+24 hit **every** one of the 10 wake-up options (rows all `A` in that range); only presses at h+4..h+8 (lost
  in the kick's recovery) let an attacking victim hit first. This is the corner combo (16.1).
- **Invulnerability elsewhere**: none in getting up from a duck or slide, landing, turning, ducking, sliding, wall
  hanging (2 ticks measured), squash or dying (dead players ignore hits; that is not a tick a living player can use).
  Only respawn, room entry, death and the win state protect (section 2, e04).

## 15. Hurtbox timelines and posture dodges (session 2 e04; flat floor of geo_wall)

Method: for each tick k of an animation, a lethal loose sword is placed at (victim x, victim y + dy), dy -14..+6 step
2, moving the way the victim faces (from behind, so no guard can block), and the victim is checked 2 ticks later
(the 2 ticks include the victim's own motion: a rising player meets swords 5 px higher). `#` = killed, `c` = caught,
`.` = survived; the row string lists dy -14, -12, ..., +6. Standing reference `...########` (box y-9..y+7).

| animation | ticks (from its first input) | rows | box | note |
|---|---|---|---|---|
| armed standing jump | 1 / 2-15 / 16-25 / 26-36 / land 37 | `##########.` -> `..#########` -> `...########` -> `....#######` | normal size, moves with the body | no change of size in the air |
| unarmed jump | 1-36 | `.#####ccccc` ... | upper rows kill, lower rows catch | catches loose swords below the waist |
| duck (armed, unarmed) | 1-17 (held) | `......#####` | y-3..y+7 | full box again 2 ticks before standing |
| slide | from the slide tick to the end | `........###` | y+1..y+7 | |
| turn while running | tick 24 of 30 | `...##....##` | normal | the guard flips with the facing: a sword now coming from the front is blocked at mid; not a dodge |
| standing stab (M), fleche, throw release | stab ticks 1-14 | `....#######` | top y-7 (2 px lower) | the lunge moves the body 19 px forward: walking into a held tip while lunging kills you |
| throw wind-up | wind-up ticks 1-15 | `...########` | normal | no sword-out flag: stance tips kill a winding-up thrower within 20 px (verified_swords 2.3) |
| unarmed kick (sprite 36) | 1-20 | `....#######` | top y-7 | |
| hop kick (sprite 60) | 1-3 / 4-6 / 7-17 / 18 | bottom row lifted, then top y-7, then y-5 | | |
| air kick (sprite 18) | 1-28 | normal, no catch rows | | |
| stunned (kicked) | 1-13 / 14-26 | normal / top y-7 | | no invulnerable tick |
| squashed (head bounce, sprite 35) | 15 ticks | `.....######` | top y-5 | |
| falling 40 px and landing | until landing | normal; no landing squat | | |
| respawn | R .. R+14 | `...........` | invulnerable | first vulnerable R+15 |
| wall cling | 2 ticks measured | normal | | longer hang NOT MEASURED |

Posture dodges that make an attack miss (flat, e02 + e05 + session 1 section 5):

| posture | dodges | does not dodge |
|---|---|---|
| duck (y-3) | stab H at every gap, fleche H, high stab-vs-duck trades (e05: a duck pressed 0-6 ticks before a high stab at 20-40 px is never hit) | stab M, stab L, fleche M, jump stabs, flat throws pressed beyond ~100 px |
| slide (y+1) | stab M/H, mid throws, jump stabs, held tips at mid (session 1) | stab L, low held tips |
| jump (airborne >= 4 ticks before the strike) | every standing strike (verified_unarmed), stab M/H/L if the jump leaves before the stab press at 30 px | jump stabs, air kicks, low stab read (16.5) |
| squash | nothing (the box shrinks to y-5 but a squashed player cannot block: verified_crossgame) | |
| turning | nothing (the guard turns at once) | |

## 16. Techniques found or measured in session 2

### 16.1 Corner kick combo (true combo) [d02, e06 wall A/B, e09 M1]
- What: with the victim's back to a wall, an up-kick hit leaves it stunned in reach; a second strike pressed 10-24
  ticks after the hit lands before the stun ends, so it cannot be blocked or escaped by any input.
- Recipe: unarmed vs unarmed, victim at the wall (x = wall face - 5), attacker 28 px away, both idle. Hold up 2+
  ticks, tap attack (kick, hit on tick 6 = h). Hold up+toward from h+4, press attack at h+10..h+24.
- Window: presses h+10..h+19 all give the second hit on **tick 27**; h+20..h+26 give 28..33; h+6..h+9 are lost (no
  second strike). The victim exits on h+28 = 34.
- Numbers: 25 + 12 (punch range at the wall) = 37 damage; hold toward at the press to get a kick (25) instead.
- Counterplay: none once hit; avoid being kicked in the corner. It is NOT an infinite (16.2).
- Mod detection: victim state stun (sprite 53/54) and the attacker's second strike state start before the victim's
  stun ends; victim x within 8 px of a wall contact flag (co 04/08).

### 16.2 No corner infinite (negative) [e08 L]
Attacker policies (mash up-kick/punch, mash mid, mash down, mash hop, alternate up/down every 24 ticks) against 9
victim strategies (passive, hold up, hold down, mash jump, mash attack, mash up+attack, hold toward, mash jump toward,
mash duck), corner and open floor, 400 ticks each. Every policy kills some strategies (corner: tick 111 at best) and
none kills all; **mashing jump survives every policy** (hp 51-75 left). Alternating heights is the strongest
(kills 5 of 9 in the corner, at ticks 172-317).

### 16.3 Air kick -> hop chain [d06, e08 M]
- Running-jump air kick (jump toward from gap 44, attack on air tick 14) hits a mid guard on tick 33 and leaves the
  kicker +22. Hop kicks pressed every 2 ticks from the landing (tick 39) kill a victim that holds up, holds down,
  holds toward, mashes up+attack or mashes duck by **tick 127** (hop presses from landing+0; landing+2 to +12 give
  127-137). Passive mid, mash jump and mash attack survive (hp 1-51). A strong unarmed drill, not a true combo.

### 16.4 Block punish [d05, e08 P, e09 M2]
- After blocking a mid stab with a mid guard, hold down (or up) and stab: the stabber is still in its 32-tick blocked
  recoil and dies. Earliest kill: press at contact+12 at gap 20 (death tick 18), contact+11 at gap 26 (19), contact+10
  at gap 36 (22); every later press up to contact+30 also kills (death 1 tick later per tick of delay).
- Earlier presses at gap 20: contact+2..+9 offbalance the stabber instead (still in the bind), contact+10 disarms it.
- Fails: at gaps 30 and 40 the block push leaves the stabber out of reach (all trials "nothing"); a same-height stab
  or a jump stab is always blocked; walking in with a low guard is suicide (mid skewer).
- Mod detection: block recoil (0x99 negative is not in the API; use: the attacker's stab state lasting past tick 23 and
  both alive) followed by a stab death of the original attacker.

### 16.5 Jump read against a low stab [d10, e09 M3]
- Against a low stab pressed on t5 at gap 16-24, a mid-guarded defender that jumps toward on t2..t4 (1-3 ticks
  **before** the press) kills the stabber on tick 7-10. On the same tick or later it does not (late kills after
  landing only). It is a read, not a reaction.

### 16.6 Jump-over skewer against a high stab [d03, e09 M3, e08 J]
- Standing still, a mid guard is offbalanced by a high stab in the bind (gap <= 26). Jumping toward at t2..t5 (gap 20,
  stab on t5; wider at 16 and 24) clears the stab; landing and walking on (toward held) into the stabber's high guard
  kills it with the mid tip on tick 57-60. At gap 22 and 26 only jumps on t2..t5 / t4..t5 work.

### 16.7 Step-down stab [d01, e02 up1/up2]
- From the top of a 1-tile step, standing <= 8 px from the edge, a low stab (down held 22 ticks first) kills a
  standing player below at gap 24-46 on tick 10-11 (unarmed victim 26-48, ducking 34-48); a mid stab at 34-46.
  The lunge carries the stabber off the edge. From 24 px back it never connects. The lower player can never answer
  with a ground attack (12.5).

### 16.8 Meaty stab on the respawn [d08] (corrects session 1 item 18)
- A stab into a still-invulnerable body pushes the body (players collide) instead of passing through; once the
  invulnerability ends the tip is no longer inside. Respawned player moved to gap 30: stab presses R+1..R+4 never
  kill; R+5..R+7 and R+11..R+12 kill on **R+16** (hit on R+15, the first vulnerable tick); R+8..R+10 and R+13..R+14
  kill on R+17..R+19. At gap 16 no press kills (the body is pushed out of reach).
- Session 1's "a stab pressed up to 14 ticks early kills exactly at R+15" was measured with the attacker placed in
  mid-air at the victim's height (t07 A) and does not hold for a grounded stab.
