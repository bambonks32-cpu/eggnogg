# Stage hazards in EGGNOGG+ (measured)

Status: PARTIAL (session stopped). Instance 9. Scripts in
`/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/hazards/` (h01..h14, common.lua,
maps/ hzA hzB hzC made by maps/mk.py, dump/mapdumpN.lua), outputs in `/home/user/eggnogg/.game/inst/9/out/`.
Coordinates: tile 16 px; in the lab envs the centre room spans x 528..1056, floor top y=144, standing feet y=143.85.

## 1. Summary table

| Technique / rule | Effect | Input | Window | Diff | Use (fight/speed) | Status |
|---|---|---|---|---|---|---|
| Mine lighting | mine lights when a grounded body's feet x is inside its tile | walk/run/slide/crawl/land onto it | feet x in [tile x0, x0+16) | 1 | 4/2 | confirmed |
| Mine walk-over | keep moving after lighting: you are >22 px away at the blast | walk or run across | any speed | 1 | 3/3 | confirmed |
| Jump over a mine | never lights it if you do not land on it | run + jump | - | 1 | 3/3 | confirmed |
| Mine push band | 22.5-30.5 px from the blast on the ground: pushed 1.9-2.6 px/tick, alive | stand there | 8 px band | 2 | 2/2 | confirmed |
| Mine jump ("5th beep jump") | step on the mine edge, stop, jump on the 5th beep: 47-51 px high (plain jump 24) | see 6.2 | jump 32..37 ticks after lighting (6 ticks) | 3 | 3/4 | confirmed |
| Mine long jump | same, holding a direction in the air: ~101-113 px of travel | + hold left/right | same | 3 | 2/4 | confirmed |
| Mine wall-climb | mine at the foot of a 3-tile (48 px) wall: mine jump clears it | walk into the wall on the mine, jump 32..36 after lighting, hold toward | 5 ticks | 4 | 2/4 | confirmed |
| Blast sword launcher | a lying sword within 32 px of a blast becomes a lethal projectile (up to 6.4 px/tick, dangerous 26-120 ticks, flies up to ~280 px) | leave/drop a sword near a mine | sword 2-8 px from centre flies farthest | 3 | 3/1 | confirmed (kills sometimes; block possible) |
| Thrown sword lights a far mine | sword bounce (|vy|>0.3) or ching inside the mine tile lights it | throw | table not measured yet | 3 | 4/1 | code + partial (h04 spawned swords) |
| Spike walking | walking/running/sliding/ducking/standing/attacking/throwing on spikes is safe | - | - | 1 | 2/3 | confirmed |
| Spike landing kill | any fall onto spikes with vy > 0.45 kills (a 0.8 px drop is enough) | - | - | - | - | confirmed |
| Hanging spikes | kill only when the feet point rises to within ~2-3 px of their underside | - | - | - | - | confirmed |
| Spike ball hop | ball kills only within ~7 px of feet at floor level; 4 px of air clears it | jump | - | 1 | 2/2 | confirmed |
| Water / pit | feet in a water tile = instant death; pit death below y=192 | - | - | - | - | confirmed |

## 2. Hazard rule table (catalogue, question 1)

| Tile (glyph, id) | Solid | Trigger | Effect | Evidence |
|---|---|---|---|---|
| Mine `m` (6) | yes (floor) | vertical collision of a player or corpse with feet x inside the tile (every grounded tick, so standing on it lights it as soon as it is re-armed); sword or spike ball bounce with |v|>0.3 ("ching") whose point is inside the tile; sword-sword clash on it. NOT: side contact, jumping over, a sword sliding/lying, the blast of another mine | fuse thing (type 4) spawns at tile centre; blast 44 ticks after the lighting tick; then re-armed | h02, h04, h08 |
| Spikes `X` ground and `v` hanging (5) | yes | vertical collision of a LIVING player with vy > 0.45 (falling) or vy < 0.15 (any rising contact) | death (sword drops). Ignores invulnerability (also real respawn invulnerability) | h06, h09 |
| Deep water `W` (0x0e), shallow `w` (0x0f) | no | player feet point inside the tile (surface = tile top) | instant death (drowning, no statue); sword whose point enters it is removed | h07 |
| Pit / bottom of map | - | feet y > 192 (12-tile map) | death; swords removed | h07 |
| Spike ball `K` (thing type 3, spawner tile 0x1c arg 3) | thing | living player, invulnerability 0, distance feet-to-ball^2 <= 100 | death + 2 px/tick push | h08 |
| Waterfall `~` (0x10), chandelier `C`/`c` (8), spinny `A` (0x0b), tentacles `T t s` (0x13) | no | none | decoration only: players walk and jump through, swords fly through (no slowdown, no removal) | h01 tile table, h07 |
| Eggnogg `^`/`E` (9/10), goals `1`/`2` (0x1e) | no | (win / score tiles, not hazards; goal is also liquid for swords) | out of scope | code |

## 3. Mines (question 2)

### 3.1 Timing (h02, h04)
- Lighting tick T = first grounded tick with feet x in [x0, x0+16). Edge: x=575.5 no, 576.5 yes, 591.5 yes, 592.5 no (tile 576..592).
- Fuse thing appears on T (fuse 45, already 44 at the end of T). Pips (sound_pip) when fuse%8==0: T+4, T+12, T+20, T+28, T+36.
  Blast on T+44 (with a pip). Lighting from a fall: lit on the landing tick (fall h=2: t6, h=80: t37).
- One mine may pip/explode per game tick (global guard 0x541EFC): two mines lit on the same tick blow on ticks 45 and 46.
- A mine re-arms at its blast: a body standing on it (or landing back on it) lights it again at once.
- A lit fuse cannot be cancelled: it keeps running when the room changes and blows in the inactive room (h10 E2,
  h11), killing/pushing corpses there; the mine is usable again afterwards.
- Visible cue not studied (mine_action draw code reads tile arg); audible cue = pips above.

### 3.2 Blast geometry (h03, h12)
- Centre = tile centre x, tile centre y + 1 (9.15 px below standing feet). Distance measured to the feet point.
- Kill: d < 24 and invulnerability 0. Push: d <= 32, v += normalize(d)*3072/(d^2+512) (5.0 at the feet-level centre,
  2.0 at the edge); applies also to invulnerable players, corpses, swords (+ vy -0.5) and spike balls.
- Standing: killed |dx| <= 22; pushed at 22.5..30.5 (vx 2.58..1.93, vy -0.86..-0.45), apex only 1-3 px, slides ~10 px.
- Directly above: killed below 15 px feet height (14.5 dies, 15.0 lives), pushed up to 22.5 px height (vy -2.65..-1.88).
- Field table (h03 "blast field"): kill wedge shrinks with height: h=0 |dx|<=22, h=8 |dx|<=14, h=12 |dx|<=10, h>=16 none.
- Walls and floors do NOT block: a player under a 1-tile platform mine is killed with feet up to 23 px below the
  centre (y<=128 for centre 105); a player behind a 3-tile wall at dx 24.5-30 is pushed (h12 A, B).
- Ducking does not matter (point-based); invulnerability (poked 0x7C) prevents the kill only.
- Credit: victim's opponent becomes leader; two players killed by one blast -> leader set then cleared after ~13
  ticks (no GO); scores unchanged (h09 B).

### 3.3 Mine timing table (lighting -> events)
| tick after lighting | 0 | 4 | 12 | 20 | 28 | 36 | 44 |
|---|---|---|---|---|---|---|---|
| event | lit (fuse thing) | pip 1 | pip 2 | pip 3 | pip 4 | pip 5 | BLAST + re-armed |

### 3.4 Mine jump table (h03, h13; plain jump apex 23.85 px)
Jump pressed k ticks before the blast while standing dx from the centre (h03, no direction; "K" died):
| dx \ jump ticks before blast | 13-16 | 10-12 | 8-9 | 6-7 | <=5 |
|---|---|---|---|---|---|
| +-6..9 | 46-51 | 50-51 | 48-50 | 46-47 / K | K |
| +-12..15 | 24-47 | 45-49 | 41-45 | K | K |
| +-18..21 | 24 | 24-45 | 40-44 | 35-38 | K |
| +-24..27 | 24 | 24 | 24-39 | 31-36 | 24-31 |
(dx 0..3 the same heights but you land back on the re-armed mine; crossgame measured 48-52 at d=0.)

Human recipe (h13, map hzA): stand 4 px left of the mine tile, hold toward it 3 ticks (you stop with the feet just
inside the edge, dx=-8, it lights), wait, jump J ticks after lighting:
| J | <=31 | 32 | 33 | 34 | 35 | 36 | 37 | >=38 |
|---|---|---|---|---|---|---|---|---|
| no direction | 24 (lands back, relights) | 48 | 51 | 50 | 49 | 48 | 47 | killed |
| holding right (away) | 24 (J31: 46) | 47 | 48 | 48 | 48 | 48 | 47 | killed |
| holding left (over the mine) | 24 | 24 | 24 | 32 | 32 | 41 | 41 | killed (J38: 41) |
= "jump on the 5th beep (T+36), up to 4 ticks early or 1 tick late". Horizontal: holding a direction in the air after
the blast travels 101-113 px (plain running jump about 88 px, not measured here).
Wall climb (hzA, mine against a 48 px wall): start 936-940, hold toward the wall 12 ticks, jump J=32..36, hold toward:
clears the wall (apex 48-52); J=37 fails, J>=38 dies.

### 3.5 Swords launched by blasts (h12 C)
Lying sword (rest y=150, 6 px below feet level) at dx from centre -> launch v: dx 0 (0,-6.4); 2 (3.2,-5.4); 8 (4.9,-2.4);
16 (3.9,-1.2); 24 (2.8,-0.9); 30 (2.15,-0.7); 33 none. All have the danger timer 0, so they are lethal at once,
dangerous 26-120 ticks, travel up to ~280 px (dx 2-8). Vs an armed player guarding mid facing the sword at 36-96 px:
killed in 3 of 15 cases (low sliding swords get under the guard), others blocked or missed (h12 C2).

### 3.6 Triggers measured (h04): walk/run from any distance, from either side, backing in, sliding, crawling (down+dir),
landing from any height (2..80 px), jumping in place on it, corpse sliding/landing on it, sword falling on it from
1 px at rest or faster, sword clash/bounce on it, spike ball dropped on it (h08) -> all light it, for p0 and p1 alike.
Not lit: 1-tick tap that does not enter the tile, jumping over, a ball rolling (stopped by friction before it),
another mine's blast, sword bouncing 2 px outside the tile.

## 4. Spikes (question 3; h06, h09)
- Kill rule: vertical collision with tile id 5 while alive and vy > 0.45 or vy < 0.15. A2 sweep: vy 0.00-0.45 safe,
  0.50+ kills. From rest: drop 0.6 px safe, 0.8 px kills. Feet x decides: falling 16 px at x 687 safe, 688 dies; 735 dies, 736 safe.
- Safe: walking/running across (both sides, backing), standing 120 ticks, ducking, sliding onto them, stab, throw.
- Deadly: jump in place on spikes (dies on landing), landing on top of hanging spikes (same tile), any fall.
- Walking onto spikes then jumping and landing beyond them is safe if you land off the tiles.
- Hanging spikes: tile collision is the feet point only (body above the feet never collides). Rising with vy=-1
  dies only when feet y <= 114 under a spike bottom at 112 (holding down: 115). A jump from a floor 32 px below never
  reaches them. Side contact with a hanging block at body height: harmless (9 heights tested).
- Invulnerability does not help (poked 15, and real respawn invulnerability 15/5/1/0: all die). CONTRADICTS
  verified_crossgame.md ("invulnerability also covers spikes": they only ran across, which is safe anyway).
- Respawn placement avoids spike tiles (respawned at 680/744 next to spikes 688..736, h11). A respawn drops 16 px
  (vy 2.0 -> 2.9, lands after 7 ticks), so a spawn over spikes would kill; none observed.
- Corpse on spikes: bounces, nothing happens. Swords bounce on spikes like floor.
- Not tested yet: hzC map (spike tunnel 16 px gap, spikes on platforms, ball falling on spikes), walking off a real
  ledge onto spikes (only simulated falls), wall jumping into spikes.

## 5. Spike ball (question 4; h08, h09, h11)
- Rests at the spawner (hazards env: 1016, 149.98), never moves by itself (200 ticks).
- Kill: living, invulnerability 0, (player feet - ball)^2 <= 100. On the floor that is |dx| <= 7; feet 2 px up |dx| <= 5;
  feet 4+ px up: never. Walking into it dies at dx -7.5.
- Invulnerable players pass through it without moving it (no push either way). Respawn-invulnerable player standing on
  it: survives while invulnerable, dies the tick invulnerability ends if still overlapping.
- Swords fly through it (no interaction). Players do not push it.
- Mine blasts push it hard: dx 0 -> vy -5.9; dx 10 -> (4.7,-1.4) and it rolled ~200 px (a moving killer); 34 -> none.
- It lights mines when it bounces onto one (dropped from 1..40 px, lit). Rolling at vx 2 stopped before reaching the mine.
- Leaves with the room (freed when its room is not active) and is re-spawned fresh at its spawner when the room is
  re-entered (moved ball at 960 came back at 1016, h11).

## 6. Water, waterfalls, pits (questions 5, 6; h07 on map hzB)
- Death when the feet point is inside a `w` or `W` tile, i.e. the surface is the tile top (y=144 for a floor-row tile).
  Placed at x=559 (floor tile) safe, 561 (water tile) dies on the first tick. Walking, sliding, falling, jumping short:
  all die at the edge. Shallow and deep water behave the same for players. No way to survive found (no invulnerability
  effect: respawned player dies too).
- Swords entering water are removed (surface crossing). Waterfalls do nothing to players or swords.
- Pit: alive at y=189.24, dead at 192.39: kill line y > 192 (map height), 34 ticks after walking off floor level.
- Credit: drowning/pit: victim's opponent becomes leader, scores unchanged.

## 7. Credit (question 7)
Every hazard death goes through player_die: the victim's opponent gets the GO (leader), scores do not change (score
only at round end). Double kill by one blast: no leader. Dying on purpose hands the GO to the opponent.

## 8. Built-in maps (question 8)
Full ASCII of every room: `lab/hazards/builtin_maps_ascii.txt` (X = both spike kinds). Summary (selector: rooms):
- 0 (11 rooms): room 1/9 tentacles over a full row of deep water W at the bottom (row 11); room 2/8 three mines in
  a floor at row 6 (x cols 8,16,24); room 3/7 spinny tiles and 4 single ground spikes in 1-wide pits; centre room 5 a
  chandelier only.
- 1 (7 rooms): spikes along every ceiling (rows 0-1) and edges of the end rooms; room 1/5 four pairs of mines at the
  bottom of 2-wide shafts; rooms 2-4 large shallow-water pools, waterfalls, spike ceilings; sword spawners.
- 2 (9 rooms): water everywhere (pools in the floor, bottom rows), waterfalls, room 2/6 two mines with spawners above,
  centre room 4 two chandeliers.
- 3 (11 rooms): rooms 1/9 three mines + 2 spikes, room 2/8 water bottom row, rooms 3/7 one mine, rooms 4/6 ledges of
  ground spikes (row 7) and 2 mines at row 10.
- 4 (1 room, goal map): 5 chandeliers, 16 mines, goals, platforms.
Spawner args (sword vs spike ball) not read yet: open.

## 9. Myths and negative results
- Chandeliers, spinny tiles, tentacles, waterfalls are harmless decoration.
- Invulnerability does not protect against spikes or water (only mines and spike balls).
- Walls and floors do not shield a blast. A mine blast does not light neighbouring mines.
- Walking across a mine does not kill if you keep going. Jump height is fixed (held = tapped = 23.85 px).
- Spike balls cannot be pushed by players, invulnerable or not; swords pass through them.

## 10. Challenge ideas
- "Fifth beep": light a mine, jump on the 5th beep, land on a 3-tile ledge (only reachable by mine jump).
- "Mine sprint": cross a corridor of 6 mines in under N ticks without dying (keep moving).
- "Wall of fire": climb a 48 px wall with the mine at its foot.
- "Spike carpet": cross a spike field that has a 1-tile step down in the middle (must not drop: jump over the step).
- "Ball hop": jump 5 spike balls on flat ground; then one launched by a mine.
- "Launcher": drop your sword next to a mine and have the blast throw it into a target dummy.
- "Overhang": run under hanging spikes and jump between them (jumps are safe 32 px below them).

## 11. Coverage
- Mines: arrival methods x p0/p1 swept on flat ground (hazards env); blast field 2D (dx -34..34, h 0..48); invuln;
  platform/wall shielding; mine jump grids (dx -30..30 x jump tick 20..45; recipes x direction). Not done: armed vs
  unarmed comparison, real respawn vs blast (lab attempt broken, see open), throw-to-mine table, chains.
- Spikes: drop heights, vy threshold, edges, ground arrivals x p0/p1, invuln, hanging head height. Flat env only.
- Water/pit/decor: hzB only, p0/p1.
- Ball: kill radius 2D, invuln, swords, mines, blast, room cycle.

## 12. Open questions and lab problems
- NOT TESTED YET: throw-to-detonate table (script h14_throwmine.lua written, never run); hzC map (spike tunnel,
  balls on ledges/over spikes); pushing/baiting the opponent into hazards; sword bouncing off a spike ball (swords pass
  through, so likely impossible); blast-assisted pit crossing; chain of mines via flung corpses; spawner args in the
  built-in maps; visible mine cue.
- Lab: lab.place(x) without y drops from y=0, so under an overhang it puts you ON TOP (use from_y). Spawned swords at
  y=143.85 sink 6 px (rest y is 150). Blast vs a really respawned player gave no push at all in h10 C2 (unexplained;
  maybe the guard 0x541EFC or the respawn state), use poked invulnerability results instead.
