# Verified: picking up swords and re-arming (EGGNOGG+ lab)

Status: COMPLETE (session 2)

Session 1: instance 8 (scripts p01..p70). Session 2: instance 9 (scripts p71..p80). Scripts are in
`<scratch>/lab/pickups/` (shared helpers in `common.lua`), maps in `<scratch>/lab/pickups/maps/`, demos in
`<scratch>/lab/pickups/tech/` (`run_all.sh`). Outputs: `/home/user/eggnogg/.game/inst/8/out/` (session 1) and
`/home/user/eggnogg/.game/inst/9/out/` (session 2; copies of runs that share a script name across maps are kept as
`<scratch>/lab/pickups/*.out`). `<scratch>` = `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad`.
Maps: `pkenv` (session 1: corner, tunnels, step, platform, pit, water, spikes, mine), `box9` (closed room, walls at
x 544 / 1040, ceiling 112 px above the floor), `fuse3/4/5` (open-top room, 3/4/5 tiles of water then a mine), `rooms9`
(five flat rooms with `*` tiles, swords) and `rooms9k` (same, karate). Other features were drawn at runtime by writing
tile ids through `map_coord_tile` 0x434b30 (the walls agent's trick; solid 1, empty 20).
Everything below is measured unless marked **code only**. Ticks at 60/s; "press" = the attack press of a throw.
Lab note: `lab.reset()` does not restore the second RNG (0x496DA0); `C.reset` pokes it back to 12345.

## 1. Summary table

| Technique | Effect | Input | Window | Diff | Use fight/speed | Status |
|---|---|---|---|---|---|---|
| Duck pickup | take a sword lying within 13 px below the feet | standing, down + jump, no left/right | duck's first tick only; armed that tick | 1 | 5/3 | confirmed |
| Slide pickup | take a sword on any slide/crawl tick, no speed loss | run 5+ ticks, down + jump | every slide tick; reach 10-11.5 px ahead | 2 | 5/5 | confirmed |
| Air catch | jumper takes a flying (not lying) sword within 9 px below the feet | be in the jump state (also hanging, wall jump, wall kick) | takeoff tick to the last airborne tick (not the landing tick) | 3 | 4/2 | confirmed |
| Catch-and-throw (volley) | catch at tick c -> air throw wind-up c+1, release c+16 | attack held from c-1, c or c+1 | press on c+1 or earlier (from c-1) | 3 | 4/2 | confirmed (corrects session 1) |
| Slide catch of a throw | an unarmed player sliding INTO a neutral / D1 / D2 throw takes it | run at the thrower, slide | 200 px: slide on any tick 2..40 of the run (N, D2) | 2 | 5/1 | confirmed (200 px only) |
| Reload cycle | throw, slide pickup, throw: 55 ticks between releases | spare swords <= 24 px apart, run route | steady 55 (16-24 px), 55-58 (32 px) | 3 | 3/4 | confirmed |
| Jump-out re-arm | after a slide or duck pickup, jump at the first free tick and air-throw: 1 tick faster than running | slide: down off by slide tick 14, jump slide tick 18 | 1 tick | 3 | 2/2 | confirmed |
| Boomerang (wall return) | catch your own rebound in the air | see 3.7 tables | bands 2-16 ticks | 3 | 3/3 | confirmed |
| Boomerang re-throw | catch high enough to throw again: 31-43 ticks between releases | D1/D2 at 26-28 px, jump10 N at 32 px, U1 at 64-72 px | 2-17 ticks | 4 | 3/3 | 2 throws confirmed; 3+ unverified (3.8) |
| Buffered landing duck | down held, jump re-pressed in the last 4 air ticks -> duck pickup at landing +5 | down + jump | landing -4..+2 | 2 | 2/2 | confirmed |
| Hitstop re-arm | a duck pressed during the kill freeze fires at its end (K+7) | down + jump | K+1..K+7 all give K+7 | 1 | 3/2 | confirmed |
| Death-drop steal | take the sword a dying player drops | jump at once / duck from tick 21 | see 3.10 | 1 | 4/1 | confirmed |
| Disarm and steal | after a punch / kick / air kick the sword flies 54 px toward the attacker | attacker jumps (k 11-60) or ducks | victim never gets it back | 2 | 5/1 | confirmed |
| Fuse shot | a throw lights a mine across water | per-aim distance bands (3.11) | 2-12 px wide | 4 | 2/1 | confirmed |
| Fountain catch | catch a mine-launched sword in the air | - | never (0 of ~15,000 trials) | - | - | does not work |
| API arm/disarm/place | official `apply_sword_snapshot` sets has_sword, moves and creates swords | mod call | - | - | mod | confirmed |

## 2. Shared rules (code try_pickup, measured)
- The sword must be strictly below the feet line (sword.y > feet.y); distance feet-to-sword <= 13.0 px (duck, slide)
  or <= 9.0 px (air), both inclusive. Lying swords rest at feet + 6.08, so a duck or slide reaches +-11.4 px.
- The air catch never takes a lying sword (byte +2 = -2). `*` swords and death drops lie at once or after landing.
- No pickup while armed: an armed player runs, slides, stabs or throws over a lying sword without moving it (p60).
- Moving dangerous swords (speed^2 > 0.5, harmless timer 0) are skipped when sign(sword.vx - player.vx) ==
  sign(player.vx). A player standing still (vx 0) therefore never catches a lethal sword falling straight down (vx 0).
- Order: players move, then run their logic (pickup) in slot order (P0 first), then swords move. A sword is tested where
  it ended the previous tick. **Ties go to P0** (3.1).
- Mirror (p71): P1's duck radius map (251 cells), air radius map (117 cells) and duck->stab timing are identical to P0's.

## 3. Techniques

### 3.1 Races for one sword (p60 session 1 output, p71_race@flat)
- Duck race, sword lying at 790, P0 at 790-a, P1 at 790+b (a, b = 2..13 px), P1 ducks o ticks after P0:
  - same tick (o = 0): **P0 wins whenever it is in reach (a <= 11)**, on either side of the sword (swapped sides: same);
    P1 wins only when P0 is out of reach (a >= 12).
  - P1 one or two ticks earlier (o = -1, -2): P1 wins whenever in reach; one or two ticks later: P0 wins.
  So the earlier duck wins, and P0 wins exact ties: slot order, not position.
- Air race (falling harmless sword between two jumpers): P0 wins at sx 786-790 for every offset; P1 only when the sword
  falls on its side (792-794) and it jumped at the same tick or later (the earlier jumper is higher and misses).
- Crawl race from +-60 px, symmetric: P0 armed at tick 104 for every start offset -3..+3 of P1 (the two crawlers meet
  and stop 12 px apart with the sword between them, both in reach: P0 takes it).
- Stab vs a duck-picker (p60): an armed P0 at 20-40 px always kills the re-armed ducker (it cannot block while ducking:
  K for every stab tick 1..30 once the duck is done); at 50 px the stab does not reach.
- Mixed duck-vs-slide (p71): inconclusive (script set-up blocked the slider); not retested.
- Mod detection: has_sword 0->1 for one player while the loose sword disappears; for a tie compare the tick of the
  duck/slide state entry.

### 3.2 Duck pickup (session 1, p10; p72)
- Recipe: stand unarmed, idle (stance timer > 4). Down + jump on the same tick, or jump while down is held. Do not hold
  left/right (that is a run). Armed on the press tick (the duck's first tick only).
- Duck lock 15 ticks. Attack tapped on duck ticks 7..16 -> stab on tick 16 (17 -> 17, 18 -> 18); ticks 1..6 are lost.
- **Fastest throw after a duck pickup (p72):** right held any time from tick 2 to 17 and attack pressed on tick 18 ->
  wind-up 18, **release 33**. Down must be released by tick 15 (down held to 16: release 34; to 17: 35). Attack 7..17 is a
  stab. **Jump route:** jump pressed on tick 16 (the first free tick; presses 2..15 are lost) and attack on 17 -> air
  throw, **release 32**. Down held past tick 5 still allows the jump on 16.
- Fleche after a duck pickup: attack tapped on tick 18 with right held = throw wind-up feint -> fleche at 18+6 (the
  feint rule of verified_things 2.1).

### 3.3 Slide pickup (session 1, p20; p72)
- Run 5+ ticks (|vx| > 1), down held + jump. Every slide and crawl tick picks up; the vx trace is identical with and
  without the sword (no speed loss). Reach 10.2..11.5 px ahead.
- **The pickup does not change the slide lock** (p72 1d): with or without a sword, holding right, the first run tick
  is slide tick 19 (down released by tick 13), later if down is held longer.
- **Fastest throw after a slide (p72, slide on tick 21, sword taken on 24):** right held, attack pressed on slide tick
  20 -> wind-up that tick, release slide tick 35 (tick 56). Attack on slide ticks 6..19 = a stab (session 1: the stab
  lunges at vx 4.29). Releasing down early (anywhere from slide tick 1 to 14) does not make it earlier.
- **Attack held from before the pickup never throws**: a held attack is not a press. You need a new press.
- **Jump route:** release down by slide tick 14, jump on slide tick 18 (earlier presses are lost; down held 3 ticks too
  long delays it), attack the next tick -> air throw release at slide tick 34: **one tick faster** than running.
- Sliding off a ledge ends the slide (session 1). On a block top, a slide from an 8-tick run-up stopped before swords
  at edge-2..-20 and only a sword 30 px back was taken by the crawl (p78): slide early enough.

### 3.4 Air catch (session 1, p30, p32; p72, p78)
- Radius 9 below the feet. Active on every jump-state tick from takeoff to the **last airborne tick**; the landing tick
  itself does not catch (p78: sword checked on tick 31..36 caught, 37 = landing not).
- Also active while **hanging on a wall, during a wall jump, and during a flat wall kick** (p78 wall: a floating sword 4 px
  under the feet is caught for every tick k -8..20 around the hang / wall jump, -8..13 around the kick).
- **Correction to session 1:** pressing attack on the tick before the catch or on the catch tick does NOT always ruin it.
  At jump tick 22 (falling), attack held from catch-1 or catch gave the catch and an air throw wind-up on catch+1,
  release catch+16 (p72). Session 1's failure (attack on ticks 30..41 of P0's jump) was an air kick started before the
  sword arrived. Rule: the catch works if the sword arrives before the attack turns into a kick; safest is attack on
  catch+1 (wind-up catch+1, release catch+16; +2 -> release +17 ...).
- Not during stun (p78: a duck pressed at stun+1..40 never armed the punched player; the sword lay 3 px ahead).

### 3.5 Catching an opponent's throw, by phase (p32 session 1; p77 catch by phase)
P1 runs left 1 tick and throws (press 2, release 17) at unarmed P0 D px away; P0 jumps at tick k (none / holding toward /
holding away). Codes: r = P0 rising at the catch, f = falling, b = the sword had already bounced on the floor, t = the
sword near the top of its arc (|vy| < 0.4).

| P1 throw, D | jump in place | jump toward | jump away |
|---|---|---|---|
| N 100 | 5-6f, 8-9f, 35-36r | 1-2f, 33-36r | none |
| N 150 | 17-21 fb(t), 51-52 rb | 6-11f, 51-52 rb | none |
| N 200 | 34-39 fbt, 69 rbt | 18-23 fbt, 69 rbt | none |
| N 250 | none | 36-40 fbt | none |
| U1 200 | 38-46f, 51-57r | 40-42f, 43-55r | none |
| U1 250 | 43-49 fb, 78 rb | 38-42f, 77-78 rb | none |
| U1 300 | 61-67 fb(t), 92-94 rbt | 44-53 fb, 91-94 rbt | none |
| U2 300 | 67-72f, 81-85r | 79r, 95r | none |
| D2 100 | 10-14 fb, 44-46 rb | 1-4 fbt, 44-46 rb | 31-36 fbt |
| D2 150 | 33-39 fbt, 67-68 rbt | 12-16 fb, 67-68 rbt | none |
| D2 200 | none | 36-42 fbt | none |
| D 150 | 55-58f, 59-61r, 75r | none | none |
| D 200 | 66-77 fb(t), 95-97 rb | 52-55f, 93-97 rb | 92-95 fb |
| D 250 | 94-105 fb(t) | 72-84 fb(t) | none |
| D 300 | none | 97-107 fbt | none |
| U1 100-150, U2 100-250, D 100, N 300, D2 250-300 | none | none | none |

- Catching **after a floor bounce** is the common case at 150 px and more (b cells), and the sword is then slow and near
  the top of its little hop (t). Catching a lob at its top in flight: U1 at 200 px (f/r without b).
- Jumping **away** only catches slow bounced lobs that overtake you (D2 100, D 200).
- **Slide catch (p78):** unarmed P0 runs at P1 (200 px) and slides on tick k. N: caught for every k 2..40 (catch tick
  44-61, the sooner the later you slide); D2: k 1..40 caught; D1: k 17..40; D (lob): k 1-5, 7-8 only (the lob lands
  behind otherwise). k 1 with N/D1/D2 = killed. A slide is the most forgiving catch measured: a 39-tick window.
- Armed defenders against throws (block, jump-forward reflect): see verified_things 2.10 (not redone).
- Volley (catch and throw back): catch c -> release c+16 (3.4). Session 1: P0 caught at 41, released 57, P1 dead at 75.
- Mod detection: P0 has_sword 0->1 in state jump (air catch) or duck with slide flag (slide catch) while a type-2 thing
  with |v| > 0.7 disappears.

### 3.6 Re-arm cycles: RELOAD (p73_reload@flat)
Bot: throw (right + attack held, released at press+15), the thrown sword is removed at release (stands for "hit an egg"),
run right, slide when the next lying sword is <= trigger px ahead, then throw again as early as possible. Best
parameters per spacing (gaps between consecutive releases; the first gap includes the start from standing):

| spacing | slide + run throw | slide + jump throw | duck + run | duck + jump |
|---|---|---|---|---|
| 16 px | 59, **55, 55, 55** (4 swords: 224 ticks release 1->5) | (bot failed) | (bot failed) | (bot failed) |
| 24 px | 63, 55, 55, 55 (228) | 58, 59, 59, 59 | - | - |
| 32 px (2 tiles) | 65, 55, 58, 55 (233) | 58, 59, 59, 59 | - | - |
| 48 px (3 tiles) | 62, 61, 62, 60 (245) | 60, 65, 64, 64 | 70, 72, 72, 71 | 70, 74, 74, 73 |
| 64 px (4 tiles) | 59, 72, 65, 67 (263) | 60, 73, 69, 69 | 70, 79, 78, 78 | 70, 81, 80, 80 |
| 96 px (6 tiles) | 61, 83, 78 | 58, 88, 81 | 70, 92, 91 | 69, 94, 93 |
| 128 px (8 tiles) | 62, 96, 90 | 60, 99, 94 | 70, 106, 105 | 69, 108, 107 |

- **One spare sword ahead of a standing thrower** (single re-arm): 16 or 24 px ahead: 55 ticks (run route) / **54**
  (jump route); 32 px: 58/57; 40 px: 59/58; 56 px: 65/64.
- **The RELOAD claim "55 ticks from one throw to the next" holds** for swords 16-24 px apart (and 32 px with luck),
  in steady state, with the run route. The jump route wins a single re-arm by 1 tick but loses 4 ticks per cycle in a
  chain (the air throw's landing delays the next slide). Where the cycle is 55: 15 ticks of throw recovery + 5 ticks of
  run (slide needs a run older than 4 ticks) + 35 (slide start to release).
- The fastest re-arm of all is the volley (catch c, release c+16) or the boomerang re-throw (3.8: 35 ticks between
  releases), both from the air.
- Mod detection: count the ticks between consecutive "has_sword 1->0 while state 4" events; the slide pickup is
  has_sword 0->1 while state is duck (3) with a slide speed |vx| > 1.

### 3.7 Boomerang: catching your own sword off a wall (p74_boom on box9; throws report 2.7)
Thrower facing the right wall, d = feet-to-wall at the press (16 px steps). Free flight: wall contact tick after the press,
tick and height where the sword comes back past the thrower ("back@ h"), and the idle outcome. Then the jump-press ticks
k (after the press) that catch it, standing still ("none") or holding toward the wall after the release. Only bands
whose catch is >= 3 px above the floor allow a re-throw from the same jump (3.8).

**Jump presses during the throw state are buffered**: any press on press+21..+30 fires on press+30 (the first free
tick), so a printed band "k21-30" is one timing, not ten.

| throw | d where the idle thrower is killed by its own rebound | catch bands (none / toward), selected |
|---|---|---|
| stand N | 32-80 (dies +32..+78) | d48: 41-44 / 36-38; d64: 21-30 (fires +30), 56-58 / 45-46; d80: 43-47, 76-78 / 51-52; d96-128: none / 21-30, 36-38, 44-46 (walk into it); 144+: nothing |
| stand U1 | 80-128 | d64: 37-46 / -; d80: 36-43, 65-70; d96: 49-61, 81-83 / 36-48; d112: 64-75, 98-101; d128: 84-96; d144-192: - / 45-51 ... 66-69 |
| stand U2 | 112, 144, 160 | d96: 83-86; d112: 63-74, 92-98; d128: 85-99, 107-111; d144: 100-107, 125-129; d176-192: - / 64-75 |
| stand U3 | 128, 176, 192 | d128: 85-96, 110-117; d144: 101-127 |
| stand U (ceiling 112) | 64, 96, 112 | d48: 43-60 (caught 19 px up); d64: 41-77; d80: 116-122; d96-144: - / 39-55, 44-53, 57-77, 68-78 |
| stand D1 | 32 | d32: 34-35 / 33-34 (caught on the takeoff tick); d48: - / 42-43; 64+: none |
| stand D2 | 32, 48 | d32: 35-38 / 33-35; d48: 21-31, 54-57 / 42-43; d64-112: - / 50-51, 21-31, 38-41, 72-75 |
| stand D3 | 48, 64 | d32: 21-32, 45; d48: 21-32, 49-54 / 21-38; d64: 40-53, 74-78; 96-192: - / 36-42 ... 106-109 |
| stand D (lob) | 64, 80 | d48: 65-68 (20 px up); d64: 49-71, 83-87; d80: 78-97, 107-113; d112-192: - / 49-54 ... 83-87 |
| run N | 32-80 | d48: 40-43 / 36-37; d64: 55-57 / 45; d80: 41-47, 74-75; d112-144: - / 35-37, 43-45, 75 |
| run U1 | 80-144 | d80: 36-40, 58-62; d96: 43-56, 77-79 / 36-46; ... d192: - / 63-68 |
| run D2 / run D | 32-48 / 64-96 | D2 d32: 34-37 / 32-35; D d64: 49-62, 73-81; D d112: - / 50-65 |
| jump2 N (attack on jump tick 2) | 64-112 | d64: 52-57 / 25-36; d80: 37-49, 69-71; d96: 53-60, 85-88; d128-192: - / 42-48 ... 67-71 |
| jump10 N | 32-80 | **d32: 21-32 / 21-31 (12 ticks, caught 9 px up)**; d64: 21-38, 62-64; d96-176: - / 21-33 ... 94-95 |
| jump2 U1 / jump10 U1 | 96-160 / 64-96 | jump10 U1 d48: 21-37 (23 px up) |
| jump2 D2 / jump10 D2 | 32-64 / - | jump2 D2 d32: 25-34 (both holds); jump10 D2 d32: 21-33 |

Full rows (every d from 32 to 192, back tick and height, rest position, an example catch) are in
`/home/user/eggnogg/.game/inst/9/out/p74_boom.txt`. Facts:
- **Your own rebound kills you** whenever it comes back lethal at body height: no owner protection (all "dies" cells).
- The rebound of a neutral throw comes back 0-6 px above the floor (skimming), U1/U2/U3 come back high (2-104 px) when
  the wall is close, D lobs come back 36-43 px up from 32-48 px walls.
- Catch bands are 2-16 ticks wide and come in pairs (an early jump that falls onto the sword, a late one whose rising
  feet pass over it), as for enemy throws. Holding toward the wall after the release catches far rebounds that stop
  short of a standing thrower (d 96-192).
- **Design claim BOOMERANG/ONE SWORD "jump 32 to 39 ticks after the press, wall 70 px away, throw again from the same
  jump":** the catch part matches the throws report (d70 standing neutral, jump +32..39); but presses +32..+39 at d64-80
  catch the sword only 2 px above the floor on the last airborne tick, so **the re-throw from the same jump fails**
  (the attack lands on the landing tick = stab). See 3.8 for the re-throw windows that do work.
- Ceiling 112 px (box9): a full U throw from 48 px comes back 60 px up and is caught 19 px up (k 43-60), then
  re-thrown (release +85).

### 3.8 Boomerang re-throw and loops (p79_boom2 on box9)
Same room as 3.7 (box9), d in 2-px steps; jump press k after the attack press, then attack on the tick after the
catch. R = caught and a second release followed; c = caught but no second throw (landed first, the attack became a
stab). "h" = catch height above the floor; "G" = caught on the last air tick at floor level (the second throw still left,
but as a ground throw after landing). Gap = ticks between the two releases.

| throw | d (px) | k with re-throw (none / toward the wall) | best gap | catch h |
|---|---|---|---|---|
| stand D1 | 26-28 | 21-31 / 21-31 (all buffered to +30) | **31** | 0 G |
| stand D1 | 30-48 | 34-35 ... 47-50 / 33-34 ... 42-43 | 34-43 | 0 G |
| stand D2 | 26-28 | 21-31 / 21-31 | **33** | 5 |
| stand D2 | 30-44 | 32-35 ... 51-53 / 31-33 ... 40-42 | 34-42 | 3-5 |
| jump10 N | 32-34 | 21-32 / 21-31 | **35** | 9 |
| jump10 N | 36-44 | 34-37 ... 43-44 / 32-34 ... 38-39 | 36-40 | 3-7 |
| jump2 D2 | 30-48 | 25-34 ... 47-50 / 25-37 ... 38-40 | 37-44 | 5-13 |
| stand N | 40-56 | 33-36 ... 49-50 / 31-34 ... 41-43 | 36-43 | 3-7 |
| stand N | 58-96 | late bands 53-78 / 43-58 | 44-58 | 0 G (54-57 at 82-90: h3) |
| **stand N d70-72** | 70 | **32-39 catch only (c)**; 65-66 R / 48-49 R | 49 | 0 G |
| stand U1 | 64-72 | 36-52 (one band, none only) | 59-64 | **18-23** |

- jump2 D2 at d24-28 printed R for every k 16-75: a measuring artefact (the sword bounces between thrower and wall), not a
  usable result.
- **Loops (3+ throws from one sword):** a bot repeating "jump at release + (k-15)" got only 2 releases in every set-up
  (stand D1/D2 d32, jump10 N d32, stand N d48): after the second throw the thrower is at a new distance/height and the
  third catch was not found. Two throws per jump cycle are proven; a sustained loop is **not verified**.
- Air catches high enough for a true air re-throw: jump10 N d32 (9 px), D2 (5 px), jump2 D2 (5-13 px), stand U1 d64-72
  (18-23 px, the most forgiving: 11-17 ticks wide).

### 3.9 Ground and environment cases (session 1 p40/p41 on pkenv; p78 with runtime tiles)
- Corner, tunnels 1 and 2 tiles high, foot of a step, platforms, pit edge, water, spikes: as session 1 (duck works next
  to walls and in tunnels; a sword over a pit or in water is gone; swords rest on spikes and can be taken there).
- **Ledge edge (p78):** a sword dropped onto a block's top edge stays on top when its x is 1..10 px inside the edge and
  falls to the floor when x >= the edge (contact point is the sword's x; no partial overhang). A player on the block
  ducks it from feet x edge-13..edge-1.
- **One-tile pillar:** a sword lying on a 16-px pillar top is taken by a player standing on the pillar (feet 0..14 px
  from its left edge); never from the floor beside it. Hopping onto the pillar over it never takes it (lying).
- **Through thin walls/floors: never.** A 1-tile wall between player and sword (player 7 px from the face, sword 1 or
  4 px behind the far face): no pickup. Player on a 1-tile platform with the sword on the floor below: no.
- Landing: see 3.12. Hanging/wall jump: air catch active (3.4).

### 3.10 Losing the sword and re-arming (session 1 p70; p77)
- Death drop: at the hand, vy -0.75, random vx about +-0.5, harmless 120 ticks; rests 42 ticks later at -8..+33 px.
  An unarmed opponent 12 px away steals it by jumping at k 1..42 or ducking at k 21..60.
- **Where a disarmed sword goes (p77, P0 or P1 as attacker: identical):**

| disarm | disarm tick | sword launch (toward attacker = negative) | lies at | lies at x |
|---|---|---|---|---|
| press disarm (armed, bind 16 px, up t1, attack t4) | 4 | (+0.25, -1.96), harmless 120 | t103 | victim **+23** (behind the victim) |
| punch (unarmed, 22 px) | 4 | (-0.75, -1.46) | t83-89 | victim **-54** (past the attacker) |
| standing kick (30 px) | 7 | (-0.75, -1.46) | t86 | victim -54 |
| air kick (44 px, jump t1, attack t15) | 33 | (-0.75, -1.46) | t112 | victim -54 |

- **Who gets it (p77, responses at tick k 1..90):** the victim never re-armed after any disarm (jump in place, toward,
  away, duck). The attacker: press disarm -> the armed attacker cannot pick up (it ducks from k 5 on: nothing to take,
  it is already armed; the 'duck k5-90' cell only means it stays armed); punch -> attacker jumps at k 11-35 (in place),
  11-34 (toward the sword), 11-36 (away) or ducks at k 44; kick -> jump k 17-60, duck k 47-67; air kick -> jump k 28-46
  (away: 28-50, 61, 66-77). The disarmed sword is harmless for 120 ticks, so catching it in the air is safe.
- Run kick (6-tick run from 40 px) did not disarm in this set-up (session 1: it disarms at 10, 22-38 px).
- A second sword when you already hold one: you cannot carry, push or move it (armed run, slide, stab, kick, a thrown
  sword through it: p60). It just lies there.

### 3.11 Swords and hazards: THE FUSE and THE FOUNTAIN (p76 on fuse3/4/5, p76b)
- Water: a sword whose y goes below the surface is deleted (session 1, throws report). Floor-skimming throws (stand N,
  D1, D2, run N) never cross water.
- **Fuse bands** (distance from the mine centre to the thrower's feet at the press, open-top room, 2 px steps; the
  same for 3, 4 and 5 tiles of water as long as the bounce point is beyond the water):

| throw | direct bands (width) | lighting tick after the press |
|---|---|---|
| stand U1 | 234-240 (8 px) | +74 |
| stand D3 | 136-142 (8) | +63 |
| stand D (lob) | 168-178 (12) | +86 |
| run U1 / run D | 250-256 (8) / 184-192 (10) | +74 / +86 |
| jump2 N (attack on jump tick 2) | 194-200 (8) | +63 |
| jump10 N | 106-108 (4) | +41 |
| jump10 D2 / jump2 D2 | 172-174 (4) / 156 (2) | +71 / +64 |
| stand N, D1, D2, run N | never | - |

  High lobs (stand U2, U3, U, jump2 U1) give wider bands (18-54 px) only because they rebound off the room's far wall
  onto the mine (lighting +150..+280); they move with the wall. **Design claim "bands of 10 to 20 px": the direct bands are
  2-12 px wide** (8 px typical): say "one 8-px spot per aim".
- **Fountain cycle is not 144 ticks.** A sword dropped on a mine is relaunched forever, but the period depends on the
  ceiling (p76b, 3000 ticks each): open top: irregular 62-231 (launch vy -1.8 .. -7.2, up to 270 px high); ceiling
  128 px: alternating 107 / 65; 112: 97-101 with a 62-64 every third; 96: 87-90 / 97-102; 80: 81 / 104-110;
  64: 71-74 / 107-121; 48: 65-66 / 82-85. The throws report's 141-147 came from a spawned sword in its box room.
- **Catching the fountain sword in the air: never** (0 of about 15,000 jumps: 3 ceilings x 3 holds x 7 start distances x
  240 jump ticks). The rising sword (6 px/tick) is never caught; the falling one is lethal (timer 0) and kills when it
  passes within +-4 px of an unarmed jumper's x; a player standing still is skipped by the catch rule (vx 0).
  **THE FOUNTAIN as written cannot work.** Alternative: slide through the fuse (3.11b) below.
- **Slide through the fuse to grab the relaunched sword (p80 on fuse3): never armed** in 186 trials (from both sides,
  run start lit+0..60, slide 8/12/16 ticks after the run start). Cause not found (the sword is airborne/lethal while
  over the mine, and a sliding player only takes swords strictly below the feet). Treat as not possible.
- Mine blast on lying swords (session 1, hazards report 3.7): 12-30 px from the centre they fly at 2.2-4.8 px/tick,
  lethal.

### 3.12 Pickups during other systems (p78, p72)
- **Landing:** down held and jump re-pressed 0-4 ticks before landing (or on landing +0..+2) -> a duck on landing that
  takes a sword at the landing spot at **landing +5** (tick 42 for a jump that lands on 37). Presses 5+ ticks before
  landing are lost. Without the re-press nothing happens. Same with right held.
- **Hitstop:** P0's throw kills P1 at tick K; a duck pressed on K+1..K+7 next to a spare sword arms P0 at K+7 (the end
  of the kill freeze; buffered), later presses at once. Pressed at K-2..K: nothing.
- **Throw follow-through:** after a standing throw (release 17) a duck pressed on release+1..+10 is lost; +11..+16 all
  give the duck pickup at tick 37 (throw state ends at press+30, then the duck needs stance timer > 4).
- **Stun:** no pickup at all while stunned (duck pressed stun+1..40: nothing within 80 ticks).
- **Room-entry freeze:** not tested directly (code: a frozen thing skips its update, so no pickup).
- During a fleche or any armed move: no pickup (armed).

### 3.13 Room changes, respawns and `*` tiles (p75, p75b on rooms9 / rooms9k; session 1 p50)
- `*` tile: an ordinary lying sword spawned at the tile centre when the room is set up (y 150 on a floor at 144). Same
  pickup rules as any lying sword: duck from +-11, slide, no air catch. A thrown sword passes through it without moving it.
- **Death and respawn in the same room:** loose swords stay exactly where they lie; `*` swords that were taken do not
  come back; each death of an armed player adds its drop. The respawner is armed only if loose swords + armed players
  (itself counted) <= 4 (e.g. 2 `*` swords + a drop + armed P1 + itself = 5 -> unarmed).
- **Room change (leader crosses the exit):** all loose swords of the old room are deleted (including a sword lying 24 px
  before the edge), and the new room's `*` swords spawn. A dead opponent comes back in the new room at leader x + 160
  (here on top of a `*` sword), armed on a swords map. **The unarmed leader stays unarmed** (no free sword).
- **Coming back** into a room (P1 became leader and ran back): its `*` swords are spawned again (refilled), the room
  just left loses its swords.
- A carried sword persists through any room change.
- **Map mode:** swords map: both start armed, respawn armed (count rule). Karate map: both start unarmed, respawn
  unarmed, and `*` tiles still spawn swords.

### 3.14 Inventions (part E)
- Slide catch of an enemy throw (3.5): new, forgiving, practical.
- Jump-out re-arm (3.2, 3.3): 1 tick.
- Boomerang re-throw loops (3.8).
- Hitstop-buffered duck (3.12).
- Attack out of a slide: a pickup during a slide does not cancel the slide lock; the attack out of it is the lunging
  stab at slide tick 16 (session 1) or the throw at slide tick 20.
- **Relay (throw ahead, slide-pick it up, carry on; p80):** armed plain run 200/300/400 px = 106/153/201 ticks, unarmed
  90/130/169. Relay 300 px: best 163 (slower than just running armed); 400 px: 199 (2 ticks faster, U1 throw at the
  start, re-armed exactly at the line). Not worth it as a speed tech; running unarmed is 15-20% faster than armed.
- Not possible: pickup through a 1-tile wall or floor; pickup while armed; two pickups on one tick by one player (one
  sword at a time; the second stays); a sword stuck in a wall (swords never stick); pickup during stun.
- Not tested: juggling two swords, throwing up and catching as a stall, zero-distance throw into a wall caught by the
  thrower (the throws report: a wall 12 px ahead kills the thrower on the release tick for every aim that hits it).

## 4. Frame data: from pickup to action

| pickup | armed at | first stab | first throw release | fastest | first fleche |
|---|---|---|---|---|---|
| duck (standing) | press tick (1) | 16 (attack 7..16) | 33 (right by 17, attack 18) | **32** (jump 16, attack 17) | 24 (feint of the 18 press) |
| slide (from slide start s) | first tick in reach | s+16 (attack s+6..s+16), lunging | s+35 (attack s+20) | **s+34** (jump s+18, attack s+19) | s+26 |
| air catch at c | c | - (air: attack = throw) | c+16 (attack on c-1..c+1) | c+16 | - |
| landing duck | landing +5 | landing +20 | landing +37 | | |
| after a kill (hitstop) | K+7 | | | | |
| death respawn | +120 (armed only if the count allows) | | | | |

## 5. For the mod (official API only)
- **Detection** (per player x, y, vx, vy, state id, state timer, has_sword, command bits; loose swords' positions and
  velocities): duck pickup = has_sword 0->1 on the tick state becomes 3 (duck) with |vx| < 1; slide pickup = has_sword
  0->1 while state 3 and |vx| > 1 (or during the crawl); air catch = has_sword 0->1 while state 0 and not grounded, and a
  loose sword with |v| > 0 vanished; boomerang = the vanished sword was released by the same player (remember the
  release tick: has_sword 1->0 in state 4) and its vx sign flipped (wall); volley / re-throw = state 4 entered the tick
  after the catch while airborne; slide catch = has_sword 0->1 in state 3 while the vanished sword was moving;
  fuse = a type-4 thing appears in `mod.game.entities` (blast 44 ticks later); race winner = who flipped first.
- **Swords in a room from the first tick:** (a) `*` tiles: work in swords and karate maps; a lying sword at the tile
  centre (y = floor + 6); they come back every time the room is entered, never on a death in the room. (b) The official
  `mod.game.apply_sword_snapshot(t)` (a gameplay mutation, refused online): takes `{p0_has_sword, p1_has_sword,
  swords = {{slot, x, y, prev_x, prev_y, vx, vy, room_index, state_id, flags, head_blob, motion_blob, action_blob,
  state_blob, tail_blob}, ...}}`. Every active sword NOT listed is deleted, so always start from
  `mod.game.sword_snapshot()`. Moving an existing sword (same slot, new x/prev_x) works fully (picked up there).
  A clone into a free slot (all blobs copied) and a minimal entry (slot, x, y only) were both picked up; the coordinator
  reports that a sword made from nothing is never drawn, so clone an existing one instead. A clone keeps the lying byte
  (-2) in its blobs: given a velocity it flies but is harmless (did not kill P1 at 4 px/tick) until that byte is cleared.
  (c) A second player dropping one: possible (death drop / disarm), not practical.
  Map scripts (`map.lua`) can only change x, y, vx, vy of a sword touching a sensor (doc, not tested).
- **After a death and respawn in the same room:** swords are as they were plus the death drop; nothing resets. A mod that
  restarts rooms must restore swords itself (apply_sword_snapshot or a room re-entry).
- **Loadout:** swords map = armed at start and on respawn (count rule <= 4), karate = unarmed. `apply_sword_snapshot`
  with `p0_has_sword = true/false` changes it at once (an API-armed player stabs and kills; an API-disarmed one kicks).

## 6. Room designs with measured numbers
Tiles 16 px. `@` rock, `o` egg (16-px target), `g` cup, `>` start, `X` spikes, `m` mine, `w` water, `*` sword.

Ticks are from the first input; "line" = fastest measured, "slow" = an easy line for a first clear.

**BOOMERANG** (box9 room; wall 2 tiles ahead, ceiling 7 tiles)
```
@@@@@@@@@@@@
@          @
@ o        @     egg 5 tiles up the wall side (hit by the second throw)
@          @
@ >  .  .  @     > start 32 px (2 tiles) from the right wall
@@@@@@@@@@@@
```
Line: jump, attack on jump tick 10 (neutral) -> release 26, jump again k21-32 after the press (one timing, buffered to
+30), catch 9 px up, attack next tick -> second release **61 (gap 35)**. Slow: stand at 64-72 px, throw U1, jump k36-46,
catch 18-23 px up, re-throw: gap 59-64. The claimed "70 px, jump +32..39" catches but **cannot** re-throw (use k48-49
holding toward the wall, gap 49, or k65-66 standing, a ground throw). A third throw from one sword is unverified.

**RELOAD** (flat, 4 spare swords 1 tile apart, 4 eggs ahead)
```
 >    *  *  *  *         o  o  o  o
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
```
Line: throw at once (release 17), run, slide over each `*`, throw: 55 ticks per cycle after the first (59-63);
release 1 -> 5 = **224 ticks, last release about 241**. 2-tile spacing: 233. Slow (duck pickups): ~70-72 per cycle,
about 300 ticks. Detectable: has_sword 0->1 in duck state with |vx|>1.

**THE FUSE** (open top, 4 tiles of water then a mine; any 3-5 tiles behaves the same)
```
                        
 >..........wwwwm         marks: D3 spot 136-142 px from the mine centre,
@@@@@@@@@@@@@@@@@@        jump10 N spot 106-108, stand D spot 168-178
```
Line: stand on the D3 spot, throw down-3: mine lit **press +63**, blast +107. Fastest: jump10 neutral from 106-108 px,
lit +41 (4-px spot, hard). Slow: lob (stand D) from 168-178 px (12-px spot), lit +86. Spots are 2-12 px wide: draw a
mark on the floor. Detection: a type-4 entity appears in `mod.game.entities(false,false)` (blast 44 ticks later).

**THE FOUNTAIN** cannot work as written (period not 144, sword never catchable in the air, slide-through never arms).
Alternatives: (a) a ceiling of 112 px over the mine makes the relaunch near-regular (97-101 ticks, a 62-64 every
third) -> use it as a timed hazard or a "wait for the gap" corridor, not a pickup; (b) give the sword through a `*`
tile beside the mine and let the mine be the target of a FUSE shot.

**ONE SWORD** (one sword for the whole room, wall-return play)
Neutral rebounds skim the floor (0-6 px) and die in any water, so build on stand U1 from 64-72 px of a wall: catch
18-23 px up (k36-46, 11-tick band), re-throw gap 59-64; two throws ~ 17 + 64 = **81 ticks**; a third from the same
sword is unverified. Slow fallback: let it lie and duck/slide-pick (55-70 per cycle).

## 7. Myths and negative results
- A held attack never becomes a throw on pickup: a new press is needed.
- A duck held next to a sword does not pick it up later; jumping over a lying sword never takes it.
- The landing tick does not air-catch; a stunned player cannot pick up.
- No pickup through a 1-tile wall or floor; no pickup while armed; an armed player cannot move a lying sword.
- The pickup does not shorten the slide lock or the duck lock.
- The victim of a disarm never got its sword back in 90 ticks with any response.
- The fountain sword cannot be caught in the air; the fountain period is not 144 (depends on the ceiling).
- Fuse bands are 2-12 px wide, not 10-20 (wider only with a wall rebound).
- Re-throw "from the same jump" after the d70 wall return does not work (caught 2 px up on the last air tick).

## 8. Challenge ideas
- Reload: 4 swords 1 tile apart, 4 eggs: par 224 ticks release 1 -> 5 (gold), 240 silver.
- Slide catch: an AI throws from 200 px; slide into it (39-tick window), then volley it back.
- Boomerang loop: wall 2 tiles away, keep the sword in the air for 5 re-throws (D1 or jump-tick-10 neutral).
- Disarm and steal: air kick an armed dummy, catch its sword (jump 28-46 ticks after your jump).
- Hitstop reload: kill with a throw and duck into a spare sword on the kill freeze (armed K+7).
- Fuse: light a mine across 4 tiles of water from a marked spot (8-px spots per aim).

## 9. Coverage
| mechanic | swept | not swept |
|---|---|---|
| duck / slide / air radius | full maps, P0 and P1, both facings | other surfaces than floor (ledge, pillar spot checks only) |
| post-pickup timings | release-of-down 21..45, attack 22..60, jump 16..50 (slide); right 2..18, attack 2..30, jump 2..20 (duck); attack c-2..c+5 (air) | from crawl, from a running duck |
| races | positions 2..13 px x offsets -2..+2 (duck), air, crawl | duck vs slide (failed set-up) |
| reload | spacings 16-128, 2 methods x 2 routes, trigger 0..60, down release 2..20 | real eggs, pits between swords |
| boomerang | 22 throw types x d 32..192 x k 16..130 x 2 holds; re-throw in 3.8 | ceilings other than 112, walls behind targets |
| enemy throws | 5 aims x 5 distances x 110 k x 3 holds; slide catch 4 aims x 40 k at 200 px | other distances for the slide catch, wall-jump catches |
| hazards | fuse 17 throws x 2-px positions x 3 water widths; fountain 7 ceilings; catch 15k trials | spikes, spike ball with swords |
| disarms | 4 disarms x 2 attacker slots x 4 responses x 90 k | reversal disarm, disarm next to walls / pits |
| rooms / API | respawn, leader entry armed/unarmed, return, karate; apply_sword_snapshot arm/disarm/move/clone/minimal | room-entry freeze pickup |

Demos: `<scratch>/lab/pickups/tech/run_all.sh` runs 11 demos on instance 9: **11 WORKS, 0 FAILS** (duck pickup, slide
throw 56, volley c+16, slide catch, boomerang re-throw gap 35, hitstop duck K+7, landing duck 42, API move/disarm, fuse
D3 +63, disarm steal, room refill).

## 10. Open questions
- Duck-vs-slide race (p71 set-up blocked the slider).
- Slide catch at distances other than 200 px and against P1 as the catcher.
- Fountain alternative timings on other ceilings.
- Juggling two swords; throw-up stall.
- Third throw in a boomerang loop; slide through a lit fuse (never armed, cause unknown).

## 11. Addendum (2026-12-16): the reload on the spot and the duck-flat throw

Measured afterwards with the Arcade's own harness (official API only) while building the
room HIGH AND LOW; scripts, outputs and full tables in `research/lab/aim/` (`NOTES.md`).
R = the tick a thrown sword leaves; one more sword lies at the thrower's feet.

- **Reload on the spot.** The throw state lasts until R+14, and a duck is refused until
  R+19: the first tick a pickup can happen is R+20. Down + jump pressed from R+11 to R+19
  and held is taken on R+20 (the jump press is kept 9 more ticks; down has to be held when
  it fires). A two-tick tap before R+19 picks up nothing and comes out as a jump. The next
  sword leaves 33 ticks after a press on R+19: 52 ticks from throw to throw (section 3's
  55 ticks is the slide route over swords lying 16 to 24 px apart).
- **Duck-flat throw (new).** A throw with no aim made straight after a duck pickup leaves
  at (4.000, +0.020) px a tick instead of (3.966, -0.971): dead level, sinking from the
  first tick, 5 to 7 px lower over its whole flight. The cause is the duck (the same after
  a lob and after a high throw; the duck leaves the aim low). It is gone when the throw
  comes long after the duck (300 ticks: the usual vector), after a jump in between
  (3.972, -0.862) or two ticks of up in the stance (3.968, -0.941). One tick of up on
  tick 9 of the wind-up gives the usual flat throw back (3.967, -0.953); on ticks 10 to 14
  it rises more with every tick (to 3.930, -1.419); on tick 15 it does nothing. Full up
  and full down, held through the wind-up, are not changed by the duck.
- Not measured: the same after a slide pickup or an air catch, and how long after the duck
  the aim is back in the middle (between 33 and 300 ticks).
