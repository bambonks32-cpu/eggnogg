# Verified: invulnerability, hitboxes, hit resolution, hitstop, buffers (EGGNOGG+)

Status: PARTIAL (stopped by shutdown). Sections 1-9 measured. NOT TESTED YET: environment depth (walls, steps, low ceiling; script t11_env.lua written, never run), swapped attacker P1 in the attack x posture table, victims facing away, stun buffers with a real (unblocked) stun, throw range sweep, demo scripts in tech/. Agent instance 7.
Scripts: `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/iframes/` (`t01`..`t10`,
helpers `common.lua`, `postures.lua`, own 5-room map `map_ifr/`, demos in `tech/`).
Outputs: `/home/user/eggnogg/.game/inst/7/out/<script>[@ENV].txt`.

**Conventions.** `x, y` = the player position the game and Yule report (`y` = 143.85 when standing on a floor whose
top is at 144). `dx, dy` are offsets from that point; negative `dy` = higher; `+dx` = in front (the way the player
faces). "Tick T" counts from 1 = the first tick of a `lab.run`. "K" = the victim died, "R" = the attacker died,
"X" = both (double KO). "Death tick" = the first tick the state is 8 (dead).

## 1. Summary table

| # | Technique / fact | One-line effect | Input | Window (ticks) | Diff 1-5 | Use fight/speed | Status |
|---|---|---|---|---|---|---|---|
| 1 | Respawn invulnerability | 15 ticks immune to all attacks, mines, spike balls; not to spikes, water, pits | (automatic) | respawn tick R .. R+14; first vulnerable tick R+15 | - | 5/1 | confirmed |
| 2 | Room-entry freeze + invulnerability | the respawned opponent is frozen 30 ticks, then invulnerable 15 more | (automatic) | entry E .. E+43; first vulnerable tick E+44 | - | 5/3 | confirmed |
| 3 | Invulnerable but lethal | during its invulnerability a player's held sword, stab, and thrown sword still kill | stand / stab / run at the attacker | whole invulnerability | 2 | 5/1 | confirmed |
| 4 | Kill hitstop | every death freezes the whole world 6 ticks (12 for a double KO) | - | 6 | - | 3/2 | confirmed |
| 5 | Hitstop buffer | any jump/attack/direction pressed during the hitstop comes out on the first live tick | press during freeze | all 6 frozen ticks + the first live tick | 1 | 3/2 | confirmed |
| 6 | Freeze buffers do not decay | a press during a freeze stays valid for 10 live ticks after it | press during freeze | freeze + 9 live ticks | 2 | 3/2 | confirmed |
| 7 | Hold through respawn | jump held through the respawn jumps on the landing tick; attack held gives a throw on R+1 | hold | press any time before R+1 | 1 | 4/2 | confirmed |
| 8 | Hold through countdown | anything held through the countdown acts on the first live tick (presses during it are lost) | hold | hold before tick 90 | 1 | 2/4 | confirmed |
| 9 | Room-entry buffer | the frozen player's presses fire on the first live tick (attack = air throw, jump = on landing) | press during freeze | E+1 .. E+35 | 1 | 4/2 | confirmed |
| 10 | Held sword is lethal | the tip of a sword held in stance, running or in the air kills whoever walks, runs, jumps or slides into it | none | always | 1 | 5/1 | confirmed |
| 11 | Same-height clash | stab vs stab at the same height never kills; different heights within 2 ticks = double KO | stab | +-2 ticks trade, 3 ticks lead wins | 3 | 5/1 | confirmed |
| 12 | Sword kills resolve first | a loose/thrown sword kill is applied on the contact tick, a stab/held-tip kill one tick later | - | 1 tick | - | 4/1 | confirmed |
| 13 | Posthumous throw | a sword released before the thrower dies still flies and kills | throw | released >= 0 ticks before death | 2 | 4/1 | confirmed |
| 14 | Duck under high | ducking dodges every high stab and most thrown swords | down+jump | duck box y-3..y+7 | 2 | 5/1 | confirmed |
| 15 | Slide under mid/high | sliding dodges mid and high stabs, all mid throws, jump stabs and held tips at mid | run, down+jump | slide box y+1..y+7 | 2 | 5/2 | confirmed |
| 16 | Unarmed slide eats swords | an unarmed slider picks up any loose sword it touches instead of dying | run, down+jump | whole slide | 2 | 4/1 | confirmed |
| 17 | Airborne unarmed catch | an unarmed player in the air catches swords in the lower half of its box | jump | box rows y-0..y+7 | 3 | 3/1 | confirmed (things agent owns the details) |
| 18 | Kill on the first vulnerable tick | a stab pressed up to 14 ticks early, or a sword parked in the box, kills exactly at R+15 / E+44 | stab at gap 16 | press R+1 .. R+9 kills on R+15 (unarmed victim) | 3 | 4/1 | confirmed |

## 2. Invulnerability (i-frame) table

Writers of the player's invulnerability timer (struct 0x7C) in the binary: `player_respawn` (15), the score-map
ending (300, four writers), and the per-tick decrement in `player_update_logic`. No move sets it. The other
protections below come from other checks in `player_check_opponent_hit` / `check_hits` (dead 0x18, pending death
0x70&0x600, win condition) or from the freeze counters.

| Source | Start event | Length | Protects against | Not against | Can act | Can hit others | Evidence |
|---|---|---|---|---|---|---|---|
| Respawn (death timer, warp respawn) | respawn tick R (state 0, inv=15) | 15 ticks: inv 15 at R, 0 at R+15; **first vulnerable tick R+15** | stab, fleche, held tip, loose/thrown sword, punch and kick (no damage at all), mine blast (push remains), spike ball | ground spikes (falling on them), water, pit | yes, from R+1 (cmd cleared on R) | **yes**: stab, held tip and thrown swords kill during it | t01 A, t07 A/B, t10 |
| Room-entry respawn | tick E the leader's room changes | frozen 30 ticks (E..E+29, frz counter 30), inv stays 15 during the freeze, counts down E+30..E+44; **first vulnerable tick E+44** | as respawn | as respawn | not while frozen; presses buffered (sec. 6) | not while frozen (no update; its tip flag 0x400 stays set but it hangs 16 px in the air, see 2.2) | t02 A1/A2, t07 C |
| Dead / corpse | death tick | until respawn (120 ticks, longer while airborne) | everything (hits ignored) | - | no | no; a sword it threw before dying still kills (sec. 4.4) | code, t09 |
| Pending death | HP <= 0 tick until death tick | 1 tick | a second hit (no double counting) | - | - | its own stab still resolves that tick (trade) | code, t08 A |
| Kill hitstop | death tick D (global `_freeze`=6) | world frozen D+1..D+6 | nothing moves, nothing is checked | - | no; presses buffered | no | t01 C, t06 A |
| Win condition (end room / score reached) | entering the last room | until the match ends | no hits at all for anybody | - | leader yes | no | code (spawns agent) |
| Score-map ending | score target reached | 300 ticks | as respawn | - | - | - | code only |

### 2.1 Respawn timeline (t01 A, t07 A)
`lab.kill(1)` on tick 0 (no hitstop for this artificial kill): corpse until tick 119; **tick 120** respawn in the
air (inv=15, vy=+2.0, cmd and buffers cleared, sword by the armed limit); lands on **tick 127** (state 1);
inv 8 at landing; **inv=0 on tick 135**. A natural kill adds 6 hitstop ticks before the corpse timer runs.

Attacks against the respawned player, by the tick the attack starts (victim unarmed so nothing blocks, t07 A):

| attack | start ticks that kill | death tick | note |
|---|---|---|---|
| stab, gap 16 (press on start+1) | 120..142 all kill | 136 (hit on 135) for starts 120..128, i.e. presses R+1..R+9; later presses kill 7-8 ticks after the press | the stab's lethal phase (23 ticks) is long enough to sit in the victim until R+15 |
| held tip, attacker walking in | 123.. | 136 | walking into a just-respawned player with your sword out kills it on R+15 |
| loose sword lying in the box (moving) | 128..134 | 135 (same-tick death: sword kills resolve at once) | a sword passing through earlier (120..127) just flies through |
| punch (up aim), gap 12 | 126.. | no kill; first damage on tick 135 (-12 HP) | punches during invulnerability do no damage at all |
| kick (up aim), gap 24 | 124.. | no kill; first damage tick 137-139 (-25 HP) | |

Armed respawned victim (guard mid): the stab is blocked at every start; only swords from behind kill.

### 2.2 Room-entry timeline (t02 A1, A2; t07 C)
- P0 leads: the leader's room changes on tick E; the opponent is respawned and frozen in the same tick (frz 29 at
  the end of tick E), positioned 160 px ahead (80 px behind near the room edge) at y=128, i.e. **hanging 16 px in
  the air** for the whole freeze. Freeze ends after tick E+29; first live tick E+30; it falls and lands E+36;
  inv 15 counts E+30..E+44.
- P1 leads: same lengths (frz shows 30 on tick E because P0 had already been updated that tick).
- During the freeze the frozen player is not updated at all, but other things can touch it. Ground attacks at the
  normal height miss it because it hangs at y=128 (its box is y 119..135; a standing stab tip is at y 143.9).
- A player walking under the hanging frozen player passes underneath without contact (t07 C3).
- Kill windows (attacker starts its move at E+j, victim made unarmed, t07 C2): stab kills only if started at
  **E+25 or later** (death E+45 = hit on E+44, the first vulnerable tick); a lethal loose sword lying in the
  box from E+37..E+43 kills at E+44; running into it with the sword out kills from a start at E+26.
- "Frozen" and "invulnerable" overlap completely: there is **no gap** between the end of the freeze and the
  invulnerability, and no frozen-but-vulnerable tick. Total protection = 44 ticks after entry (45 counting E).

### 2.3 Invulnerable but lethal (t07 B)
With the respawned player armed and the attacker unarmed next to it (start ticks 120..138):
- respawned player stabs: the other player dies on tick 128..132 when the stab starts at 120..125, i.e. **while
  the stabber is still invulnerable**;
- the other player walks into the respawned player's held sword: dies on tick 141..143 (R+21..R+23) — also from
  starts during the invulnerability; the respawned player is never hurt;
- unarmed respawned player punching: no kills (12 damage only).
Consequence: you cannot trade with a player who just respawned. Its sword is live, yours is not.

### 2.4 Hazards (t10; invulnerability set by poking 0x7C, which is the same field respawn sets)
| hazard | inv 0 | inv 15 | inv 300 | note |
|---|---|---|---|---|
| ground spikes, dropped 10 px | dies t13 | **dies** (inv 2 left) | **dies** | spikes ignore invulnerability |
| ground spikes, walking on | survives | survives | survives | walking on spikes is safe anyway (hazards agent) |
| water, dropped in | dies t12 | **dies** | **dies** | |
| pit (fall below map) | dies t31 | **dies** | **dies** | |
| spike ball, walking into | dies t16 | dies (inv ran out at t15) | **survives, pushes the ball** | protected while inv > 0 |
| mine blast at 0/12/20 px | dies | **survives** (pushed 2.8-3.3 px/tick) | - | protected; push still applies |
| mine blast at 28 px | survives (pushed) | survives | - | outside the 24 px kill radius |

## 3. Hurtboxes (where a lethal point must be)

### 3.1 Rule (code `bbox_hit_ex`, verified by sweeps in t03)
A hit point (sword tip, hand, loose sword position) hits if `x-a <= px <= x+a` and `top <= py <= top+h`, with
`a` = 6 when armed, 4 when unarmed (box 13 / 9 px wide counting both edges), and `top = y + oy - 9`, `h` taken
from the current body sprite (all body sprites are 16 px tall images). The box does **not** depend on facing.
Measured (t03, 1479 sword positions per posture, two sword directions): every posture matched the formula exactly
(rows below +5 could not be tested because the floor bounces the probe sword).

| posture (sprite) | box dy (rel. to y) | width | measured |
|---|---|---|---|
| armed stance, any guard (0/1) | -9 .. +7 | +-6 | -9..+5 (floor) |
| unarmed stance (24/25) | -9 .. +7 | +-4 | -9..+5 |
| running armed / unarmed (8/9/10) | -9 .. +7 | +-6 / +-4 | yes |
| rising / falling armed (29/30) | -9 .. +7 | +-6 | -9..+6 |
| rising / falling unarmed (8/9) | -9 .. +7 | +-4 | lower half catches the sword instead (see 3.3) |
| stab lunge, fleche (3, 5) | -7 .. +7 | +-6 | yes |
| throw wind-up (16), release (17) | -9..+7 / -7..+7 | +-6 | -7..+5 measured at t8 (sprite 17) |
| duck (11), duck-walk (62) | -3 .. +7 | +-6 / +-4 | yes |
| slide (12) | +1 .. +7 | +-6 | yes (armed); unarmed: picks the sword up |
| prone crawl (63) | -1 .. +7 | +-4 | from t05 (stab mid kills crawlers) |
| wall cling (40) | -9 .. +7 | +-6 | the wall side is inside the wall |
| squashed (35) | -5 .. +7 | | code only |
| just respawned (30) | -9 .. +7 | | box normal, but invulnerable |
Full sprite table (all 71 sprites) in t03 output, section "constants".

ASCII maps (t03; `#` = killed, `b` = blocked/bounced, `.` = passed; columns dx -14..+14, `|` = dx 0, front to the
right; rows dy). Armed stance, mid guard, sword coming toward its front:
```
       dx -14         |         +14
  -9 ........#############........
  -5 ........#############........
  -4 ........#######bbbbbb........     <- guard window: dy -4..+3, only in front (dx +1..+6)
   0 ........#######bbbbbb........
  +3 ........#######bbbbbb........
  +4 ........#############........
  +5 ........#############........
```
High guard: guard window dy -8..-1 (hand at -5). Low guard: dy +1..+5 (and below, untestable). Same sword from
behind: never blocked, full box. Duck: rows -3..+5 only. Slide: rows +1..+5 only. Unarmed rising, sword moving the
way the player faces: rows -9..-1 kill, rows 0..+6 are caught (the player picks the sword up).

### 3.2 Height facts that decide dodges
- Stab tip height = guard hand height: mid y+0, high y-5, low y+5 (reached 5 ticks after pressing up/down: -1.3,
  -2.4, -3.4, -4.3, -5.0). Tip x reaches +23.4 px at stab tick 7 (attacker moves forward ~12 px meanwhile).
- So: high stab (dy -5) misses duck (-3..) and slide (+1..); mid (0) hits duck, misses slide; low (+5) hits all
  three. The standing box (-9..+7) is hit by all three heights.
- A held sword tip (stance/run/jump) sits at dx +12.9 (+9.8 when aimed fully up/down), dy = aim height.

### 3.3 Things that replace a hit
- Unarmed slide: picks up any loose sword it touches (radius 12) → no loose/thrown sword ever kills an unarmed
  slider in the sweeps (0 kills in 2958 positions).
- Unarmed airborne: the pickup check (radius 8, sword strictly below the feet line... measured: rows 0..+6) runs
  before the sword's hit check because players update before swords.

## 4. Hit resolution

### 4.1 Timeline of a kill (t01 C, t06 A, t07, t08 B)
| kill type | HP / hit tick | death (state 8) | hitstop |
|---|---|---|---|
| stab, held tip, unarmed blow (resolved in `check_hits`, post loop) | T | **T+1** | world frozen T+2..T+7 |
| loose or thrown sword, spike ball (resolved in the thing update) | T | **T** | world frozen T+1..T+6 |
| hazards like spikes/water/pit | T | T | none (the death routine is called directly) |
| `lab.kill` (the death routine) | - | T | none |
Global freeze counter `_freeze` (0x542070) = 6 at the end of the death tick, then 5..0; double KO → 12.

### 4.2 What keeps running during the hitstop (t02 B, t06 A)
Frozen: every thing's update — players (no movement, timers, buffer decay), swords in flight (positions frozen),
corpse respawn timers, invulnerability timers, mine fuses and spike balls (thing updates). Still running: the input
stage (presses are read and buffered), the camera, particles, the game tick counter (0x547BA0 keeps counting).

### 4.3 Update order and trades (t08)
- **Stab vs stab, simultaneous presses, same height** (mid/mid, high/high, low/low): never a kill at any gap 16-44
  or offset -3..+3 (the tips clash).
- **Different heights** (any pair): presses 0-2 ticks apart → **double KO** at most gaps 28-44 (both die on the same
  tick, 12 hitstop ticks, no GO arrow); a 3-tick head start wins outright at most gaps. Gaps 16-24: nothing (too
  close). Results are symmetric between P0 and P1: no update-order advantage was found for stab trades.
- **Sword death beats your stab on the same tick** (t08 B): if a loose sword reaches the attacker on the tick its
  stab connects, the attacker dies and its victim **survives** (sword deaths are applied before `check_hits`); if
  the sword arrives one tick later, both die. Identical for P0 and P1.
- Held tips trade too: armed runner vs armed jumper met tip to tip → double KO on tick 35 (t04 B).

### 4.4 What a death cancels (t09)
- A thrown sword already released keeps flying and **kills the killer** (thrower killed on the release tick or
  up to 3+ ticks after: the target still died on tick 51; with a natural kill the hitstop delays it to 57).
- Killed 1 or 3 ticks **before** the release: the throw never happens (the sword is dropped).
- Any stab or punch in progress is cancelled by death (state 8).

### 4.5 Unarmed damage against invulnerable players
None: `player_check_opponent_hit` returns before any damage when the target's invulnerability is > 0
(t07 A: first damage on the first vulnerable tick 135, 12 HP for a punch, 25 for a kick).

## 5. Attack x posture table (t05, ENV=flat)

Victim P1 prepared in a posture (facing the attacker), attacker P0 placed at the swept gap / run-up and attacking.
Cells: victim deaths / trials and attacker deaths. Parameter swept: gap 8..46 (stabs), 4..30 (punch), 16..50
(kick) or press tick 1..40 with a 110-150 px run-up (fleche, throws, run kick), jump-stab press tick 1..30.

| attack \ victim | stand A mid | stand A high | stand A low | stand U | duck A | duck U | slide A | slide U | crawl U | rise A t4 | apex A | fall A | rise U | fall U | run A | run U |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| stab mid | 0/20 | 18 | 18 | 17 | 18 | 17 | **0** | **0** | 11 | 0 | 0 R4 | 8 R4 | 0 | 17 | 0 | 20 |
| stab high | 8 | 0 | 18 | 17 | **0** | **0** | **0** | **0** | 0 | 0 | 11 | 1 | 0 | 17 | 17 R3 | 20 |
| stab low | 8 | 18 | 0 | 17 | 18 | 17 | 19 | 18 | 19 | 0 | 0 R5 | 11 R6 | 0 | 16 | 17 R3 | 20 |
| fleche | 0 | 10 | 14 | 15 | 15 | 15 | 4 | 4 | 10 | 0 | 0 | 0 | 15 | 15 | 0 R3 | 20 |
| throw mid | 8 | 5 | 13 | 16 | 8 | 8 | **0** | **0** | 2 | 8 | 8 | 8 | 16 | 16 | 8 R7 | 20 |
| throw up | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 R20 | 2 |
| throw down | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 R19 | 10 |
| run in (held tip) | 0/1 | 1 | 1 | 1 | 1 | 1 | 0 | 0 | 1 | 0 | 0 | 0 | 1 | 1 | 0 | 1 |
| jump stab | 10/30 | 16 | 30 | 30 | 30 | 30 | **0** | **0** | 15 | 10 | 10 | 10 | 30 | 30 | 0 | 0 |
| punch | 0 R6 | 0 R3 | 0 R3 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 R4 | 0 R7 | 0 | 0 | 0 R9 | 0 |
| kick | 0 R3 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 R4 | 0 R4 | 0 | 0 | 0 R18 | 0 |
| run kick | 0 R18 | 0 R10 | 0 R10 | 0 | 0 | 0 | 0 | 0 | 0 | 0 R18 | 0 R18 | 0 R18 | 0 | 0 | 0 R17 | 0 |

Reading: bold zeros are posture dodges. Punch/kick never kill in one blow (12/25 damage; 24/50 from behind) and the
unarmed attacker often dies on the armed victim's held tip (R). Throws aimed fully up or down at these ranges fly
over / into the floor; the throw table needs a range sweep (open item). "rise A t4" (victim jumped 4 ticks before)
is never hit by stabs: it is above the tip for the whole lunge.

## 6. Buffers across freezes

Jump and attack presses set a 10-tick buffer; it decays at the end of each tick the player is updated.

| freeze | presses during it | best first action | earliest useful press | evidence |
|---|---|---|---|---|
| Kill hitstop (6 ticks) | kept, no decay | any action on the first live tick D+7 (stab, jump, run) | any tick of the freeze (also a held button) | t06 A, A2; t08 D |
| Room-entry freeze (30 ticks) | kept, no decay | attack → air throw wind-up on E+30; direction → moves on E+30; jump → jumps on landing E+36 | E+1 (a press 35 ticks earlier still fires) | t07 C1 |
| Respawn (corpse → R) | **lost** (cmd and buffers cleared at R) | hold jump → jump on landing R+7; hold attack → throw wind-up on R+1; hold up → respawn with vy -2 (hop) instead of +2 | hold before R; a new press from R+1 | t06 C |
| Round-start countdown | **lost** (input stage off) | anything held → acts on the first live tick (tick 90 of the countdown) | hold before | t06 D |
| Stun (punch 12, kick 27) | NOT TESTED YET (my t06 E punch was blocked, so no stun happened; code says the attack buffer is cleared every stun tick, the jump buffer is not) | - | - | t06 E (invalid setup) |
| Attacker's own block/hit freeze (0x0D = 1-2 ticks) | kept | - | - | t06 E |

Measured detail, hitstop (t06 A): victim died on tick 6; frozen ticks 7..12; presses on any tick 7..13 produced the
jump / stab on tick 13. Buffer frozen (t08 D): a press on frozen tick 8 still jumped on a landing at tick 22
(= 10 live ticks after the freeze); a landing at 23 did not. Without the freeze the last landing that worked was
press+9.

## 7. Frame data and constants

| quantity | value |
|---|---|
| respawn invulnerability | 15 ticks (first vulnerable tick R+15) |
| room-entry freeze / total protection | 30 / 44 ticks after entry |
| kill hitstop | 6 ticks per death, 12 double KO, additive |
| corpse time | 120 ticks (+ airborne hold) |
| respawn: lands | R+7 (from y=128 onto flat floor) |
| hurtbox width | 13 px armed (x-6..x+6), 9 px unarmed |
| hurtbox height | standing 16 (y-9..y+7), stab 14, duck 10, slide 6, crawl 8 |
| guard (block) window | hand y +-4 px, in front only; mid -4..+3, high -8..-1, low +1..+8 |
| stab tip | dx +16.5 at t1, max +23.4 at t7, lethal flag t1..t23, attacker locked 23 ticks |
| held tip | dx +12.9 (9.8 aimed), always lethal in stance/run/jump (flag 0x400) |
| sword kill vs stab kill | same tick vs +1 tick |

## 8. Myths and negative results
- "Invulnerable players cannot hurt you": false (2.3).
- "Respawn invulnerability saves you from spikes/water/pits": false (2.4).
- "There is a vulnerable moment between the room-entry freeze and the invulnerability": false (2.2).
- "Buffered presses survive a respawn": false; only held buttons do.
- "P0 wins simultaneous trades because it updates first": not observed in stab trades (4.3).
- "Running into a standing armed player is safe if he does not attack": false — his held tip kills you (t04 B).

## 9. Challenge ideas (first set)
- **Dodge school**: the dummy stabs high, mid, low in random order; survive 10 stabs using only duck and slide.
- **First vulnerable tick**: the dummy respawns in front of you; kill it on its first vulnerable tick (R+15) — gold
  for the exact tick, silver within 3.
- **Room-entry ambush**: enter the room and kill the frozen opponent the moment it can die (E+44).
- **Don't touch the ghost**: a just-respawned dummy walks at you with its sword out; survive 15 ticks without
  trading (you cannot hurt it, it can hurt you).
- **Hitstop buffer**: kill the dummy and leave the frame on the first live tick after the hitstop (jump on D+7).
- **Countdown start**: be moving on the very first live tick of the round.
- **Posthumous**: throw, then get killed — your sword must still take the dummy with you.
- **Clash rhythm**: match the dummy's stab height every time for 10 stabs (no kills on either side).

## 10. Coverage (so far)
- Respawn/room-entry timings: flat floor and the steps of map_ifr; both leaders; armed and unarmed victims.
- Hurtboxes: 23 postures on flat floor (centre room of map_ifr), 2 sword directions, dx -14..14, dy -44..+6.
- Attack x posture: flat floor only (ENV=flat), attacker P0 only, victim facing the attacker only.
- Trades: flat floor, both armed, 9 aim pairs, gaps 16..44, offsets -3..+3.
- Hazards vs invulnerability: ENV=hazards and ENV=pits, poked invulnerability.
- NOT TESTED YET: walls, steps/platforms (height differences), low ceilings (t11_env.lua is ready: run with MAP=map_ifr), swapped attacker (P1) for the posture table, victims facing away, the code-based prediction that players one tile (16 px) apart in height cannot stab each other (tip dy +-5 vs box -9..+7).

## 11. Open questions and lab problems
- `lab.place(i, {x=...})` without `y` searches the floor from y=0, which is solid in the arena and all envs: the
  player is put at y=0 and falls ~100 px. Workaround: pass `from_y` (my `C.put`). README example is affected.
- In the 3-room arena the outer rooms are end rooms: entering one is a win condition, so the room-entry respawn never
  happens there. Room-entry tests need 5+ rooms (my `map_ifr`).
- `lab.spawn_sword` sets the sword's 0x89 to 15 (harmless for 15 ticks); poke 0 for an immediately lethal sword.
- `lab.kill` gives no hitstop; natural deaths do.
