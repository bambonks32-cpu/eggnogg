# Verified: spawns, respawn rules, spawn camping, leader and room rules

Status: **complete for this session** (two sessions, instance 5). Every number below comes from a script that ran in the real
game through the lab unless it is marked **code only**.

- Scripts: `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/spawns/` (`s01`..`s10`,
  engine `camp.lua`, maps in `maps/`), outputs in `/home/user/eggnogg/.game/inst/5/out/<script>[@ENV].txt`.
- Demo scripts (one per technique, each prints `... WORKS` or `FAILED`; all 12 print WORKS):
  `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/spawns/tech/` (`t01`..`t12`;
  runners `tech_flat.lua` (ENV=flat), `tech_rooms.lua` (MAP=maps/rooms), `tech_pits.lua` (ENV=pits), `tech_hazards.lua` (ENV=hazards)).
- Running log: `.../lab/spawns/NOTES.md`.

Words used in this report:
- **leader**: the player with the GO arrow (the last one to kill). **victim / respawner**: the other player, coming back.
- **appearance tick** (r = 0): the first tick on which the respawner is alive again. "+n" or "r = n" means n ticks after it.
- **spot**: the x where the respawner appears (always the centre of a 16-px tile column).
- **tile boundary**: an x divisible by 16 (in these maps tile columns start at multiples of 16).
- **exit edge**: the room edge the leader runs toward (right edge 1056 of the middle room for P0, left edge 528 for P1).
- **camper**: the leader waiting for the victim to come back. **bot camper**: a scripted camper that reacts every tick
  (frame-perfect); **human recipe**: fixed inputs at fixed ticks, no reaction.
- Guard heights: high = hold up, mid = nothing, low = hold down. A stab is blocked only by a guard at the same height
  (sword agent; confirmed again here in s05 A).
- Outcome codes in tables: K victim killed (at every spot tested), k killed at some spots, X camper died, x camper died at
  some spots, T mixed, `.` nobody died within the window.

## Spawn-camping manual (for a human player)

What decides everything: the victim comes back **126 ticks (2.1 s) after a kill**, **64-96 px ahead of you** (or **32-48 px
behind you** when you stand near the exit), lands 7 ticks later and **cannot be hurt for 15 ticks**. It can attack you during
those 15 ticks. Only your x position on the appearance tick matters.

The three best setups (flat floor, you armed, victim armed):

1. **Exit-edge camp (one exact spot, 40 px behind you).** Stand on a tile boundary between 56 and 72 px before the exit
   (x = 992 or 1008 in a 528..1056 room; mirror for P1). The victim always appears **40 px behind you**. Face back toward it
   and stab **high** (up+attack; low also works against a mid guard) **any time from +5 to +30** (pre-turned: from +0): a
   passive victim dies at +16 (presses +5..+10) or 11 ticks after the press. Window **26 ticks**: easy.
   *What beats it:* the victim attacking as soon as it lands (+7) kills you while it is still invulnerable; holding away
   (drifting back toward its own goal), running away, jumping, and copying your guard height. **Better version:** back off to
   48 px or more while it is invulnerable, then step in and stab high (low if it guards high) once 4 or fewer invulnerable
   ticks remain: this beats the landing attack too (bot: 15 of 24 victim behaviours killed, camper never killed except by
   a held-attack throw and two counter-stab behaviours).
2. **Two-spot throw.** Stand still on a tile boundary (x % 16 = 0) away from the exit: the victim appears exactly 72 or 88 px
   ahead (50/50). On the appearance tick hold toward; from +6 hold toward+attack for 19 ticks (a running throw). The sword
   kills a passive victim **at either spot** (+32 / +36). Start of the hold: **+6 to +20** (window 15 ticks, kill +32..+43).
   *What beats it:* high guard (hold up), duck, holding attack (throw stance), drifting away.
3. **Two-spot high fleche.** Same stance; hold toward+up from the appearance tick and tap attack at **+18 to +30**: kills a
   passive victim at both spots (+30..+40); it also kills a low guard and a landing stab. *What beats it:* a high guard
   (blocks the high fleche), the hop (hold up), holding away / running away, holding attack, and running at you (trade).

Golden rules for both sides:
- **Victim:** never stand still. The guaranteed escapes against every camper we tested are: **hold away from the camper** (from
  the appearance tick), **run away** after landing, and **copy the camper's guard height every tick** (needs reflexes). Against
  a camper who is within 43 px when you land, **stab on the landing tick (+7)**: you are invulnerable until +15 and it kills him.
- **Camper:** never stand within stab reach (43 px) of the landing spot during ticks +7..+15; you cannot hurt the victim before
  +15 anyway (a stab pressed up to about 8-10 ticks early still lands at +15/+16).
- Unarmed victims (the 3rd kill of an armed camper brings the victim back unarmed, see 6) are easy: the bot camper kills
  24/24 behaviours ahead and 20/24 behind (only runners escape).

## Summary table

| Technique / rule | Effect | Input | Window | Diff | Use (fight/speed) | Status |
|---|---|---|---|---|---|---|
| Respawn timer | back 126 ticks after a real kill (120 + 6 freeze) | - | exact | - | 5/4 | confirmed |
| Spawn placement | 64-96 px ahead of the leader, tile-column centre, 16 px up | leader x | 3 spots (2 on a tile boundary) | 2 | 5/3 | confirmed |
| Two-spot stance | leader on x%16==0: spot +72 or +88 | stand still | exact px | 3 | 4/1 | confirmed (t01) |
| Behind rule / exit-edge camp | spot 32-48 px behind; on a tile boundary exactly 40 behind | stand within 72 px of the exit | 72 always / 72-104 mix | 2 | 5/4 | confirmed (t02) |
| Respawn invulnerability | 15 ticks; lands +7; first death +15/+16 | - | exact | - | 5/2 | confirmed |
| Early stab into invulnerability | a stab pressed 8-10 ticks before invulnerability ends still kills | stab | inv <= 8 (gap 20) / <= 10 (gap 30) | 2 | 4/1 | confirmed (s05 D) |
| Victim landing counter | victim stabs on landing (+7) and kills a camper within 40 px while invulnerable | attack at +7 | +7..+14 | 2 | 5/1 | confirmed (t04) |
| Back-off punish (camper) | keep >= 48 px until inv <= 4, then stab opposite to the guard | movement + stab | see 3.4 | 4 | 5/1 | confirmed (t04) |
| Mirror-guard escape (victim) | copy the camper's guard height: never killed by the bot | up/down | every tick | 4 | 4/1 | confirmed (t05) |
| Run-away escape (victim) | hold away from the camper: never killed in the behind setup | hold away | from +0 | 1 | 4/2 | confirmed |
| Two-spot throw camp | running throw covers both spots | toward, toward+attack from +6..+20 | 15 ticks | 2 | 4/1 | confirmed (t11) |
| Two-spot high fleche | toward+up, tap attack +18..+30 | 13 ticks | 2 | 3/1 | confirmed (s06b) |
| Seed picks the spot (mod) | `set_rng_seed(S)` before tick D+126 chooses offset and surface | mod | 1 tick | - | mod | confirmed (t03) |
| Hazard / pit funnel | spawn slides to the first safe floor after a pit or hazard: 1 spot | stand before the hazard | 25-64 px of leader x | 2 | 3/1 | confirmed (t08) |
| Pit-edge self-kill | at the funnel spot the victim's own stab lunge or a step toward drops it into the pit | - | - | 1 | 3/1 | confirmed (s06f) |
| Spike-ball spawn kill | spawn beside a spike ball dies at +15 | leader x=988 in ENV hazards | 20/20 | 2 | 4/1 | confirmed (t10) |
| Room-entry spawn | opponent put at column centre of (leader x + 160), frozen 30, then 15 invulnerable | cross the edge | always | 1 | 5/5 | confirmed (t06) |
| Earliest kill after entry | +45 (stab pressed +34..+42 from 30-40 px) | stab | 9 ticks | 4 | 3/4 | confirmed (s07b F) |
| Throw-and-hop room run | throw on entry, hop the respawn: next room at +263 (empty room 250) | see 5.4 | jump +182..+196 | 3 | 1/5 | confirmed (t12) |
| Leader heal on entry | +25 HP when entering a room (capped 100) | - | - | - | 2/1 | confirmed (s07 A3) |
| Living-loser warp | a living loser more than 184 px behind the leader is teleported 64-96 ahead | - | 180 no / 184 yes | - | 3/3 | confirmed (s07 D) |
| Armed respawn limit | back unarmed when loose swords + armed players (incl. respawner) > 4 | kill | 3rd kill (armed camper) / 4th (unarmed) | 1 | 4/1 | confirmed (t07) |
| Round start | inputs ignored while countdown > 0; held buttons fire on the first live tick; taps are lost | hold | exact | 1 | 3/2 | confirmed (t09) |
| Double KO | both back after 120 ticks at the start spots (centre +-32), no leader | - | - | - | 3/1 | confirmed (s07 E) |

## 1. Respawn timing and placement (measured in session 1; re-verified where noted)

### 1.1 Timing (s03_rule A)
- `lab.kill(1)` (scripted): back at tick 120, invulnerable 15, lands +7, first hittable +15.
- Real kills (standing stab on an unarmed victim, gaps 12-40; throws at 80/120/160 px): **back exactly 126 ticks after the death
  tick** (death tick = first tick the victim is dead). 126 = 120 + the 6-tick world freeze of a kill. Re-verified with a stab in
  s09 C (D=6, R=132, 24/24 trials) and t03.
- An airborne corpse that lands within the 120 ticks does not delay the respawn (drops up to 80 px tested).

### 1.2 Where (s02, s03, s09)
- Spot x = `16*floor((L + g*d)/16) + 8`, d = 16*(4 + 2*r3/65535) in 64..96, g = the leader's goal direction (+1 for P0, -1 for P1),
  y = 16 px above the top surface of that column, vy = +2. Lands 7 ticks later, faces the leader.
- **L is the leader's x on the appearance tick, after its own movement when the leader is P0, before its movement when the
  leader is P1** (P0 updates first and the respawn happens in the victim's update). s09 D: P0 running at 2.5 px/tick matches
  the after-move x 100/100 (before-move 86/100); P1 running matches the before-move x 100/100 (after-move 86/100).
- Leader standing on a tile boundary: **2 spots, +72 / +88** (s09 A: 108/92 of 200); on a tile centre 3 spots +64/+80/+96
  (25/50/25%); elsewhere 3 spots with skewed odds. Height, facing, air time and where the leader stood at the kill do not matter.
- **Behind rule:** if L + g*d comes within 8 px of the exit edge, the spot is `16*floor((L - g*d/2)/16)+8`, 32-48 px behind.
  P0 leader, exit 1056: x <= 952 always ahead; 954-982 a mix; >= 984 always behind. Ahead spots are clamped at x <= 1032.
  **On a tile boundary the behind spot is exactly 40 px behind** (L=992 -> 952, 1008 -> 968, 1024 -> 984, 1040 -> 1000;
  s06e flat, 3 seeds each; t02 31 trials). Mirror for P1 at the left edge (L=576 -> 616, s06d A2).
- Platforms and walls: the respawner goes onto the top surface of the chosen column (walls 1-6 high, pillars, steps; a column
  with two surfaces gives either). Pit, mine, spike and water columns are skipped: the search moves forward to the first safe
  floor (session 1, s04_geo per ENV). Never inside a solid tile, never over a pit.

### 1.3 Victim input on the appearance tick (s03 F; held from death, pressed on the tick or 1 tick before are identical)
- none / down: drop at vy +2, land +7 in stance. up: hop (vy -2), lands much later. left/right: slow float (vy -0.25,
  vx +-0.19), faces the held side, not landed by +11. down+left/right: drop and run. attack held: throw stance (state 4) from +1.
  jump held: jumps again on landing (+7).

## 2. Choosing the spot from a mod (seed formula) — s09_seed, s09b_dir, t03

Yule's `mod.game.set_rng_seed(n)` writes 0x496DA0 (lua_manager.c L10987), the generator the respawn uses.

**Recipe.** Let S be the seed set right before the appearance tick's update. Draw the game's mrand from S four times
(`u = S*0x41C64E6D + 0x3039 mod 2^32; S' = (u>>1) ^ u ^ (u odd ? 0xD0000001 : 0); output = S' >> 16`):
- draws 1-2: used by the per-tick room animation (not the spawn);
- **draw 3 = r3: distance d = 16*(4 + 2*r3/65535)** (64..96); spot as in 1.2;
- **draw 4 = r4: r4 odd -> the respawner is placed on the top surface of a column with two surfaces (platform), r4 even -> the
  bottom one** (800/800 trials over 4 platform columns and both leaders, s09b).
- The tick: **the seed set before tick D+126** (D = the first tick the victim is dead, real kill; D+120 for `lab.kill`) is the
  one that decides. Seeds set before D+124, D+125 or D+127 do not (chance-level 8/12 matches; D+126: 12/12) — s09 C, both
  P0 and P1 as leader, with a different seed set before every other tick as a mod would.
- Model accuracy: 200/200 at each of 6 leader positions with P0 leading and 5 with P1 leading (s09 A/B), 100/100 with the leader
  jumping, stabbing, airborne or running on the appearance tick (s09 D, using the correct L from 1.2). The arena (with a
  platform) and ENV=flat give the same draw order; 17 draws per tick in total.

Spot as a function of r3 (leader on a tile boundary L, goal +1): `r3 < 32767.5 -> L+72`, else `L+88` (r3 = 65535 -> L+104, never seen).
Leader on a tile centre: `d < 72 -> L+64`, `72 <= d < 88 -> L+80`, `d >= 88 -> L+96`, i.e. r3 < 16384 / < 49152 / above.

Example seeds (set before the appearance tick; s09 G, each checked in the game):

| Leader x | Offset | Seeds (r4 parity in brackets: odd = top surface) |
|---|---|---|
| 752 (boundary) | +72 | 3668340964 (odd), 2027809429 (odd), 387277894 (even) |
| 752 (boundary) | +88 | 2654436738 (even), 1013905203 (odd), 3041713655 (odd) |
| 760 (centre) | +64 | 3668340964, 4055617881, 2415086346 |
| 760 (centre) | +80 | 1013905203, 2027809429, 387277894 |
| 760 (centre) | +96 | 2654436738, 3041713655, 3816267489 |

(The table's "odd/even" was printed as hi/lo of r4 in s09 G; the parity rule was established afterwards in s09b. A mod should
compute the parity itself with the formula above.)

A second, formula-free way (code only for a mod, but it is exactly what the lab does): save `full_state_blob()`, set a seed,
`simulate_ticks(1, 1)`, read the respawner's x, `apply_full_state_blob()` and try the next seed.

## 3. Spawn camping

### 3.1 Attack primitives against a fresh spawn (s05_prim, arena)
- Standing stab vs an armed victim at the same height: kills only when the aim differs from the victim's guard, gaps **28-42 px**
  (kill tick 4-9 after the press); gaps 10-26 nothing (blades bind). Vs an unarmed victim: gaps 10-40, any aim, kill tick 2-9.
- Running fleche (from vx 2.5) vs a mid guard: only up or down aim kills; tap at tick 1-4 reaches 40-60 px (kill 8-13), later
  taps reach up to ~110 px.
- Running throw vs a passive mid guard: kills at 60-110, 160-170 and 210-250 px (bounce pattern), kill tick 31-86.
- **Pressing into invulnerability:** a stab pressed while the victim still has 8 (gap 20) or 10 (gap 30) invulnerable ticks
  left still kills when invulnerability ends (the blade stays active 16 ticks). Pressed with 10 (gap 20) or 15 left: no kill.

### 3.2 Fixed-timing camping table (s06b_camp@flat; 17 victim behaviours; 2 spots ahead, 1 behind)
Victim behaviours (from the appearance tick): none; up (hop); tw/aw (hold toward/away); atk (hold attack); jump (hold jump);
gup (up from +1 = high guard after landing); gdown (hold down = low guard); duck (down, down+jump at +7); atk7 (attack at +7);
mash (attack every 3 ticks from +7); thr (attack held to +8 then released); runat / runaway (toward / away from +1);
jumpaway (away, jump at +7); upatk / dnatk (high / low stab at +7).

| Camper family (P0 armed) | Kill windows vs a passive victim | Also kills | Kills the camper |
|---|---|---|---|
| Behind, pre-turned (facing the spot), stab up or down at +k | **k 0..24** (death +16..+30) | up: gdown; down: gup, duck, runat (k 7-19) | atk7, mash, dnatk (+ tw, runat for some k) |
| Behind, turn-and-stab (left+up+attack) | **k 5..30** (t02) | as above | as above |
| Ahead (752), fleche: hold right+up, tap at +k | **k 18..30** (death +30..+40) | gdown, atk7, dnatk, duck (mid/down aim) | tw, atk, runat, mash |
| Ahead, running throw from +k (19 ticks held) | **k 6..20** (death +32..+43) | gdown, atk7, mash, dnatk, jumpaway | atk, up (k 6-8), late k: many |
| Ahead, run in then standing stab | only k = 30 | - | - |
| Ahead, jump-stab | k 30..36 (up) | atk, duck, gdown | - |
No fixed-timing family beats more than 9 of the 17 behaviours. **aw (hold away), runaway and jumpaway are never killed** by any
fixed recipe.

### 3.3 Bot camper (frame-perfect, reactive) — s06c, s06d, t04
Bot rule (`smart2` in s06d): while the victim has more than K invulnerable ticks left, keep at least SD px away (back off), mid
guard; then walk in and stab when 28-40 px away and level, aiming **up**, or **down** if the victim guards high or ducks; wait
(mid guard) while the victim winds up a throw. 24 victim behaviours: the 17 above plus hopaway (up at +0 then away), hopover
(up at +0 then toward), tjump7 (toward, jump at +7), awthrow (away + attack to +8), mirror (copy the camper's guard height
each tick), mirroratk (mirror + stab when within 42), waitstab (high guard, stab when the camper comes within 42).

| Setup (ENV=flat) | Bot K / SD | Killed / 24 | Victim behaviours that survive | ...that kill the camper |
|---|---|---|---|---|
| Behind 992 (spot 952) | 4 / 48 | **15** | aw, runaway, jumpaway, hopaway, tjump7, mirror | atk, hopover, mirroratk |
| Behind, P1 camper at 576 (spot 616) | 4 / 48 | 15 | identical to P0 (mirror symmetric) | same |
| Ahead 752 (2 spots) | 8 / 48 | **16** | hopover, mirror (+ tw, mash, runat mixed) | atk (+ mixed) |
| Ahead 760 (3 spots) | 8 / 48 | 16 | same | same |
| Ahead, P1 camper at 832 | 8 / 48 | 15 | same | same |
| Ahead 752, **unarmed victim** | 8 / 48 | **24** | none | none |
| Behind 992, unarmed victim | 8 / 48 | 20 | aw, runaway, jumpaway, hopaway | none |
- Standing still at 40 px (SD 0) behind: only 6-7 killed and the camper dies to atk7, mash, runat, upatk, dnatk (s06c A).
- K = 4 vs K = 8: behind, K = 4 is better (stab arrives as invulnerability ends); ahead, K = 8 (more distance to cover).
- **Guaranteed escapes for an armed victim** (never killed by any camper tested, fixed or bot, in 150 ticks): **mirror guard**;
  in the behind setup also **any form of moving away** (hold away, run away, hop away, jump away). **Guaranteed punish:**
  a victim **holding attack from the appearance tick** (throw stance) killed the bot camper in every setup; the victim's
  stab on landing kills any camper standing within ~40 px (t04: camper dead at +13).
- **Unarmed camper** (s06c C, unarmed bot that punches/kicks when vulnerable and within 30 px, 240-tick window): kills an armed
  victim only when it guards high/low, ducks or runs (up, gup, gdown, duck, runaway, jumpaway, upatk, dnatk: 9/17 at best);
  an armed victim that does nothing, attacks or runs at it kills the unarmed camper. Not recommended.

### 3.4 Human recipes measured (s06d H, H2; ENV=flat; 24 behaviours, no reaction)
- Behind 992: hold away (right) for n ticks, then left+up+attack at k. Best: **n = 8, k = 16: kills 6/24, never hurt**;
  n = 6..8, k = 18..20: 5-6 killed, hurt by 1. Pure standing stab (n = 0) kills more passive behaviours but loses to
  the landing counters.
- Ahead 752: hold right+up n ticks, stop, stab up at k. Best: **n = 12, k = 26: 4/24, never hurt**.
- Conclusion: against a passive or slow victim the exit-edge camp and the two-spot throw are reliable; against a victim who
  knows the escapes, camping without reactions fails.

### 3.5 Can one attack cover both of the 2 spots?
Yes. From a tile boundary (spots +72 / +88): the **running throw** started at +6..+20 kills a passive victim at both spots
(t11: +32 at 824, +36 at 840), and the **high fleche** tapped at +18..+30 kills at both (s06b). A standing stab cannot (reach 43).
In the behind setup there is only one spot anyway.

### 3.6 Environments (s06e per ENV, bot K=8 SD=48 and K=4, leader x 560..1040 every 16 px, 3 seeds, 7 behaviours)
- flat: 3-4 of 7 killed at every x; behind spots (992-1040) one exact spot.
- walls: wherever a wall stands between the leader and the spot (the spot is on top of a wall or behind one) the bot kills
  nothing (it does not climb): terrain between camper and spot protects the victim. Open stretches behave like flat.
- ledges / pits: the pit funnel sends every spawn to the first floor after the pit (e.g. ENV=pits, L 816..880 -> 984, 100/100
  seeds, s06f G). The bot camper walking toward the victim falls into the pit (X in every cell for L 576-624 and 880-960).
  **Throwing over the 6-wide pit never killed the victim** (s06f: L 816-864, throw start 0..24, 3 aims). But at the funnel spot
  the victim **kills itself** if it steps toward the pit or stabs (its lunge carries it over the edge): tw, atk7, mash, runat,
  upatk, dnatk, hopover, tjump7 all die (9/24, s06f) — **pit-edge self-kill**.
- hazards: same funnel effect at x 680, 744, 968 (after mines, spikes, water); the bot dies on the hazards when it approaches.
  The spike-ball column (leader 988 -> spot 1016) kills every victim at +15 (t10, 20/20 seeds).
- ceilings: tunnel columns (two surfaces) halve the kill rate ("k"): the spawn is on the block top or in the tunnel.

## 4. Room entry (s07_room, s07b_run, s07c_run2 on MAP=maps/rooms: five flat rooms, centre 1056..1584; t06, t12)
- When the leader crosses the exit edge, **the opponent (dead or alive) is placed at the column centre of leader x + 160**:
  x = 1752 (= 164-165 px ahead) on every one of 300 trials (100 seeds x 3 entry speeds 0.5/1.5/2.5). No randomness; the
  code's "behind" check never fired at the entrance. Dead for 20 or 100 ticks or alive: identical.
- It is placed 16 px up (y 128), **frozen 29 more ticks after the crossing tick** (30 in all), then invulnerable 15: falls
  from +30, lands about +36, **first vulnerable tick +44**. Same as the crossgame agent's measurement (verified_crossgame 2.12).
- **Earliest kill after an entry: +45.** With the leader 30-40 px away (teleported in the lab), a high stab pressed at
  +34..+42 kills at +45; pressed earlier it whiffs (s07b F, t06). A real runner cannot get there in time (it is at ~1680
  at +40); the earliest practical kill is a **running throw started on the crossing tick: kill at +46** (+44 if the victim
  runs at you; s07b C).
- The leader **heals 25 HP on entry** (10->35, 50->75, 74->99, 75/90->100).
- Running into the frozen body (no attack): the runner stops ~12 px short and pushes it after it unfreezes; no damage (s07 B2).
- Buffering through the freeze (crossgame agent, verified_crossgame 2.12): an attack pressed during the freeze fires on the
  first live tick as an air-throw wind-up; jump fires on landing.
- Edges (s07 C): with no leader both players stop 7-19 px short of the room edges; the leader going backwards stops 43 px inside
  its back edge; a living loser cannot pass the leader's exit edge (stops 8 px short). P1 as leader running left crossed into
  room 1 normally.
- **Living-loser warp** (s07 D): a living loser left behind the leader is teleported 64-96 px ahead when it is more than
  **184 px** behind (180: no warp in 60 ticks; 184: warp after 20 ticks as the camera caught up; 188+: next tick). Default
  window size only (the code makes it game_w/2 + 16: not swept).
- **Double KO** (both `lab.kill` on the same tick, 40 seeds): no leader; both back after 120 ticks at the start spots
  1288/1352 (room centre -32/+32), whatever the seed. **Leader dies while the victim is dead**: the victim comes back on its
  own timer at its start spot with no leader. **Killing the leader**: the killer becomes the leader; the old leader comes back
  96 px ahead of it after 120 ticks (one seed).
- **End room** (s07 F): when the leader enters the end room the dead opponent stays dead and is parked; killing the leader
  there leaves both dead at y = -100 with no leader (code: the win is cancelled; not followed further).

### 4.4 Running through a room against a reappearing opponent (speedrun; s07b, s07c)
Measured from the crossing tick to the next crossing (528-px flat room). An **empty room takes 250 ticks** (s07c I).

| Opponent behaviour | Plain run | Best safe route found | Next room at |
|---|---|---|---|
| passive armed (none) | blocked / killed by its blade | running throw on the crossing tick (attack held 18 ticks): dies +46, back at +172 ~80 px ahead; **jump at +182..+196** | **+263** |
| high guard | the runner's blade kills it (+70), it reappears, run on: +287 | throw at +9, jump +206 | +259 |
| stabs when you come near | runner killed (+64) | throw at +9, slide (down+right) from +170..+214 | **+249** |
| attack buffered in the freeze | blocked | throw at +9, jump +190..+196 | +264 |
| runs at you | blocked | no kill, jump at +40..+52 | +261 |
- Jumping over a passive armed opponent was never safe (s07c H, jump or slide at +40..+90): its standing blade kills the runner.
- After a kill in stride the opponent reappears 126 ticks later, 57-104 px ahead of the runner (s07b "back+..@x").

## 5. Armed respawn limit (s08_armed, t07; arena, limit 4)
- The victim comes back **armed only if loose swords + armed players (counting the respawner as armed) <= 4** (code says: and
  the respawner is in the active room). Each armed death drops a sword that stays.
- Armed camper, nothing picked up: kills 1 and 2 -> back armed, **kill 3 and later -> back unarmed** (3 loose + 2 = 5).
  Unarmed camper: **kill 4** first unarmed return. With swords added by hand: 2 extra loose swords make the 2nd return unarmed.
- A camper forces unarmed returns by **not picking up** the dropped swords (and by keeping his own). A victim who picks a
  sword up lowers the count.

## 6. Round start (s10_start, t09; countdown poked to 89 after a reset)
- Inputs are ignored while the countdown (0x542048) is above 0; the game sees buttons from the tick on which it reaches 0
  (tick 89 here). Right held from tick 1: state changes on 89, x moves from 90.
- **Taps during the countdown are lost** (jump tapped at 75..88: no jump). **A button held through the countdown fires on the
  first live tick** (held jump jumps at 89; held attack stabs at 89/90), because the game saw "not held" during the countdown.
- Symmetric openings (both do the mirrored plan at the same tick, players 64 px apart): stab, high stab, walk-and-stab,
  fleche, high fleche: **nobody dies** for any start tick 90..120 or offset -4..+4. Mirrored running throws: the result
  depends on the start tick (P0 dies at k=90, P1 at k=91, both at 92/105, P1 at 95/100) and with offsets the later thrower
  usually wins (P1 later by 1-4: P1 dies; P1 earlier: P0 dies at -4,-2,-1). No side advantage that a human can use.

## 7. Frame data and constants

| Quantity | Value | Evidence |
|---|---|---|
| Respawn after a real kill | death tick + 126 (lab.kill: +120) | s03 A, s09 C |
| Appearance height / speed | 16 px above the surface, vy +2 | s02, s03 |
| Landing | +7 | s03 D |
| Invulnerable | 15 ticks: first hittable +15; death from a hit +15 (spike ball) / +16 (stab) | t02, t10 |
| Spawn distance | 64..96 px (d = 16*(4+2*r3/65535)) | s09 |
| Behind distance | d/2 = 32..48 px; exactly 40 on a tile boundary | s03 G, t02 |
| Behind threshold (P0, exit 1056) | ahead <= 952, behind >= 984 | s03 G |
| Room-entry spot | column centre of leader x + 160 | s07 A2 |
| Room-entry freeze / inv / vulnerable | 30 / 15 / +44 | s07 A, t06 |
| Earliest kill after entry | +45 (stab), +46 (throw from the crossing tick) | s07b F, C |
| Leader heal on entry | +25 HP | s07 A3 |
| Loser warp threshold | 184 px behind | s07 D |
| Armed limit (default) | loose + armed <= 4 | s08 |
| Countdown | first live tick = countdown reaches 0; taps lost, holds fire | s10 |
| Empty room crossing (run) | 250 ticks | s07c I |
| Stab kill reach vs a fresh armed spawn | 28-42 px, aim != guard | s05 A |

## 8. For the mod (solo drills; the mod scripts the dummy tick by tick and picks the appearance seed)

1. **Exit-edge camp.** Player kills the dummy near the exit; the mod forces nothing (the spot is fixed). Player stands at
   x = exit - 64 or - 48 on a tile boundary. Dummy behaviour: passive (bronze), stabs on landing (silver), random among
   {none, atk7, gup, gdown} (gold). Medal = kill tick after the appearance: bronze <= +40, gold <= +24, perfect = +16
   (press at +5..+10 turned, +0..+10 pre-turned, from 40 px).
2. **Back-off punish.** Dummy stabs on landing (+7). Player must not be hit and must kill it. Gold: kill by +24 (the bot's
   time, t04); perfect: +16 (stand at 44-48 px and stab high at +6..+8 so the blade arrives as invulnerability ends).
3. **Two-spot read.** Mod picks the spot by seed (2.); player on a tile boundary must kill at either spot. Throw: hold-start
   window +6..+20; bronze kill <= +45, gold <= +36, perfect = +32 at 824 / +36 at 840 (t11).
4. **Mirror-guard survival (victim side).** The player respawns; the dummy is the bot camper (smart2). Survive 150 ticks.
   Copying the dummy's guard height works for a frame-perfect player; holding away from the appearance tick is the easy
   answer in the behind setup. Bronze: survive 60 ticks, gold: 150, perfect: survive and kill the dummy.
5. **Landing counter (victim side).** Dummy camper stands 40 px from the landing spot. Player kills it with a stab at +7
   (bronze: any kill before +15; perfect: +7 press, camper dead at +13).
6. **Room-entry snipe.** Enter the next room; kill the frozen spawn as early as possible. Perfect +45 (teleport-free route:
   throw on the crossing tick, +46); gold <= +50; bronze <= +70.
7. **Throw-and-hop run.** Cross a flat room against a passive armed dummy. Empty room: 250 ticks. Perfect 263 (throw on the
   crossing tick, jump +188..+196), gold <= 270, bronze <= 300 (s07c G).
8. **Funnel trap.** ENV pits: dummy appears at 984 every time; the mod makes the dummy step toward or stab: it falls. As a
   victim drill: survive at the funnel spot (do nothing / guard / hold away).

## 9. Myths and negative results
- "The spawn depends on the leader's height or facing": no (s03 C).
- "A human can choose the spot by timing the kill": no; only the seed of the appearance tick matters (s09).
- "The respawn searches for safe open ground": no for walls/shafts/tunnels; yes for pits and hazards (skipped).
- "After a room entry the opponent appears near the entrance": no, always leader x + 160 at a column centre (s07).
- "Camping the spawn at point-blank range is strong": no. The victim is invulnerable until +15 and can attack from +7; a
  camper within 40 px dies to a landing stab (s06b, t04).
- "Throwing across a pit at the funnel spot": never killed in s06f (the sword does not reach / drops).
- "Buffered taps during the countdown fire at GO": no, only held buttons do (s10).
- "Symmetric openings favour P0 (updates first)": no for stabs and fleches (nobody dies), inconsistent for throws (s10 C/D).
- "Jumping over a passive armed spawn on a run": never safe in our sweeps (s07c H).

## 10. Challenge ideas
- Exit-edge camp, back-off punish, two-spot read, mirror-guard survival, landing counter, room-entry snipe, throw-and-hop run,
  funnel trap: see section 8 for numbers.
- "Behind you": make the dummy reappear behind you (be within 72 px of the exit when it returns), then leave the room untouched.
- "Unarmed comeback": as the victim, return unarmed (third kill) and survive 5 s against a camper (only running escapes
  were measured to work).
- "Countdown hold": hold attack through the countdown and stab on the first live tick.

## 11. Coverage
- Placement: leader x every 4 px across the room (session 1), every 8 px in walls/shafts/ceilings/ledges/pits/hazards (s04),
  200-1000 seeds per key point; both leaders; leader standing, running, jumping, stabbing, airborne on the appearance tick
  (s09 D). Seed model: 1700+ trials (s09), platform surface rule 800 trials (s09b).
- Camping: ENV=flat in depth (fixed timing: 7 families x 3 aims x up to 31 timings x 17 behaviours x 1-2 spots; bot: 4
  setups x 4-9 parameter pairs x 24 behaviours; P1 as camper; armed and unarmed victims; unarmed camper). Other ENVs with the
  bot only (6 ENVs x 31 leader x 2 K x 7 behaviours x 3 seeds). Funnel: ENV=pits only with throws. Not covered: camping on
  the built-in maps, camping with mines (no mine next to a spawn spot was set up), corpses and loose swords as obstacles.
- Room rules: flat 5-room map only; one entry position (running in from 30 px before the edge); warp at the default window.
- Round start: countdown poked after a reset (not a real round start after a score).
- Victim inputs at the appearance tick: 15 combinations x 3 press timings, one seed (session 1).

## 12. Open questions and lab problems
- The arena's middle room has a 1-tile step from x = 960: behind-camp results in the arena (s06b without ENV) are all misses
  because camper and spawn are at different heights. Use ENV=flat for camping work.
- Throws at the funnel spot over a pit: only the 6-wide pit and a standing-start running throw were tried.
- The "leader stands in water" case of session 1 (all spawns at 824) is still not explained.
- Window size (game_w) effect on the warp: not swept (no poke of 0x55A394).
- Mod timing: the lab sets the seed between two ticks; a Yule mod must call `set_rng_seed` in a hook that runs after tick
  D+125 and before tick D+126's update (not tested from a real mod callback).
- Cross-game items for this area: XG-SPN-2 (RNG manipulation) confirmed and extended (section 2); XG-INV-3 (respawn
  aggression) confirmed (landing counter, t04); XG-SPN-1 / XG-SPN-3 measured by the crossgame agent and consistent with 4;
  XG-SPN-4 only the default threshold (184 px); XG-SPN-5 (leader standing on the predicted spot) cannot happen: the spot is
  never within 32 px of the leader (code: columns next to the opponent are skipped).
