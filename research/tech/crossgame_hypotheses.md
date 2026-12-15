# Cross-game hypotheses for EGGNOGG+ (techniques borrowed from other games)

Status: **v2** (v1 + web additions in §12 + lab status below) (written from memory of the other games plus the three code digests; no web research yet, no lab results yet).
Author: cross-game agent (instance 13). Test report: `verified_crossgame.md`.

How to read an entry
- **ID** `XG-<area>-<n>`, name, source game. **There**: what it does in the source game. **Pattern**: the engine rule that makes it exist.
- **EGG**: does EGGNOGG+ have the pattern, with the digest section (`MOV` = decomp_movement.md, `THG` = decomp_things.md, `FLOW` = decomp_flow_ai.md, `WEB` = web_tech.md).
- **Hyp**: the concrete EGGNOGG+ hypothesis. **Lab**: start situation, inputs, sweep, what confirms it. **Prio**: H/M/L.
- Ticks: T0 = the tick the first input is pressed. "Buffer" = the 10-tick jump (0xA0) / attack (0xA1) buffers.
- Items marked **[XG owns]** combine several systems; the cross-game agent will test them unless an area agent reports them first.
  Every other item: area agents, please take the ones in your area.

Quick index of the highest-value items: XG-MOM-1 (landing-buffered slide), XG-MOM-3 (mine blast boost), XG-HAZ-2 (invulnerable
mine launch), XG-SPN-1 (buffer through the respawn freeze), XG-SPN-3 (squash an invulnerable / frozen spawn), XG-UNA-1 (head-bounce
pogo + squash lock), XG-UNA-3 (slide-through cross-up from behind), XG-THR-1 (stationary catch = "front catch glitch"),
XG-THR-3 (self-catch), XG-PIK-1 (disarm steal), XG-INV-1 (port priority mirror harness), XG-INV-2 (trade window / GO removal),
XG-GLI-1 (push clip into walls), XG-GLI-3 (top-of-map out of bounds), XG-WAL-2 (pit recovery by no-contact wall jump),
XG-SWD-3 (passive blade), XG-SWD-1 (armed divekick).

## Lab status of these hypotheses (see verified_crossgame.md for numbers)
- CONFIRMED: XG-UNA-1 (squash-break, pogo lock, bounce-stab), XG-THR-1 (front catch, spawned and real throws), XG-MOM-1 (landing slide buffer, no
  speed gain), XG-UNA-3 (slide cross-up punch 24), XG-MOM-3 (blast jump 45-56 px, push band 24-30 px), XG-HAZ-2 (invulnerable mine ride),
  XG-SWD-3 (passive blade, 3x3 guard matrix), XG-WAL-2 (pit recovery by mashing jump toward the near wall), XG-SPN-1 (buffer through the respawn
  freeze), XG-SPN-3 (squash lands when invulnerability ends), XG-SWD-1 (down-aimed jump-in beats a high guard), XG-INV-2 (5-tick trade window).
- NEGATIVE: XG-HAZ-3 (unarmed stance dies in water), XG-GLI-1 (push clip: < 1 px into walls), XG-INV-1 (no port-priority difference in 252
  mirrored duel cells), XG-THR-3 self-catch after a running throw (never caught), XG-MOV-3 L+R (just faces the held/raw-left direction when attacking).
- ALSO CONFIRMED (b11): XG-MOM-5 border speed storage (+ room-entry snap of up to 6.5 px), jump-kick disarm (XG-PIK-1, the steal itself not yet).
  NEGATIVE (b11): XG-WAL-4 infinite climb (max 59-71 px), XG-GLI-5 up+down (= down).
- UNTESTED, still promising: XG-UNA-2 (stacking), XG-PIK-1 steal routine, XG-THR-4 (catch-return), XG-SWD-7 (stab deflects a throw), XG-GLI-3 (top OOB), XG-GLI-4 (entity overflow vs mine fuses), XG-MOM-7
  (lunge off a ledge), XG-SPN-2 (respawn RNG), XG-SPN-4 (window-size warp).

---------------------------------------------------------------------------------------------------
## 1. Movement

### XG-MOV-1 Short hop / hop menu (Smash short hop; Nidhogg "small hop")
- There: tapping jump gives a low jump; used for low aerials. Nidhogg: run, duck, jump for a small hop.
- Pattern: jump height depends on button hold or on a special state.
- EGG: no jump cut (MOV §4 "jump height fixed", §9 negatives). But several fixed hop heights exist: down+wall jump vy 0 (MOV §3.4),
  kick-hop vy -1.5 (MOV §3.7), stab hop vy -0.75 path (MOV §3.7), head bounce vy -2.0 (MOV §3.8), respawn hop vy -2 (FLOW §3).
- Hyp: there are exactly these vertical impulses: -2.75 (jump), -2.75/1.25 and /1.5 (wall jumps 2, 3), -2.0, -1.5, -0.75, 0 (down wall kick),
  -2 (respawn up). No hold-based short hop; Nidhogg's duck-then-jump gives duck->stance, not a hop (MOV §3.6).
- Lab: (a) jump, hold jump 1..30 ticks, record apex: all identical. (b) run, down+jump (slide), jump again at slide tick 1..20: record
  state and vy (expect duck, no hop). (c) measure apex height and airtime of each impulse in the list (table for level design).
- Prio: M (movement). Mostly a negative + a table.

### XG-MOV-2 Dash dance / pivot (Melee)
- There: alternating dash directions inside the initial-dash window; pivot = turn around in place with no skid.
- Pattern: a run start state that can be re-entered in the other direction without a turnaround/skid state.
- EGG: no skid state; run turns by decelerating, facing flips when vx changes sign and that direction is held (MOV §3.2 "Turning",
  update_vel_flip). Stance in fencing mode just turns (MOV §3.1 step 7).
- Hyp: alternating L/R every N ticks in run never leaves run (xaxis is never 0) and gives a jittery "dash dance" whose x oscillates
  by a few px; the fastest full turnaround (from +2.52 to -2.52) takes a fixed number of ticks; releasing for exactly 1 tick
  (run -> stance(1) -> run) turns faster than holding the opposite direction (stance x0.85 drag then run accel).
- Lab: run right at full speed; sweep: (i) hold left from T0; (ii) release 1..5 ticks then left; (iii) alternate R/L every 1..8 ticks
  for 60 ticks. Record ticks until vx <= -2.4, facing-change tick, min/max x. Compare armed vs unarmed, and in fencing range.
- Prio: M (movement).

### XG-MOV-3 Moonwalk / reverse-facing run (Melee moonwalk; B-reverse family)
- There: moving one way while facing the other.
- Pattern: facing and velocity stored separately, facing only updated under some conditions.
- EGG: facing (0x98) changes only in update_vel_flip (needs sign(vx) direction held), fencing stance turning, try_attack_ex
  (MOV §3.7: "if facing away from opponent and holding a direction, facing := held direction first"), wall cling. Left+right held:
  xaxis = +1 but both raw bits stay set and try_run/update_vel_flip/try_attack_ex read raw bits (MOV §5).
- Hyp: (a) hold L+R together: you run right while facing can end up left (raw-bit readers may prefer bit 0x08), a real moonwalk.
  (b) Back-pedal in fencing mode at 1.4 px/tick already is a moonwalk; holding L+R in fencing mode may move right while facing left.
- Lab: from stance (fencing and not fencing), armed and unarmed, P0 and P1: hold L+R for 60 ticks; log facing, vx, state. Then add
  attack at tick 10 (which way does the stab/punch go?), and jump.
- Prio: M (movement / glitches) [XG owns the L+R part].

### XG-MOV-4 B-reverse / turnaround attack (Smash B-reverse, wavebounce)
- There: flip facing (and momentum) at the start of a special move.
- Pattern: an attack start that re-reads the direction input to set facing.
- EGG: try_attack_ex sets facing to the held direction when facing away from the opponent (MOV §3.7, THG §2.1 same for throws).
  Ground stab lunge adds 3*facing, air stab keeps x0.975 only while moving toward facing (MOV §3.7).
- Hyp: running AWAY from the opponent, press back+attack: facing flips and the stab lunges back toward the opponent from full run
  speed (vx = 0.9*2.1 - 3 = about -1.1 next move, i.e. a "reverse fleche" that stops your retreat in one tick). In the air, a
  reverse air stab (moving opposite to facing) keeps normal air control/drag instead of the x0.975 carry: a way to stop drifting.
- Lab: P0 runs left (away from P1) at full speed; on tick k press right+attack (and attack alone as control). Sweep k and distance
  to P1 (30..200 px). Record facing, vx per tick, hit/no hit. Air version: jump while running away, press back+attack at apex.
- Prio: H (sword duel / movement) [XG owns].

### XG-MOV-5 Fast fall (Smash) and strafing fall
- There: tap down at the apex to fall at a higher fixed speed.
- Pattern: a down input that sets a larger terminal velocity.
- EGG: no fast fall (MOV §9 negatives); the |v| <= 3 vector cap trades vx for vy (MOV Q12); down only matters on walls (1.5 slide).
- Hyp: holding down in the air changes nothing; holding a direction lowers terminal vy (3.15 -> about 2.86); the fastest descent
  is no input. Air stab/air kick (x0.975 carry, no apply_brakes) may skip the 3.0 cap and fall faster than 3.15.
- Lab: drop from the top of a tall shaft (build map), sweep input {none, down, left, right, attack at tick 5/10/20 (unarmed kick /
  armed stab)}; record vy per tick and landing tick.
- Prio: L (movement), but the air-attack fall part is M.

### XG-MOV-6 Coyote time and jump buffering (platformer speedrun basics)
- There: jump a few frames after leaving the ledge; a jump pressed before landing fires on landing.
- EGG: coyote 6 ticks (MOV §3.3), landing jump through jump->run(1)->try_jump (MOV §5). Duck/slide also go to jump(1000) when
  airborne (MOV §3.6) so a slide off a ledge has coyote too.
- Hyp: (a) known (T1/T2). (b) **slide coyote**: slide off a ledge and press jump within 6 ticks: normal jump with vx halved from
  slide speed. (c) the coyote jump from jump(1000) entry fires on the entry tick if the buffer was charged on the ground by a press
  that the ground state did not consume (pressed while down held: try_jump refuses with down) -> "down-buffered ledge jump".
- Lab: on the arena platforms: run/slide off a ledge, sweep jump press tick -10..+8 relative to the leave tick, with and without
  down held at the press. Record jump tick and vx.
- Prio: M (movement / momentum).

### XG-MOV-7 Bunny hop and its speed (Quake/Source bhop; Smash "hop chains")
- There: chaining jumps on the landing frame keeps or gains speed.
- EGG: landing jump halves vx (MOV Q1, T2) -> a bhop loses speed; but kick-hop sets vx = facing*max(2,|vx|) (MOV Q14).
- Hyp: plain bhop chain converges to air terminal ~1.3-1.7, slower than running. **Kick-hop chain** (unarmed): air kick pressed
  so landing happens within 4 ticks, repeat after the 33-tick kick ends -> average speed? Probably slower than 2.52 run but it
  crosses spikes/gaps with a low arc. Armed: stab hop (vy -0.75, vx +2.25) chains?
- Lab: flat floor, 300 ticks: (i) run; (ii) bhop with jump pressed every landing; (iii) kick-hop chain; (iv) stab-hop chain (find
  the entry path that gives the -0.75 hop). Record distance covered.
- Prio: M (momentum).

---------------------------------------------------------------------------------------------------
## 2. Momentum / speed tech

### XG-MOM-1 Landing-buffered slide = "waveland" (Melee wavedash/waveland) [XG owns]
- There: air dodge diagonally into the ground converts air momentum into a low-friction ground slide, skipping landing lag.
- Pattern: a buffered input on landing that enters a low-friction ground state directly.
- EGG: landing = jump -> run(1) (MOV §3.3). In run, try_duck needs run timer > 4, down held and the jump buffer; slide needs
  |vx| > 1 (MOV §3.2, §5 T17). try_jump refuses with down held, so a down+jump press made in the air is NOT consumed on landing
  and survives 10 ticks. Slide friction x0.975 with no cap (MOV Q8).
- Hyp: holding direction+down, press jump 0..5 ticks before landing (so the buffer still lives at run tick 5): the slide starts on
  run tick 5 after landing with no stance tick, keeping the air vx (up to 1.7, or 2.0 after a wall kick, or more after a mine boost).
  Earliest press = landing-5, later presses up to landing+? also work; this is the fastest landing-to-slide.
- Lab: jump while running (unarmed and armed), hold dir from the start; sweep the down+jump press tick from landing-12 to landing+6;
  record slide start tick and slide vx. Also: hold down already in the air (does down in the air change anything?).
- Prio: H (momentum).

### XG-MOM-2 Wall-kick waveland (Melee wavedash out of a wall; TowerFall hyper)
- There: convert a wall action into flat fast ground speed.
- EGG: down + wall jump = vy 0, vx ±2.0 (MOV §3.4, Q2); cling throw kick vx ±3.0 (Q7).
- Hyp: from a wall cling just above the floor, down+jump gives a flat 2.0 dash; with down still held and a buffered jump press
  it lands into a slide at 2.0 (higher than 1.7 air terminal, close to armed run 2.1, slide keeps it x0.975). Armed: cling throw
  (vx 3.0, no sword released if attack is released early -> throw feint stab) = "wall-throw-feint dash".
- Lab: build a wall next to floor; cling at heights 0..30 px above floor; down+jump; then down+jump again at landing-5..landing.
  Record ground speed for 60 ticks. Armed: cling + attack held 6..14 ticks then released (stab instead of throw): record vx.
- Prio: H (momentum / walls) [XG owns].

### XG-MOM-3 Blast boost / damage boost (speedrun damage boosts; TF2 rocket jumps; Smash "momentum from hits")
- There: take a hit or explosion on purpose to gain speed or height.
- Pattern: an external impulse added after speed caps.
- EGG: mine blast adds v += normalize(d)*3072/(d²+512) (6 px/tick at centre, 2 at 32 px), kill only if d < 24 px and no
  invulnerability (THG §5 Mines). Impulse 0x4c/0x50 is added after all caps (MOV Q9). Slide keeps >3 speed (Q8).
- Hyp: (a) standing 24-32 px from an exploding mine gives a free 2-2.7 px/tick push without dying ("mine boost"); with a slide
  (no cap) the boost is kept for many ticks. (b) In the air the boost is capped next tick by apply_brakes (3.0) unless in air kick /
  air stab (no cap): air kick + mine = long flight.
- Lab: mine in the outer room (or own map with a mine and floor); place P0 at d = 20..40 px (step 1) left/right/above the mine;
  P0 states: stance, run, slide, jump, air kick; trigger the mine (sword drop or step), record vx, vy, death, distance flown in 60 ticks.
- Prio: H (hazards / momentum) [XG owns].

### XG-MOM-4 Clash boost (Samurai Gunn clash knockback; Smash "clank")
- There: two attacks meeting push both players back.
- EGG: sword clash pushes via impulse 0x4c (MOV Q9, E:23305/E:23369), added after caps.
- Hyp: a clash while running/sliding gives speed above 3 (impulse after the cap) that a slide keeps.
- Lab: swords duel: both stab at the same height at distances 20..50; record impulse, vx next tick. Then repeat with P0 in slide or
  run at the clash tick.
- Prio: M (sword duel / momentum).

### XG-MOM-5 Speed storage at the room border (SM64 speed storage)
- There: velocity kept while position is blocked, released later.
- EGG: room clamp sets x without touching vx (MOV §6, Q10, T21).
- Hyp: a non-leader pinned at the border keeps vx 2.52 (or any value, e.g. from a mine boost); stance glide (x0.85) with stored vx
  continues; if the leader dies while you are pinned (you become leader), you shoot across at stored speed; a slide entered while pinned
  keeps the stored speed. Also the stored vx makes the feet point "move" each tick into the clamp: does the wall-jump / cling logic see
  anything? (no wall flag set).
- Lab: P0 runs into the left border of the centre room as non-leader; log vx 60 ticks; press down+jump (slide) while pinned; kill P1
  remotely (lab.kill(1)) while P0 is pinned toward P0's goal side; record x speed after GO.
- Prio: M (momentum / spawns / glitches) [XG owns].

### XG-MOM-6 Hitstun / knockback influence (Smash DI / SDI)
- There: holding a direction during knockback changes the launch angle; SDI shifts position during hitstop.
- EGG: stun keeps vx *= 0.925 with no input (MOV §3.7); air control +0.21*xaxis in JUMP state applies to any airborne velocity.
  Inputs are polled during per-thing freeze (0x0D) and world freeze, but positions do not move (FLOW §1, §5).
- Hyp: (a) no DI while stunned on the ground; (b) a mine blast that sends you airborne in JUMP state can be steered by air control
  (DI) ±0.21/tick; (c) no SDI (positions do not change during freeze).
- Lab: mine blast at d=26 px with input none / toward / away / up / down; also block pushback with each input. Record trajectory.
- Prio: M (hazards / iframes).

---------------------------------------------------------------------------------------------------
## 3. Walls and vertical

### XG-WAL-1 Wall cling stall (Smash ledge stall / planking; Rivals wall cling)
- There: hang on a ledge indefinitely to stall.
- EGG: cling never expires while in contact; hang vy -> 0 with 0x90 = 0 (MOV §3.5, T7).
- Hyp: indefinite hang; as leader it waits out the opponent's respawn invulnerability/freeze above their reach; as non-leader it denies
  approach. Can the hanging player be hit? Can it attack (cling attack launches vx 2.25/3.0)? Does a hanging armed player block a throw?
- Lab: cling for 600 ticks; check y stays; opponent throws at the clinging player at each aim; opponent stabs from below.
- Prio: M (walls / sword duel).

### XG-WAL-2 Pit recovery by no-contact wall jump (Smash recovery / ledge snap) [XG owns]
- There: recover to the stage after being knocked off.
- EGG: wall jump needs only a solid tile within 6 px of the feet point at feet height (MOV §3.4, Q3, T6); pits are deadly only at
  the feet (MOV §6).
- Hyp: falling down a pit beside its wall, a wall jump (or cling) saves you as long as a solid tile is within 6 px; pits in the outer rooms
  are survivable after walking off. Up to 3 wall jumps per airtime; the cling resets nothing.
- Lab: own map with a 2-3 tile wide pit; walk off at speeds 0.5..2.5; press jump at every tick of the fall; record survival and height
  regained. Also with down held (flat kick).
- Prio: H (walls / hazards).

### XG-WAL-3 Wall tech after a hit (Smash/Rivals wall tech)
- There: press shield as you hit a wall during knockback to stop bouncing.
- EGG: stun ends -> run(1) -> airborne -> jump(1); the jump buffer is not cleared during stun (MOV §3.7, T19). A wall jump needs
  JUMP state msg 0 with a live buffer (MOV §3.4).
- Hyp: knocked (block pushback or mine) airborne against a wall, a jump pressed in the last ticks of stun gives a wall jump on the second
  tick after stun ends (a "wall tech").
- Lab: create stun (offbalance via blade press or a punch) near a wall over a pit; press jump at each tick of the stun; record wall jump.
- Prio: L (walls / unarmed).

### XG-WAL-4 Wall-jump count reset by attacks (Celeste "dash refresh"; Smash "walljump refresh")
- EGG: 0x90 reset by any state switch (MOV Q13, T20).
- Hyp: wall jump x3, air attack, wall jump x3 again -> unlimited climbing of a single wall (a shaft "infinite climb") if the air attack
  ends while still in range. Unarmed air kick lasts 44 ticks (too long?); armed air stab 32 ticks; cling attack launches away from the wall.
- Lab: 1-tile shaft and single wall; sequence 3 wall jumps + attack + jumps; record max height reached in 300 ticks, armed and unarmed.
- Prio: H (walls) — walls agent likely owns; listed for the "infinite" angle.

---------------------------------------------------------------------------------------------------
## 4. Sword duel

### XG-SWD-1 Armed divekick / jump-in from above (Nidhogg divekick; Divekick; Smash "jump-in")
- There: Nidhogg's divekick beats any stance when it hits the head; divekick into a sword is fatal.
- EGG: air stab exists (armed attack in JUMP state, MOV §3.3/3.7), aim while airborne via update_sword_arm_angle (THG §2.2); blocks
  need sword height match (THG §2.5 for thrown swords; assume similar for stabs). AI has no anti-air (FLOW §7 T6).
- Hyp: a falling stab aimed down at a standing opponent hits through mid/high guards at some height differences (the defender's guard
  point is too high/low); there is a "head window".
- Lab: P1 standing armed at guard high/mid/low; P0 jumps from distances 20..80 px (step 4) toward P1, presses attack at tick 1..25 of the
  jump with aim up/none/down. Record P1 death / block / P0 death. Also unarmed air kick vs armed guard (WEB row 13).
- Prio: H (sword duel / unarmed).

### XG-SWD-2 Parry-disarm by guard change at contact (Nidhogg)
- There: moving your sabre into the attack line at the right moment disarms.
- EGG: manual/store page: "disarm with a perfectly timed parry and thrust" (WEB rows 11-12); try_disarm_sword exists (THG §2.6).
- Hyp: changing guard height into the attacker's line on the contact tick (or 1-2 ticks before) disarms; the window is a few ticks.
- Lab: P1 stabs mid at fixed distance; P0 starts in high or low and switches to mid at tick k relative to P1's attack press (-10..+10);
  also P0 stabs at k. Record disarm/block/death.
- Prio: H (sword duel) — sword agent owns, listed for the Nidhogg method.

### XG-SWD-3 Passive blade / running onto a held sword (Nidhogg; Karateka; Bushido Blade)
- There: in Nidhogg running into a held blade kills you; the blade is always active.
- EGG: unknown whether a stance sword is a hitbox outside attacks (check_hits; FLOW §1 step 14).
- Hyp: either the idle blade tip kills a runner (passive hitbox), or only attacks hit. If passive: walking into a guard at the wrong
  height dies, jump-ins onto a raised blade die (WEB row 14 "jump-attack bait").
- Lab: P1 armed stance at each guard; P0 (unarmed, and armed at each guard) runs into P1 from 100 px; P0 jumps onto P1's raised blade.
  Record deaths with zero attack presses.
- Prio: H (sword duel / iframes) [XG owns unless the sword agent has it].

### XG-SWD-4 Whiff punishing and spacing (Bushido Blade, One Strike, Foil, Nidhogg lunge spacing)
- There: an attack that misses has recovery; the defender steps in and punishes; spacing just outside reach.
- EGG: stab 32 ticks (0x89), lunge +3 vx (MOV §3.7, Q5); fencing walk 1.4 px/tick (T18).
- Hyp: there is a distance band where a whiffed stab can be punished by a step-in stab before the attacker recovers; the "max punish
  distance" = reach + 1.4*(recovery ticks - startup ticks).
- Lab: P0 stabs at distances 30..90; P1 starts its punish (walk in + stab) at tick k after P0's press (0..32); record winner. Table.
- Prio: M (sword duel).

### XG-SWD-5 Feints (One Strike, Samurai Gunn, Nidhogg stance feints)
- EGG: throw wind-up released at 6..14 ticks becomes a stab (THG §2.1); guard height change is free.
- Hyp: throw-feint stab comes out later than a tap stab -> a delayed "fleche" that baits a block/jump; the feinted stab keeps the run's
  lunge. Measure startup of tap fleche vs feint stab per release tick.
- Lab: run, attack held 1..16 ticks; record stab start tick, reach, and whether a sword is released.
- Prio: M (sword duel / thrown swords).

### XG-SWD-6 Option select on attack (Smash OS, fighting-game OS)
- There: one input that gives the right action in several situations.
- EGG: attack buffer: stance -> stab, run with direction -> throw wind-up, airborne -> throw (armed) / kick (unarmed), duck -> duck attack
  (MOV §3.1-3.7). Jump buffer: wall jump if near a wall, landing jump otherwise, duck/slide with down.
- Hyp: a buffered attack during landing gives a ground stab instead of an air throw if pressed on the landing tick; holding a direction
  turns it into a throw. A buffered "down+jump" in the air gives wall-kick near walls and a landing slide elsewhere (XG-MOM-1).
- Lab: sweep attack press tick around landing (-5..+3) with and without direction held; record which attack starts.
- Prio: M (sword duel / movement).

### XG-SWD-7 Blade-stab deflects a flying sword (Samurai Gunn deflect; Lethal League)
- EGG: block of a thrown sword needs armed, state != duck/throw, facing, sword y within 4 px of hand y (THG §2.5). Stab state is not
  excluded; the hand point moves forward during a stab.
- Hyp: stabbing into an incoming throw deflects it (extended reach), reflected at 0.35x speed away from you, still lethal (|v| >= 0.707
  for a 4 px/tick throw -> 1.4). A reflection at close range can kill the thrower ("reflect kill").
- Lab: P1 throws neutral at P0 from 40..150 px; P0 stabs at tick k before arrival (0..20) at each aim; record deflect/death and where
  the sword goes; does it kill P1?
- Prio: M (thrown swords / sword duel).

---------------------------------------------------------------------------------------------------
## 5. Unarmed and body combat

### XG-UNA-1 Head-bounce pogo and squash lock (Mario stomp chains; TowerFall stomp; Smash "jab lock") [XG owns]
- EGG: falling onto the head: vy = -2.0, opponent squashed 15 ticks with inputs ignored, re-squashed on every bounce (MOV §3.8, §7, T13).
  Squashed = duck state; duck/throw targets cannot block a thrown sword (THG §2.5).
- Hyp: (a) repeated bounces keep the opponent squashed most of the time (bounce period about 26 ticks vs 15 ticks squash: 11-tick gaps);
  an air kick (which also head-bumps and returns to jump, MOV §3.7) shortens the period. (b) A squashed armed opponent cannot block
  a stab or a throw -> guaranteed kill after a bounce. (c) Bounce + air stab downward = "pogo kill".
- Lab: P1 armed standing guard mid/high/low; P0 drops onto P1 from heights 30..60 px; after the bounce P0 stabs/throws at tick 1..20.
  Record P1 death. Also measure squash duty cycle over 300 ticks of repeated bouncing with and without air kicks.
- Prio: H (unarmed / sword duel).

### XG-UNA-2 Player stacking / infinite height (EGGNOGG community, WEB row 21; Smash "Ice Climbers" desync height)
- EGG: head bump vy -2.0 needs feet > 6 px above, overlap, my vy >= 0 (MOV §3.8). Two players can alternate.
- Hyp: two players bouncing on each other alternately gain height without limit (each bounce -2.0 from wherever you are).
- Lab: script both players: P0 jumps, P1 jumps so its feet meet P0's head while P0 rises... search over offsets; record max height
  after 300 ticks.
- Prio: M (unarmed / glitches; leads to XG-GLI-3).

### XG-UNA-3 Cross-up from behind after a slide-through (Smash cross-up; Nidhogg roll-past) [XG owns]
- EGG: sliders pass through bodies (0x12, MOV §7); unarmed hits from behind do double damage (FLOW §3: 25->50 kick, 12->24 punch).
  try_attack_ex turns you toward the held direction if facing away (MOV §3.7).
- Hyp: slide through the opponent, release down (3-tick duck -> stance), hold back + attack: kick/punch from behind for double damage
  before the opponent turns. Two kicks from behind kill.
- Lab: unarmed vs unarmed (and vs armed); P0 slides from 60 px; sweep the release tick and attack tick; record damage, opponent facing
  over time, time to kill. Also jump-over cross-up (jump over, attack on landing).
- Prio: H (unarmed / momentum).

### XG-UNA-4 Crouch under attacks (Melee crouch cancel; Nidhogg duck under throws)
- EGG: combat hurtbox height comes from the sprite (MOV §4 end); duck sprite 11, slide 12, squash 35.
- Hyp: ducking/sliding makes high stabs, high throws and punches whiff; mid may also whiff; ducking loses all blocking (duck excluded).
- Lab: P1 duck/slide/crawl; P0 stab at high/mid/low, punch, kick, throw neutral/up; distances 15..40. Table of hit/whiff.
- Prio: H (iframes / unarmed / swords) — likely owned by iframes agent; listed.

### XG-UNA-5 Body-push ring-out (Stick Fight, Smash "shield push" off stage)
- EGG: running into a stationary opponent averages relative speed (they gain half, MOV §7); push is x only and clamped to room.
- Hyp: running into an idle opponent near a pit edge pushes them in (they die, you get the GO? No: suicide gives GO to the opponent,
  FLOW §2; a hazard death of the victim gives the GO to the pusher).
- Lab: P1 idle 2..20 px from a pit edge; P0 runs into P1 at full speed (armed/unarmed); record P1 death, leader.
- Prio: M (unarmed / hazards).

### XG-UNA-6 True combos / stun loops (Smash chain grabs, infinites)
- EGG: punch -12 / kick -25 HP, doubled from behind; stun from 0x99 (FLOW §3, MOV §3.7).
- Hyp: some kick -> kick or punch -> punch sequence is inescapable (stun outlasts the attacker's recovery).
- Lab: P0 kicks/punches P1 repeatedly with optimal timing; P1 mashes jump/attack/back each tick (inputs buffered); record whether P1 can
  act between hits.
- Prio: M (unarmed).

---------------------------------------------------------------------------------------------------
## 6. Thrown swords

### XG-THR-1 Stationary catch explains the "front catch glitch" (TowerFall arrow catch; Melee item catch) [XG owns]
- EGG: try_pickup rule 2 skips a dangerous sword only when sign(sword.vx - player.vx) == sign(player.vx); with player vx == 0 sign is 0 and
  the test always passes (THG §3). Air pickup radius 8, not lying (THG §3). Players update before swords (slot order, THG §1), so the
  pickup in the player's own update happens before the sword's hit check that tick.
- Hyp: an unarmed player who is airborne with vx exactly 0 (apply_brakes snaps |vx| < 0.1 to 0) catches a frontal throw whose y is just
  below the feet; with vx > 0 toward the sword it also passes (sword.vx - vx < 0); moving away from it fails. madgarden's "from behind
  works, front is a glitch" (WEB row 16-17).
- Lab: P0 unarmed; P1 throws neutral from 60..150 px; P0 jumps straight up at tick k (sweep 0..30) with vx 0 / toward / away; record
  catch / death / miss. Also armed P0 (no pickup).
- Prio: H (thrown swords / pickups).

### XG-THR-2 Glide toss / momentum throw (Melee glide toss; Duck Game throws)
- EGG: release velocity = player v + (4 sin, 8 -cos) (THG §2.3); throw wind-up applies apply_brakes 15 ticks (THG §2.1).
- Hyp: the fastest throw comes from the highest player speed at release: falling fast (vy +3) with down aim -> vy +8; jump throws add
  player vy; a mine boost during wind-up adds up to 6.
- Lab: throw from: standing run start, full run, jump rising, jump apex, falling, wall cling throw, mine boost. Record sword v at release.
- Prio: M (thrown swords).

### XG-THR-3 Self-catch / juggle your own sword (Melee item juggle; TowerFall arrow retrieval) [XG owns]
- EGG: throw up aim gives vy -5.14 (THG §2.3); thrower becomes unarmed; unarmed airborne picks up a non-lying sword within 8 px below
  the feet (THG §3); no owner check means the falling sword kills you if not caught (THG §2.4).
- Hyp: throw straight-ish up, jump so your feet pass just above the falling sword: you re-arm in the air ("toss and catch"), or die.
  Useful to dodge (you are unarmed and faster for a moment: 2.52 vs 2.10) and re-arm.
- Lab: stand/run, throw with full up aim, then jump at tick k (sweep), move under it; record catch tick / death.
- Prio: H (thrown swords / pickups).

### XG-THR-4 Catch-return (Lethal League rally; Samurai Gunn)
- EGG: after an air catch you are armed and airborne; try_throw_sword works in JUMP (THG §2.1).
- Hyp: catch an enemy throw mid-air and throw it back before landing (attack buffer pressed before the catch fires on the catch tick?).
- Lab: as XG-THR-1 with attack pressed at catch-5..catch+5; record a second release.
- Prio: M (thrown swords).

### XG-THR-5 Z-drop / place a sword (Melee Z-drop)
- EGG: no voluntary drop (try_drop_sword only at round end, THG §2.6). Full-down air throw: vy +5.14 into the floor bounces x -0.5.
- Hyp: a down-aimed throw from a short height plants the sword at your feet as a near-instant drop; as a trap it is lethal while moving.
  It also feeds the armed-respawn denial (THG §7.17).
- Lab: from stance (if throw needs running, from 1 run tick) and from jump apex, full down aim; record where the sword rests and after
  how many ticks it becomes harmless.
- Prio: L (thrown swords / spawns).

---------------------------------------------------------------------------------------------------
## 7. Pickups

### XG-PIK-1 Disarm steal (Smash "item steal"; Nidhogg "kick the sword away and take it") [XG owns]
- EGG: disarmed sword: vy = 0.25*victim.vy - 1.5, vx small, 120 ticks harmless (THG §2.6, §7.18); unarmed air pickup radius 8 non-lying.
  Unarmed midair kick disarms (WEB row 13).
- Hyp: an unarmed air kick that disarms leaves the attacker airborne next to the rising sword; it can catch it before it lands (or land
  and duck-pick it). The victim, also unarmed now, can catch it back by jumping. Race windows.
- Lab: P0 unarmed jump-kicks armed P1 (distances/heights sweep from XG-SWD-1); after a disarm, P0 tries jump/duck pickups at each tick;
  P1 too. Record who ends armed.
- Prio: H (pickups / unarmed).

### XG-PIK-2 Pickup race priority (port priority)
- EGG: P0 updates first (FLOW §1 asymmetry), pickups happen in the player's update.
- Hyp: when both can pick up the same sword on the same tick, P0 always gets it.
- Lab: sword between symmetric players; both slide/duck at the same tick; repeat with mirrored positions.
- Prio: M (pickups / iframes).

---------------------------------------------------------------------------------------------------
## 8. Hazards

### XG-HAZ-1 Mine bait / delayed trap (Bomberman; Duck Game mines)
- EGG: fuse 45 ticks, kill radius 24, push 32 (THG §5); swords can trigger mines when bouncing (THG §7.12).
- Hyp: arm a mine and walk the opponent into the blast; throw a sword to trigger a far mine timed with the opponent's arrival.
- Lab: covered by hazards agent; XG checks only the throw-trigger timing table (throw angle -> trigger tick).
- Prio: L.

### XG-HAZ-2 Invulnerable mine launch (Smash "invincible respawn abuse" + damage boost) [XG owns]
- EGG: mine kill requires 0x7c == 0 but the push applies regardless (THG §5); respawn gives 15 ticks of invulnerability (45 after a
  room transition, FLOW §2).
- Hyp: a freshly respawned player standing on/at an exploding mine survives and is launched at up to 6 px/tick: a huge free boost.
- Lab: place P0 on a mine tile, set 0x7c = 15 (or real respawn), trigger; d = 0..24; record survival, launch speed and distance.
- Prio: H (hazards / spawns / momentum).

### XG-HAZ-3 Squash / unarmed-stance immunity to deadly tiles (state-flag glitch family) [XG owns]
- EGG: deadly tile kills unless 0x88 == 2, which unarmed STANCE and squashed duck write every tick (MOV §6, T15).
- Hyp: an unarmed player gliding in stance (x0.85) into water/pit, or squashed while drifting over one, does not die until it changes state.
- Lab: own map with water at floor level; unarmed glide into it from 2.52; squash P1 while its feet are over water; record death tick.
- Prio: H (hazards / glitches).

### XG-HAZ-4 Corpse triggers (Duck Game ragdolls)
- EGG: corpses are player things running player_update_movement; mine trigger = player vertical collision with tile 6 (THG §5); corpses
  bounce vy *= -0.5 (THG §4).
- Hyp: a corpse landing on a mine tile arms it; a bouncing corpse can trigger it several times.
- Lab: kill P1 above a mine (lab.kill), record mine trigger.
- Prio: L (hazards).

### XG-HAZ-5 Spike-safe landings (subpixel landing family)
- EGG: spikes kill on vertical contact if vy > 0.45 or < 0.15 (THG §5).
- Hyp: falls of 1-2 ticks (vy 0.15..0.45) are safe: dropping from a 1-px step... only possible through resolve_pos_dir pushes or kick-hop
  landings? Head bounce (vy -2.0) onto spikes kills. Squash on spikes?
- Lab: hazards agent; XG adds: wall-cling slide down onto floor spikes (vy at hang = 0 -> 0.15?) -> safe landing from a cling!
- Prio: M (hazards / walls) — the cling-onto-spikes part [XG owns].

---------------------------------------------------------------------------------------------------
## 9. Invulnerability and hit rules

### XG-INV-1 Port priority mirror harness (Melee port priority) [XG owns]
- There: in Melee lower port wins simultaneous grabs/clanks.
- EGG: P0 updates before P1 (FLOW §1); deaths applied next tick after both checks (trades); community reports P2 favoured in
  simultaneous-death respawns and asymmetric kick disarms (WEB rows 24-25).
- Hyp: for every symmetric situation (stab vs stab, kick vs kick, clash, pickup race, body push, head bump), the mirrored setup gives a
  different result in some cells.
- Lab: one script runs each duel scenario twice (P0 left/P1 right, then swapped roles via mirrored inputs and x), sweeping distance
  and relative timing -5..+5; prints cells where the mirror differs.
- Prio: H (iframes / glitches).

### XG-INV-2 Trades and GO removal (Smash trades; phantom hits)
- EGG: same-tick mutual lethal hits both die; a double KO clears the GO (FLOW §1, §8.12).
- Hyp: a losing player can erase the leader's GO by forcing a trade; window = the relative timings where both hits land the same tick.
- Lab: stab vs stab, fleche vs stab, kick vs kick; relative press offset -6..+6, distances 20..60; record who died, leader after.
- Prio: H (iframes / spawns).

### XG-INV-3 Respawn invulnerability aggression (Smash respawn platform abuse)
- EGG: 0x7c = 15 after respawn; hits check the victim's invulnerability only (THG §2.5).
- Hyp: the respawned player can attack freely for 15 ticks (45 after room transition, 30 of them frozen) and kill an opponent who
  cannot hurt back; respawn hop (hold up: vy -2) puts it over the opponent.
- Lab: P1 respawns next to armed P0; P1 stabs immediately; P0 stabs back at each tick; record outcomes.
- Prio: H (spawns / iframes).

### XG-INV-4 Hitstop buffering (fighting-game hitstop buffer; Celeste freeze-frame buffering)
- EGG: kill adds 6 ticks of world freeze; block adds >= 3 per-thing freeze; inputs polled, buffers do not decay (FLOW §5, §8.11).
- Hyp: a press anywhere in the freeze fires on the first live tick, and presses made up to 9 ticks before the freeze plus the freeze
  length still count: effective buffer = 10 + freeze ticks.
- Lab: after a kill (and after a block), press jump/attack at freeze tick 1..6 and before; record action tick.
- Prio: M (iframes).

### XG-INV-5 Frame advantage after block (fighting games, "plus on block")
- EGG: block sets per-thing 0x0D >= 3 on one side (FLOW §0 table), 0x99 = -10 recoil on the blocker for thrown swords (THG §2.4).
- Hyp: one side is frozen longer after a block -> the other can act first; measure who is "plus".
- Lab: stab into a block; both press attack at every tick after contact; record who strikes first.
- Prio: M (sword duel / iframes).

---------------------------------------------------------------------------------------------------
## 10. Spawns and rooms

### XG-SPN-1 Buffer through the respawn freeze (Celeste/Smash "buffer out of a freeze") [XG owns]
- EGG: room-transition respawn: opponent frozen 30 ticks (0x0D), invulnerable 15 more; input stage still runs; buffers are not decayed
  while frozen (FLOW §2, §5).
- Hyp: the respawned player can press attack/jump during the freeze; it fires on the first live tick with 15 invulnerable ticks left,
  making a stab at a leader who passes close safe.
- Lab: P0 leader crosses the room edge; P1 presses attack at freeze tick 1..30; P0 runs past at several distances; record P1's attack
  start tick, outcome.
- Prio: H (spawns / iframes).

### XG-SPN-2 Respawn RNG manipulation (speedrun RNG manipulation; Nidhogg respawn interception)
- EGG: respawn distance 16*frnd(4,6) = 64..96 px; the RNG advances 2 draws per tick plus particles (FLOW §3, §6).
- Hyp: the respawn offset is a fixed function of the tick of respawn for a given seed; a leader can choose (by delaying the kill) to make
  the opponent appear far or near; near the room exit it flips to 32-48 behind.
- Lab: with the pinned seed, kill P1 at tick k = 0..120; record respawn x - leader x. Also 200 seeds for the distribution.
- Prio: M (spawns).

### XG-SPN-3 Squash an invulnerable or frozen spawn (TowerFall stomp on spawn; Smash "spawn trap") [XG owns]
- EGG: head bump does not obviously check 0x7c (MOV §3.8); a frozen body still collides (FLOW §2: push loop ignores 0x0D).
- Hyp: jumping onto a frozen/invulnerable spawn squashes it (15 more ticks of no input after the freeze, in duck state = cannot block);
  pending event 0x80 may wait until the freeze ends.
- Lab: P0 leader crosses, jumps onto P1 during freeze ticks 1..30 and during invulnerability; record P1 state after the freeze.
- Prio: H (spawns / unarmed).

### XG-SPN-4 Loser warp depends on window size (resolution-dependent mechanics, e.g. FPS-dependent physics)
- EGG: warp threshold game_w/2 + 16 with game_w from the window (FLOW §3, §4).
- Hyp: a larger window changes when the loser warps; in a tournament both players' rule changes with F1.
- Lab: poke game_w (0x55A394) to 240 / 274 / 320; loser runs back; record warp tick.
- Prio: M (spawns / glitches).

### XG-SPN-5 Spawn camping / edge-hog the spawn spot (Nidhogg spawn camping; Smash edge hog)
- EGG: find_good_spot picks a floor near the target (FLOW §3); the respawned player faces the leader.
- Hyp: the leader standing exactly on the predicted spawn spot moves the spawn (body overlap) or makes it spawn on top (head bump?).
- Lab: leader stands at leader.x + 64..96 offsets; trigger respawn; record spawn x, any overlap push.
- Prio: L (spawns).

---------------------------------------------------------------------------------------------------
## 11. Glitches

### XG-GLI-1 Push clip into walls (zips and clips; Smash "pushed into the wall") [XG owns]
- EGG: player-player push moves x without map collision (only clamped to the room, MOV §7); a feet point inside a solid tile triggers
  resolve_pos_dir, which spirals up to 4 tiles to the nearest free tile and moves half the distance per tick (MOV §6).
- Hyp: pressing the opponent against a wall pushes its feet into the tile; the ejection can send it through the wall or up onto it (zip).
- Lab: own map with walls 1, 2, 3 tiles thick and a 1-tile step; P1 against the wall, P0 runs/slides into P1 at full speed, P0 also
  slides out (slider has no collision); record P1 x/y each tick, whether its feet entered the tile, where it ended.
- Prio: H (glitches).

### XG-GLI-2 Feet-only collision clips (head through ceilings) (Mario "ceiling clip")
- EGG: only the feet point collides (MOV §6, T23).
- Hyp: walk under 1-tile gaps standing; jump up next to an overhang and land on top of a 1-tile-thick platform from the side when the
  feet clear its top; stand inside a wall with only the body.
- Lab: glitches agent likely; XG adds the corner case: horizontal step resolved before vertical -> diagonal corner entry (x free, y into
  a ceiling corner) -> ceiling bonk while visually beside the tile.
- Prio: M (glitches).

### XG-GLI-3 Top-of-map out of bounds (out-of-bounds family)
- EGG: map 12 tiles tall; outside the map map_coord_tile returns 0 (not solid) (FLOW §3 airborne-corpse note); falling below the map kills,
  nothing checks the top.
- Hyp: reaching y < 0 (stacking, wall jumps in a shaft open at the top, mine launch up) lets a player walk over walls above the map;
  room clamp still applies.
- Lab: own map with a shaft open at the top; climb by wall jumps / stacking / invulnerable mine launch; record y min, behaviour above.
- Prio: M (glitches).

### XG-GLI-4 Entity slot overflow (speedrun "entity limit" glitches)
- EGG: 16-slot pool, slot 0 unused; sword_new recycles the next sword when full (THG §1); mine fuses are things (type 4).
- Hyp: with the pool full of swords/corpses, a mine trigger cannot allocate its fuse thing -> the mine never explodes (or a sword vanishes);
  spike balls likewise.
- Lab: spawn 13 swords with lab.spawn_sword, then trigger a mine; record fuse and explosion; also check which sword is recycled.
- Prio: M (glitches / hazards).

### XG-GLI-5 Double-input bits (Up+Down, Left+Right) (SM64 "opposite directions" glitches)
- EGG: axis resolves right/down wins, raw bits keep both (MOV §5, FLOW §5).
- Hyp: up+down held: y axis down but bit 0x20 also set; does guard read the bit (aim up) while try_jump sees down (refuses jumps)?
  L+R: see XG-MOV-3.
- Lab: hold U+D in stance, run, jump; press jump/attack; record guard height (0x58), states.
- Prio: M (glitches).

### XG-GLI-6 Duplicate starting sword (WEB §3; item duplication)
- Hyp: in vanilla the first room can reset twice and spawn an extra sword. In the Yule lab this is fixed -> note only.
- Prio: L.

### XG-GLI-7 Ending/countdown skips (speedrun countdown skips)
- EGG: hold-through countdown gives a frame-1 action (FLOW §8.1); attack after 180 ticks of the ending returns to the menu (FLOW §8.10).
- Hyp: known; spawns/speedrun agents.
- Prio: L.

### XG-GLI-8 Pause buffer eat (Smash pause buffering)
- EGG: on the unpause tick a buffer equal to exactly 10 is cancelled (FLOW §5).
- Hyp: a press on the exact unpause tick is lost; a press held through pause is not seen as a press. Training-mod relevant (pause menus).
- Lab: lab may not be able to pause; note.
- Prio: L.

---------------------------------------------------------------------------------------------------
## 12. Phase 2 additions (web research, brief)

Network note: WebSearch works, WebFetch is blocked for most game wikis (as web_tech.md found). Nidhogg guides are already
summarised in `web_tech.md` §5 (divekick, roll, low blade vs roll, parry disarm, throw blocked by high/mid, overhead throw,
respawn interception, small hop); those ideas are folded into XG-SWD-1/2, XG-UNA-4, XG-MOV-1, XG-SPN-2 above.

### XG-INV-6 Carry invulnerability into an action (Melee "GALINT": ledgedash keeps the remaining ledge intangibility)
- Source: https://www.ssbwiki.com/Ledgedash , https://www.ssbwiki.com/Waveland
- EGG: 0x7C counts down only in player_update_logic, so it is NOT counted down while frozen (0x0D) (FLOW §2: 30 frozen + 15).
- Hyp: every respawn-invulnerable tick can be spent attacking; the fastest attack out of a respawn (buffered during the freeze, XG-SPN-1)
  is active while still invulnerable. Measure "invulnerable active ticks" for stab, fleche, throw, kick.
- Prio: H (folded into XG-SPN-1 / XG-INV-3 tests).

### XG-MOM-7 Dash cancel / hyper (TowerFall hyper dash; Celeste hyper/wavedash)
- Source: TowerFall Quest guide https://loup-vaillant.fr/tf/TF-quest-8-stages-guide-A4.pdf ; https://celestegame.fandom.com/wiki/File:Wave_hyper.gif
- Pattern: a ground dash cancelled by a jump keeps the dash speed in the air.
- EGG: the only ground "dashes" are the slide (no jump out: jump -> duck, MOV §3.6), the punch lunge (+2 after the cap) and the stab
  lunge (+3 after the cap). None can be jump-cancelled on the ground, but leaving a ledge during them goes to jump(1000) with the
  speed kept (stance/duck/run all do; stab/punch?).
- Hyp: **lunge off a ledge**: a stab or punch lunge started at a ledge edge carries > 3 px/tick into the air; a slide off a ledge keeps
  slide speed (x0.975 only while in duck; jump state then caps at 3). Test which attack states go airborne (do they keep the attack?).
- Lab: ENV=ledges, run to the pit edge, stab/punch/slide at distances 0..20 px from the edge; record vx in air, distance cleared.
- Prio: M (momentum).

### XG-THR-6 Two-shot vs a catcher (TowerFall: fire two arrows to beat a dash catch)
- Source: same TowerFall guide.
- EGG: one sword per player, but a throw followed by an unarmed kick covers the catch: a catcher who catches is airborne and
  unarmed-to-armed on that tick. Low priority; mainly a design note for challenges.
- Prio: L.
