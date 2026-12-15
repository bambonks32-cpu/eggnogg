# Verified cross-game techniques in EGGNOGG+ (lab results)

Agent: cross-game (instance 13). Hypotheses: `crossgame_hypotheses.md` (IDs XG-...). Scripts: `lab/crossgame/` (b1.lua, b2.lua, ...;
run with `lab/crossgame/go.sh <script> <ENV|arena>`; outputs `/home/user/eggnogg/.game/inst/13/out/<script>[@ENV].txt`).
Status: partial, updated after every batch. Demo scripts (all checked, print WORKS): `lab/crossgame/tech/*.lua` (see section 6).

## 1. Summary table

| Technique (XG id) | Effect | Input | Window | Diff. | Use fight/speed | Status |
|---|---|---|---|---|---|---|
| Squash-break: a squashed player cannot block (XG-UNA-1) | after a head bounce the victim is in duck state for 15 ticks and every stab kills it, whatever its guard | land on the head, then attack | stab tick 4..13 after the squash event at 18-24 px (1..13 at 30-36 px) | 2 | 5 / 1 | confirmed |
| Pogo lock (XG-UNA-1) | standing still on top of a head re-squashes it forever: 61 % of the time squashed, the bouncer never falls off | drop onto the head, no input | 11 bounces in 270 ticks, 15 squashed + ~10 free ticks per cycle | 1 | 4 / 1 | confirmed (escape options not yet tested) |
| Bounce-stab combo (XG-UNA-1) | real drop onto an armed guarding opponent then attack kills | fall on head, drift 2-6 px past, attack | tap at squash+12..14; hold (throw) at squash+6..14 | 3 | 5 / 1 | confirmed (band, see 2.2) |
| Front catch = moving toward or standing still (XG-THR-1) | an unarmed jumper catches a frontal flying sword | jump so the feet pass just over the sword; vx 0 or toward it | 3-5 tick diagonal band per height; wider when moving toward | 3 | 4 / 1 | confirmed |
| Landing slide buffer (XG-MOM-1) | down+jump pressed in the air is kept and slides on the 5th run tick after landing | hold dir, press down+jump from land-4 to land+5 | 10 ticks, all give the same slide (land+5) | 1 | 3 / 2 | confirmed (no speed gain) |
| Blast jump (XG-MOM-3 / Smash-TF2 rocket jump) | jump 8-12 ticks before a mine blows while standing 0-12 px from it: you survive and rise 45-52 px (plain jump 24) | jump at blast-12..blast-8 | 3-5 ticks; up to 56 px holding toward the mine | 3 | 3 / 4 | confirmed |
| Mine push survival band (XG-MOM-3) | standing 24-30 px from a blast: pushed 15-20 px at 2.0-2.45 px/tick, alive; 22 px or closer on the ground dies | stand there | 24..30 px | 1 | 2 / 2 | confirmed |
| Invulnerable mine ride (XG-HAZ-2) | during invulnerability any distance survives; push up to 3.3 px/tick, 33 px up at d=0, 48 px with a jump | be invulnerable at the blast | while 0x7C > 0 | 2 | 2 / 2 | confirmed (poked invulnerability) |
| Passive blade / run-through (XG-SWD-3, Nidhogg) | a sword held still is always lethal: running into a blade at another height than your own kills you; same height = blades stop each other | run at the opponent | contact; see the 3x3 matrix in 2.8 | 1 | 5 / 1 | confirmed |
| Fast runner slips past a raised or lowered guard (XG-SWD-3) | unarmed, starting 80+ px away at full speed, you pass an idle up/down guard and end behind it; from 30-70 px you die; mid guard always kills | hold toward from >= 80 px | start distance >= 80 px | 2 | 4 / 2 | confirmed (unarmed runner only) |
| Pit recovery by wall jump (XG-WAL-2, Smash recovery) | after running/walking off into a bottomless pit, hold toward the near wall and mash jump: wall jump(s) bring you back out | hold back + mash jump | mashing must start by leave+18 (run-off); any time up to leave+30 for a slow walk-off | 2 | 4 / 3 | confirmed |
| L+R backward attack (XG-MOV-3/4, moonwalk / B-reverse) | holding left+right runs right, but an attack then faces LEFT when the opponent is to the left (raw left bit wins in try_attack_ex) | hold L+R, press attack | any tick | 1 | 2 / 1 | partly (only when facing away from the opponent) |
| Pogo escape (XG-UNA-1) | the pogo victim breaks free by mashing attack (28 ticks after the first squash) or jump (51), or by walking away (53); idling or ducking stays locked | mash attack | - | 1 | 3 / 1 | confirmed |
| Buffer through the respawn freeze (XG-SPN-1) | a fresh room-transition spawn can press attack or jump at any of its 30 frozen ticks; the action fires on the first live tick | press during the freeze | freeze ticks 1..28 all fire at the unfreeze tick | 1 | 3 / 1 | confirmed |
| Squash waits for invulnerability (XG-SPN-3) | a head bounce on a frozen or invulnerable spawn does not squash it; the squash lands on the first tick after invulnerability ends | stand/bounce on the spawn | squash at unfreeze+15 | 2 | 3 / 1 | confirmed |
| Down-aimed jump-in beats a high guard (XG-SWD-1, Nidhogg divekick) | running jump with DOWN held, tap attack in the air: kills an idle up-guard over a wide range; a low guard stops it | jump toward, hold down, tap attack | up guard: 30-50 px k 2-14, 60-90 px k 8-26 | 2 | 5 / 1 | confirmed vs idle |
| Trade window (XG-INV-2) | two stabs at different heights from 32-40 px kill both when pressed within about 2 ticks of each other | both attack | offset -2..+2 (gaps at 40 px) | - | 3 / 1 | confirmed; no port priority found |
| Border speed storage (XG-MOM-5, SM64 speed storage) | running into the room border keeps vx 2.51 while x is pinned; when you get the GO you leave at full speed at once | hold toward the border, get the kill | as long as you hold | 1 | 2 / 3 | confirmed |
| Room-entry snap (found while testing XG-MOM-5) | the leader entering a new room is moved to roomL+8: a free 1-6.5 px forward jump on the crossing tick | cross the edge | crossing tick | 1 | 1 / 2 | confirmed (one map) |
| Jump-kick disarm (XG-PIK-1 / WEB row 13) | unarmed running jump + air kick disarms an idle armed opponent at 40-60 px (any guard) | jump toward, attack at air tick 14-26 | see 2.15 | 2 | 4 / 1 | confirmed; the steal itself rarely worked |
| Slide cross-up punch (XG-UNA-3) | slide through, punch from behind: 24 HP (double) | slide, then back+attack | any tick after the pass except during the 3-tick duck | 2 | 4 / 1 | confirmed vs idle |

## 2. Techniques

### 2.1 Squash-break (squashed players cannot block) — XG-UNA-1 (from Mario stomps / TowerFall stomps / Smash jab lock)
- What: a head bounce (falling onto a head, MOV §3.8) puts the victim in the duck state for 15 ticks (sprite 35). A stab into a
  squashed armed player kills it at every guard height, where the same stab is blocked when the player is not squashed.
- Recipe (lab b1 §B): both armed, standing 18..36 px apart facing each other, same guard (mid/up/down held by both); the defender gets the
  head-bump event (0x84 |= 0x80, exactly what the game sets on a head bounce); attacker taps attack at tick k.
- Window: table, K = defender killed, "." = blocked/no kill:

  | D (px) | k=1 | 4 | 7 | 10 | 13 | 16 |
  |---|---|---|---|---|---|---|
  | 18, 24 | . | K | K | K | K | K (guard down at 24: .) |
  | 30 | K | K | K | K | K | K (down: .) |
  | 36 | K | K | K | K | K (down: .) | . |
  Not squashed: no kill in any cell (all 36 cells blocked). The squash lasts 15 ticks; late stabs that arrive after it fail.
- Counterplay: do not get landed on; keep 13+ px of x distance from a jumper (head bounce needs overlap of the feet circles, 12 px).
- Mod detection: victim state duck (state id 3) with sprite 35 right after the attacker's vy jumps to -2.0; victim death within 15 ticks.
- Evidence: b1.lua §B. Coverage: flat floor, armed vs armed, 4 distances x 3 guards x 6 timings; squash forced by the event bit.

### 2.2 Bounce-stab combo and pogo lock — XG-UNA-1
- Real drop (b2 §E, ENV=flat): P1 armed in guard at x=800; P0 armed released at y=100 above x=800+dx. P0 bounces on the head (squash), then
  attacks k ticks after the squash starts. Kills (K) only when P0 has drifted to the side it faces:
  - P0 facing left, dx +2..+6: tap kills at k = 12, 14; attack held 18 ticks (air throw) kills at k = 6..14.
  - P0 facing right, dx -2..-6: tap kills at k = 12, 14; held kills at k = 6..8, 12..14, and k=10 (and 12-14 at dx -2) P0 dies (its own throw?
    to check). dx 0 never kills (P0 stays on the head). dx ±8: no squash (feet circles do not overlap).
  - Guard up: only dx=4,k=14 kills; guard down: dx=4, k=8..14 kills.
- Pogo lock (b2 §F): P0 dropped exactly on P1's head with no input keeps bouncing: P1 squashed 165 of 270 ticks (11 squash starts,
  ~15 squashed then ~10 free per cycle); P0 is still above P1 after 300 ticks. Armed or unarmed bouncer: identical.
- Open: what P1 can do in the 10 free ticks (walk out 1.4 px/tick x 10 = 14 px > 12 px overlap? stab up?), see open questions.
- Evidence: b2.lua §E, §F.

### 2.3 Front catch (stationary or approaching) — XG-THR-1 (TowerFall arrow catch, Melee item catch)
- What: madgarden says catching a thrown sword "from the front" is "more of a glitch". The code rule (THG §3, try_pickup rule 2) skips a
  dangerous sword only when sign(sword.vx - player.vx) == sign(player.vx). Measured: an unarmed airborne player catches a sword flying at
  it when its own vx is 0 or toward the sword; moving away it never catches (it dies instead).
- Recipe (b1 §C): P0 unarmed standing at x=760; a dangerous sword spawned 60 px in front at height h above the floor, vx -3.5 (arrives
  ~tick 16); P0 presses jump at tick k (optionally holding right = toward, left = away).
- Window: C = caught (all at tick 13-16), D = killed, "." = missed. Standing still (mode still), the catch band is a diagonal: e.g.
  h=12: k=13-14; h=18: k=10-12; h=24: k=6-9; h=30: k=1-4. Each height has 2-5 good ticks; one tick early or late -> killed.
  Holding toward the sword widens it: h=21: k=1..10 all catch; h=18: k=7..12. Holding away: no catch in 176 cells.
  Not jumping: killed at h 0..21, missed at h >= 24.
- Why: players update before swords (slot order), so the pickup in the player's own update happens before the sword's hit check.
- Mod detection: has_sword 0 -> 1 while airborne with a loose dangerous sword disappearing that tick.
- Evidence: b1.lua §C. Coverage: flat floor, one sword speed (3.5), horizontal sword, unarmed P0 only.

### 2.4 Landing slide buffer — XG-MOM-1 (Melee waveland)
- What: down+jump pressed while airborne is not used in the air (no wall near) and not used by the landing (try_jump refuses with down),
  so it stays in the 10-tick buffer and fires the slide on the first tick the run state allows (run timer > 4).
- Window (b1 §A, arena, running jump): press from landing-4 to landing+5: slide always starts exactly at landing+5 (vx 1.97 unarmed,
  1.80 armed). Press at landing-5 or earlier: buffer expires, no slide. Press at landing+6..+8: slide at the press tick.
- Result for speed: no gain (the slide is slower than running: 56 px vs 128 px in the 54 ticks after landing, unarmed). Value: a lenient
  10-tick window to slide (pick up a sword, pass through a body) right after landing.
- Evidence: b1.lua §A. Note: the arena's middle room has a 1-tile block at x 608-624; one armed trial did a down-wall-kick off it (not a
  new tech).

### 2.5 Slide cross-up punch — XG-UNA-3 (Smash cross-up, Nidhogg roll-past)
- What: a slide passes through the opponent (no body collision). Turning and attacking right after gives a punch from behind:
  24 HP (12 doubled) per punch, against idle unarmed and idle armed opponents alike.
- Recipe (b2 §D, flat): P0 unarmed at 745 runs right, slide at tick 30 (down+jump) through P1 at 840; release down rel ticks after passing,
  press left+attack d ticks later. Damage 24 for every rel 0..14, d = 0, 4..12; d = 2 gives 0 (attack during the 3-tick slide->duck).
- Mashing left+attack every 6 ticks after the pass: punches land every ~13-17 ticks, 76/52/28/4/-20 -> kill 58-63 ticks after the pass.
- Not tested yet: the opponent turning around (the scripted reaction tables were invalid), kick from behind (50) from farther away.
- Evidence: b2.lua §D.

### 2.6 Blast jump and mine push band — XG-MOM-3 / XG-HAZ-2 (rocket jump, damage boost)
- Setup (b3, b4, ENV=hazards): P1 kept invulnerable stands on the mine (x=584) to start its 45-tick fuse; P0 stands at mine.x + d.
- Ground, no input (b3): d <= 22 px: dead (kill radius 24 px measured from the fuse thing, consistent with THG §5). d = 24, 26, 28, 30:
  alive, max vx 2.45 / 2.28 / 2.12 / 1.96, pushed 20 / 18 / 17 / 15 px. d >= 32: nothing. Mirror side identical.
- **Blast jump** (b4 table, height above the start floor in px; a plain jump is 24; D = died). Jump pressed j ticks before the blast:

  | d \ j | 0-4 | 6 | 8 | 10 | 12 | 14 | 16+ |
  |---|---|---|---|---|---|---|---|
  | 0 | D | D | 48 | 50 | 52 | 51 | 33-36 |
  | 2-12 | D | D | 45-47 | 48-49 | 48-51 | 24 | 24 (D at d 2-4, j 18-20: landed back) |
  | 14-16 | D | 40-41 | 44-45 | 47 | 24 | 24 | 24 |
  | 18-20 | D (j=4: 34-35) | 39-40 | 43-44 | 24 | 24 | 24 | 24 |
  | 22-26 | j=2: 28, j=4: 34 | 39 | 24 | ... | | | |
  Armed and unarmed identical. Holding toward the mine during the jump: up to 56 px (d 16-24, j 6).
  Use: 48-56 px clears a 3-tile (48 px) wall that a plain jump (24 px) cannot. Window: about 3-5 ticks (j 8..12 at d <= 12).
- **Invulnerable**: with 0x7C held > 0 (respawn invulnerability), every distance 0..24 survives; max vx 3.3 at d 10-12, rise 33 px at d=0,
  48 px with a jump at j=8. Running over the ground spikes while invulnerable did not kill (invulnerability also covers spikes).
- Air kick through a blast gave no push at all (maxvx 0) in one setup; unexplained, see open questions.
- Mod detection: a mine fuse thing (type 4) disappears and the player's y goes more than 26 px above its jump start without a wall jump.
- Evidence: b3.lua, b4.lua "blast jump".

### 2.7 Real thrown swords are caught the same way — XG-THR-1
- b4 "real throw catch": P1 runs left 2 ticks and holds attack (real throw, neutral or up aim) from 80/110/140 px; P0 unarmed jumps at tick k.
  Neutral, 80 px: caught when jumping at k=4-6 (on the way down) and k=30 (C15); 140 px: k=14-16 standing, k=6-10 holding toward.
  Up aim from 140 px, holding toward: caught at k=30-38 (41-47 ticks after release, a lob catch). 110 px gave no catch in this sweep.

### 2.8 Passive blade (the held sword is always a hitbox) — XG-SWD-3 (Nidhogg, Karateka, Bushido Blade)
- What: no attack button is needed to kill. A player who walks or runs into an idle armed opponent's blade dies if the blade height
  (guard) differs from what it can block; two blades at the same height stop each other.
- Matrix (b7 "passive blade matrix", ENV=flat, both armed; P0 runs at idle P1 from 70, 100 and 160 px, identical for all three):

  | runner P0 guard \ idle P1 guard | mid | up | down |
  |---|---|---|---|
  | mid | nothing (blades meet, runner stops) | P1 dies | P1 dies |
  | up | P0 dies | nothing | both die (trade) |
  | down | P0 dies | both die (trade) | nothing |
  So the mid guard is the "run-through" stance: a runner in mid kills an idle up/down guard; an idle mid guard kills an up/down runner.
- Unarmed runner into an idle armed P1 (b7, start distance d): mid guard kills at every d 30..160 (death tick 17..68). Up/down guard kills
  only for d <= 70; from d >= 80 the unarmed runner (speed about 2.3+ at contact) ends up behind P1 alive ("past"). Jumping in from 100 px
  dies; a slide from 40 px dies vs mid (b6).
- Counterplay: match the runner's height; as runner keep mid.
- Mod detection: a death with no attack state on the killer (killer in stance/run, state ids 0/1) right after the bodies come within ~25 px.
- Evidence: b6.lua, b7.lua. Coverage: flat floor, idle defender only, 3 start distances, run input only (no walk/fencing walk).
- Likely in the sword agent's area; reported here because it came from the Nidhogg list.

### 2.9 Pit recovery by wall jump — XG-WAL-2 (Smash recovery / ledge snap)
- Setup (b6 "pit recovery mash", ENV=flat with a bottomless pit carved at centre cols 20..19+w): P0 unarmed leaves the left edge at full
  run or at a slow walk; after leaving it holds a direction and presses jump every 2nd tick from leave+m. Result L/R = landed on that side, D = died,
  digit = wall jumps used.
  - Run-off, holding left (back to the near wall): saved for m = 6..14 (1 wall jump) and m=18 (3 wall jumps); m >= 22: dead even with 4 wall jumps.
    Same for pit widths 2, 3, 4.
  - Walk-off, holding left: saved for every m 6..30 (1 wall jump).
  - Holding right: saved only in narrow pits (2 wide) or at m=6 (reaching the far wall); 3-4 wide mostly dead.
  - No direction held: always dead.
- A single jump press (b7) saves a walk-off at k=1..3 (coyote jump back) and k=27..30 (wall jump), but a single press never saved the
  full-speed run-off in this sweep; mashing did. Not understood yet (see open questions).
- Evidence: b6.lua, b7.lua.

### 2.10 Pogo escape — XG-UNA-1
- b5 "pogo escape v2": P1 inputs start at the first squash (or 15 ticks later; identical results). Idle: 11 squashes, never escapes.
  down+mash jump (trying to duck): never escapes. Mash attack or up+attack: free after 1 squash (P0 falls off 28 ticks after the first squash);
  armed vs armed, the mashing P1 then died at tick 33 (killed by P0 standing next to it: passive blade, 2.8). Mash jump: free after 1 squash (51).
  Hold left/right: free after 2 squashes (53).

### 2.11 Left+right held — XG-MOV-3/4
- Holding L+R runs right with facing +1 (x axis: right wins, MOV §5), armed or unarmed, fencing or not.
- An attack pressed while holding L+R (or left alone) when the opponent is on the LEFT and you face right turns you left first
  (try_attack_ex "facing away + holding a direction"): unarmed -> kick facing -1, armed -> throw wind-up facing -1 then stab facing -1 with
  vx going from +1.66 to -1.41 (a moonwalk stab). With the opponent on the right, L+R+attack attacks right. So L+R is not a reliable
  backward attack; plain back+attack does the same.

### 2.12 Room-transition spawn: buffering, squash, invulnerability — XG-SPN-1 / XG-SPN-3 / XG-INV-3
- Map: `lab/crossgame/maps/flat5` (flat, 5 rooms, centre room x 1056..1584). P0 armed at 1530 is made leader by `lab.kill(1)` and runs right
  across x=1584 (b9).
- Spawn: P1 appears at x=1752 (166 px ahead of P0), **in the air at y=128** (16 px above the floor), state jump, frozen 29 more ticks,
  invulnerable 15. Timeline after the crossing tick: unfreeze 29-30, lands 36, invulnerability ends 44.
- **Buffer through the freeze**: attack pressed on any freeze tick 1..28 starts P1's action exactly at tick 30 (first live tick). Because the
  spawn is airborne, a buffered attack is an AIR THROW wind-up (armed), not a stab. Jump pressed on any freeze tick fires on the landing tick 36
  (the buffer only starts decaying after the unfreeze).
- **Squash vs spawn**: dropping P0 onto the spawn at tick 1..35 never squashes it while frozen or invulnerable; the squash happens at tick 44
  (the tick invulnerability ends) when P0 is on its head then (dropped at 20), otherwise at the next bounce (49-61). After that the
  squash-break (2.1) applies: 15 ticks in which the spawn cannot block.
- **Attacking the invulnerable spawn**: P0 placed 20 or 28 px from the frozen spawn, stabbing at k=1..49: the spawn never died; P0 itself died at
  tick 34 when it stabbed at k=29 (gap 20) or k=21..29 (gap 28), except when the spawn had buffered an attack (f=20, 28, 31). Probably the
  falling spawn's passive blade (2.8); not analysed further.
- Evidence: b9.lua on maps/flat5.

### 2.13 Armed jump-in ("divekick") — XG-SWD-1 (Nidhogg divekick, Divekick)
- b10 "armed jump-in" (ENV=flat): P0 armed, running jump (jump on tick 1, right held 30 ticks) from d px at idle armed P1; aim held all the
  time; attack tapped (1 tick: an air attack while armed starts a throw wind-up that becomes a stab when released early) or held 20 ticks
  (a real air throw) from tick k. K = P1 dies, X = P0 dies.
- **Aim down + tap vs guard up**: K in almost every cell: d 30-50 at k 2..14 (k >= 17 trades or P0 dies), d 60 at k 8-26, d 70 k 11-26,
  d 80 k 17-26, d 90 k 20-26. This is the strongest anti-high-guard option found.
- Aim down + tap vs guard mid: K in a diagonal (30/k5-8, 40/k11-14, 50/k17-20, 60/k23, 70/k11 and 26, 80/k17, 90/k20); later presses: P0 dies.
- Aim down vs guard down: P0 dies at 30-50 px for late presses, otherwise nothing: the low guard is the counter.
- Aim mid + tap: kills mid and down guards at d 40-60 when pressed at k 20-26 (stab as you land), dies vs an up guard.
- Aim up: almost never kills (only mid guard at 60-70 px, k 23-26); mostly P0 dies.
- Held 20 ticks (air throw): aim mid kills at d 70-90 for k 14-26 vs mid/down guards; vs up guard kills at 80-90 px k 17-20.
- Evidence: b10.lua. Coverage: idle defender only; one jump timing (jump on the first tick of a run); no defender reaction.

### 2.14 Trades and port priority — XG-INV-1 / XG-INV-2
- b10 "trade mirror": both armed, standing at 24/32/40 px; left player presses attack at tick 10, right player at 10+o (o = -4..+4); the
  whole table is run twice, once with P0 on the left and once with P1 on the left.
  - Same guard (mid/mid) or 24 px: nothing happens at any offset (stabs blocked / out of reach).
  - Different guards (up/down, down/up, mid/up) at 32 px: o = -2..+2 both die (trade, 5-tick window); o <= -3 (right player attacks 3+ ticks first) only the
    left player dies; o >= 3 only the right player dies: the earlier attacker wins. At 40 px the window has holes: trades at o = -2, 0, +2.
  - Unarmed (punch/kick at 16-32 px): nothing died in 70 ticks.
  - **Port priority: zero differences** between "P0 on the left" and "P1 on the left" in all 252 cells. In these setups the update order does
    not decide anything (trades are symmetric, as the code's deferred death predicts).
- Evidence: b10.lua.

### 2.15 Border speed storage, room-entry snap, jump-kick disarm — XG-MOM-5 / XG-PIK-1 (b11)
- Storage: P0 (non-leader) holding left into the centre room's left border: x pinned at 536.00 with vx -2.514 (run). Releasing: stance
  glide with x still pinned. A slide started while pinned keeps vx -1.5 (slide). Pinned at the right border (P0's goal side) when P1 is killed:
  holding right P0 leaves at 2.48 px/tick from the first tick (no 20-tick acceleration); releasing, it glides 18 px on the stored speed.
- Room-entry snap: in the same runs the crossing tick moves P0 from 1060.4 to 1064.0 (vx 2.5: +1.1 extra) and from 1057.5 to 1064.0
  (vx 0.71: +5.8 extra): the new room's clamp puts the leader at roomL+8 = 1064.
- Jump-kick disarm (unarmed P0 running jump at idle armed P1, attack at air tick k): disarms ("d") at d=40-50 for k 14-26 and d=60 for k 23-26,
  for mid, up and down guards; P0 dies at some earlier presses (k 5-11 at 30-40 px, up guard k 11-17 at 40 px). P0 picked the sword up once
  (up guard, d 40, k 20, 51 ticks after the disarm) with a crude "duck on landing" routine; a proper steal routine is still to do.
- Infinite climb (XG-WAL-4) did NOT appear: single wall + mash jump rose 59 px max (4 wall jumps); attacking after 2-3 wall jumps rose 50-64 px;
  1-tile shaft 37-42 px, armed with attacks after 2 wall jumps 71 px. The attack reset of the counter gives at most one extra wall jump here.
- Up+down held = down (guard +5 px, jump press ducks). Nothing hidden.

## 3. Frame data and constants (measured here)
- Mine: kill radius 24 px on the ground (22 dies, 24 lives); push band 24-30 px (vx 2.45 -> 1.96); nothing at 32+.
- Blast jump: +21..+32 px over a plain jump (24 px).
- Room-transition spawn: 166 px ahead, 16 px above the floor, frozen 29-30 ticks, invulnerable 15 after, lands 6 ticks after unfreeze.
- Trade window between two stabs at different heights: 5 ticks (offset -2..+2) at 32 px.
- Squash: 15 ticks; pogo cycle about 24-25 ticks (11 squashes / 270 ticks).
- Air catch: catch happens in the player's update before the sword's hit check; tick of catch 13-16 for a 60 px, 3.5 px/tick sword.
- Landing to slide: minimum 5 ticks after landing (run state timer > 4).

## 4. Myths and negative results
- Self-catch of an up-thrown sword (XG-THR-3) after a running throw: never caught and never killed in 63 trials (b10): the sword gets
  the run speed plus 3 px/tick and lands far ahead. A standing-still throw variant is untested.
- Push clip (XG-GLI-1): a runner pushing a player against a wall pushes its feet at most 0.5 px into the tile (0.94 px if the victim also
  holds into the wall); no ejection, no zip, for walls 1-2 tiles thick and 1, 2, 6 tiles high (b5 "push clip").
- Kill by L+R kick (seen in b5/b6) was a LAB ARTIFACT: the parked opponent (moved to x=60 with lab.place and frozen with 0x0D) keeps its
  sword hand/tip points (0x54-0x60) at its old position (~x 830), because a frozen thing is not updated. Anything reaching that spot is hit by
  an invisible blade (P0 HP 100 -> 0 at x ~804-812, both got clash impulses). Other agents using a `park1()` helper (movement/common.lua) should
  park the opponent unarmed (sword=false) or run one unfrozen tick after placing it.
- Unarmed stance does NOT protect from shallow water (XG-HAZ-3, from the 0x88 == 2 code path): gliding in stance into `w` water kills at x 912.6-915 exactly like armed; placed inside, both die on tick 2 (b3 "water").
- "Waveland" speed: buffering the slide into the landing gives no speed; slide speed = landing vx (<= 2.0).

## 5. Challenge ideas
- Passive blade: "the dummy changes guard every 2 s; run through it" (teaches: run in mid, or match the height).
- Divekick: "kill the high-guard dummy from the air"; then the dummy switches to low guard (lesson: low guard counters).
- Blast jump: "reach the ledge 3 tiles up using the mine" (only a blast jump gets there).
- Pit recovery: "walk off the edge and come back" with pits 2-4 wide.
- Respawn buffer: (defence) "you respawn frozen in front of the leader: throw on the first live tick".
- Pogo: "stay on the dummy's head for 5 s" (pogo lock), then "bounce and stab before the squash ends".
- Catch: "catch 5 incoming swords" with the sword height varied (diagonal band teaches the timing).
- Slide cross-up: "slide through and land 2 punches from behind before the dummy turns".

## 6. Demo scripts (`/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/crossgame/tech/`)
Run: `cd /home/user/eggnogg && ENV=flat XDG_RUNTIME_DIR=/run/user/0 tools/lab/run.sh <script> <instance>` (blast_jump: ENV=hazards;
respawn_buffer: MAP=lab/crossgame/maps/flat5). Each prints one note ending in WORKS or FAILED; all ten print WORKS.
squash_break.lua, pogo_lock.lua, front_catch.lua, blast_jump.lua, passive_blade.lua, pit_recovery.lua, landing_slide.lua,
slide_crossup.lua, divekick.lua, respawn_buffer.lua.

## 7. Coverage
| Mechanic | Swept | Not swept |
|---|---|---|
| Squash-break | 4 distances x 3 guards x 6 stab ticks (forced squash); real drop: dx -8..8 x k 0..14 x facing x tap/hold, guards up/down | defender reactions; unarmed attacker; slopes/walls |
| Pogo lock / escape | 9 escape inputs x 2 delays x armed/unarmed pairs | walls nearby, ceiling, pogo by a running bouncer |
| Front catch | h 0..30 x jump tick 1..16 x still/toward/away (spawned sword); real throws: 3 distances x jump tick 4..40 x neutral/up aim x still/toward | armed catcher (no pickup by code), catch then throw back, ducking/sliding catches |
| Landing slide | press tick land-12..land+8, armed/unarmed, one jump | other approach speeds, wall-kick landings |
| Slide cross-up | release tick x attack delay vs idle unarmed/armed | turning opponent, kick range |
| Blast jump / mine band | d 0..40 x jump tick 0..20 x armed/unarmed x hold toward; invulnerable d 0..24 | double mines, mine + slide (attempt failed: died), air kick (no push seen) |
| Passive blade | 3x3 guards x 3 start distances (both armed); unarmed d 30..160 x 3 guards; run/jump/slide/forced run | walking (fencing walk) in, defender moving, crouch |
| Pit recovery | pit 2/3/4 wide x run/walk x hold none/left/right x mash start 6..30; single press 0..30 | armed, deeper/shallower pits, cling instead of jump |
| L+R | armed/unarmed x facing x fencing x extra attack/jump | in air, U+D |
| Respawn spawn | buffer tick 1..34 attack/jump; squash drop tick 1..35; leader stab tick 1..49 x 2 gaps | leader on the other side (P1 leader), throw at the spawn |
| Divekick | d 30..90 x k 2..26 x aim 3 x guard 3 x tap/hold | defender reacting, unarmed air kick vs guards |
| Trades / port | 3-4 guard pairs x 3 distances x offset -4..4 x both port orders | fleche vs stab, body push, pickup race |
| Water immunity, push clip, self-catch | see section 4 (negative) | |

## 8. Open questions / lab problems
- Pit recovery: a single jump press never saved the full-speed run-off while mashing did; needs a tick trace.
- Air kick through a mine blast showed no push at all.
- The leader dying at tick 34 while stabbing at a frozen spawn (2.12) is unexplained (probably the falling spawn's passive blade).
- Lab: lab.place + freeze (0x0D) on an armed player leaves its sword points behind (section 4).
- Pogo escape options for the victim; real throw-catch (thrown by P1, not spawned); mine boosts (next batch).
