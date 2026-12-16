# Action cancel matrix (EGGNOGG+) -- COMPLETE for the listed scope (sessions 1 and 2)

Session 2 (instance 9) added sections 7-13: situations, environments, real freezes, things and hits, speed chains,
invented probes, demos. Session 1 sections 1-6 are kept as they were (the "not analysed yet" notes in them are now
answered in sections 7-8). Randomness: none of the session 2 trials depends on chance (no thrown-sword bounces, no AI);
the lab's pinned seeds were used as saved and not changed, so no per-tick reseeding was needed.

Author: cancel-matrix agent, instance 15. Scripts: `<scratch>/lab/cancels/` (framework `common.lua`, catalogue
`actions.lua`, runner `go.sh script.lua [ENV]`). Outputs: `<scratch>/lab/cancels/out_<script>[@ENV].txt`.
`<scratch>` = `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad`.
Everything below is measured in the real game unless marked otherwise.

Analysed so far: the full armed and unarmed matrices on flat floor with the opponent far away
(`out_m01_armed@flat.txt`, `out_m02_unarmed@flat.txt`; the first run on the default arena,
`out_m01_armed.txt` / `out_m02_unarmed.txt`, gives the same cells), a probe of death, respawn, block and press
(`out_m03_probe.txt`), and attack starts measured with numbers (`out_f01_attacks@flat.txt`).
**Not analysed yet**: situations (`m04_situations` on flat: stun, kill hitstop, respawn, being blocked, blocking,
blocked punch and kick, squashed, near duel, player 1) and environments (`m05_walls`, `m06_ceil`, `m07_ledges`,
`m08_pits`). `queue.sh` was running them when the session stopped. Their outputs may be in the folder. If they are
missing, rerun them.

## Method
For each action A, a baseline is recorded from a fixed start, with a saved state before every tick of A. For every
tick t of A and every input B, the game is reloaded at t, B is applied on top of the action's own held inputs, and
40 ticks are compared with the baseline. A B that contains a direction replaces the held direction; `rel` releases
everything. About 20,000 trials per launch.
**Cell** = the first state that differs, as a letter, plus the absolute tick of A where it starts. When no state
differs: `v` (only position or velocity), `g` (only guard angle), `.` (identical).
Letters: s stance, r run, j jump, d duck, l slide (duck with 0x88=1), p punch, k kick, b stab, t throw wind-up
(state 0x427000, also the first 6 ticks of a fleche), X dead. Uppercase = the same state entered again.
**Inputs**: a1/a3/a8/a20 attack held 1/3/8/20 ticks; j1/j10 jump held; ja jump+attack on the same tick; u d f b
held (f = toward facing); fj bj uj dj fa ba ua da = direction held + a tap; fdj bdj = direction+down held + jump
tap; lr = left+right; ud = up+down; rel.
**Compressed form** (lines `# K <action> <input>:` in the outputs): `rows:x@T` means every press in those rows
comes out at tick T (buffered or locked); `rows:x+0` means it comes out on the press tick (immediate).
State is read from 0x158 (the function pointer). The lab's `st` column (0x78) is only a sub-state.

## 1. Summary table

| # | Technique | Effect | Input | Window | Diff | Use F/S | Status |
|---|---|---|---|---|---|---|---|
| 1 | Glide stab (run-release stab) | instant stab out of a full run, no 6-tick fleche wind-up; lunge vx 4.59, tip reach 43 px | at full run: release the direction (or switch to up/down) and press attack on the same tick | 1 tick for the fastest (vx 4.59). Press 2 ticks later: vx 4.15, tip 45.7 | 2 | 5/1 | confirmed |
| 2 | Landing stab | armed: attack on the landing tick gives a ground stab at once (vx 4.47, tip 42.7) instead of an air throw or fleche | attack on the landing tick of a running jump | exactly 1 tick: 1-2 ticks early or late you get throw wind-up + fleche (6-tick delay) | 4 | 4/1 | confirmed |
| 3 | Freeze buffer | a jump/attack press made at any tick of a 30-tick freeze (0x0D) fires on the first live tick | press anytime during the freeze | the whole freeze (tested with 0x0D poked to 30) | 1 | 4/2 | confirmed (poke); real room-entry freeze not yet re-checked |
| 4 | Landing slide ("waveland") | slide 5 ticks after landing, keeping the air speed | hold toward+down, press jump between landing-4 and landing+3 | 8 ticks; slide starts at landing+5 | 2 | 2/4 | confirmed |
| 5 | Jump-tick slide | from a run, toward+down+jump on the jump tick gives a slide, not a jump | fdj while running at >1 px/tick | from run tick 8 (armed) | 1 | 2/3 | confirmed |
| 6 | Release slide | down+jump with the direction released on the same tick also slides (run's duck check comes before its stop check) | dj from a run | run tick 8+ (armed); on a glide only on the release tick | 2 | 2/3 | confirmed |
| 7 | Turnaround slide | while turning, down+jump gives a slide in the new direction once speed is >1 again | dj/fdj during a turn | turn ticks 1-3 slide (old direction), 4-14 duck, 15+ slide | 2 | 2/3 | confirmed |
| 8 | Buffered stab chain | the next stab starts on the stance tick (24) | attack on stab ticks 15-24 | 10 ticks; ticks 1-14 are lost | 1 | 4/1 | confirmed (agrees with verified_swords) |
| 9 | Stab-to-jump | jump out of a stab on tick 24, the first stance tick (a run needs tick 25) | jump on stab ticks 15-24 | 10 ticks | 1 | 3/2 | confirmed |
| 10 | Guard preset during stab | the guard moves from stab tick 17 (armed), kick tick 12, punch tick 9 | hold up/down during recovery | from that tick | 1 | 4/1 | confirmed |
| 11 | Duck/slide lock buffer | a jump or attack pressed on duck/slide ticks 7-15 fires on tick 16 (stand / stab / re-duck) | press during the lock | ticks 7-16 | 1 | 3/1 | confirmed |
| 12 | Duck-release jump | releasing down with a buffered direction+jump during the duck lock gives a jump on tick 16 | fj/uj on duck ticks 7-16 | 10 ticks | 2 | 2/2 | confirmed |
| 13 | Stance duck lockout | down+jump within 4 ticks of any stance entry (landing, glide, stab end) gives a duck on stance tick 5 | dj | buffered | 1 | 2/1 | confirmed |
| 14 | Throw aim until release | up/down held changes the throw guard angle until wind-up tick 15 (the release); later it is frozen | hold up/down during the throw wind-up | wind-up ticks 1-15 | 2 | 3/1 | confirmed (angle only; flight not measured) |
| 15 | Fleche delay | re-pressing attack on wind-up ticks 5-7 (held through tick 7) delays the fleche until release, up to tick 15 (throw) | attack | wind-up ticks 5-7 | 2 | 3/1 | confirmed |
| 16 | Same-tick priorities | stance: down+jump > attack > jump. Run: jump > throw. Landing tick: jump > attack. Unarmed air: attack = kick at once | - | - | - | 3/2 | confirmed |
| 17 | No jump-hold effect | j10 = j1 in every cell of both matrices: jump height is fixed | - | - | - | - | confirmed (negative) |

## 2. Techniques

### 2.1 Glide stab (run-release stab) [f01: glide_stab_t1, t3; m01 glide a1, run_start ua/da]
- What: while running armed, any attack press gives the throw wind-up, and the fleche follows 6 ticks later. If the
  direction is released (or replaced by up or down) on the same tick as the attack, run goes to stance on that tick
  and stance's attack makes a plain stab at once. The stab lunge (+3) is added on top of the run speed.
- Recipe: run toward for 40 ticks (2.07 px/tick armed). Tick 1: release the direction and press attack.
- Numbers: stab on tick 1, max vx 4.59 (stand stab 3.00), tip reach 43.2 px from the start x (stand stab 37.5),
  23-tick stab, back in stance on tick 24. Pressing attack 2 ticks after the release: stab on tick 3, vx 4.15, tip
  45.7. A fleche reaches further (tip 70.9, travel 74.6) but hits 6 ticks later and lasts 29 ticks.
- Use: a fast, untelegraphed poke out of a run. It is the run's cancel into a stab.
- Mod detection: state run -> stab with no throw state between, vx > 3.5 on stab tick 1.
- Not yet tested: kill tables against guards, at each distance.

### 2.2 Landing stab [f01 land_stab_off-2..+2; m01 jump_run a1 row 37]
- Landing runs jump -> run(1). On that entry tick the run state skips its throw check, so an attack press gives a
  plain stab with run speed. One tick earlier you are still in the air (air throw / fleche). One tick later you are
  in run (throw wind-up).
- Window: the landing tick only (offsets -2, -1, +1, +2 all give t1 b7 = fleche, start 6 ticks later).
- Numbers: vx 4.47, tip reach 42.7, travel 24.8, 23-tick stab.
- Holding a direction does not matter on the landing tick (fa row 37 = stab).

### 2.3 Freeze buffer [m01/m02 frozen]
- Poking 0x0D = 30 (the room-entry freeze): a press of attack, jump or down+jump at ANY of the 30 frozen ticks comes
  out on tick 31, the first live tick. Even a 1-tick tap on freeze tick 1 survives, so the buffer is not decayed while
  frozen. Directions held in the freeze also act on tick 31.
- To do: confirm with a real room transition (iframes agent: freeze 30 + invulnerability 15).

### 2.4 Slides [m01 flat fdj/bdj/dj columns]
- From a run start (armed), fdj on run ticks 2-6 gives a duck on tick 6, tick 7 a duck, and tick 8+ a slide
  (speed > 1 is reached on run tick 8).
- Jump-tick slide: the running jump tick with down held gives a slide (jump_run fdj row 1 = l@1).
- Landing slide: fdj pressed in the air 4 ticks before landing up to 3 after gives a slide on landing+5 (run tick 5).
  Pressed earlier, the buffer is gone. bdj gives a duck instead (speed drops below 1 while turning).
- Glide: dj on the release tick = slide. Glide ticks 2-6: duck on tick 6. Later: duck at once.
- Turn: turn ticks 1-3 slide, 4-14 duck, 15+ slide.
- In a slide: inputs are locked for 15 ticks. Jump on ticks 7-16 turns the slide into a duck on tick 16. Attack on
  ticks 7-16 gives a stab on tick 16 with vx 4.21 (slide stab, tip 42.2). Releasing down on ticks 2-16 gives the
  3-tick duck then stance from tick 16. A slide never ends while down is held (87 ticks tested).

### 2.5 Recovery and buffer table (flat, opponent far)

| action | length | first tick a buffered press acts | buffer rows | directions read from | guard read from |
|---|---|---|---|---|---|
| stand stab (any height) | 23 (stance 24) | 24 (attack/jump), run 25 | 15-24 | 25 | 17 |
| fleche (run tap) | wind-up 1-6, stab 7-29, stance 30, run 31 | 30 | 21-30 | 30 (direction ignored from wind-up tick 2) | 23 |
| throw (hold) | 1-30, sword released at 15, then run 31 | 31 (unarmed: running kick) | 22-31 | 31 | until 15 |
| air fleche / air throw | 1-6 / 1-30 | landing | - | - | - |
| duck / slide | lock 15 | 16 | 7-16 | 16 | - |
| crawl | none | at once | - | at once | - |
| kick (unarmed, ground) | 22 (stance 23) | 23 | 14-23 | 24 | 12 |
| running kick | 20, stance 21, run 22 | 21 | 12-21 | 21 | - |
| air kick | until landing | landing tick | 22-31 in the test | ignored | 22 |
| punch | 19 (stance 20) | 20 | 11-20 | - | 9 |
| jump | 36 to landing | landing jump: presses on landing-9..landing | - | always (air control) | always |
| frozen (0x0D 30) | 30 | 31 | whole freeze | 31 | 31 |

Stance, run, glide, turn and crawl: every input acts on the press tick (no lock). Exceptions: duck needs stance timer
> 4, and slide needs run timer > 4 and speed > 1.

### 2.6 Same-tick and entry-tick rules
- Stance, attack+jump on one tick: stab (armed) or kick (unarmed). The jump is dropped.
- Stance, down+attack+jump: duck.
- Stance, down+direction+jump: run (forced run, as the manual says).
- Run, attack+jump: jump, then the live attack buffer gives an air throw/fleche on tick 2 (unarmed: air kick on tick 2).
- Landing tick: jump+attack gives a jump. Attack alone gives a ground stab (2.2).
- Jump tick from stance with attack: stab (no jump). Unarmed: ground kick.
- Up, down, up+down, or releasing the direction while running gives stance on that tick (run needs x input).

### 2.7 Death and respawn timing [m03 kill_p0]
Dead for 119 ticks (lab.kill of a non-leader, opponent far). Respawn on tick 120 in the air (jump state), invulnerable
15 ticks, lands on tick 127. Matrix over respawn: `m04 respawn` (not analysed yet).

### 2.8 Blocks and stun [m03]
- Stab vs a mid guard at the same height: both get recoil 0x99 = -10, no freeze, no stun.
- Punch or kick into an unarmed mid guard (blocked): the victim gets recoil -10 and stays in stance. The attacker gets
  a 0x0D freeze of 1 tick (punch) or 2 ticks (kick).
- The stun state is entered only by an unblocked unarmed hit (see verified_unarmed). The stun matrix is in
  `m04 stun_punch / stun_kick` (not analysed yet).
- Blade press (both holding toward at gaps 14-26, attack): only repeated blocks. No offbalance found in 4 trials.
  Open.

## 3. Myths / negative results
- Holding jump longer changes nothing anywhere (j10 = j1 in all cells).
- No action has a jump cancel before its natural end: stab, kick, punch, fleche, throw, duck, slide.
- Directions do not steer a stab, fleche, ground kick or air kick (cells only change at the end).
- Holding attack longer than 1 tick changes nothing except in the run/air throw wind-up.
- Left+right acts as right (= f for a player facing right); up+down acts as down for guard, but not for duck
  (ud row = guard only).

## 4. Challenge ideas
- Glide stab: "Stab the dummy from a full sprint before it can raise its guard": the target guards 4 ticks after you
  enter fleche range, so only an instant stab works.
- Landing stab: "Hop and pop": jump a gap and kill a dummy right at the landing spot; 1-tick window, ghost shows the press.
- Freeze buffer: "Out of the gate": after a room change, strike within the first live tick.
- Landing slide: "Duck under the low bar right after landing" (a ceiling one tile high 30 px after the landing point).
- Turnaround slide: "Reverse and slide under": turn and slide through a gap behind you within a time limit.
- Stab chain / stab-jump: "Three stabs in 69 ticks" and "stab then hop over the returning sword".
- Guard preset: "Block the counter": the dummy counter-stabs at a random height right after your stab.
- Duck lock buffer: "Stand-and-stab": duck under a throw, then stab on tick 16.

## 5. Coverage
- Swept: armed and unarmed; every listed input at every tick of: idle, guard up/down, run start (1-30), run turn,
  glide, standing and running jump (all 40 ticks), duck, crawl, slide (45), stab mid/high/low, fleche, throw
  mid/up/down, air fleche, air throw, running jump attack, frozen, kick, running kick, air kick, punch. Player 0 only,
  flat floor, opponent 340 px away (punch: 18 px).
- Run but not analysed: stun, kill hitstop, respawn, being blocked, blocking, blocked strikes, squashed, near duel,
  player 1, walls (cling, wall jump, cling attack), ceilings c1/c2, ledges (walk-off run/glide/slide, edge attack/duck),
  pits.
- Not tested yet: pickup, eggnogg, over-a-pit air attacks beyond m08, blade press/offbalance, a real room-entry freeze.

## 6. Open questions / lab notes
- The default arena has a block at x 608-624 and a step at x >= 960 in the middle room. Use ENV=flat for clean tests.
- The lab's `st` column is the 0x78 sub-state. Read 0x158 for the state.


---------------------------------------------------------------------------------------------------------------------
# Session 2 (instance 9)

Scripts in `<scratch>/lab/cancels/`: `n01_freeze` (flat), `n01b_room` (MAP=`map_rooms`, a copy of the spawns agent's
five-room map), `n02_hits`, `n03_speed`, `n04a_throwledge` (ledges), `n04c_bounce`, `n04d_mine` (hazards), `n05_invent`
(flat and ledges). Outputs: `out_<script>[@ENV].txt` in the same folder. Diff tools: `py/tdiff.py` (cell diff of two
matrices), `py/colcmp.py` (two columns of every matrix). Timer note: the state timer 0x8C is 0 on the entry tick, so
"stab tick n" = timer n-1.

## 7. Summary table, session 2

| # | Technique / fact | Effect | Input | Window | Diff | Use F/S | Status |
|---|---|---|---|---|---|---|---|
| 18 | Nothing beats running | over 600 px no cancel loop is faster than holding the direction | hold toward | - | 1 | 0/5 | confirmed (section 11) |
| 19 | Throw-away sprint (armed) | throwing the sword then running unarmed covers 600 px in 271 ticks vs 286 armed | hold attack while running | any run tick | 2 | 0/4 | confirmed (agrees with verified_momentum) |
| 20 | Kill hitstop buffer (real) | any press on the death tick+1..+7 fires on D+7, the first live tick | press during the 6 frozen ticks | D+1..D+7 | 1 | 3/2 | confirmed (agrees with verified_iframes) |
| 21 | Room-entry buffer (real) | the frozen loser's attack fires as an air throw on E+30, jump on landing E+36, guard/direction act on E+30/E+36 | press during the freeze | E+1..E+30 (jump to E+36); presses while still dead (<=E) are lost unless still held at E+1 | 1 | 4/2 | confirmed |
| 22 | Countdown hold | taps during the countdown are lost; anything held at the first live tick fires on it | hold | hold over the 1->0 tick | 1 | 2/3 | confirmed (agrees with spawns/iframes) |
| 23 | Stun buffers asymmetric | during an unarmed stun a jump press (from 10 ticks before the exit) jumps on the exit tick; an attack press is dropped, attack works from exit+1 | jump in the last 10 stun ticks | punch stun: ticks 8-17 -> 17; kick stun: 26-35 -> 35 | 2 | 4/1 | confirmed |
| 24 | Blocked-stab early guard | after your stab is blocked the guard answers from the block tick (7), not 17; buffer moves to 24-33 (fires 33) | hold up/down | from tick 7 | 1 | 4/1 | confirmed |
| 25 | Fall attack lock | after leaving the ground without a jump (walk, run, slide off, placed in the air) attack is held back until fall tick 6 (wind-up/kick on tick 6); jump on fall ticks 1-6 is the coyote jump | attack in the air | fall ticks 1-5 buffered to 6 | 2 | 2/2 | confirmed |
| 26 | Last-moment trade | vs a stab that kills you on tick D, your own stab pressed on D-2 trades (double KO), D-1 is too late; a jump on D-4 or earlier escapes a low stab | attack / jump | D-2 exact for the trade | 4 | 4/0 | confirmed (one setup: gap 36, low stab vs high guard) |
| 27 | Two buffers: attack wins | with a jump and an attack both buffered in a stab or duck lock, the attack comes out and the jump is lost, whatever the order | - | - | - | 3/0 | confirmed |
| 28 | Wall stab recoil | a stab into a wall lasts 35 ticks (stance 36); buffer 27-36; guard from tick 5. A kick into a wall: 25 ticks, buffer 17-26 | stab touching a wall | - | 1 | 2/0 | confirmed |
| 29 | Blocked kick | a blocked unarmed kick is 2 ticks longer (attacker 0x0D freeze 2); everything shifts by 2 | - | - | - | 2/0 | confirmed |
| 30 | Moves carried off ledges | a stab, fleche or throw wind-up keeps its state in the air: a fleche started up to ~60 px before a pit edge ends in the pit; a running throw still releases the sword on tick 16 in mid-air | attack near an edge | see 9.3 | 1 | 3/1 | confirmed |
| 31 | Unarmed bounce eats attack | unarmed attack pressed on the exact head-bounce tick is lost (no kick); one tick later it kicks. Armed: an air throw on that tick works | - | 1 tick | - | 1/0 | confirmed |
| 32 | Fencing range changes the matrix | within 58 px of a facing opponent "toward" walks in stance, so toward+attack = stab (never a fleche) and down+jump = duck (never a slide); "back" turns into a run only once 58 px away | - | |dx|<58 | 1 | 4/0 | confirmed (agrees with verified_momentum 2.2) |
| 33 | Player 1 = player 0 | every P1 cell equals the P0 cell; only left+right differs because it always means "right" | - | - | - | - | confirmed |
| 34 | Left+right / up+down | in every matrix left+right = right and up+down = down; exception: at a wall (run-into and wall jump) left+right is not the same as right | - | - | - | - | confirmed |

## 8. Situations and environments: cells that differ from the flat base (m04, m05-m08, n04)

Flat base = sections 2.5/2.6. Ticks are absolute ticks of the situation's own timeline.

### 8.1 Stunned (unarmed, m04 stun_punch / stun_kick)
- Punch stun: hit on tick 5, stunned 5-16, stance 17. Kick stun: stunned 8-34, stance 35.
- Attack (all hold lengths, with any direction) pressed during the stun AND on the exit tick is dropped; it works from
  exit+1 (18 / 36). Jump is buffered: presses on the last 10 stun ticks fire on the exit tick (17 / 35).
- Directions: run starts on the exit tick (17 / 35). Guard (u/d) moves during the stun at once (g+0 from tick 4 / 7).
- Duck: down+jump gives a duck 5 ticks after the exit (22 / 40), the stance duck lockout.
### 8.2 Kill hitstop during your own stab (killstab_hitstop)
- The killing stab lasts 29 ticks (23 + 6 frozen). Buffer rows 21-30 fire on 30; directions from 31; guard from 23.
  A press made during the frozen ticks (8-13) has run out by the end of the stab: hitstop buffering only helps when you
  are free (section 9.2).
### 8.3 Respawn (respawn, lab.kill)
- Dead 1-119, respawn in the air on 120, lands 127. A tap while dead is lost; a button held from death into tick 121
  counts as a new press (attack -> air throw on 121; jump -> jump on landing 127). Jump presses 121-127 jump on 127.
  Directions held: run on landing. Down+jump: duck 132 (lockout).
### 8.4 Blocked / blocking (stab_blocked, blocking, U_punch_blocked, U_kick_blocked, NEAR_attack_mid)
- Your stab blocked by a mid guard: stab state 1-32 (recoil), stance 33. Buffer 24-33 -> 33. Guard from tick 7 (#24).
  Back: run only on 40.
- While you block their stab: you can stab, jump or duck at once (no block-stun for the defender). Moving the guard
  off mid on ticks 1-3 of their stab kills you (X7).
- Blocked punch: identical to the base punch (the base punch was blocked too). Blocked kick: +2 ticks (#29).
### 8.5 Squashed by a head bounce (squashed)
- Squash 15-29: presses on 15-20 are lost; 21-28 fire on the exit tick 30 (agrees with verified_aerial 2.4).
### 8.6 Duel range (NEAR_, gap 40) and player 1 (P1_): #32 and #33.
- NEAR jump with toward held on ticks 7-15: you land on/over the opponent (J35 new jump = head bounce, ticks 14-15 die).
### 8.7 Walls (m05, walls w6)
- Cling (sub 4, y 120): attack -> air throw (armed) / air kick (unarmed) at once; jump -> wall jump at once; down ->
  drop and stance 25 ticks later; up/down guard. Same armed and unarmed.
- Wall jump flight: attack at once (air throw); jump only buffered to landing (34-40 -> 43).
- Stab or kick touching the wall: #28.
### 8.8 Ceilings (m06 c1, c2)
- Only difference: a direction held on standing-jump ticks 1-5 under the c1/c2 spots keeps the jump state at 37
  (landing later: head hits the ceiling). Stab, duck, idle: no difference. Note: the c1 jump still lasts 36 ticks in
  the baseline, so the "inside" spot may not be fully under the 1-tile roof; not re-checked.
### 8.9 Ledges and pits (m07, m08, n04a, n05 section 2)
- Run off: coyote jump on fall ticks 1-6; attack locked to fall tick 6 (#25); after that nothing but air moves.
- Slide off: the slide carries into the air; jump on air tick 1 does nothing, air ticks 2-6 jump (coyote, agrees with
  verified_momentum); attack after the slide lock gives a slide stab that carries off the ledge; unarmed kick locked
  to fall tick 6-7.
- Stab at the edge (edge+7): the stab carries off and stays a stab in the air until 23, then falls; a buffered attack
  (16-25) gives an air throw on 25.
- Throw / fleche near the edge: section 9.3.
### 8.10 Head bounce (n04c, n05 section 1)
- No buffer survives the bounce: the jump buffer decays through it (trace: 9,8,7,6 across the bounce tick) and a
  jump pressed 1-7 ticks before the bounce does nothing. A jump pressed on fall ticks 1-6 (before the bounce) is a
  coyote jump in mid-air. Unarmed attack on the bounce tick: #31.
### 8.11 Mine launch (n04d, jump 9 ticks before the blast)
- Launched like a jump (state j): air throw / air kick at once on every tick, jump buffered to the landing (42-51 -> 51),
  down+jump duck on landing+5. No cancel differs from a plain jump.

## 9. Real freezes (n01, n01b)

### 9.1 Room entry (MAP=map_rooms, P0 leader, P1 respawned frozen; E = entry tick)
- Frozen E..E+29 in the air, first live tick E+30, lands E+36 (rows 3/33/39 in the matrix).
- Attack (tap, any direction) pressed on E+1..E+30: air throw wind-up on E+30 (then fleche). Jump on E+1..E+36: jump on
  landing E+36. Guard on E+30. Directions: run on landing E+36. Down+jump: duck E+41.
- Pressed on E-2..E (still dead): lost, unless the button is still held on E+1 (a8/j10 rows 1-3 fire).
### 9.2 Kill hitstop while free (p1 walks into p0's blade; death tick D)
- Global freeze 6 set on D; frozen D+1..D+6; first live tick D+7. Any press on D+1..D+7 (attack, jump, duck, guard,
  directions) acts on D+7. Armed and unarmed identical.
### 9.3 Countdown (poked to 89, the game's own countdown then runs; first live tick 89)
- Taps before 89: lost. Held through 89 (a3 from 87, a8 from 82, j10 from 80, a20 from 75, any held direction or
  guard): acts on 89. A tap on 89 itself works. Unarmed: attack = kick, same ticks.
### 9.4 Block freezes
- Blocked kick: attacker 0x0D = 2 on tick 6 (frozen 6-7). Blocked stab: no freeze, recoil only (0x99).
### 9.5 Moves near a ledge (n04a, ledges pit5)
- Running throw (attack held 20) started d px before the edge: d <= 10 the wind-up runs off the edge and the player
  dies in the pit in the throw state; the sword still leaves on wind-up tick 16 in every case. d >= 25: the wind-up
  ends (run on 31) before the edge.
- Fleche (tap): d 10..60 -> the fleche (stab 7-29) carries over the edge and you fall in; d >= 65 safe.

## 10. Things and hits (n02)

Codes: 0 p0 died, 1 p1 died, B both, n p0 stunned/offbalanced, m p1 stunned, b block/recoil only, . nothing.
Rows = p0's action started on tick 1; columns = p1's press tick (gap 36 armed, 14 punch, 28 kick).
- vs p1 mid stab: idle and walking forward always block; holding up/down from tick 1 dies to any stab pressed from
  tick 2; your own mid stab always ends in a block; your high/low stab is blocked until p1 presses on 14, then you die
  (guard locked until 17); a standing jump avoids it (p1 dies on 20-22: it lunges into your falling blade); duck dies
  from tick -2.
- vs p1 high or low stab: your stab (any height) blocked first, then p1's stab on 4..16 (22 for mid) offbalances you
  (30-tick stun, 0x99=30); pressed on 4..8 it also disarms you and takes 25 HP (n05 section 3; this is the swords
  agent's press offbalance/disarm). Walking forward kills p1 when p1 presses early (<=0) or late (>=20).
- Unarmed: your kick/punch started first stuns p1 (m) when p1 presses before you; same tick: both stunned (N); later:
  you are stunned (n) unless blocked. Duck and guard changes lose to strikes at the other height.
- Press on the dying tick (low stab kills a high guard on tick 6): #26. Down+jump never escapes.
- Air catch during a running jump (unarmed, sword spawned 5 px under the feet moving -1 px/tick): taken 1 tick later
  on every air tick 1-36; the jump is unchanged (lands 37). Duck/slide pickups: see verified_pickups.
- Respawn and room-entry presses: 8.3 and 9.1.

## 11. Speed chains (n03_speed@flat; odometer: x wrapped by -352 px when > 980, flat floor is translation invariant)

| method | standing start ticks to 200 / 400 / 600 px | flying start 600 px | avg px/tick |
|---|---|---|---|
| run, unarmed | 90 / 169 / 249 | 239 | 2.51 |
| run, armed | 106 / 201 / 296 | 286 | 2.10 |
| armed throw-away then run (best R) | - / - / 279 | 271 | 2.21 |
| force-run opener (down+toward+jump) | 90 / 169 / 249 (same as run) | - | - |
| hop-kick opener, then run (unarmed) | 96 / 176 / 255 | - | - |
| slide loop (run 40, slide, release), unarmed best | 100 / 197 / 288 | 287 | 2.09 |
| fleche chain (tap every 40 run ticks) | 113 / 216 / 324 | 311 | 1.93 |
| unarmed kick-hop (jump, attack on air tick 36) | 109 / 217 / 318 | 318 | 1.89 |
| unarmed running hop kick every 40 | 102 / 204 / 297 | 321 | 1.87 |
| air fleche loop | - | 342 | 1.75 |
| bunny hop | 138 / 266 / 397 | 388 | 1.55 |
| landing-stab loop (jump, land-stab, jump on stab 24) | 207 / 431 / 629 | 625 | 0.96 |
| glide-stab loop | 166 / 355 / 547 | 565 | 1.06 |

Swept: fleche period 1-40; glide R 1-40 with run/jump ends and jump press 13-22; landing stab press 33-36 x jump
13-22; slide R 8-40 x S 1-31 (armed and unarmed); landing slide R 1-30 x press 29-36 x S 1-21; hop buffer 0-10; air
fleche R 1-31 x k 1-36; kick period 1-40; kick-hop R 1-31 x k 28-36; throw R 1-41. 278 policies.
**Answer: nothing beats plain running.** Unarmed running is the fastest way over any distance; armed, the only gain
is to throw the sword away (15 ticks over 600 px). Every stab-based loop is slow because a stab moves you back:
stab ticks 17-23 have vx -2.7 .. -1.1 (net ~11 px per 23-tick stab even from 4.6). Jumps start at about half the run
speed (vx 1.13 from an armed full run). Medal times should be set from plain running (table above).

## 12. Invented probes (n05)
- Bounce buffer, fall lock, recoil hit, two buffers: #25, #27, #31, 8.10, section 10.
- Contact-flag ticks: attack on the landing tick = landing stab (1 tick); down+jump on the landing window = landing
  slide; jump on the first airborne tick after running off = coyote jump; attack on that tick = locked (fall lock).
- Surprises: fall attack lock (#25), unarmed bounce-tick attack loss (#31), held-through-death buttons counting as
  fresh presses at respawn and room entry (8.3, 9.1), stun dropping attack but keeping jump (#23).

## 13. Demos
`<scratch>/lab/cancels/tech/t01..t29_*.lua` (helper `D.lua`), all print `DEMO <name> WORKS`. `tech/run_all.sh` runs
them on instance 9 with the right ENV/MAP (t20 MAP=map_rooms, t21/t27 ledges, t26 walls, the rest flat). Last run:
29/29 WORKS. t01-t17 cover session 1 rows 1-17 (t03 = poked freeze); t18-t29 session 2.
Mod detection for the new rows: state id + timer (stun exit, stab length 29/32/35), has_sword, attack/jump buffers,
contact flags (fall lock: ground flag 0 and no jump state entry by a jump), room change (entry), who died (trades).

## 14. Coverage, session 2
- Situations: stun (punch, kick), kill hitstop (own stab; free, armed and unarmed), respawn (ticks 105-140), blocked
  stab / blocking / blocked punch / blocked kick, squashed, near duel (6 actions), player 1 (8 actions), room entry
  (armed and unarmed loser), countdown (armed/unarmed). All 24 inputs per tick.
- Environments: walls (cling, wall jump, run into, stab/kick at the wall; armed and unarmed), ceilings c1/c2 (6
  actions), ledges (walk/run/glide/slide off, edge stab/duck), pits (running jump over, fall off), head bounce, mine
  launch. Not done: shafts, water, spikes, platforms of 1 tile, end room, built-in maps, ceiling c3.
- Hits: 12 actions x 3 armed stab heights x 18 press ticks; 12 x 4 unarmed strikes x 18. One gap each. Not done:
  hits during fleche/throw/slide/air, gap sweeps.
- Speed: flat floor only, 278 policies; no level geometry.

## 15. Contradictions with neighbours
- None found. Kill hitstop first live tick D+7 matches verified_iframes; countdown and room entry match verified_spawns
  and verified_iframes; speed matches verified_momentum (bunny hop 1.53 vs their 1.51; throw-away gain).

## 16. Open questions
- The fall attack lock and stun attack drop were not read in the code (measured only).
- Blade press / offbalance from the cancel side is the swords agent's area; only the recoil-hit case was probed.
- Hit tables at other gaps and during air/slide/fleche; c3 and shafts matrices.
