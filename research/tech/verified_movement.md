# EGGNOGG+ movement: verified in the game (instance 3)

Status: **session 2 complete** (open-list items A-I measured, 9 room designs measured, 16 demos all WORKS). Everything marked
"measured" was run in the real game; anything else is marked "not tested". "s2" marks what session 2 added; unmarked facts are
session 1.

Scripts: `<scratch>/lab/movement/v2/` (session 1: m01..m05; session 2: s2_a_ceil, s2_b_fall, s2_c_edge, s2_d_pit, s2_d2,
s2_e_steps, s2_f_body, s2_g_h, s2_g_h2, s2_i_inv, s2_p1, s2_rooms, s2_rooms2, s2_dbg; helpers in `common.lua`). Outputs:
`/home/user/eggnogg/.game/inst/3/out/<script>@flat.txt`. Demos: `<scratch>/lab/movement/tech/*.lua` + `tech/run_all.sh`.
All runs on ENV=flat with the geometry built per trial by tile edits (`set_tile` at 0x434B00, id 1 solid, id 20 empty).
Player 0 performs unless stated; the opponent is parked inside the solid ceiling and frozen (0x0D = 120 every tick) unless the
section uses him. `<scratch>` = `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad`.

**Units and labels.** 1 tile = 16 px, tick = 1/60 s, speeds px/tick, y grows downward. Floor top y = 144 means standing feet
y = 143.85. **Leave tick** = the first tick whose row has no ground contact flag; "leave+k" counts from it (leave+0 = that tick).
**L** = landing tick (first grounded tick). Centre room x 528..1056, columns 0..32 (column c starts at x 528+16c), rows 0..11
(row r spans y 16r..16r+16). "Full run" = at 2.52 (unarmed) / 2.10 (armed).

Facts measured by the main session today (used as a base, not re-measured): running jump with the direction held 57.4 px from the
last ground position to the landing after a full run (35 air ticks); 56.3 after 20 run ticks, 53.4 after 10, 51.2 after 6; standing
jump holding the direction 44.3. A jump pressed 0-9 ticks before landing comes out on the landing tick and is always 54.4 px / 36
ticks. Full-run air control: let go after k air ticks lands 12.5 (k0) .. 56.9 (k32) px out; neutral then held 47.6 (k4) .. 16.8
(k24); reversed -31 (k0) .. +42.5 (k24). A jump may start on floor spikes; the side of a spike tile is an ordinary wall.

## 1. Summary table

| technique | effect | input | window | diff | use (fight/speed) | status |
|---|---|---|---|---|---|---|
| Run | 2.519 px/t unarmed, 2.100 armed | hold dir | - | 1 | 5/5 | confirmed |
| Coyote jump | jump after leaving a ledge | jump | leave+0..+5 after a run, walk, glide or fencing back-walk (6 t); slide-off leave+1..+5; running kick leave+0..+1; **none** off a stab lunge or fleche (s2) | 2 | 2/3 | confirmed |
| Landing buffer | jump fires on the landing tick | jump L-9..L | 10 ticks | 1 | 3/3 | confirmed |
| s2 Landing duck/slide buffer | down+jump in the air: duck (no dir) or slide (dir) on landing | down+jump L-4..L-1 or later | 4 t before; **L-5..L-12 gives nothing at all** | 2 | 2/2 | confirmed |
| s2 Slide input order | slide only if down is held on the jump tick | down then jump (any gap 0-10 t, down still held) | jump first = jump | 1 | 2/2 | confirmed |
| No jump cut | apex always 23.85 | - | - | - | - | confirmed (negative) |
| Neutral-tick turnaround | back at the start 2 ticks sooner | dir, 1 neutral tick, opposite | exactly 1 tick | 3 | 3/2 | confirmed |
| s2 Reverse tap beats neutral tap | a 1-tick reverse costs less ground than a 1-tick release (210 vs 186 px in 120 t, every 8 t) | - | - | - | 1/1 | confirmed |
| Slide | x0.975/tick, 61-68 px unarmed | run >= 5 t, down + jump | run tick 6+ | 2 | 3/2 | confirmed |
| Slide cancel | stance at 1.67 and run | release down + jump at slide tick >= 15 | - | 2 | 2/2 | confirmed |
| s2 Slide-off lock cancel | sliding off a drop ends the slide lock: run on landing | slide over an edge | - | 1 | 1/2 | confirmed |
| Prone crawl / duck-walk | 0.244 / 0.250 px/t | down + dir | - | 1 | 1/1 | confirmed |
| Forced run | down+dir+jump from fencing stance runs | down+dir+jump | any tick | 2 | 4/1 | confirmed |
| Stab lunge over cap | 4.62 px in one tick | release dir + attack from a run | same tick | 2 | 3/1 | confirmed |
| Fleche | +8.8 px over 20 ticks vs running | tap attack <= 6 t while running | - | 2 | 4/1 | confirmed |
| s2 **Fleche leap** | a fleche started just before a drop carries 3.2 px/t through the air: 62 px out from a 1-tile drop (run-off 29), 107 px from 8 tiles (run-off 80) | armed, run, tap attack ~12 px before the edge | see 2.13 | 2 | 2/3 | **confirmed (new)** |
| s2 **Kick edge cancel** | a running kick that goes off a drop ends on landing: next jump at +14 instead of +21 (1-tile drop) | unarmed, attack ~6 px before the edge | - | 2 | 2/2 | **confirmed (new)** |
| Wall jump | vx 2.00 away, vy -2.60/-2.05/-1.68 | jump within 6 px of a face | 3 per air time | 2 | 3/5 | confirmed |
| Down wall kick | vx 2.00, vy 0.15 | down + jump near a wall | press tick | 2 | 2/2 | confirmed |
| Wall cling | hang at vy 0 | hold toward while falling at a wall | - | 1 | 3/3 | confirmed |
| s2 Cling re-grab | after sliding down (down held n t) releasing down hangs again 3-7 t later, count unchanged | down n t, release | any n | 1 | 2/2 | confirmed |
| Single-wall climb | 3 tiles 41 t, 4 tiles 64 t, 5 impossible | see 2.5 | 719 / 95 of 1024 combos | 4 | 2/4 | confirmed |
| s2 Ceiling bonk | vy -> 0, y = underside + 0.15, **vx halved** | feet reach a ceiling | - | 1 | 1/2 | confirmed |
| s2 Ceiling hop | under a 1-tile clearance: rise 15.70, 23 air ticks; slower than open hops | jump | - | 1 | 0/0 | confirmed (negative for speed) |
| s2 Tunnel-mouth cling | full-run jump 16-40 px before a 1-tile tunnel mouth hangs you on the roof face | - | 7 positions | 1 | 0/0 | confirmed (trap) |
| s2 Kick dive (fast fall) | unarmed air kick lifts the 3.15 fall cap: 6 tiles 46 t instead of 51, 10 tiles 47 t instead of 62 | attack in a fall | fall tick 0-20 (of a 6-tile fall) | 1 | 2/3 | confirmed |
| s2 No landing lag | any fall height: run on the landing tick, jump from it | - | - | - | - | confirmed |
| s2 Run off to go down | the fastest way down any drop or stairs; a jump costs ~14 t | hold dir | - | 1 | 1/4 | confirmed |
| s2 Coyote turn-back | run off, reverse-jump in coyote time, back on the ledge (37-40 t after leaving) | back+jump at leave+1..+5, hold back >= 16 t | 5 ticks | 2 | 2/3 | confirmed |
| s2 Platform save | walk off a 1-tile platform, coyote jump back | back+jump at leave+1..+5, hold back 4-12 t, then let go | 5 ticks x 5 hold lengths | 3 | 2/2 | confirmed |
| s2 **Far-wall pit crossing** | a 5-tile (80 px) pit is crossable: jump, one wall jump off the far wall ~19 px below its lip | run, coyote jump leave+1..+5 or ground jump 0-4 px before the lip, hold toward, mash jump | 6 take-offs; mash timing free | 2 | 2/4 | **confirmed (new; earlier reports: 4 max)** |
| s2 Pit escape depth | deepest falling start that still climbs out: 1-2 wide 56 px, 3-4 wide 32 px; 1 wide armed: unlimited (chimney) | toward + timed wall jumps | see 2.9 | 4 | 2/3 | confirmed |
| s2 1-tile step hop | full run, jump 16-48 px before the face: +14 t vs flat, face never touched | jump | 33 px band unarmed (29 armed) | 1 | 1/4 | confirmed |
| s2 Body push | walking into a standing body pushes both at 0.70 px/t (ducking body 0.77) | hold toward | - | 1 | 3/1 | confirmed |
| s2 Shove off a ledge | push an idle body off a ledge and stay on top | let go 3-16 t after contact | 14 ticks | 2 | 4/0 | confirmed |
| s2 Head-bounce double jump | running jump onto a standing head: lands 90-105 px out in 62 t (plain 58 px / 36 t) | jump 48-60 px before the body | 4 positions (13 px) | 2 | 3/3 | confirmed |
| s2 Pivots | none exist: a reverse+action tick still acts in the old facing | - | - | - | - | confirmed (negative) |
| s2 Air facing | facing follows the sign of vx in the air (flips when air control reverses vx) | hold the other dir | - | 1 | 2/0 | confirmed |
| Air kick carry | shorter than a plain jump | - | - | - | - | refuted |
| Kick-hop | +27 px hop on landing | attack at air tick >= 32 | 5 ticks | 3 | 2/1 | confirmed, slower than running |

Difficulty 1-5, usefulness 0-5 (fight / speedrun).

## 2. Technique sections

### 2.1 Running (m01 A, m02 A; s2_g_h H5)
First tick +0.252 (unarmed) / +0.21 (armed), then v = 0.9v + a. Top 2.519 / 2.100. Ticks to 16/32/48/64/100/128/160/200/300/400/500 px
from standstill, unarmed: 15/22/29/36/50/61/74/90/130/169/209; armed: 16/25/33/41/58/71/87/106/153/201/247. Identical for player 0 and
player 1, both directions. Fencing walk 1.4 px/t when an opponent is in fencing range. Left+right: right wins; up+down: down wins; up
alone, or up held with the direction: no effect. Turnaround from a full run: hold opposite = facing flips t7, back at the start x t17,
overshoot 8.65 px (unarmed); release 1 tick first: flip t6, back t15. Dash dancing stays in run within ~25 px. Glide after release
(stance x0.85): 15.37 px unarmed, 12.81 armed.
- **s2 stutter steps (H5):** holding right with one interrupted tick every n ticks, distance in 120 ticks from standstill (hold
  throughout 277.2 px): a neutral, down or up tick every 4/8/16/32 ticks gives 128/186/226/253 px; a 1-tick **reverse** every
  4/8/16/32 gives 141/210/245/263 px. Every interruption costs; a 1-tick reverse costs less than a 1-tick release (the release enters
  stance, the reverse stays in run). Holding up with the direction costs nothing.
- s2: no technique keeps more than 2.52 on the ground for more than a few ticks (session 1 + verified_momentum 2.8: fleche 3.20 for
  ~10 ticks, stab lunge one tick of 4.62, mine push up to 2.45). Landing speed carries into the run (2.7, B5).

### 2.2 Jumping (m01 B, B2, C, C2; m04 A2; s2_g_h H1, H2, H6)
Standing: vy -2.60 at first move, apex 23.85 at tick 19, lands tick 37 (36 air ticks; the main session counts 35 between the last
ground position and the landing). Running unarmed: vx 2.519 -> 1.299 on takeoff (halved), vy -2.55, apex 22.95. Armed: apex 23.85.
Releasing the direction at takeoff 13.5 px; reversing -31.6 px. Hold length irrelevant (no jump cut). Bunny hop chain 1.507 px/t
(500 px in 336 t vs 209 running). A coyote jump halves vx like a ground jump. The jump has no squat: it rises on the tick after the
press, also on the landing tick after any fall (B3).
- **s2 pivot jump (H1):** from a full run right, left+jump on the same tick: the jump keeps facing right with vx 0.93 (unarmed; 0.74
  armed), then air control turns it (facing flips on air tick ~6); holding left it lands 34.7 px BEHIND the take-off (armed 37.4);
  letting go after the press it lands 10.1 px ahead. Compare the plain reversed jump (jump, then reverse) -31.6 px: the pivot jump is
  3 px longer backward. No other pivot exists (2.4).
- **s2 facing in the air (H2):** a jumping player holding the opposite direction turns when his vx changes sign (standing jump held
  right then left from air tick 1/5/10/20: facing flips on tick 4/10/17/28). Armed and unarmed the same.
- **s2 air attacks never shorten a jump (H6):** standing jump + attack at air tick 0..30, armed or unarmed: always 36 air ticks.
  Only falls longer than ~2 tiles get faster with a kick (2.7).

### 2.3 Slide, duck, crawl (m01 D-D4, m02 B; s2_g_h G1, H3; s2_a_ceil A4)
Down alone never ducks. Slide = in run, down held + jump press, earliest run tick 6; needs |vx| > 1 (unarmed 5 run ticks, armed 7).
x0.975/tick: 61.3 px until |vx| <= 1 (t37), stops at 68.6 px (t55) unarmed; armed 44.7 / 51.9. Crawl 0.244 px/t, duck-walk 0.250.
Releasing down in slide ticks 1-14: no effect until tick 15. Release + jump at slide tick >= 15: stance next tick at 1.67 then run
(slide cancel). No jump out of a slide.
- **s2 input order (G1, full run, both armed and unarmed):** with down pressed on tick D and held, a jump on tick J >= D (same tick or
  any delay 1-10 tested) slides; a jump 1-6 ticks BEFORE the down press jumps. A short down tap slides only if down is still held on
  the jump tick (down 1 tick + jump same tick: slide; jump 1 tick later: jump; down 2 t: jump +0..+1 slide; 3 t: +0..+2; 4 t: +0..+3).
- **s2 slide off a drop (H3):** a slide that goes over a 1-tile drop flies (the slide speed carries, verified_momentum 2.5), lands in
  run (t32 after the slide press when it started 40 px before the edge) and a jump works on its first air tick (coyote). The 15-tick
  slide lock does not apply after leaving the ground.
- s2: a 1-tile tunnel changes nothing for the slide (66.1 px from x 800, both with and without the tunnel), crawl (29 px in 120 t) or
  duck (A4).

### 2.4 Attacks as movement (m02 C, C2, D; s2_g_h H1, H3; s2_i_inv I1)
Unarmed standing kick 22 ticks, 7.1 px. Running kick loses ~15 px over 20 ticks vs running. Armed standing stab 23 ticks, 11.9 px.
Stab right after a full run (release dir + attack): step 4.62 px (unarmed kick: 3.00). Fleche: 50.8 px in 20 ticks vs 42 running;
holding attack 8/10/14 ticks: 45.8/40.3/30.0 px; 16+ throws. No attack chain beats running over 500 px.
- **s2 no pivot attacks (H1):** from a full run right, left+attack on one tick: unarmed = a running kick facing right (vx 1.71); armed =
  the fleche wind-up facing right, stab at t7 forward (vx 3.00). left+down+jump = an ordinary slide to the RIGHT (2.42 px/t; armed
  2.02). Holding left afterwards changes nothing. A player must wait for the turn (facing flips on tick 6-7 of a turnaround) before
  acting the other way. (L+R raw-bit attacks: verified_crossgame 2.11.)
- **s2 edge cancels (H3, 1-tile drop):** a running KICK pressed ~6 px before the edge leaves the ground on its tick 1 and ends on
  landing (tick 15, stance) instead of tick 22; the first jump that works comes at +14 instead of +21 (7 ticks saved). A STAB and a
  FLECHE that go off the edge keep their full length (stab 23 ticks, fleche stance at 29 either way). A slide: see 2.3.
- **s2 attacks off ledges (I1; landing distance from the edge / air ticks, full run in):**

| drop | run-off unarmed | run-off armed | kick at the edge | kick 8 px before | fleche at the edge | **fleche 12 px before** | fleche 20 px before | stab at the edge |
|---|---|---|---|---|---|---|---|---|
| 1 tile | 29.4 / 14 | 27.1 / 14 | 28.9 / 14 | 37.9 / 26 | 22.1 / 14 | **61.8 / 20** | 55.5 / 20 | 15.9 / 14 |
| 2 | 39.6 / 20 | 37.0 / 20 | 38.3 / 20 | 44.0 / 32 | 27.0 / 20 | **69.3 / 26** | 63.0 / 26 | 18.9 / 20 |
| 3 | 48.0 / 26 | 45.3 / 26 | 43.9 / 24 | 47.6 / 36 | 29.9 / 24 | **75.3 / 31** | 69.0 / 31 | 20.6 / 24 |
| 5 | 61.4 / 37 | 58.6 / 37 | 53.4 / 32 | 56.2 / 46 | 34.2 / 33 | **88.0 / 42** | 81.7 / 42 | 23.2 / 33 |
| 8 | 79.8 / 53 | 77.0 / 53 | 61.2 / 40 | 73.6 / 62 | 45.4 / 49 | **107.4 / 59** | 101.1 / 59 | 23.3 / 48 |

  The kick at the edge falls fastest (8 tiles in 40 ticks instead of 53) but lands shorter. The fleche started 12 px before the edge
  (its 6-tick wind-up ends at the edge, the stab's 3.2 px/t carries through the air) is the longest horizontal reach of any ground
  action onto lower ground. It never rises, so it does not cross a pit whose far side is level (I2: 3-, 4- and 5-tile bottomless pits,
  fleche and kick at any distance: 0 crossings; running jump: 3 tiles from 8 px past to 16 px before the lip, 4 tiles only 8 px past).

### 2.5 Walls (m03, m04, m05; s2_g_h H4)
Wall-jump range: feet within < 6.0 px of the face, either side. vx exactly 2.00 away; vy -2.60, -2.05, -1.68; 4th press nothing.
Down + jump near a wall: flat kick vy 0.15, vx 2.00. Cling: hangs at vy 0.000 for 120+ ticks; release/away/up do nothing; down slides.
Cling attack: unarmed kick vx 2.25 (lands 32.9 px out); armed throw vx 3.0, tap -> stab (30.8 px out), held -> sword thrown. Plain jump
onto walls: 1 tile from standstill 0..36 px, from a run when jumping 3..48 px before the face; 2 tiles never. Single wall, start
touching: 3 tiles 41 ticks (719/1024 combos), 4 tiles 64 ticks (95/1024), 5 impossible; max feet height 72.18. Shafts: exit 3-tile walls
w1 40 ticks, w2 56; 4-tile w1 55, w2 64.
- **s2 cling re-grab (H4; hang on a 6-tile wall, hold down n ticks while still holding toward, release down):** the player hangs
  again 3-7 ticks after the release: slid 0.3 / 1.2 / 3.4 / 7.2 / 19.4 / 33.5 px for n = 1 / 3 / 6 / 10 / 20 / 30. The wall-jump count
  stays 0 (the next presses give -2.60 then -2.05). So a hang can be lowered in steps for free, as far as the wall goes.

### 2.6 s2 Ceilings and bonks (s2_a_ceil A1-A6, s2_e_steps E7, s2_p1)
Collision with a ceiling is by the feet point (verified_walls 2.13): a ground jump touches a ceiling only at a clearance of exactly
1 tile (rise 23.85 < 32). "1.5 and 2.5 tile" clearances cannot be built from whole tiles on a flat floor; they happen for jumps
that start in the air (wall jumps, bounces), so the bonk was measured against the vertical speed at contact (A1, placed in the air
below a slab):
- **Bonk rule:** on the contact tick vy is set to 0.00 and y to the underside + 0.15; the next tick gravity resumes (+0.15). vx is
  halved: with no direction held it comes out x0.445 (= air drag 0.89 x 0.5; 1.948 -> 0.867, 1.157 -> 0.515, -1.157 -> -0.515); holding
  the direction ~0.55-0.63 x (1.34 -> 0.78, 2.04 -> 1.09, 1.03 -> 0.65) and air control rebuilds it. Same for vy at contact -0.9 to
  -2.45, armed or unarmed, player 0 or 1. A rise that stops short never touches.
- **Under a 1-tile clearance:** bonk on air tick 8 with vy -1.55; rise 15.70, 23 air ticks (35 open); distance standing+dir 24.4 px,
  after 6/10/20/40 run ticks 29.3/31.2/33.6/34.6 (open 53.6/55.9/58.8/59.9), letting go at takeoff 9.8; armed 28.5/30.1/32.0/33.0.
  Under 2 tiles: identical to open ground.
- **Ceiling hop chain (A3):** 100/200/300 px take 79/162/242 ticks (open hops 65/131/198, run 40/80/120; armed run 48/96/144).
  A low ceiling never makes anything faster.
- **Lowest ceiling per action:** a 1-tile tunnel does not change running (2.520 inside), sliding, ducking or crawling (A4: same ticks
  and distances with and without it). Nothing lower than 1 tile exists on whole tiles, so every ground action fits every tunnel.
- **Jumping into a 1-tile tunnel (A5, full run, mouth x 848; the roof's face spans y 112-128):** take-off 52+ px before the mouth:
  a normal 36-tick jump; 44-48 px: hits the roof face, drops in (48 ticks); **16-40 px: the feet hit the roof face and the player
  hangs on it (y 121, 23 px up) until he presses down**; 0-12 px: enters and bonks, lands after 24 ticks. Armed: the hang band starts
  at 44 px.
- **Jumping out of a tunnel (E7, exit x 976):** pressed 16+ px before the exit: bonk (24 ticks, apex 15.7); 12 px or less before:
  a full jump (36 ticks, apex 22.9). Time to x 1040 changes by at most 2 ticks.
- Mod detection: contact flag 02 on the bonk tick; vy exactly 0 while airborne.

### 2.7 s2 Falls (s2_b_fall B1-B5, s2_c_edge B4, s2_rooms2 R3)
Geometry: a ledge (cols 0-15, edge x 784) h tiles above a floor at row 11.
- **Fall time from rest:** 16 ticks for 1 tile, 22 for 2, then +5 per tile: 27, 32, 37, 42, 47, 52, 57, 62 (10 tiles, 160 px).
  Landing vy 2.25 after 1 tile, **3.15 (terminal) from 2 tiles on** (reached on fall tick 22).
- **Drift table** (px from the last ground x to the landing x; full-speed run-off unless said):

| tiles | air t | hold toward | let go at leave | let go after 8 | after 16 | walk off from rest (20 px run-up) | reverse at leave | reverse after 8 | after 16 |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 15 | 31.6 | 20.3 | 29.2 | 31.6 | 21.6 | 9.3 | 26.8 | 31.6 |
| 2 | 21 | 41.8 | 22.5 | 33.7 | 41.1 | 30.9 | 3.0 | 25.3 | 40.1 |
| 3 | 27 | 50.2 | 23.3 | 35.4 | 44.9 | 39.0 | 0.2 | 21.2 | 40.3 |
| 4 | 32 | 56.5 | 23.3 | 36.2 | 46.6 | 45.1 | hang | 16.3 | 37.1 |
| 5 | 38 | 63.6 | 23.3 | 36.2 | 47.3 | 52.1 | hang | 9.8 | 32.6 |
| 6 | 43 | 69.4 | 23.3 | 36.2 | 47.3 | 57.9 | hang | 4.3 | 26.3 |
| 7 | 49 | 76.3 | 23.3 | 36.2 | 47.3 | 64.8 | hang | 0.7 | 20.8 |
| 8 | 54 | 82.0 | 23.3 | 36.2 | 47.3 | 70.5 | hang | hang | 14.1 |
| 9 | 60 | 88.8 | 23.3 | 36.2 | 47.3 | 77.3 | hang | hang | 8.4 |

  Holding toward adds ~6.5 px per extra tile (vx tends to 1.7). Letting go caps the drift at 23.3 px. "hang" = reversing brings the
  player back to the ledge face, where holding the direction makes him hang (2.8).
- **Fast fall:** down or up: no effect. **Unarmed air kick lifts the 3.15 cap** (gravity keeps adding 0.15/tick): 4 tiles 30 ticks
  (32 plain), 6 tiles 46 (51 incl. the walk to the edge; kick on fall tick 0-20 all 46, 25: 48, 30: 50, 35+: 51), 10 tiles 47 (62);
  landing vy 4.35 / 5.40 / 6.90. Armed air tap (air fleche): vy reaches 4.35 during the stab; 4 tiles 30, 10 tiles 60. A held attack
  (air throw) changes nothing. Player 1 identical.
- **Landing lag:** none at any height (1, 4, 10 tiles): run state on the landing tick with a direction held, +16 px after 14 ticks and
  +32 after 21 (from standstill on flat: 15 / 22); a jump pressed on the landing tick rises on the next tick.
- **Buffers across a landing (open air, drop of 48 px, L = 27):** jump L-9..L -> jump on L (L-10: nothing). down+jump (no direction):
  L-4..L-1 -> duck on landing; **L-5..L-12 -> nothing at all** (down held through the landing cancels the buffered jump, so it is not a
  jump either); L and later: duck. toward+down+jump: L-4..L-1 -> slide (the waveland; it starts at L+5, verified_cancels #4);
  L-5..L-12 -> run only. Attack: unarmed = an air kick at once (no buffer); armed = air throw wind-up then air stab; exactly on L =
  ground stab (verified_cancels #2); after L with a direction held = fleche. A held attack in the air throws in the air.
- **Down a drop (B5, standstill at x 600 -> x 1000):** flat 169 ticks unarmed / 201 armed; drops of 1/2/3/5 tiles 174/177/181/187
  (armed 204/206/209/214), landing vx 1.93/1.64/1.43/1.31. Ways down compared (C4, 1/2/3 tiles): run-off 174/177/181; slide pressed
  20 px before the edge 176/179/183, 40 px 181/184/187; any jump at the edge (0-32 px before, or coyote) 188-195. **Run off; never
  jump down.** Stairs down (E4, four 1-tile steps, any depth 1-3 tiles): running off every step 190 vs 185 on flat; mashing jump 299.

### 2.8 s2 Edges (s2_c_edge C1-C2, s2_d_pit C1x, s2_d2 C3n, s2_rooms R9, s2_p1)
- **Coyote by way of leaving** (3-tile ledge; jump pressed at leave+k; C = coyote jump, W = ledge-face wall jump, - = nothing):

| way of leaving | leave vx | k = 0 1 2 3 4 5 6 7 8 |
|---|---|---|
| full run unarmed (player 0 and 1) | 2.43 | C C C C C C - - - |
| full run armed | 2.06 | C C C C C C - - - |
| walk off from rest (4 px run-up) | 1.56 | C C C C C C - - - |
| glide after release (vx 0.76 / 1.05 at the edge) | 0.76 | C C C C C C W W W |
| fencing back-walk (armed, facing the opponent, walking backward off) | 1.30 | C C C C C C - - - |
| slide off (down held) | 1.26 | - C C C C C - - - |
| running kick off the edge | 2.10 | C C - - - - - - - |
| stab lunge off the edge | 1.83 | - - - - - - - - - |
| fleche off the edge | 3.20 | - - - - - - - - - |

  A slow leave keeps the feet within 6 px of the face after the coyote window, so a press at k >= 6 is the ledge-face wall jump
  (verified_walls 2.2). An attack in progress blocks the coyote jump, except the first two ticks of a running kick.
- **Knocked off by a hit (s2_p1, partial):** an opponent's air kick that hits a player standing at the edge stuns him for 27 ticks
  in the air (state stun, no jump possible however much he presses); there is no coyote save from a hit. (Two of five setups hit; the
  other three missed. Where the victim ends up was not resolved.)
- **A jump pressed before the edge and held** is an ordinary ground jump at that point; holding it does nothing (no jump cut).
- **Coyote turn-back (C2, R9):** run off at full speed over a bottomless pit, press back+jump at leave+1..+5 and hold back for 16+
  ticks: back on the ledge 37-40 ticks after leaving (121-124 ticks from a standstill start 184 px before the edge). Holding back for
  0-8 ticks lands short (dies); leave+6 fails. After the coyote window a full-speed run-off cannot get back: reversing at leave+k the
  player reaches the face only 49 / 64 / 82 / 100 / 115 px below the lip (k = 0/2/4/6/8, unarmed; armed 37/52/70/82/100/118 for k 0..10),
  deeper than any wall-jump recovery (2.9). With a floor 2-4 tiles below, mashing gets back on top via that floor (48-117 ticks).
- **Floating one-tile platform (C3n; x 784-800, 80 px above the floor):** walk off it from rest; back+jump at leave+1..+5 holding back
  4-12 more ticks then letting go lands back on the 16 px top; pressed on leave+6 it is the face wall jump and holding back 22-30 ticks
  also lands on top. Holding back longer overshoots. A hang on the 16 px face never happened (0/32 attempts).
- **Dropping to a lower ledge without losing speed:** 2.7 (run off; 5-18 ticks lost for 1-5 tiles; the air terminal is 1.7, so no
  way keeps 2.52 through the air; the fleche leap goes farther but not faster).

### 2.9 s2 Pits (s2_d_pit, s2_d2, s2_e_steps E5-E6, s2_rooms R1-R2)
Geometry: surface row 3 (top y 47.85), pit from x 848, 8 tiles deep (floor 128 px below the lip), unless said.
- **Auto-hang in narrow pits:** falling into a 1- or 2-tile pit while holding toward a wall hangs you 13-18 px below the lip, and
  from there any jump mash gets out: 36-74 ticks after leaving (R2: 57-103 ticks from a standstill 28 px before the lip, out on
  either side).
- **Deepest falling start that still climbs out** (D4: placed falling at a walk-off fall's speed at depth D, 120 random policies of
  wall side, vy threshold and hold-away per cell, unarmed): w1 **56 px** (2/120 policies at 56, 0 at 64), w2 **56** (1/120), w3 **32**
  (3/120), w4 **32** (2/120). Success rates at 8/16/24/32/40/48 px: w1 67/55/27/24/10/7 of 120; w2 25/19/12/7/3/1; w3 14/10/5/3/0;
  w4 19/8/2/2/0. With simple mashing after a neutral fall (D1n): w1 38 px, w2 16, w3/w4 only inside the coyote window. (Matches the walls
  agent's 38 px single-face recovery by mashing.)
- **Armed, 1-wide pit: no limit.** The endless chimney (verified_walls 2.5) also works from a fall: after a neutral fall of 0-40 ticks
  (down to 101 px below the lip) it climbs out in 36-494 ticks (E6). From the floor of an 8-deep 1-wide pit: out on t531 (player 0 and
  player 1 identical).
- **Wide pits by the far wall (D2, D3, E5, R1):** a running jump crosses 3 tiles freely and 4 only with a coyote jump (verified_hazards
  6). **A 5-tile pit (80 px) can be crossed:** run at full speed, jump on leave+1..+5 (coyote) or on the ground 0-4 px before the lip
  (armed: 0 px), keep holding toward and press jump repeatedly: the feet reach the far wall ~19 px below its lip and one wall jump
  lifts the player onto it. With a far wall 8 tiles deep: 70-91 ticks after leaving; in a standard room (pit 3 tiles deep, then the
  bottom of the room) the same works: 180-215 ticks from a standstill at x 600 (R1). The mash timing does not matter (any start 0-20
  ticks after take-off, either parity). leave+6 or a ground jump 8+ px before the lip fails. Random search: 26/300 (unarmed) and 16/300
  (armed) policies cross; 6- and 7-tile pits 0/700 each. Player 1 identical.
- Mod detection: success = grounded beyond the far lip at surface height; the far-wall kick shows as a wall-jump count of 1 before
  landing, or vy jumping to -2.6 next to the far face.

### 2.10 s2 Steps and stairs (s2_e_steps E0-E4, s2_g_h2 E3b, s2_rooms R4, R7)
Start standstill at x 560, goal x 1000 on top; flat reference 185 ticks unarmed / 220 armed (to x 1040: 201).
- **1-tile step at full speed:** jump 16..48 px before the face (armed 16..44): 199 / 230 ticks (+14 / +10), face never touched.
  4..12 px: the feet touch the face but you still get up: 205-208 (armed 237-240). 0 px or 52+ px: you hang on the face (holding
  toward) and stay there.
- **2-tile step (R7, sweep of jump distance X and first wall-jump threshold v):** works for X 2-24 px and v -2.06..0 (60/91 cells);
  best **212** (X 10-14, wall jump at the first chance, v -2.06) = +27; median 220; a wall jump that waits until vy >= 0.5 fails. Armed best
  245 (random search).
- **3-tile step (random search):** best 231 (+46) unarmed, 264 (+44) armed (75/300 and 78/300 policies).
- **Staircases of four 1-tile steps:** 3 tiles deep (R4, jump when the next face is X px ahead): X 16-42 all give **251** vs 201 flat
  to the same x (+50); X 2-14: 258-293 (face touches); X 0 or 46+: stuck. 2 tiles deep: best 240 (X 40-48). 1 tile deep (45 degrees):
  best found 214 vs 141 flat (+73; hop pattern: hold right 18 ticks after each hop, 3 ticks neutral, jump mashed in the air), 202/300
  random policies work. 4 tiles deep: best 248 vs 198 (+50).
- **Down:** run off every step (2.7).

### 2.11 s2 The other player as terrain (s2_f_body F1-F6, s2_g_h F6, s2_rooms R6, R8)
Opponent standing at x 840 unless said.
- **Running into a body:** an unarmed runner switches to stance at contact (dx ~12) and **pushes**: both move together at 1.04 falling
  to **0.70 px/t** after ~25 ticks (ducking body 0.77). From touching distance 90 ticks of holding toward move the pair 58.8 px (69 vs a
  duck). Armed pushers push the same way. An armed runner's blade kills an unarmed, high- or low-guard body on contact and is stopped by
  a mid guard; an unarmed runner dies on every armed guard (passive blade, verified_crossgame).
- **Pushing off a ledge (F6, R6):** a body idle 10 px from a ledge edge is pushed off after ~21 ticks of contact. If you keep holding
  toward you follow him down; **letting go 3-16 ticks after contact leaves you on top** (r 0-2: he does not fall yet, 17+: you fall too).
  Against an armed body the pusher dies on the blade.
- **Corpse:** a dead player lies where he died (the dead player struct itself; no separate thing) and blocks, pushes and bounces no one:
  runners, jumpers and sliders pass through.
- **Jumping over a standing body** (full run, jump X px before it, hold toward; unarmed jumper vs unarmed body, either facing, or
  ducking): X 8-40 clears it (R8: without moving him only X 20-44, X 48-52 by a bounce; 160-168 ticks to x 900); **X 48-56 (to 60) lands on
  the head and bounces**; X 64+ lands in front and pushes. Unarmed jumper vs an armed guard: X 8-16 dies, 24-40 clears (high guard 32-40),
  48-56 bounces, 64+ dies on the blade. Armed jumpers: clear at 24-40 (vs mid guard 8-40), bounce at 48-56, kill an unarmed body at 8-16
  and 64+.
- **Slider (F3):** passes under a standing, ducking, facing-away or armed mid/high body without moving him; dies to a low guard
  (verified_momentum 2.6 agrees).
- **Head-bounce double jump (F5):** jump X = 48-60 px before a standing body (either facing): the feet meet the head ~11 px above the
  floor, vy becomes -1.70 and a second arc follows (apex 23 px again); landing 105 / 99 / 91 / 90 px from the take-off (X 48/52/56/60)
  after 61-62 ticks, against 58 px / 36 ticks for a plain jump. The victim is squashed (duck state) for ~15 ticks. Holding the direction
  carries you off the head (no pogo lock).

## 3. Frame data and constants (measured)
gravity 0.15/tick; jump vy -2.75 set, -2.60 first move; fall terminal 3.15 (lifted during an unarmed air kick); air terminal vx ~1.70;
air drag x0.89 with no direction; run 2.519/2.100; stance drag x0.85; slide x0.975; duck-walk 0.25; crawl 0.244; wall jump vx 2.00,
vy -2.60/-2.05/-1.68; cling kick 2.25 / throw 3.0; coyote 6 ticks (leave+0..+5); buffers 10 ticks; landing duck/slide buffer 4 ticks;
slide input lock 15 ticks; fencing walk 1.35-1.4; body push 0.70 (duck 0.77); bonk vy 0, vx x0.5; head bounce vy -1.70..-1.85;
fleche in the air 3.20 px/t.

| fall (tiles) | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| ticks from rest | 16 | 22 | 27 | 32 | 37 | 42 | 47 | 52 | 57 | 62 |
| with an air kick at once | - | - | - | 30 | - | 46* | - | - | - | 47 |
| full run-off: air ticks | 15 | 21 | 27 | 32 | 38 | 43 | 49 | 54 | 60 | - |
| run-off holding toward: drift px | 31.6 | 41.8 | 50.2 | 56.5 | 63.6 | 69.4 | 76.3 | 82.0 | 88.8 | - |
| fleche leap: px out (air ticks) | 61.8 (20) | 69.3 (26) | 75.3 (31) | - | 88.0 (42) | - | - | 107.4 (59) | - | - |

\* R3: 46 ticks from the start including the walk to the edge (51 without the kick).

| action | startup to movement | duration | notes |
|---|---|---|---|
| jump | rises on press+1 | 36 air ticks (23 under a 1-tile ceiling) | no squat, no cut |
| landing | 0 lag | - | jump on L rises L+1 |
| slide | same tick | lock 15 t | ends at once when it leaves the ground |
| running kick | same tick | 22 t on flat; ends on landing if it leaves a ledge (15 t off a 1-tile drop) | - |
| stab / fleche off a ledge | - | full length (23 / 29 t) in the air | no coyote |
| cling re-grab | - | 3-7 t after releasing down | count unchanged |

## 4. Myths / negative results
No jump cut. No jump out of a slide/duck. Air kick does not carry farther than a jump. Bunny hopping is slower than running.
Pressing away does not release a cling. 5-tile walls cannot be climbed. Armed and unarmed air physics are identical.
s2: a low ceiling never makes anything faster (ceiling hops are slower than open hops). Holding down or up does not fast-fall. No landing
lag or stun after any fall. Jumping down a drop is always slower than running off it. down+jump buffered 5-12 ticks before a landing does
nothing (neither a jump nor a slide). There are no pivots (turn and act on one tick) for jumps, slides or attacks. Air attacks never
shorten a jump. Stutter steps of any kind lose ground. A head bounce does not lock the bouncer on the head while a direction is held.
Corpses are not solid. A 1-tile tunnel slows no ground action. A 6-tile pit is not crossable by any wall route found (0/700). The fleche
leap does not cross level gaps. A 16 px platform face cannot be hung on after a fall past it.

## 5. Corrections and agreements with other reports
- **verified_hazards 6 / verified_momentum 2.10 ("pit 5: no", "widest crossable pit 4 tiles"):** a 5-tile pit IS crossable by a
  coyote or edge jump followed by one wall jump off the far wall below its lip (2.9; demo `far_wall_pit5`). Their statement holds for a
  jump alone, and for water (no far wall to kick, no coyote).
- **verified_walls 2.16 ("nothing beats free fall, no fast fall"):** the unarmed air kick is a fast fall for drops of 3+ tiles
  (6 tiles: 46 vs 51 ticks, 10 tiles: 47 vs 62); verified_aerial 7.2 already noted the missing cap during a kick.
- **verified_momentum 2.5 / verified_walls 2.12 (coyote "air ticks 1..5" vs "leave+0..+5"):** both describe the same 6-tick window:
  the press works on the first airborne tick and the 5 after it. For a slide-off, only the 5 after it (leave+1..+5).
- **Session 1 (this report) said "Coyote: leave tick + 5 (6 ticks)":** confirmed for runs, walks, glides and back-walks; it does not
  exist after a stab lunge or a fleche, and lasts only 2 ticks during a running kick.
- verified_momentum ("slide: down must not come after jump"): agreed, with the finer rule that down must still be held on the jump tick.
- verified_cancels #4 (landing slide L-4..L+3): agreed for the before-landing part (L-4..L-1); new: pressing L-5..L-12 gives nothing.
- verified_walls 2.14 (recovery from 38 px below the top with first-chance presses): agreed (mash after a neutral fall: 38 px in a
  1-wide pit); a searched policy reaches 56 px in 1- and 2-wide pits.

## 6. Coverage
| mechanic | axes swept (ranges) | not covered |
|---|---|---|
| bonk | vy at contact (-0.3..-2.6), vx (0..2.5, -1.3), dir held or not, armed/unarmed, P0/P1, clearances 1-3 tiles, run-up 0-40 t | bonks during wall jumps or bounces in real geometry |
| tunnels | run, slide, crawl, duck inside; jump at entry (X 0-80, 4 px steps) and exit (X -36..+8), armed/unarmed | tunnels 2 tiles at the mouth (no contact possible), falling into a tunnel |
| falls | height 1-10 tiles; toward/let go/reverse at 0/8/16 t; walk vs run; down, up, kick (t0-40), armed tap/hold, landing lag at 1/4/10, buffers jump/dj/rdj/a/ra at L-12..L+3, armed/unarmed, P0/P1 | being hit during a fall; falls onto spikes (verified_hazards) |
| coyote | 9 ways of leaving, k 0-8, armed/unarmed, P0/P1 | being pushed by a body or blast off a ledge (one kick setup only) |
| edges | turn-back k 0-24 x heights 2-8; 1-tile platform k 0-5 x hold 0-30, face recovery k 6-20 x hold 0-12 | 3-tile platforms; turn-back armed beyond k10 |
| pits | width 1-8, depth 3 (room) and 8; entry walk/run; policies mash far/near, chimney, random search (120-700 per cell); start depth 8-64 px | water pits with walls; pits with a ceiling |
| steps | heights 1-3; X 0-84; random search for 2-3; stairs depth 1-4 (fixed X sweep + 300 random); armed for 1-3 | steps with a ceiling above; mixed stairs |
| bodies | 8 body kinds (unarmed facing/away/duck, armed mid/high/low/away, corpse) x runner/jumper/slider, armed and unarmed performer, X 8-88; push from 10 px; push off a 3-tile ledge, release 0-30 | a moving or attacking body; bounce over real pits; bodies on slopes/steps |
| pivots/air facing | jump/slide/attack/release-attack pivots, armed/unarmed; air flip at k 1-20 | pivot throws (hold attack) not separately |
| edge cancels | slide, stab, kick, fleche at a 1-tile drop | other drop heights for the kick (assumed: ends on landing) |
| stutter | release/reverse/down/up every 4-32 t | armed |
Flat ground or tile-built geometry on ENV=flat throughout; built-in maps not used.

## 7. Challenge ideas (session 1; section 8 has the measured room designs)
Wall climb 4 tiles in under 70 ticks; "slide cancel" race; coyote gap; cling-hang survival; down-wall-kick dash through a slot;
forced-run approach vs walk; 500 px sprint (209 ticks unarmed).

## 8. For the mod: room and drill designs (s2_rooms, s2_rooms2)
Each room is the centre room of a 3-room map (33x12 tiles; rows 0-1 solid ceiling, rows 2-8 empty, rows 9-11 solid floor unless said);
only the differing tiles are listed as columns/rows of that room (column c = x 528+16c). Start: player 0 standing, facing right,
unarmed unless said, tick 1 = first input tick; the other player parked out of play unless he is the dummy. Times are ticks from tick 1
to the goal: **relaxed** = slowest success found in the sweep, **good** = 25th percentile, **best** = minimum. Success tests use only
per-player x, y, vx, vy, grounded (contact flag 01), state, has_sword and dead.

1. **Far wall** (5-tile pit). Cols 20-24 rows 9-11 empty (pit x 848-928, open to the room bottom). Start x 600. Goal: grounded, x > 928,
   y < 145. Recipe: hold right; jump on leave+1..+5 (or on the ground 0-4 px before x 848); keep right held and tap jump repeatedly: the
   far wall kick lifts you out. Times: relaxed **215**, good **181**, best **180** (63/81 cells of the sweep succeed: all 7 working take-offs
   x 9 mash timings; jumping later than leave+5 or 8+ px early always falls). Detect: wall-jump count rises to 1 while x is between 900
   and 928, then the goal.
2. **Pit escape** (2-wide, 8 deep). Surface row 3 (rows 3-11 solid, rows 1-2 empty, row 0 solid), cols 20-21 rows 3-10 empty (pit x
   848-880). Start x 820 on the surface (y 47.85). Goal: grounded on the surface again (either side), after having been 8+ px below it.
   Recipe: hold right into the pit (you hang on the far wall), mash jump. Times: relaxed **103**, good **60**, best **57** (38/42 policies
   succeed). Variant for experts: the 3-wide pit from a neutral fall (deepest start 32 px).
3. **Express elevator** (kick dive). Platform cols 12-16 row 3 (top y 47.85, edge x 800), floor row 9 (96 px = 6 tiles below). Start x 790
   on the platform. Goal: grounded on the floor in <= 46 ticks (gold), <= 48 (silver), any (bronze). Recipe: walk off, press attack in
   the first 20 ticks of the fall. Times: relaxed **51** (no kick), good **48** (kick on fall tick 25), best **46** (kick on fall tick
   0-20). With rows 2-8 empty and the platform at row 3 the gain is 5 ticks; a taller map (10 tiles) gains 15. Detect: state kick
   while airborne, then landing.
4. **Step sprint** (four 1-tile steps, 3 tiles deep). Rows 8-s solid from col 20+3s to col 32 for s = 0..3 (faces x 848, 896, 944, 992).
   Start x 560. Goal: x >= 1040 grounded on the top step (y 79.85). Recipe: full run, jump when each face is 16-42 px ahead. Times:
   relaxed **293** (jumping 2 px before each face), good **251**, best **251** (flat run to the same x: 201). Detect: goal box.
5. **Low door** (hurdle + 1-tile tunnel). Col 17 row 8 solid (hurdle x 800-816), cols 21-27 rows 2-7 solid (tunnel mouth x 864). Start x
   560. Goal: x >= 1000. Recipe: jump the hurdle 16-30 px before it (no direction change), keep running. Times: relaxed **211** (jump 2-4
   px before: the feet touch the hurdle), good **201**, best **201**; jumping 50+ px before the hurdle or exactly at it hangs you on the
   tunnel roof or the hurdle (fail, detect: airborne with vy 0 for 20 ticks). Teaches the tunnel-mouth trap.
6. **Shove** (dummy off a ledge). Cols 0-15 rows 6-8 solid (ledge top y 95.85, edge x 784). Dummy: unarmed, idle at x 774 facing left.
   Start x 700 on the ledge. Goal: dummy y > 100 (below the ledge top) and you grounded on the ledge. Recipe: walk into him, let go 3-16
   ticks after contact. Times: relaxed **71** (let go after 3 ticks), good **59**, best **58** (let go after 4-5). Holding 17+ ticks: you
   fall too (fail: your y > 96.5). Detect: both y values, your grounded flag.
7. **Two-tile step** (wall kick up a step at speed). Cols 20-32 rows 7-8 solid (face x 848, top y 111.85). Start x 560. Goal: x >= 1000 on
   top. Recipe: run, jump 2-24 px before the face, jump again the moment you touch it (holding right). Times: relaxed **232** (late wall
   jump, vy 0), good **216**, best **212** (jump 10-14 px before, wall jump at once). 60/91 cells succeed. Flat: 185. Detect: wall-jump
   count 1, goal box.
8. **Hurdle the dummy**. Flat floor; dummy unarmed idle at x 840 facing left. Start x 560. Goal: x >= 900 grounded with the dummy moved
   less than 2 px. Recipe: full-run jump 20-44 px before him (48-52: you bounce on his head, also legal). Times: relaxed **168** (bounce),
   good **161**, best **160**. Jumping 16 px or closer, or 56+ px away, pushes him (fail). Detect: dummy x, your x and grounded.
9. **Look before you leap** (coyote turn-back). Cols 16-32 rows 9-11 empty (bottomless from the edge x 784). Start x 600. Goal: grounded
   at x < 784 after having been airborne at x > 784. Recipe: run off, press left+jump on leave+1..+5, hold left 16+ ticks. Times:
   relaxed **124** (press on leave+5), good **121**, best **121** (leave+1). Holding left 8 ticks or less, or pressing on leave+6: you fall.
   Detect: airborne with x > 784 then the goal; death = dead flag.

Further measured drill material (no full room run): **Platform save** (2.8: 1-tile platform, coyote back, hold 4-12 ticks);
**Fleche leap** (armed; 2.4: a 1-tile drop with the landing zone 50-62 px out is reachable only by the fleche or a jump);
**Kick edge cancel** (2.4: kick off a 1-tile drop, jump 7 ticks sooner); **Cling ladder** (2.5: lower a hang in steps on a tall wall,
hitting marked heights without touching the floor).

## 9. Level-design tables (what a room needs, with margins)

| technique | geometry needed | margins measured |
|---|---|---|
| plain jump gap | gap <= 3 tiles (48 px) for any full-run jump; 4 tiles needs a coyote jump | 3: take-off from 16 px before to 8 px past the lip (bottomless, I2); 4: only 6-10 px past (3 ticks) |
| far-wall gap | gap = 5 tiles, far wall face at least ~20 px tall below the lip (3 tiles used) | take-off leave+1..+5 or 0-4 px before the lip; 6 tiles impossible |
| 1-tile step at speed | a 1-tile step, >= 60 px of run-up after full speed | jump 16-48 px before the face (33 px band); 4-12 px still mounts with a face touch |
| 2-tile step | a face <= 2 tiles; wall jump needed | jump 2-24 px before, wall jump while vy <= 0 |
| single-wall climb | <= 4 tiles (72 px max feet height) | 4 tiles: 95/1024 timing combos (hard) |
| pit escape | width 1-2: escape from <= 56 px below the lip (falling); 3-4: <= 32 px; armed 1-wide: any depth | auto-hang when holding toward in 1-2 wide pits keeps you at 13-18 px |
| tunnel | 1 tile is enough for every ground action | keep jump take-offs out of 16-40 px (44 armed) before a 1-tile mouth, or players hang on the roof face |
| ceiling over a jump | clearance 1 tile caps the rise at 15.7 and the jump at 23 ticks / 35 px | 2+ tiles: no effect on ground jumps |
| falls | any height is safe, no lag | landing x tables in 2.7; a kick saves 5 t on 6 tiles, 15 t on 10 |
| ledge recovery | a run-off is recoverable only by the coyote turn-back | press leave+1..+5, hold back >= 16 t |
| 1-tile platform | landable by walking off and coyote-jumping back | press leave+1..+5, hold back 4-12 t |
| head bounce | a standing body | take-off 48-60 px before it; lands 90-105 px out |
| shove | body within ~10 px of the edge | let go 3-16 t after contact |
| fleche leap (armed) | landing zone 1+ tiles lower | fleche pressed 12-20 px before the edge |
| down | drops of any height: run off | jumping costs ~14 t; stairs down: 5 t over 4 steps |

## 10. Demos (`<scratch>/lab/movement/tech/`, run with `tech/run_all.sh`; all 16 print WORKS, 112 s)
ceiling_bonk, tunnel_mouth_cling, kick_dive, landing_duck_buffer, coyote_turnback, platform_save, far_wall_pit5, pit_escape,
body_push, shove_off_ledge, head_bounce_double_jump, step_hop, kick_edge_cancel, fleche_leap, cling_regrab, low_door.
Each builds its geometry with tile edits on ENV=flat (`tech/common.lua` = `v2/common.lua`).

## 11. Open questions and lab notes
- Being knocked off a ledge by a hit: only one air-kick setup hit (stun 27 ticks in the air, no jump); the push distance and what
  happens after the stun were not resolved. Being pushed off by a body is resolved (2.11).
- Head bounce used over a real pit (body standing on a pillar or at the lip): not run. The bounce lands only ~45 px past the body.
- Stairs 1 tile deep: the best found (214, +73 over flat) comes from a 300-trial random search; a better hop pattern may exist.
- 6-tile pit: 0/700 random far-wall policies; a mine blast or a head bounce might make it possible (not tried here).
- Lab notes: `lab.place(x)` with a solid row across the whole room places the player ON that row (give y explicitly). A player
  standing with the feet at y = 16k - 0.15 directly under a solid row k-1 gets stuck (feet inside the tile above): keep one empty row
  above standing surfaces. In scripts that detect the leave tick inside the input function (which sees the previous tick's row) the
  press lands one tick later than the counter suggests; all windows above are converted to the true leave tick.
