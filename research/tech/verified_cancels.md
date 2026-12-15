# Action cancel matrix (EGGNOGG+) -- PARTIAL (session stopped mid-work)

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
