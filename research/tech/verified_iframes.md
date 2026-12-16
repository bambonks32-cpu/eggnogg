# Verified: invulnerability, hitboxes, hit resolution, hitstop, stun, frame advantage (EGGNOGG+)

Status: COMPLETE for the scope in the coverage table (section 21); open items in section 22. Session 1 measured the
flat-floor basics (sections 2-11, kept, with corrections marked **[corrected s2]**). Session 2 (same instance 7) added
environments, height differences, both player slots, frame advantage, stun and wake-up, hurtbox timelines, thrown
swords, new techniques and dummy drill designs (sections 12-20).
Scripts: `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/iframes/` (session 1:
`t01`..`t11`, `common.lua`, `postures.lua`, `map_ifr/`; session 2: `e02`..`e09`, helpers `c2.lua`, analysers `summ.py`
`cmp.py` `boxrun.py`, maps `maps/geo_*` built by `maps/build.py`, runner `run_geo.sh <script> <geo>`).
Outputs: session 1 in `/home/user/eggnogg/.game/inst/7/out/`; session 2 copies in `<that folder>/out/<script>@<geo>.txt`.
Demos: `<that folder>/tech/d01..d10_*.lua`, `tech/run_all.sh` prints WORKS / FAILS per demo (all 10 WORKS).

**Conventions.** `x, y` = player feet as reported by the game (`y` = 143.85 on a floor whose top is 144). `gap` = |x
difference| at the attack press. "Tick T" counts from 1 = the first tick of a `lab.run` (for attacks, the press tick
unless stated). Outcome letters in tables, from the point of view of the attack named first: **K** victim died, **R**
attacker died, **X** both died, **D** victim disarmed, **H** victim damaged (unarmed hit), **S** victim stunned or
offbalanced, **h/d/s** the same for the attacker, **B** blocked (victim got the block recoil), **.** nothing, blank =
placement impossible. In range cells "K24-46" = kills at gaps 24..46 (step 2 for stabs, 4 for runs/jumps).
Victim codes: **sA mid/high/low** armed standing with that guard held, **sU** unarmed standing (mid guard), **sU up**
unarmed holding up, **dA/dU** ducking armed/unarmed. Attack codes: **stab M/H/L** standing stab with that guard held
for 22 ticks first; **fleche M/H/L** run from 150 px back, tap attack when the gap reaches the value; **jstab kN**
standing jump toward, attack on air tick N (**jstabL** with down held: the Nidhogg divekick); **walk M/H/L** walk in
with the sword held at that height (no press: the held tip); **fist M/U/D** unarmed attack with that aim (punch at
gap <= 22, kick beyond); **hop** run in and attack (hop kick); **akick kN** jump toward and kick on air tick N.
Coined words: **first actionable tick** = the first tick on which a fresh jump or attack press acts on that same tick;
**advantage** = victim's first actionable tick minus the attacker's (positive = attacker acts first); **true combo** =
a second hit the victim cannot avoid with any input; **meaty** = an attack timed so its active part starts exactly when
the opponent becomes hittable; **corner** = victim's back against a wall.

## 1. Summary table

Rows 1-18 session 1 (flat), rows 19-40 session 2. Use = fight / speedrun, 1-5.

| # | Technique / fact | One-line effect | Input | Window (ticks / px) | Diff 1-5 | Use | Status |
|---|---|---|---|---|---|---|---|
| 1 | Respawn invulnerability | 15 ticks immune to all attacks, mines, spike balls; not to spikes, water, pits | (automatic) | R .. R+14; first vulnerable tick R+15 | - | 5/1 | confirmed |
| 2 | Room-entry freeze + invulnerability | the respawned opponent is frozen 30 ticks, then invulnerable 15 more | (automatic) | E .. E+43; first vulnerable E+44 | - | 5/3 | confirmed |
| 3 | Invulnerable but lethal | an invulnerable player's held sword, stab and thrown sword still kill | stand / stab / run at the attacker | whole invulnerability | 2 | 5/1 | confirmed |
| 4 | Kill hitstop | every death freezes the world 6 ticks (12 for a double KO) | - | 6 | - | 3/2 | confirmed |
| 5 | Hitstop buffer | a press during the hitstop comes out on the first live tick | press during freeze | 6 frozen ticks + first live tick | 1 | 3/2 | confirmed |
| 6 | Freeze buffers do not decay | a press during a freeze stays valid 10 live ticks after it | press during freeze | freeze + 9 live ticks | 2 | 3/2 | confirmed |
| 7 | Hold through respawn | jump held through the respawn jumps on landing; attack held throws on R+1 | hold | any time before R+1 | 1 | 4/2 | confirmed |
| 8 | Hold through countdown | anything held acts on the first live tick | hold | hold before tick 90 | 1 | 2/4 | confirmed |
| 9 | Room-entry buffer | the frozen player's presses fire on the first live tick | press during freeze | E+1 .. E+35 | 1 | 4/2 | confirmed |
| 10 | Held sword is lethal | a held tip kills whoever walks, runs, jumps or slides into it | none | always | 1 | 5/1 | confirmed |
| 11 | Same-height clash | stab vs stab at the same height never kills; other heights within 2 ticks = double KO | stab | +-2 trade, 3 lead wins | 3 | 5/1 | confirmed |
| 12 | Sword kills resolve first | a loose/thrown sword kill applies on the contact tick, a stab kill one tick later | - | 1 tick | - | 4/1 | confirmed |
| 13 | Posthumous throw | a sword released before the thrower dies still kills | throw | release >= 0 ticks before death | 2 | 4/1 | confirmed |
| 14 | Duck under high | ducking dodges every high stab, and flat running throws pressed within ~100 px **[corrected s2]** | down+jump | duck box y-3..y+7 | 2 | 5/1 | confirmed |
| 15 | Slide under mid/high | sliding dodges mid and high stabs, mid throws, jump stabs, held tips at mid | run, down+jump | slide box y+1..y+7 | 2 | 5/2 | confirmed |
| 16 | Unarmed slide eats swords | an unarmed slider picks up any loose sword it touches | run, down+jump | whole slide | 2 | 4/1 | confirmed |
| 17 | Airborne unarmed catch | an unarmed jumper catches swords in the lower half of its box | jump | rows y-0..y+7 | 3 | 3/1 | confirmed |
| 18 | Meaty stab on the first vulnerable tick **[corrected s2]** | a stab whose tip ARRIVES at R+15 kills on R+16; a tip that arrives earlier pushes the invulnerable body away and misses | gap 30, stab pressed R+5..R+7 or R+11..R+12 | 5 ticks of 14 | 3 | 4/1 | confirmed (d08) |
| 19 | Height wall (1 step) | 16 px of height: no ground attack of the LOWER player ever touches the upper one; only jump stabs and air kicks | - | any gap | - | 5/1 | confirmed (e02 up1) |
| 20 | Step-down stab | the UPPER player's low stab from <= 8 px of the step edge carries it off the edge and kills a standing lower player | down held, attack | gap 24-46 (kill tick 10-11) | 2 | 5/1 | confirmed (d01) |
| 21 | Two steps = fortress | 32 px of height: the lower player cannot hit the upper one at all (armed or unarmed); the upper one wins by fleche or jump stab | - | - | - | 5/1 | confirmed (e02 up2) |
| 22 | Tunnels change only jumps | under a 1-, 2- or 3-tile ceiling every ground attack is identical to flat; a 1-tile ceiling cuts jump attacks to almost nothing | - | - | - | 3/1 | confirmed (e02 t1-t3) |
| 23 | Wall changes jumps and pushes | a wall behind either player changes no ground stab, walk-in or fist cell; it changes short-gap jump stabs / air kicks / hop kicks and long fleches, and stops knockback (corner) | - | - | - | 3/1 | confirmed (e02 wall, 35/133 rows differ) |
| 24 | Corner kick combo (true combo) | victim's back to a wall: after an up-kick hit, a second strike pressed h+10..h+24 lands before the victim can act, whatever it does | toward+attack again | 15 ticks; second hit on tick 27 at best | 2 | 5/1 | confirmed (d02, e06, e09) |
| 25 | Stunned players cannot block | a strike that lands during the stun hits even at the guarded height | - | stun ticks | - | 5/1 | confirmed (e06 wall A) |
| 26 | No corner infinite | no single attack policy kills all 9 victim strategies; mashing jump escapes every corner loop tried | - | - | - | 3/1 | confirmed negative (e08 L) |
| 27 | Air kick +22 | an air kick that hits leaves the kicker 22 ticks ahead | jump toward, kick on air tick 14 | - | 2 | 4/1 | confirmed (e03) |
| 28 | Air kick -> hop chain | air kick then hop kicks re-pressed from landing kill a victim holding up, down, toward or ducking by tick 127-137 | see 16.3 | press from landing | 3 | 4/1 | confirmed (d06; passive mid / mash jump / mash attack survive) |
| 29 | Blocked stab is -25..-30 | the stabber acts on tick 33, the blocker on contact+1 | - | - | - | 5/1 | confirmed (e03) |
| 30 | Block punish | after blocking a mid stab, a stab at another height kills the stabber | hold down/up, attack at contact+12 (gap 20) / +11 (26) / +10 (36) or later | to contact+30 at least | 2 | 5/1 | confirmed (d05, e09); fails at gaps 30 and 40 |
| 31 | Bind side rule **[corrects verified_swords #9]** | in a high-vs-low bind only one side's stab offbalances; it is the left player's in the left half of the room, with player 0 on the left at x 1328-1336 nobody's does, and from x 1344 player 1's (right) does | stab at the other height in a bind | gap 8-26 | 3 | 4/1 | confirmed (e07, e07b, d04) |
| 32 | Hits from behind unblockable | every stab, jump stab and walk-in tip kills a back at every guard; unarmed blows vs an armed back disarm (never kill, never die) | - | stabs 8-42, jump stabs 20-72 | 1 | 5/1 | confirmed (e05 C) |
| 33 | Sword beats fists in trades | an armed stab beats every unarmed strike pressed -6..+6 ticks around it at 12-44 px | - | - | - | 4/1 | confirmed (e05 B) |
| 34 | Jump read vs low stab | jumping toward 1-3 ticks BEFORE a low stab at gap 16-24 kills the stabber on tick 7-10 | jump+toward | 3 ticks | 4 | 3/1 | confirmed (d10, e09) |
| 35 | Jump-over skewer vs high stab | jumping toward at press-3..press+0 clears a high stab at 16-24 px; walking on into the high guard kills (t57-60) | jump+toward, keep holding toward | 2-12 ticks by gap | 2 | 3/1 | confirmed (d03, e09) |
| 36 | No hidden i-frames | stun, landing, turning, ducking, sliding, wall hang, squash: never invulnerable; only respawn/room entry/death protect | - | - | - | 5/1 | confirmed (e04) |
| 37 | Squash shrinks the box | head-bounce squash: box top y-5 for 15 ticks (it also cannot block, verified_crossgame) | - | 15 ticks | - | 3/1 | confirmed (e04) |
| 38 | Thrown-sword table | flat running throws kill standing players at 40-250 px; armed guards block in distance bands; up/down throws hit only at 170-260 px | hold attack while running | see 19 | 2 | 4/1 | confirmed (e06d) |
| 39 | Player slot = player slot | P1 as attacker equals P0 in all 133 attack x victim rows on 7 maps except the bind rule and a few unarmed-into-armed-tip cells | - | - | - | 3/1 | confirmed (e02, e05) |
| 40 | Frame advantage table | startup / active / recovery / advantage for every attack | - | section 13 | - | 5/1 | measured (e03) |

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
| stab, gap 16 (press on start+1) | 120..142 all kill | 136 (hit on 135) for starts 120..128, i.e. presses R+1..R+9; later presses kill 7-8 ticks after the press | the stab's lethal phase (23 ticks) is long enough to sit in the victim until R+15. **[corrected s2]** t07 A placed the attacker at the airborne victim's height; with both players on the ground (d08) an early tip pushes the invulnerable body away: at gap 16 no press kills, at gap 30 only presses R+5..7 / R+11..12 kill on R+16 (16.8) |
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
| Stun (punch 12, kick 27) | **[measured s2]** jump pressed in the last 10 stun ticks fires on the exit tick; attack presses during the stun are dropped; the held direction sets the guard during the stun | jump or walk away on exit (punch: acts h+13, kick h+28) | last 10 stun ticks (jump) | e03, e06 B (section 14) |
| Attacker's own block/hit freeze (0x0D = 1-2 ticks) | kept | - | - | t06 E |

Measured detail, hitstop (t06 A): victim died on tick 6; frozen ticks 7..12; presses on any tick 7..13 produced the
jump / stab on tick 13. Buffer frozen (t08 D): a press on frozen tick 8 still jumped on a landing at tick 22
(= 10 live ticks after the freeze); a landing at 23 did not. Without the freeze the last landing that worked was
press+9.

## 7. Frame data and constants

Session 2 attack-by-attack frame data and advantage: section 13.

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
  for the exact tick, silver within 3. **[corrected s2]** on the ground the best measured death is R+16 (hit on R+15) from gap 30 with a press on R+5..7 or R+11..12; see drill D4.
- **Room-entry ambush**: enter the room and kill the frozen opponent the moment it can die (E+44).
- **Don't touch the ghost**: a just-respawned dummy walks at you with its sword out; survive 15 ticks without
  trading (you cannot hurt it, it can hurt you).
- **Hitstop buffer**: kill the dummy and leave the frame on the first live tick after the hitstop (jump on D+7).
- **Countdown start**: be moving on the very first live tick of the round.
- **Posthumous**: throw, then get killed — your sword must still take the dummy with you.
- **Clash rhythm**: match the dummy's stab height every time for 10 stabs (no kills on either side).


**[added s2]** Thrown swords by range (3 aims x 8 postures x 42-282 px): section 19; ducking dodges flat throws only when pressed within ~100 px.

## 10. Coverage (session 1)
Superseded by section 21.

## 11. Lab problems (session 1; still valid)
- `lab.place(i, {x=...})` without `y` searches the floor from y=0, which is solid in the arena and all envs: the
  player is put at y=0 and falls ~100 px. Workaround: pass `from_y` (my `C.put`). README example is affected.
- In the 3-room arena the outer rooms are end rooms: entering one is a win condition, so the room-entry respawn never
  happens there. Room-entry tests need 5+ rooms (my `map_ifr`).
- `lab.spawn_sword` sets the sword's 0x89 to 15 (harmless for 15 ticks); poke 0 for an immediately lethal sword.
- `lab.kill` gives no hitstop; natural deaths do.

- (s2) `MAP=<dir>` output files are not suffixed by map; `run_geo.sh` copies each run to `out/<script>@<geo>.txt`.
- (s2) Stance duck lockout: a duck pressed in the first ticks after placement turns into a jump; press down+jump at tick 10 or later.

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
  as flat for ground attacks; jump-stab cells for these placements are in `out/e02_geo@t1.txt` (not summarised).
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
  16.7). At 2 steps (32 px) the step-down stab kills only unarmed victims (K48-52 from 8 px); against an armed lower player the upper one falls onto its tip and dies (R38-52), so up there the jump stab is the tool (K32-72).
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
