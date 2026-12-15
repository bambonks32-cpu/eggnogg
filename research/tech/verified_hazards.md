# Stage hazards in EGGNOGG+ (measured)

Status: priorities (a)-(e) done; session 2, instance 9. Demos: `lab/hazards/tech/` (11 scripts, all print WORKS via `tech/run_all.sh`). Everything here was measured in the real game unless marked "code only"
or "not measured". Scripts: `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/hazards/`
(session 1: h01..h14; session 2: h20..h28; helpers `common.lua`; maps in `maps/`, built by `mk.py` (hzA hzB hzC) and
`mk2.py` (hzD hzE hzF hzG)). Outputs: `/home/user/eggnogg/.game/inst/9/out/<script>.txt`. Session-1 report kept as
`lab/hazards/verified_hazards_session1.md`.

**Units and labels.** 1 tile = 16 px; tick = 1/60 s; speeds in px/tick. y grows downward; "height" = px above the
floor the player stood on (standing feet y = 143.85 on a floor whose top is y = 144). "Mine centre" = tile centre x;
"dx" = player feet x minus mine centre x. "k" = how many ticks BEFORE the blast the jump is pressed (k = 11 means the
jump press is on lighting tick + 33; the 5th beep is lighting + 36, see 3.1). "Lit" = the fuse thing exists.
"Pre-lit mine" = a mine lit earlier by something else (a thrown sword, the opponent, a map script); in the lab it is
lit with the game's own trigger function (0x41E900, same as Yule's `map.trigger_mine_at`).

Maps used in session 2 (centre room; floor top y = 144 unless said):
- **hzD**: flat floor, mines at cols 20, 22, 24 (x 848-864, 880-896, 912-928; centres 856, 888, 920). Unused mines
  are erased per trial (`set_tile` id 1). Walls, pits and water are carved at run time (`set_tile` at 0x434B00:
  id 1 solid, 0x14 empty, 0x0f water). Measured: run-time water tiles kill exactly like `w` glyphs (h20).
- **hzE**: hanging spikes `v` at clearance 16/32/48/64 px (cols 1-5 row 7, cols 7-11 row 6, cols 21-25 row 5,
  cols 27-31 row 4), floor mines under each (cols 3, 9, 23, 29).
- **hzG**: floor spikes `X` cols 7-12 and 21-26 (x 640-736, 864-960), mine col 27 (centre 968).
- **hzF**: copy of built-in map 2 (selector 2) room 2: spike balls fall through 1-wide holes onto mines.

## 1. Summary table

| Technique / rule | Effect | Input | Window | Diff | Use (fight/speed) | Status |
|---|---|---|---|---|---|---|
| Mine lighting | mine lights when a grounded body's feet x is inside its tile | step/run/slide/crawl/land on it | feet x in [x0, x0+16) | 1 | 4/2 | confirmed (s1) |
| Mine high jump | stand on the mine, jump k = 7..12 ticks before the blast, no direction: 47-52 px (plain 23.85) | jump on lighting+32..+37 | 6 ticks | 3 | 2/5 | confirmed |
| Mine + wall jumps (**new**) | mine at the foot of a wall: blast jump then 3 wall jumps reaches 100 px; climbs 5-tile walls (impossible otherwise, max 72 px) and, barely, 6-tile walls | see 3.6 | 5 tiles: k 7..12, ~100 timing combos each; 6 tiles: 1 combo | 4-5 | 1/5 | confirmed |
| Mine long jump | standing on the mine, k 7..11, hold away: lands 72-84 px from the centre (plain standing jump 47.6) | see 3.5 | 5 ticks | 3 | 1/4 | confirmed |
| Mine gap crossing | 4-tile water or pit (64 px) from a standing start on the mine; running jump does 3 (water) | see 6 | 53 of 264 tested combos | 3 | 0/4 | confirmed |
| Mine-boosted coyote jump | running over a pre-lit mine at a pit edge, coyote jump 5-6 ticks before the blast: crosses a 5-tile pit (80 px) | see 6 | 3 combos (1-2 ticks) | 5 | 0/3 | confirmed |
| Push band | standing 24-30 px from the centre: pushed 15-20 px, alive; 22 or closer dies; 32+ nothing | - | 8 px | 1 | 3/1 | confirmed (identical armed/unarmed, standing/ducked) |
| Run through the band | a runner passing 24-30 px past the centre at the blast gets +2.2 vx but becomes airborne: net gain 0-1 tick | - | - | - | 0/0 | confirmed (negative) |
| Blast slide | sliding through the band: slide speed 4.1-4.9 (slide decays x0.975) | slide | 6 ticks | 3 | 1/1 | confirmed, never faster than running |
| Two staggered mines | second blast adds nothing in the air (apex 53 vs 52) | - | - | - | 0/0 | confirmed (negative) |
| Head bounce (**new**, not a hazard but found here) | landing on a standing body's head sets vy = -1.85 (bounce ~11 px) | fall onto a head | - | 2 | 2/2 | confirmed (3 drop heights) |
| Thrown sword lights a far mine | only throws whose bounce point falls inside the mine tile; lighting 32-165 ticks after release | stand throw from 140-320 px | bands of ~10-20 px | 4 | 3/1 | confirmed (T1) |
| Water: no coyote | over water a run-off dies on the first air tick (feet enter the water tile) | - | - | - | - | confirmed |
| Blast on a spike field | push-band bodies (23-30 px) die on the hop's landing: kill radius 30 px on spikes | - | - | 1 | 4/0 | confirmed (p0 and p1) |
| Mine chase | a dummy running after you over the mine you lit dies 90-120 px behind (40-80 if armed) | run over the mine | 30-40 px band | 2 | 4/0 | confirmed |
| Blast push into water/pit | band dummy (23-30 px) drowns/falls when the hazard edge is 40 px past the centre | - | - | 2 | 4/0 | confirmed |
| Ball geyser (built-in map 2) | spike ball + mine under a 1-tile hole fires every 89 ticks, up to 22 px above the floor | - | - | 1 | 2/1 | confirmed |
| Hanging-spike clearance | 16 px: no jump; 32: plain jumps; 48: no mine jump; 64: all but wall-jump chains | - | - | 1 | 2/3 | confirmed |
| Spike walking | walking/running/sliding/standing on spikes is safe | - | - | 1 | 2/3 | confirmed (s1) |
| Spike landing kill | any landing with vy > 0.45 kills (a 0.8 px drop) | - | - | - | - | confirmed (s1) |
| Hanging spikes | kill when the feet point rises to within ~2-3 px of their underside | - | - | - | - | confirmed (s1) |
| Spike ball hop | ball kills feet within 10 px of its centre (|dx| <= 7 at floor level); 4 px of air clears it | jump | - | 1 | 2/2 | confirmed (s1) |
| Water / pit | feet in a water tile = instant death; pit death below y = 192 | - | - | - | - | confirmed (s1) |

## 2. Hazard rule table

| Tile (glyph, id) | Solid | Trigger | Effect | Evidence |
|---|---|---|---|---|
| Mine `m` (6) | yes (floor) | vertical collision of a player or corpse with feet x inside the tile (every grounded tick, so standing on it lights it as soon as it is re-armed); sword or spike-ball bounce with |vy|>0.3 inside the tile; sword-sword clash on it. NOT: side contact, jumping over, a lying/sliding sword, another mine's blast | fuse thing (type 4) at tile centre; blast 44 ticks after the lighting tick; re-armed at the blast | h02, h04, h08 |
| Spikes `X` ground / `v` hanging (5) | yes | vertical collision of a LIVING player with vy > 0.45 or vy < 0.15 (code; standing gives exactly 0.15, safe) | death (sword drops); ignores invulnerability | h06, h09 |
| Water `W` (0x0e), `w` (0x0f) | no | feet point inside the tile (surface = tile top) | instant death | h07, h20 |
| Pit | - | feet y > 192 (12-tile map) | death | h07 |
| Spike ball `K` (thing type 3) | thing | living, not invulnerable, (feet - ball)^2 <= 100 | death + 2 px/tick push | h08 |
| Waterfall, chandelier, spinny, tentacles | no | none | decoration only | h01, h07 |

Credit for every hazard death: the victim's opponent becomes leader (gets the GO); scores do not change. A double
kill by one blast leaves no leader (h09).

## 3. Mines as movement tech

### 3.1 Timing (s1: h02, h04; s2: h20)
| tick after lighting | 0 | 4 | 12 | 20 | 28 | 36 | 44 |
|---|---|---|---|---|---|---|---|
| event | lit (fuse thing appears, fuse 45) | beep 1 | beep 2 | beep 3 | beep 4 | beep 5 | BLAST + re-armed |
One mine may beep/explode per game tick (global guard): two mines lit on the same tick blow on consecutive ticks.
A lit fuse cannot be cancelled; it keeps running when the room changes.

### 3.2 Blast field (s1 h03, s2 h23)
Push: v += normalize(feet - centre) * 3072 / (d^2 + 512) for d <= 32 px, centre = tile centre, 1 px below
(9.15 px below standing feet level). Kill: d < 24 and not invulnerable. Walls and floors do not shield.
Standing on the ground (h23 S3; identical for standing/ducked and armed/unarmed):

| dx | 18 | 20 | 22 | 24 | 26 | 28 | 30 | 32 |
|---|---|---|---|---|---|---|---|---|
| result | dead | dead | dead | alive | alive | alive | alive | nothing |
| velocity after | 2.82,-1.36 | 2.66,-1.13 | 2.49,-0.94 | 2.45,-0.78 | 2.28,-0.65 | 2.12,-0.54 | 1.96,-0.45 | 0 |
| pushed distance | - | - | - | 20 px | 18 | 17 | 15 | 0 |

### 3.3 The standing mine jump: full 2D tables (h23 S4)
Player placed standing at dx (right of the centre; the left side is the mirror image), mine lit; jump pressed k
ticks before the blast. Cell = apex height after the blast / landing x minus mine centre / landing tick after the
blast. K = killed by the blast. "24/..." = no boost (a plain jump: the player was too high or too far at the blast).

**Policy "none" (no direction at all):**
| dx\k | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 | K | K | K | 48/+0/47 | 49/+0 | 50/+0 | 51/+0 | **52/+0/48** | 51/+0 | 48/+0 | 45/+0 |
| 8 | K | K | K | 47/+13 | 48 | 49 | 50 | 51/+12 | 48 | 24 | 24 |
| 12 | K | K | 44/+20 | 45 | 47 | 48 | 49 | 48 | 24 | 24 | 24 |
| 16 | 38/+27 | 40 | 42 | 44 | 46 | 47/+24 | 24 | 24 | 24 | 24 | 24 |
| 20 | 37 | 39 | 41 | 43/+30 | 24 | 24 | 24 | 24 | 24 | 24 | 24 |
| 24 | 36/+36 | 39/+35 | 24 | 24 | ... | | | | | | |
| 28 | 24 (k 3+) ... k0: 25, k1 28, k2 31 | | | | | | | | | | |
dx 0..7 is standing ON the mine (it would light itself; landing back on it re-lights it: you must step off within
44 ticks of landing).

**Policy "after" (no direction until the blast, then hold away):** best compromise of height and distance.
| dx\k | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 |
|---|---|---|---|---|---|---|---|---|
| 0 | K | 48/+63/47 | 49/+64 | 50/+65 | 51/+65 | **52/+66/49** | 51/+65 | 48/+62 |
| 4 | K | 47/+70 | 48/+70 | 49/+71 | 50/+71 | 51/+72 | 51/+72 | 47/+67 |
| 8 | K | 46/+75 | 47/+75 | 48/+76 | 49/+76 | 50/+76 | 48/+75 | 24 |
| 12 | 43/+79 | 44/+80 | 45/+81 | 47/+81 | 47/+81 | 48/+81 | 24 | 24 |
| 16 | 41/+83 | 43/+84 | 44/+85 | 45/+85 | 24 | 24 | 24 | 24 |
| 20 | 39/+88 | 41/+88 | 24 | ... | | | | |

**Policy "R" (hold away from the jump press on):** lower (40-45) but lands about as far: best +84 (dx 6, k 10),
+86 (dx 10, k 9), +88 (dx 16, k 7), +91 (dx 24-26, k 3-4, apex 29-31).
**Policy "LR" (hold toward the mine until the blast, then away):** apex up to 52 at dx 14-16, k 11, landing +66-68.

Plain jumps for comparison (movement report): standing 23.85 px high, 47.6 px long holding a direction; running
22.95 high, 60.1 long.

**Recipes (measured):**
- **Highest (52 px):** stand on the mine (feet within its tile, or 0-8 px from its centre), no direction, press jump
  on lighting + 33 (= blast - 11). Window for >= 47 px: lighting + 32..+37 (6 ticks) at dx 0-8. Landing lands back on
  the mine: walk off within 44 ticks.
- **High and away (52 px, lands 66 px from the centre):** same, then hold away from the blast tick on.
- **Farthest standing (lands +91 px from the centre):** stand 24-26 px from the centre (one tile beside the mine,
  in the push band), hold away, jump 3-4 ticks before the blast. Travel from the start 65-67 px (plain 47.6).
- **Running arrival on a pre-lit mine** (h22 B; runner at full speed from x 540, mine at 856): every boosted
  jump landed later than plain running (finish at x = 1000: 203-222 ticks against 193). Best apex from a run: 48 px
  (jump 10 ticks before the blast when 14 px short of the centre).

### 3.4 Mines are not sprint tech (h22 B, h23 S1, S2)
- Running through the push band (24-30 px past the centre at the blast): vx 2.52 -> 4.5-4.95 on the blast tick,
  but the blast's vy makes the player airborne and the jump state cuts vx to 2.96 the next tick; lands 8-9 ticks
  later at 2.3. Net: 193 ticks to x 1000 either way (192 at one blast tick). Within 22 px: dead.
- Blast slide: a slide (down held) caught 22-28 px past the centre keeps vx 3.5-4.2 in the slide state, but the
  run to x 1000 still took 198 ticks (plain run 193): the slide had to start too early.
- Two mines lit 0-30 ticks apart, player anywhere between them, every jump tick: best apex 53.1 px (single 52),
  farthest travel 82.5 px. The second blast reaches only bodies within 23 px of floor height, and the first boost
  has already lifted you out of it (h25 M).
- Conclusion: for horizontal speed a mine never beats running. Mines are worth it only for height and gaps.

### 3.5 Postures (h23 S3)
Standing and ducked: identical kill and push (the check is on the feet point). Armed and unarmed: identical.

### 3.6 Mine + wall jumps (h24) **new**
Wall (col 21, face x = 864) directly right of the mine (tile 848-864); the player stands against the wall on the
mine (x 857.5), holds toward the wall throughout, jumps k ticks before the blast, then wall jump i is pressed on the
first tick with vy >= th_i (th grid -2.0..1.0 step 0.5, 343 combos per k).
| wall | max feet height | fastest mount (ticks after the blast) | combos that mount, per k = 7/8/9/10/11/12/13 |
|---|---|---|---|
| 4 tiles (64) | 78.7 | 30 (k 7, th -1.5, 0, -2) | 213/214/91/69/0/121/21 |
| 5 tiles (80) | 90.1 | 48 (k 10, th -1, -2, -2) | 94/105/98/105/105/58/0 |
| 6 tiles (96) | 100.0 | 75 (k 11, th 0, 0, 0) | 0/0/0/0/1/0/0 |
| 7 tiles | 100.0 | never | 0 |
| control, no mine, 4 tiles | 72.0 | 66 ticks from the first jump | - |
| control, no mine, 5 tiles | 72.0 | never | - |
Shafts with the mine at the bottom: 1 wide: 5 tiles mount at blast+42 (~540 combos), 6 tiles at blast+56
(11 combos, k 10-11), 7 never; 2 wide (cols 19-20): same as the single wall (5: blast+48; 6: 1 combo; 7: never).
- **Highest recipe overall: 100 px of feet height** (mine jump k 11 + three wall jumps each pressed at vy >= 0).
- Speed: for a 4-tile wall the mine route costs lighting + 44 + 30 = 74 ticks against 64-66 by wall jumps alone,
  so a mine is only worth it on walls of 5-6 tiles, or when it was lit in advance.

### 3.7 Lying swords launched by blasts (s1 h12)
Lying sword (rest y = 150) at dx from the centre -> launch velocity: dx 0 (0,-6.4); 2 (3.2,-5.4); 8 (4.9,-2.4);
16 (3.9,-1.2); 24 (2.8,-0.9); 30 (2.15,-0.7); 33 none. Lethal at once, dangerous 26-120 ticks, flies up to ~280 px.

## 4. Throwing at mines (h26 T1; h14 never ran, replaced)
Thrower armed, facing the mine at distance L (feet x = centre - L), flat floor, mine on hzD.
- **Run throw** (run 11 ticks, then attack held with right; release on tick 27, h26b):
  | aim | L that lit it (release -> lighting ticks) |
  |---|---|
  | neutral | 170 (+32), 230 (+51), 250 (+60); 20-30: lit at once, thrower dies |
  | up | 200 (+59), 310 (+118) |
  | down | 210 (+71), 280 (+108), 310 (+128), 320 (+139) |
- **Standing throw** (right 1 tick, then right+attack held; release on tick 17):
  | aim | L that lit it (release -> lighting ticks) |
  |---|---|
  | neutral | 140 (+32), 190-200 (+51), 210-220 (+60) |
  | up | 160-170 (+59), 260-270 (+118), 300-310 (+149), 320 (+165) |
  | down | 20 (+0, self-kill), 170-180 (+71), 240 (+108), 260-270 (+128), 280 (+139) |
- **Standing jump + air throw** (release tick 17): neutral 210-220 (+51), 310-320 (+85); up 130 (+47), 230-240
  (+109), 270-280 (+141), 290-300 (+158); down 180-190 (+74), 240-250 (+110), 270 (+130), 280 (+141).
- **Running jump throw** (release 36): neutral 250-260 (+51); up 160-170 (+47), 280, 320; down 60 (+4), 220-230,
  290, 310-320.
- Reading: a sword lights the mine only when one of its bounces lands inside the 16 px tile, so lit distances come
  in bands about 10-20 px wide, several bounces down the floor; the delay release -> blast is 76-209 ticks
  (lighting + 44). The fastest remote detonation measured: standing neutral throw from 140 px, blast 76 ticks
  after release (93 after the press). A thrower 20-60 px away dies in its own blast.

### 4.1 A dummy standing near the mine you light by a throw (h26b T2; dummy unarmed, idle, facing the thrower)
| throw | dummy at mine + dx (negative = between thrower and mine) |
|---|---|
| standing neutral from 190 px | dx -36..-12 and +12..+36: killed by the SWORD itself (ticks 53-81, it skids into the dummy); dx -6..+6: killed by the blast |
| standing up-aim from 160 px | dx -36..-24 and +24..+36: alive (the sword passed over and the blast missed); -18..+6: blast; +12, +18: sword |
- CORRECTION: dummies at dx -6..+6 stand on the mine tile (848-864) and light it themselves at placement, so
  those "blast" cells do not show a throw-lit kill. Valid throw-lit blast kills: the up-lob from 160 px with the
  dummy 12-18 px from the centre on the thrower's side (sword passes over it, lands in the tile, blast kills).
- Reading: against a standing dummy a neutral throw usually kills by itself (the sword skids into it); a lob that
  flies over the dummy and lights the mine behind/under it is the clean "thrown fuse".
- T3 (launcher with a spawned sword against a dummy) hung the game on its first trial (lab problem, twice); the
  session-1 launcher table (3.7) stands.

## 5. Spikes (s1 rules)
- Kill rule: vertical collision with a spike tile while alive and vy > 0.45 (or < 0.15). Drop from rest 0.6 px safe,
  0.8 px kills. Walking, running, sliding, ducking, standing, stabbing, throwing on spikes: safe.
- Jump in place on spikes dies on landing; landing on top of hanging spikes dies.
- Hanging spikes: feet-point collision only; rising under a spike bottom at y = 112 dies when feet y <= 114
  (holding down: 115). A plain jump from 32 px below never reaches them. Side contact harmless.
- Invulnerability does not protect against spikes (contradicts verified_crossgame.md).
- Respawn placement skips spike tiles.


### 5.1 Floor spikes: every way of arriving (h27, map hzG, field x 864-960; armed and unarmed identical)
| arrival | result | landing vy |
|---|---|---|
| run onto them from a standstill 2, 8, 16, 40, 100, 200 px before the edge | safe | - |
| slide across from level floor | safe | - |
| knocked onto them by a kick / up-kick / low kick or punch (attacker 14-32 px away, victim 2-10 px from the edge) | safe (the knock slides along the floor) | - |
| creep off a 16 / 32 / 48 px ledge (1 tap every 6 ticks), or back off it | dead | 2.25 / 3.14 / 3.14 |
| jump in place on them (also holding down, also with an air attack at air tick 20) | dead | 2.65 |
| standing jump onto the field, running jump landing on it | dead | 2.63-2.65 |
| mine blast with the player on the field 23-30 px from the centre (push band) | **dead**: the small hop (apex 1-3 px) lands at vy 0.56-0.94 | 0.56-0.94 |
| same blast on plain floor (control) | alive, pushed 15-20 px | - |
| dummy standing on spikes that copies your jump | dead on landing (tick 37) | - |
- Nothing found lowers a landing below vy 0.45: holding down and air attacks do not change the fall. A fall of
  more than 0.6 px kills, so the only safe arrivals are level ones (walk, run, slide, knock).
- **A mine on a spike field has a 30 px kill radius on the ground** (24 px elsewhere).

### 5.2 Leaving a ledge onto floor spikes (h27b; ledge = raised floor ending at the field edge, run-up 120 px)
| ledge height | run off | slide off | jump off at the edge |
|---|---|---|---|
| 16 px | dead (lands 31 px out, vy 2.25) | dead (23 px out, 2.25) | dead (62 px out, 2.80) |
| 32 px | dead (41, 2.72) | dead (32, 2.76) | dead (70, 2.87) |
| 48 px | dead (50, 2.84) | dead (40, 2.86) | dead (77, 2.90) |
So a ledge of any height above a spike field is a one-way kill unless the field is narrower than the landing
distance (clear it: run-off 16 px ledge needs field < 31 px, jump-off < 62 px).


### 5.3 Hanging spikes over a floor (h28, h28b, map hzE; "clearance" = floor top to spike underside)
| move \ clearance | 16 px (1 tile) | 32 px (2) | 48 px (3) | 64 px (4) |
|---|---|---|---|---|
| run, walk, slide, duck, crawl under | safe | safe | safe | safe |
| standing jump (apex 24) | dead at 16 px | safe | safe | safe |
| running jump taking off under or into the tunnel | dead (takeoffs 10 px before the mouth to inside) | safe | safe | safe |
| running jump taking off 20+ px before the mouth | safe (comes down before / bumps the side) | safe | safe | safe |
| mine jump (apex 48-52) | dead at 16 | dead at 32 | **dead at 48** | safe (49-52) |
| mine push-band hop (2 px) | safe | safe | safe | safe |
| jump + wall jumps against a wall at the tunnel end | dead | dead unless no wall jump is made | dead, except a first wall jump pressed early (vy >= -2) that tops out at 35 | dead (reaches 64), except early first wall jump (35) |
- Collision is the feet point only, so hanging spikes never force a crawl or a slide: running under a 16 px
  clearance is safe. They only forbid rising: the largest safe hop under clearance c is any move whose apex stays
  below about c - 2 px (plain jump 24 needs c >= 32; mine jump 52 needs c >= 64; wall-jump chains need c > 64).
- Design use: a 3-tile (48 px) spike ceiling over a mine is a trap (the mine jump kills); a 4-tile ceiling allows it.

## 6. Water and pits as gaps (h25)
Gap starts right after the mine tile (x 864); far edge 864 + 16w. Success = grounded beyond the far edge alive.
| gap | running jump (window: takeoff x) | slide off then jump | standing mine jump (combos ok / 264) | running over a pre-lit mine (combos ok) |
|---|---|---|---|---|
| water 3 (48 px) | yes, 4 ticks (12..4 px before the edge) | no | 106 | 111 |
| water 4 (64) | **no** | no | 53 (R policy, dx 0-7, k 6-11) | 42 (blast at 140-145, jump 5-15 before) |
| water 5 (80) | no | no | 0 | 0 |
| pit 3 | yes, 10 ticks (12 px before to 10 px past the edge: coyote) | yes (slide at tick 116-124, jump 28-36 later) | 106 | 195 |
| pit 4 (64) | **yes, coyote only**: takeoff 6-10 px past the edge (3 ticks) | no | 53 | 95 |
| pit 5 (80) | no | no | 0 | **3** (blast 148-149, jump 5-6 before; a coyote jump boosted by the blast) |
| pit 6 | no | no | 0 | 0 |
- **Over water there is no coyote time**: the feet enter the water tile on the first air tick after the edge and
  the player dies. So the same gap is one tile harder over water than over a pit.
- Head bounce off a standing body (h25 HB): falling onto a body's head reverses vy to -1.85 at about 10 px above
  the floor, whatever the fall speed (20, 30, 40 px drops). Not yet used for gaps.

## 7. Spike balls (s1)
- Rests at its spawner, never moves by itself on flat ground. Kill: (feet - ball)^2 <= 100 (|dx| <= 7 at floor
  level, none at 4+ px of feet height). Invulnerable players pass through. Players and swords never move it.
- Mine blasts move it hard (dx 0: vy -5.9; dx 10: (4.7,-1.4), rolled ~200 px). It lights mines it bounces on.
- Built-in map 2 (selector 2), rooms 2 and 6: two spike balls spawn above 1-wide holes in the floor and fall onto
  mines two tiles down (template recovered from the binary): a ball/mine machine. Measurement pending (hzF).
- Leaves with the room and is re-spawned fresh at its spawner when the room is re-entered.

## 8. Hazards against a dummy (h32, h33, h35; ring-outs by hits are in verified_unarmed.md 8-9)
### 8.1 Mine chase: you run over a mine, a dummy runs after you
Both start from a standstill on the same tick (map hzD, you at x 700, dummy G px behind, both holding right); you
light the mine on arrival and are 110 px past it at the blast (safe). Dummy killed by the blast (K = tick):
| G (px behind) | 20-80 | 90-120 | 130-220 |
|---|---|---|---|
| unarmed dummy (run 2.52) | alive (already past) | **killed, tick 114** | alive (not there yet) |
| armed dummy (run 2.10) | 40-80 killed (tick 114); 20-30 alive | alive | alive |
Rule: the chaser dies when it is 0-24 px from the centre 44 ticks after you lit it: G = 44 x its speed - (0..24)
plus the speed difference; for an equal-speed chaser 90-120 px, for an armed (slower) chaser 40-80 px.
### 8.2 Blast push into water or a pit (dummy standing in the push band, mine lit by anyone)
| hazard begins at | dummy dx 23-30 | dummy dx 31 |
|---|---|---|
| water 40 px past the centre | drowned 8-13 ticks after the blast | alive |
| pit 40 px past the centre | falls, dies 30-33 ticks after the blast | alive |
| water/pit 56 px past the centre | alive (push is 15-20 px) | alive |
### 8.3 Blast on a spike field (h27 C, h35)
A body standing on spikes 23-30 px from the blast dies when it lands from the push hop, 8-12 ticks after the blast,
for player 0 and player 1 alike (landing vy 0.57-0.70). Drill: light the mine, get out of 24 px; a dummy on the
field within 30 px dies. You must be more than 24 px away (or not on spikes and > 22 px) at the blast: in the
drill (you run left onto the mine at x 976, lighting on tick 33, then reverse) waiting 20 ticks before reversing
killed you; reversing within 10 ticks was safe.


## 8b. Spike balls on built-in map 2: the ball geyser (h36, map hzF = copy of selector 2 room 2)
- Layout: floor at row 6 (top y 96) with 1-tile holes at cols 10 and 21 (x 688-704, 864-880); two tiles below each
  hole a mine (row 8). A spike ball spawns above each hole, falls onto the mine, lights it; the blast throws the
  ball straight up the hole; it falls back and lights the mine again.
- Measured cycle: each mine blows every **89 ticks** forever (blasts at t 65, 154, 243, ... and 80, 169, 258, ...;
  the two holes are 15 ticks apart). The ball stays in its column (x constant) and rises to y 74-134, i.e. at most
  22 px above the floor surface, at a varying height each cycle.
- A player standing beside a hole with its feet 10+ px from the hole centre was never hurt in 900 ticks; at 8 px
  (the hole edge) it died. So the geyser threatens only the hole column and the air up to 22 px above it: a jump
  across the hole is unsafe while the ball is up.
- Spike balls otherwise never move (s1); so far the only motion source is a mine blast.


## 9. Myths and negative results
- Mines give no horizontal speed (3.4). Two staggered mines give no second boost (3.4).
- Holding a direction from the jump press lowers a mine jump to 40-45 px (the player drifts out of the strong part
  of the field before the blast); hold the direction only after the blast.
- Run throws from a standstill do not light mines (they are stabs); see 4.
- Coyote jumps do not exist over water.
- Decorations (chandeliers, spinny, tentacles, waterfalls) are harmless. Invulnerability does not cover spikes or
  water. Walls and floors do not shield a blast. A blast does not light other mines.

## 10. Level-design tables

Floor top y = 144 (row 9) unless said; "mine floor" = the floor row the mine is in. All margins measured.

| Technique | Room must have | Possible when | Margin / window | Evidence |
|---|---|---|---|---|
| Mine high jump | a target whose top is 25-48 px above the mine floor, with no wall face the player can wall-jump off (a floating platform 1 tile thick, or a ledge whose face is under a spike ceiling) | target top <= 48 px above the floor; its near edge may start right at the mine tile's edge | apex 52 (4 px over a 48 px top); 6 jump ticks (lighting +32..+37); 6 run-length ticks in R1 | 3.3, R1 |
| Mine long jump / water 4 | mine as the last floor tile before a 4-tile (64 px) water gap | gap <= 4 tiles | lands 72-84 px past the centre; 53 of 264 standing combos | 6, R3 |
| Coyote pit jump | pit of 4 tiles (64 px), no mine, run-up >= 104 px | pit (not water) | takeoff 6-10 px past the edge, 3 ticks | 6, R4 |
| Mine-boosted coyote | pit of 5 tiles (80 px), mine as the last floor tile, mine lit by the map at a fixed time | run-up from x 540 to the edge 864, mine lit 103-104 ticks after the start | 3 combos (frame-perfect) | 6, R5 |
| Mine wall | wall of 5 tiles (80 px) directly beside the mine | 5 tiles: easy (about 100 of 343 timings per jump tick, jump ticks 7-12 before the blast); 6 tiles: 1 timing; 7: never | max feet height 100 px | 3.6, R2 |
| Mine shaft | 1-wide shaft with the mine at the bottom | 5 tiles: ~540 combos; 6 tiles: 11 combos; 7: never | - | 3.6 |
| Hanging spikes | clearance c above the floor | c = 16: no jump of any kind; c = 32: plain jumps (24) only; c = 48: plain jumps, no mine jumps (48-52 die); c = 64: everything except wall-jump chains | plain jump 8 px under c = 32; mine jump 12 px under c = 64 | 5.3 |
| Hurdle under spikes | 1-tile block under a 32 px clearance | jump takeoff 10-30 px before the block | 20 px of takeoff (about 8 ticks at run speed) | R7 |
| Floor spikes | level entry only (walk, run, slide, knock) | any landing kills; ledges above spikes are one-way kills unless the field is shorter than the landing distance (run-off 16 px ledge lands 31 px out, jump-off 62 px) | - | 5.1, 5.2 |
| Blast radius | mine | kill 24 px (30 px on spikes, by the landing); push 24-31 px -> 15-20 px; nothing at 32 | - | 3.2, 8.3 |
| Push into hazard | water or pit edge 40 px past the mine centre | dummy standing 23-30 px from the centre | 8 px band; edge at 56 px is out of reach | 8.2 |
| Mine chase | mine on the route, chaser behind | chaser 90-120 px behind (same speed) or 40-80 px (armed chaser) | 30-40 px band | 8.1 |
| Ball geyser | 1-tile hole, mine 2 tiles below, spike ball above | cycle 89 ticks; danger only in the hole column up to 22 px above the floor | - | 8b |

## 11. For the mod: room and drill designs

Each room: centre room of a 3-room map (33x12 tiles; outer rooms flat floor), rows listed top to bottom for the
rows that differ from a plain room (rows 0-1 solid ceiling, rows 2-8 empty, rows 9-11 solid floor). Start = player
0 standing unarmed facing right at the given x (tick 1 = first input tick after the countdown); the other player
parked out of play. Times are measured goal ticks: **relaxed** = a clean but unhurried run (named inputs),
**good** = typical in-window inputs, **best** = the minimum found by a sweep. Success tests use only per-player
x, y, vx, vy, grounded (contact flag 01), dead flag and things.

1. **Fifth beep** (mine high jump). Row 6: `.....................@@@@@.......` (platform x 864-944, top y 96); row 9:
   `@@@@@@@@@@@@@@@@@@@@m@@@@@@@@@@@@` (mine x 848-864). Start x 760. Goal: grounded with y <= 96.5.
   Recipe: hold right 39-44 ticks, let go (you glide onto the mine, it lights), press jump 32-36 ticks after the
   lighting (5th beep = +36), hold right from the blast. Times: relaxed **126-130** (run 39 ticks), good **117**
   (run 41-44, jump +33..+34), best **110** (run 42, jump +31). Only path: wall jumps are impossible (no wall
   face), a plain jump reaches 24 px.
2. **Wall of fire** (mine + wall jumps). Col 21 rows 4-8 solid (5-tile wall, top y 64, face x 864); row 9 as
   room 1. Start 760. Goal: grounded, y <= 64.5. Recipe: hold right throughout (you run onto the mine and stop
   against the wall), jump 34 ticks after the lighting, wall jump when vy reaches -1, -2, -2 (i.e. early, early,
   early). Times: relaxed **155-165** (slowest successes), good **138-144**, best **137**. 385 of 750 timing combos
   work. Without the mine a 5-tile wall is impossible (max 72 px).
3. **Water four** (mine long jump). Row 9: `@@@@@@@@@@@@@@@@@@@@mwwww@@@@@@@@` (water x 864-928). Start 760. Goal:
   grounded, x > 928. Recipe: hold right 41-45 ticks, let go on the mine, jump 33-37 ticks after the lighting
   holding right. Times: relaxed **147-149** (run 39 ticks, jump +31..+33), good **133-135**, best **131**
   (run 44, jump +34). A running jump cannot cross 4 tiles of water (no coyote time over water).
4. **Coyote pit**. Cols 21-24 empty rows 9-11 (pit x 864-928), no mine. Start 760. Goal: grounded, x > 928.
   Recipe: hold right, jump on tick 55-57 (6-10 px past the edge). Times: **92 / 91 / 91** (the window is only 3
   ticks, so all clears are within 1 tick). From start 700: 116 / 115 / 114 (4 ticks).
5. **Five-tile leap** (frame-perfect, map-lit mine). Cols 21-25 empty rows 9-11 (pit x 864-944), mine at col 20;
   the map lights the mine (`map.trigger_mine_at`) at tick 103 after the start. Start x 540. Goal: grounded,
   x > 944. Recipe: hold right, jump on tick 142 or 143 (L 103) / 144 (L 104). Times **184 / 183 / 183**; only 3
   combos in 17 x 29 tested. Gold-only room.
6. **Spike carpet**. hzG row 9 `@@@@@@@XXXXXX@@@@@@@@XXXXXXm@@@@@` (spikes x 864-960, mine x 960-976). Start 760,
   goal x >= 1040. Teaches that running over spikes is safe and jumping onto them is not; the mine at the end
   punishes stopping (blast 44 ticks after you cross it). Times: relaxed **167** (40-tick hesitation at the edge),
   good **147** (20-tick hesitation), best **123** (straight run).
7. **Low ceiling hurdle**. hzE: row 6 cols 7-11 `v` (clearance 32 over x 640-720), row 8 col 9 solid (hurdle
   x 672-688). Start x 820 facing left, goal grounded x <= 630. Recipe: jump while running when x is 690-710.
   Times: relaxed **111** (takeoff 690), good **108** (takeoff 692-704), best **101** (takeoff 706-710). The same
   course under a 16 px clearance is impossible (any jump dies).
8. **Mine chase drill** (dummy). hzD, mine col 20. You start at x 700, a dummy running after you G px behind.
   Success: dummy dead, you alive. Measured: the dummy dies on tick 114 for G 90-120 (unarmed chaser) or 40-80
   (armed chaser); you are 110 px past the mine at the blast. Medal axis = the widest G: G is set by the drill, so
   the three "times" are the dummy's start gaps that still work: relaxed 105 (centre of the band), good 95 or 115,
   best 90 / 120 (edges). Kill tick is always 114 here (lighting + 44); NOT measured: a dummy that changes speed.
9. **Push into the drink** (dummy). hzD, mine col 20, water row 9 cols 23-26 (x 896-960). Dummy standing at
   x 879-886 (23-30 px right of the centre). You light the mine by stepping on it from the left and back off left
   at least 24 px. Success: dummy drowned. Measured: the dummy drowns 53-58 ticks after the lighting (blast + 8..13).
   Times from the start for you at x 760 running in then reversing: not measured as a whole; the floor is
   lighting tick + 53 (dx 30) .. + 58 (dx 23).
10. **Spike-field blast** (dummy). hzG, dummy on the spike field 22-30 px left of the mine (x 938-946). You start
    at x 1030 facing left, run onto the mine (lit on tick 33) and reverse. Success: dummy dead, you alive.
    Measured: dummy dies on tick 77 (22 px, blast) or 85-89 (24-30 px, landing). You die if you wait 20 ticks
    before reversing; 0-10 ticks is safe. Times: relaxed 89 (dummy at 30 px), good 85-87, best 77 (dummy at 22 px).
11. **Thrown fuse** (dummy beside a mine, you far away). hzD, mine col 20, dummy standing 12-18 px left of the
    mine centre (x 838-844, off the mine tile so it does not light it itself). You armed, standing 160 px left of
    the centre, facing right. Recipe: hold right 1 tick, then right+attack held, up held on the last 1-5 wind-up
    ticks (up-lob): the sword flies over the dummy and lights the mine; the blast kills the dummy. Measured: blast
    (and dummy death) on tick **120**. Other measured lighting throws (no dummy present): standing neutral from 140
    px -> blast tick 93; run throw (run 11 ticks) from 170 px -> 103; standing neutral from 190 px -> 112; with a
    dummy in the sword's path the neutral throws kill it with the sword instead. So relaxed / good / best =
    120 (lob over the dummy) / 112 / 93 for the blast tick, the last two NOT verified with a dummy present.

How a mod can tell success (all from the official per-player and per-thing data): goal = position box + grounded
flag (rooms 1-7); death of the dummy = its dead flag (8-11); a mine jump = vertical speed jumping by more than 1.5
px/tick upward in one tick while airborne, or the fuse thing (type 4) vanishing; spike/water/pit death = dead flag
with the feet inside the hazard tile / below y 192. Whether Yule's official API lists mine fuse things (type 4)
is NOT verified here; map scripts can light mines (`map.trigger_mine_at`, map_capabilities.md).

## 12. Coverage
| Mechanic | Swept | Not swept |
|---|---|---|
| Mine jump (standing) | dx 0..34 step 2 x k 0..40 x air policy (none, R, after, LR); unarmed; flat (h22, h23) | armed jump grid (band only checked: identical), player 1 |
| Mine jump (running, pre-lit) | blast tick 96..180 x k 0..36 (h22 B) | walking speeds, armed run |
| Push band | dx 18..34 x standing/ducked x armed/unarmed; runner B 144..147; slide S 110..140 x B (h23) | crawl, wall cling in the band |
| Mine + wall jumps | walls 4-7 tiles, shafts 1 and 2 wide 5-7 tiles x k 7..13 x 343 wall-jump thresholds (h24) | walls on the far side of the mine, armed |
| Two mines | 10 positions x 16 delays x 7 k x 2 policies (h25 M) | mines at different heights (platform mines) |
| Gaps | water and pit, 3-6 tiles x running jump (51 ticks) / slide-coyote / standing mine (264) / pre-lit run (697) (h25) | head bounce and wall jumps as crossing aids, armed |
| Throws at mines | L 20..320 step 10 x run/stand/jump/runjump x aim N/U/D (h26, h26b); dummy dx -36..36 for 2 throws | launcher vs dummy (lab hang), throws from above |
| Floor spikes | 6 run-ups, ledges 16/32/48 x run/creep/back/slide/jump-off, jumps (in place, onto, running, holding down, air attack), knocks (3 attacks x 4 gaps x 2 offsets), blast push dx 18..32 (h27, h27b, h35) | wall cling drop (walls report), player 1 arrivals except blast |
| Hanging spikes | clearance 16/32/48/64 x run / standing jump / 17 running-jump takeoffs / mine jump k 8-12 / push hop / wall jumps x 4 thresholds (h28, h28b) | duck jump (no jump from duck exists), armed |
| Spike balls | geyser cycle and side safety on the map-2 room (h36); s1: kill radius, invulnerability, blasts | running jump windows over a resting ball at each speed, balls on ledges (hzC never run) |
| Dummy drills | chase G 20..220 x armed/unarmed; push into water/pit 3 edge distances x dx 23..31; spike-field blast 6 dx x 4 waits (h32, h33) | chasers that change speed, copying dummies other than one jump |

## 13. Open questions and lab notes
- Open: the running-jump window over a resting spike ball at each speed; hzC (balls on ledges, ball over spikes)
  never run; second boost from a mine set in a platform above; head bounce used to cross gaps; whether Yule's
  official API lists mine fuse things (type 4) for mod-side detection.
- Lab: h26 T3 (spawn_sword next to a mine + a dummy) hung the game twice at its first trial; cause not found.
- Lab: `lab.table` cells that end a trial early must leave >= 15 ticks after a blast for landing deaths (my R10
  drill first read "alive" because it stopped 6 ticks too soon; corrected in 8.3).
- LAB ARTIFACT: with player 1 parked inside the ceiling at x 60 and frozen (the movement agents' parking), player 0
  dies with no cause when it moves LEFT past x ~812 (any map; h29_dbg). Rightward runs are unaffected. Leftward
  trials here were redone with player 1 standing at x 1045 instead.
- h26 T1 "run" throws were scripted with right+attack on the same first tick (a stab); redo with a real run.
- h26 T2/T3 (dummy killed by a thrown-lit mine, launcher table) were cut off by the session stop.
- lab.place(x) without y drops from y = 0: under an overhang use from_y. Spawned swords sink 6 px (rest y 150).
- `lab.p().state` is byte 0x78; the real state comes from the function pointer at 0x158 (`C.sn`).
