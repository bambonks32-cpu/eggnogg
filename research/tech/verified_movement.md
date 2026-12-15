# EGGNOGG+ movement: verified in the game (instance 3)

Status: PARTIAL (session stopped). Everything below marked "measured" was run in the real game; anything
else is marked "not tested yet". Scripts: `<scratch>/lab/movement/v2/` (m01..m05, common.lua).
Outputs: `/home/user/eggnogg/.game/inst/3/out/<script>@flat.txt`. All runs on ENV=flat (geometry built by
tile edits: `set_tile` at 0x434B00, solid id 1, empty id 20). Player 0 performs unless stated.

Lab note: `lab.place(1, {x=60})` does not park the opponent: it ends at x~532 in the centre room and causes
fencing-mode walking near the left edge (the predecessor's e01..e07 results near x<570 and its shaft results,
which include an unexplained death of the test player, are unreliable). Working parking: opponent placed inside
the solid ceiling (y=12) and frozen with 0x0D=120 every tick (common.lua `setup`).

## 1. Summary table

| technique | effect | input | window | diff | use (fight/speed) | status |
|---|---|---|---|---|---|---|
| Run | 2.519 px/t unarmed, 2.100 armed | hold dir | - | 1 | 5/5 | confirmed |
| Coyote jump | jump after leaving a ledge | jump | leave tick + 5 (6 ticks) | 2 | 2/3 | confirmed |
| Landing buffer | jump fires on landing tick | jump 0..9 ticks before landing | 10 ticks | 1 | 3/3 | confirmed |
| No jump cut | apex always 23.85 | - | - | - | - | confirmed (negative) |
| Neutral-tick turnaround | release dir 1 tick, then opposite: back at start 2 ticks sooner (t15 vs t17) | dir, 1 neutral tick, opposite | exactly 1 tick (2 = t16, 3 = t18) | 3 | 3/2 | confirmed |
| Slide | low slide, x0.975/tick, passes... (pass-through not tested yet) | run >=5 ticks, hold down, press jump | earliest run tick 6; needs |vx|>1 | 2 | 3/2 | confirmed (movement part) |
| Slide cancel | release down + press jump at slide tick >=15: stance next tick, keeps 1.67 and runs; plain release loses 3 duck ticks | release down + jump | slide tick >= 15 (input lock) | 2 | 2/2 | confirmed |
| Prone crawl / duck-walk | 0.244 / 0.250 px/t | hold down + dir | crawl starts ~30 ticks after the slide stops | 1 | 1/1 | confirmed |
| Forced run (manual) | down+dir+jump from fencing stance runs instead of 1.4 walk: contact at t25 vs t34 from 50 px | down+dir+jump | jump at any tick | 2 | 4/1 | confirmed |
| Stab lunge over cap | armed stab from stance after a run: one step of 4.62 px | release dir + attack | - | 2 | 3/1 | confirmed |
| Fleche (run + tap attack, armed) | +8.8 px over 20 ticks vs running, then slower | tap attack <=6 ticks while running | hold 8..14 = weaker, >=16 = throws the sword | 2 | 4/1 | confirmed (movement) |
| Wall jump | vx 2.00 away, vy -2.60/-2.05/-1.68, 3 per air time | jump near wall | feet < 6.0 px from face; vy >= -2.06 | 2 | 3/5 | confirmed |
| Down wall kick | flat dash vx 2.00, vy 0 | down + jump near wall | as wall jump | 2 | 2/2 | confirmed |
| Wall cling | hang at vy 0 forever; away/up ignored; down slides | hold toward while falling at wall | - | 1 | 3/3 | confirmed |
| Cling attack launch | unarmed kick vx 2.25 vy 0; armed throw vx 3.0 (tap = feint into stab at t7, hold = throws sword) | attack while clinging | - | 2 | 3/2 | confirmed |
| Single-wall climb | mount 3 tiles in 41 ticks, 4 tiles in 64 ticks; 5 impossible | see recipes | see 3.4 | 4 | 2/4 | confirmed |
| Air kick carry (T10) | SHORTER than a plain running jump (33.6 px vs 60.1 when kicked at air tick 1) | - | - | - | - | refuted |
| Kick-hop (T11) | attack at air tick >=32 of a running jump: hop on landing, +27 px | attack 4 ticks before landing | air ticks 32..36 | 3 | 2/1 | confirmed, slower than running |
| T20 attack resets wall-jump count | count resets but the attack's fall loses more height than gained | - | - | - | - | confirmed but useless for climbing |

## 2. Technique sections (measured facts)

### 2.1 Running (m01 A, m02 A)
First tick +0.252 (unarmed) / +0.21 (armed), then v = 0.9v + a. Top 2.519 / 2.100. Ticks to 16/32/48/64/100/128/160/200/300/400/500 px from
standstill, unarmed: 15/22/29/36/50/61/74/90/130/169/209; armed: 16/25/33/41/58/71/87/106/153/201/247. Identical for player 0 and player 1, both
directions. Running from standstill starts on tick 1 (it does not when an opponent is in fencing range: then 1.4 px/t walk).
Left+right held: right wins (runs right, faces right); up+down: down wins; up alone: no movement effect.
Turnaround from a full run: hold opposite = facing flips t7, back at start x t17, overshoot 8.65 px (unarmed). Release 1 tick first: flip t6, back
t15, overshoot 7.24. Dash dancing (alternating every 1..8 ticks) stays in run, oscillates within ~25 px.
Glide after release (stance x0.85): 15.37 px unarmed, 12.81 armed.

### 2.2 Jumping (m01 B, B2, C, C2; m04 A2)
Standing: vy -2.60 at first move, apex 23.85 px at tick 19, lands tick 37 (36 air ticks); holding a direction 47.64 px long.
Running unarmed: takeoff vx 2.519 -> 1.299 (halved), vy -2.55 (|v|<=3 cap trims it), apex 22.95, length 60.06. Armed run: vy -2.60, apex 23.85, 58.19.
Releasing the direction at takeoff: 13.5 px; reversing: -31.6 px. Hold length of jump irrelevant (1..40 ticks same apex).
Landing buffer: press 0..9 ticks before the landing tick -> new jump on the landing tick; 10+ -> nothing.
Bunny hop chain: 1.507 px/t average, 500 px in 336 ticks vs 209 running (127 ticks slower).
Coyote: jump works on the leave tick and 5 more; placed in mid-air the same (k1..k5). A coyote jump halves vx.

### 2.3 Slide, duck, crawl (m01 D-D4, m02 B)
Down alone never ducks. Down+dir from stance = run. Slide = in run, down held + jump press, earliest on run tick 6 (press may be buffered from run
tick 2); needs |vx| > 1: unarmed 5 run ticks are enough (1.01), armed needs 7 (1.07), else a braking duck. Slide decays x0.975/tick:
61.3 px until |vx| <= 1 (t37), stops at 68.6 px (t55) unarmed; armed 44.7 / 51.9. Crawl afterwards 0.244 px/t (forward or back), duck-walk 0.250.
Releasing down during the first 14 slide ticks has no effect until tick 15; then 3 duck ticks, stance, run. Release + jump at slide tick >= 15: stance
the next tick at 1.67 px/t then run (slide cancel). Jump with down still held after tick 15: slide becomes a braking duck. No jump out of a slide.

### 2.4 Attacks as movement (m02 C, C2, D)
Unarmed standing attack with no opponent near = kick (22 ticks), 7.1 px in 20 ticks. Running kick loses ~15 px over 20 ticks vs running.
Armed standing stab: 23 ticks, 11.9 px, max step 3.0. Stab from stance right after a full run (release dir + attack): step 4.62 px (above the 3.0 cap).
Armed running tap attack = throw wind-up -> stab at t7 (fleche): 50.8 px in 20 ticks vs 42 running; holding attack 8/10/14 ticks delays the stab
(45.8/40.3/30.0 px); 16+ ticks throws the sword. Air attacks in a running jump do not extend the jump (kick decays x0.975 from the halved 1.3).
No attack chain beats running over 500 px (best alternatives 282..365 ticks unarmed, 290..311 armed). Not tested yet: a single lunge at the very
end of a 500 px run (could shave a few ticks).

### 2.5 Walls (m03, m04, m05)
Wall-jump range: feet x within < 6.0 px of the face, either side, no contact needed. Fires on press or from the 10-tick buffer.
Speeds: vx exactly 2.00 away; vy -2.60, -2.05, -1.68 for the 1st/2nd/3rd; 4th press nothing. With no direction vx decays toward 0;
holding away keeps ~1.70. Down + jump near a wall: vy 0.15 (flat), vx 2.00, lands 16 px out (36 px holding away).
Cling: starts when falling against the wall holding toward; hangs at vy 0.000 for 120+ ticks; releasing, away, up do nothing; down slides
(0.70 at 10 ticks, 1.22 at 20 ticks, toward 1.5). Cling attack: unarmed kick vx -2.25 vy 0.15 then x0.975 (lands 32.9 px out); armed throw
vx -3.0 then x0.89, tap -> stab at t7 (30.8 px out), held -> sword thrown.
Plain jump onto walls: 1 tile from standstill at gap 0..36 px, from a run when jumping 3..48 px before the face; 2 tiles never.
Single wall, start touching, hold toward, press jump when vy >= threshold:
- 3 tiles: 41 ticks: jump t1, wall jumps at t6 and t22, mount t41 (719 of 1024 timing combos work).
- 4 tiles: 64 ticks: wall jumps at t12, t28, t44 (each when vy >= -1.3/-0.5/-0.1), mount t64 (95/1024 combos work, so tight). Run-in does not help (64-68).
- 5 tiles: impossible. Max feet height on a single wall 72.18 px.
Shafts (two facing walls, policy "steer with motion", start mid-shaft): exit 3-tile walls: w1 40 ticks, w2 56; exit 4-tile walls: w1 55, w2 64;
5-tile walls never; max height ~69-72 px. For w3/w4 use the single-wall method (64 ticks for 4 tiles). The count of 3 resets only on a state
change (landing, an attack); a T20 attack reset gives 2 px more at best because the attack state falls.

## 3. Constants table (measured)
gravity 0.15/tick; jump vy -2.75 set, -2.60 first move; air terminal vx ~1.70; run 2.519/2.100; stance drag x0.85; slide x0.975; duck-walk 0.25;
crawl 0.244; wall jump vx 2.00, vy -2.60/-2.05/-1.68; cling kick 2.25 / throw 3.0; coyote 6 ticks; buffers 10 ticks; slide input lock 15 ticks;
fencing walk 1.35-1.4 px/t.

## 4. Myths / negative results
No jump cut. No jump out of a slide/duck. Air kick does not carry farther than a jump. Bunny hopping is slower than running.
Pressing away does not release a cling. 5-tile walls cannot be climbed. Armed and unarmed air physics are identical.

## 5. Challenge ideas
Wall climb 4 tiles in under 70 ticks; "slide cancel" race; coyote gap; cling-hang survival; down-wall-kick dash through a slot;
forced-run approach vs walk; 500 px sprint (209 ticks unarmed).

## 6. Not tested yet / open
- Ceilings (lowest ceiling for run/slide/crawl, bonk vx halving, feet-only collision T23).
- Pits: widest pit crossable (3,4,5,6 tiles), pit recovery by wall jump, coyote crossing.
- Falling/terminal velocity and fastest 6-tile descent (air attack beyond the 3.0 cap?).
- Waveland (landing straight into a slide), slide off a ledge, wall-kick into slide, ledge kick (T6) on a real ledge.
- Opponent interactions: head bounce (T13), slide through (T14), body push, room border clamp as leader/non-leader (T21), respawn invulnerability.
- Player 1 runs for everything but running; ENV=walls/shafts/ceilings/ledges/pits confirmation runs; input-leniency tables (D) beyond those above.
- Coverage: everything above is flat ground or tile-edited walls/shafts on ENV=flat, opponent parked (absent) except section H of m01.
