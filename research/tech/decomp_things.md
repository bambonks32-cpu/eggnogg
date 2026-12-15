# EGGNOGG+ things, thrown swords, pickups, hazards, mapgen (decomp notes)

Sources: `/home/user/loafiieee/yule/eggnoggplus-win/ghidra/eggnoggplus.exe.c` (line numbers = "L"), plus
objdump disassembly of `/home/user/eggnogg/.game/vanilla/eggnoggplus.exe` (symbols present; addresses = "0x...")
for functions Ghidra's .c does not contain (anim callbacks, tile actions). Float constants read from .rdata.
Labels: **[code]** = read directly; **[inf]** = inference from code; **[?]** = not recovered.
Conventions: ROUND() in the Ghidra output is truncation (fldcw 0xc00 + fistp). Input bits: atk 0x01, jump 0x02,
right 0x04, left 0x08, down 0x10, up 0x20. Position = feet. Tile 16 px, room 33 tiles = 528 px, map 12 tiles tall.

---------------------------------------------------------------------------------------------------
## 1. Thing pool and types

[code] `thing_new` L19488: 16 slots x 0x15c bytes at `_things` (0x542080); slot 0 unused -> 15 usable;
round-robin from `_latest`. Players are slots 1 and 2 (player_new L20412, game_init L20530) so they update first.
[code] `sword_new` L20572: if pool full, frees the next sword after `_latest`; radius +0x6c = 4.0, +0x12 = 1
(not pushable), facing +0x98 = 1, random angle +0xb8. `_danger_count` capped at 0x10.

| type | thing | update | key fields |
|---|---|---|---|
| 1 | player / corpse | player_update_logic/movement | radius 6; corpse = state 0x78=8, timer 0x18=120 |
| 2 | sword | sword_update_movement L23588 | radius 4, 0x89 = danger/pickup cooldown |
| 3 | spike ball (glyph K) | hazard_anim 0x43c450 -> hazard_update_movement L23837 | radius 0, pushable (+0x12=0) |
| 4 | mine fuse | mine_anim 0x4250c0 | 0x89 = 45 fuse |

[code] game_update L24622-24835: non-player non-sword things: 0x89--, then call fn at +0x158; if +0xd != 0 the
thing is frozen and +0xd decrements instead.

Useful offsets [code]: 0x18 dead/corpse timer, 0x54/0x58 hand point, 0x6c radius, 0x78 state, 0x7c invuln timer,
0x88 flag (sword: "spinning/bounced"), 0x89 timer, 0x8c state timer, 0x91 throw-cancel flag, 0x98 facing,
0xa1 attack buffer, 0xb0 arm pullback, 0xb8 angle, 0xc0/0xc8 spin angle/rate, 0x11 unarmed flag.

---------------------------------------------------------------------------------------------------
## 2. Thrown swords

### 2.1 Throw input and timeline (player_anim_throw 0x427000, try_throw_sword L19288)
- [code] try_throw_sword requires armed (0x11==0) and attack buffer 0xa1 (set to 10 ticks on press). If player faces
  away from opponent, held left/right sets facing.
- [code] Called only from player_anim_run (0x428e7f; grounded, needs horizontal input or 0x89 != 0) and
  player_anim_jump (0x429485; airborne, when 0x91 == 0).
- [inf] Attack from stance = stab (try_attack_ex). Attack while running (holding a direction) or airborne = throw start.
- [code] Entry: 0x89 = 30, state 4. While 0x89 > 15: pullback 0xb0 = 1 - (30 - t)/15, update_sword_arm_angle each
  tick, apply_brakes each tick.
- [code] **Release is automatic when 0x89 reaches 15**, i.e. 15 ticks after entry.
- [code] Feint/cancel: if attack NOT held, 0x8c > 5 and 0x89 in 16..29 -> switch to player_anim_stab with 0x91 = 1.
  [inf] Tap = stab; hold attack through 15 ticks = throw; release on wind-up ticks ~6..14 = stab instead.
- [code] Recovery ticks 14..1, then run anim. Facing locked during throw; gravity applies; apply_brakes:
  grounded vx *= 0.9 (0x41de00); airborne multiplier double at 0x44ae80 [?] not read.

### 2.2 Aim (update_sword_arm_angle L17959, update_sword_arm L22255)
- [code] a = 0.9a + 10*axis (down = +1, up = -1); |a| <= 40 (80 when stunned; stunned branch a = 0.95a + 0.125*target).
  [inf] ~5 ticks of holding up/down nearly saturates (0.9^5 ~ 0.59 of the gap left... reaches the 40 clamp after ~5-7 ticks).
- [code] Hand: 0x54 = x + facing*6*(1 + 0xb0); 0x58 = y + 5a/40.

### 2.3 Release velocity
- [code] calc_xy L15998: x = sin(theta), y = -cos(theta), 0 deg = up.
- [code/inf] theta = facing*(90 + a - 7.5*(1 - |a|/40)) (constants 0x44ae44=90, 0x44aea8=40, 0x44afb0=7.5; the
  operand ordering of fsubp is an inference).
- [code] vx = player.vx + 4*sin(theta) (0x44ae0c = 4); vy = player.vy + 8*(-cos(theta)) (vertical doubled).
- Table (facing right, player at rest):
  | aim | a | theta | vx | vy |
  |---|---|---|---|---|
  | neutral | 0 | 82.5 | 3.97 | -1.04 |
  | full up | -40 | 50 | 3.06 | -5.14 |
  | full down | +40 | 130 | 3.06 | +5.14 |
- [code] Sword spawns at the hand point, prev pos = player feet, owner/colour copied, angle = theta, 0x89 = 0
  (dangerous immediately); player becomes unarmed.

### 2.4 Flight (sword_update_movement L23588-23831)
- [code] 0x89-- each tick; spin 0xc0 += 0xc8; facing = sign(vx); gravity +0.075/tick unless +0x13 set.
- [code] Wall hit: x reverts, vx *= -0.5 ("ching" if |vx| > 0.3).
- [code] Floor/ceiling: if |vy| > 0.3 then vy *= -0.5 else vy = 0; y reverts; vx *= 0.75; spin *= -0.5; if 0x88 angle
  halved mod 360. If (prevx, prevy-6) is inside solid, resolve_pos_dir pushes out.
- [code] Dangerous iff speed^2 >= 0.5 (|v| >= 0.707) and 0x89 == 0 -> added to danger list.
- [code] Vs players: player_check_opponent_hit(sword, pos, player, r=4, 0). Result &7 = hit -> player_stab_at
  (health -= 100), player vx += 0.5*sword.vx, sword v *= -0.1. Result &0x38 = block -> player_block_sword_at_ex:
  player 0x99 = -10, flag 2, player vx += 0.5*sword.vx; sword steps back; v' = normalize(sword - player)*|v|*0.35;
  spin = |v'|*25; 0x88 = 1.
- [code] **No owner check** -> thrower can be killed by own sword.
- [code] Vs swords: overlap at r=4 and other sword speed^2 >= 2.0 -> circle_collide(1.0), both speeds halved, both spin.
- [code] Rest: not dangerous + on floor -> byte +2 = -2 (lying flat), angle snaps to 0/180.
- [code] Any ching (bounce >0.3 or sword-sword hit) -> trigger_mine_pos(oldpos + v).
- [code] Freed when leaving the active room (thing_roomnum = x/528 truncated, clamped) or below map_pixels_h.
- [code] game_update L24648-24787, L25230-25249: touching tile with tileinfo+8 (water 0x0f 'w', high water 0x0e 'W',
  goal 0x1e '1'/'2') -> splash + freed; goal additionally scores for player[(arg+1)&1]. Touching tile 10 ('E') ->
  state 9: v *= 0.75 every tick forever (permanently harmless).

### 2.5 Blocking (player_check_opponent_hit L21947-22076)
- [code] Returns 0 (no effect) if target dead (0x18), event flags 0x600, invuln 0x7c set, or win condition.
- [code] Target bbox (bbox_hit_ex L19185) +-6 px armed, +-4 unarmed; height from sprite.
- [code] Block needs ALL: armed; state != 3 (duck) and != 4 (throw); sign(sword.x - tgt.x) == tgt facing; sword
  facing != tgt facing; |sword.y - tgt.0x58| <= 4. Otherwise kill.
- [inf] Unarmed, ducking, sliding or mid-throw targets always die to a dangerous sword; facing away always dies.

### 2.6 Other sword spawns
- [code] Death drop (player_die L20816-20907): at hand + 4 px along blade; vx = clamp(0.5*pvx + 0.5*rand(-1,1), +-1);
  vy = -0.75; 0x89 = 120; spinning.
- [code] Disarm (try_disarm_sword L22661): at victim feet; vx = 0.25*victim.vx + 0.25*attacker facing;
  vy = 0.25*victim.vy - 1.5 (one path -0.5 more); 0x89 = 120.
- [code] try_drop_sword L20611: at feet, player velocity, 0x89 = 15 (round end).
- [code] Map sword spawn (spawn_thing_action 0x43ca20, event 9, glyph '*'): tile centre x, y = centre + 12, 0x88 = 1.

---------------------------------------------------------------------------------------------------
## 3. Swords on the ground and pickups (try_pickup L22204)

Per sword in slot order, first match wins [code]:
1. sword.y > player.y (sword strictly below the feet line).
2. If sword dangerous: skip when sign(sword.vx - player.vx) == sign(player.vx).
3. If EDX=1: skip lying swords (byte2 != 0).
4. dist <= radius + 1.
On success: armed, colour copied, sword freed; player velocity unchanged.

Callers [code]:
- Duck entry (event 1) while unarmed: radius 12, lying allowed.
- Slide (duck with 0x88=1, grounded): every tick, radius 12; slide friction vx *= 0.975 (0x44af50); +0x12 = 1 (not pushed).
- player_anim_jump while unarmed: every tick, radius 8, EDX=1 (lying excluded) -> mid-air catch of flying swords.
- try_duck 0x41eed0: down held + jump buffer + state timer > 4; slide if |vx| > 1 coming from run, else duck.
  try_jump requires down not held.
- [code] Lying swords are never dangerous. No sticking in walls (+0x13 set only in water path).
- [?] player_anim_stance pickup path not fully read (likely try_duck with EDX=0).

Respawn armed rule (player_respawn L22446-22612) [code]: armed unless karate map (DAT_0055a2f8). Count = all swords +
armed players incl. respawner; if count > DAT_0055a310 (default 4 at L28606; 2 for SWORDSKETBRAWL L29195) and in
active room -> respawn unarmed. Health 100, invuln 0x7c = 15 ticks.

---------------------------------------------------------------------------------------------------
## 4. Corpses and gore

- [code] Corpse = player thing, state 8, 0x18 = 120. Gravity 0.15 (player_update_logic L23534). Floor: corpse
  vy *= -0.5 (bounces), living vy = 0. Wall: vx *= -0.25 (player_update_movement L21403-21734).
- [code] Corpses excluded from push and hits (0x18 != 0). Mines push corpses and zero health.
- [code] At respawn a skeleton_statue (L19994) is added to room_info decoration (32/room) unless drowned (flag 0x10).
  Mines within 32 px shatter statues. [inf] Statues are cosmetic (no collision found).

---------------------------------------------------------------------------------------------------
## 5. Hazards and tiles

Tile info table [code]: base 0x55ab40, stride 0x2c; +6 solid kind, +8 liquid flag, +0x24 action fn.
Solid kinds: 1 wall, 2 floor, 3 '!' one-way platform, 4 ceiling, 5 spikes, 6 mine. Liquids: 0x0e, 0x0f, 0x1e.
Tile action events (tiledef.c 0x43c440-0x43f280): 1 init, 2 draw, 5 trigger, 8 per tick (active room),
9 room reset (spawn things), 10 post-plot.

### Spikes (player_update_movement L21594-21734, L23414-23525)
- [code] Vertical collision with tile 5 kills if vy_before > 0.45 or < 0.15 (0x44af40, 0x44ae34).
- [inf] Standing/walking on floor spikes (vy = 0.15 per tick gravity) is safe; any real fall/landing kills; bonking
  ceiling spikes (vy < 0) kills. Horizontal contact harmless [code: no check on x-collision].

### Liquids / pit / eggnogg
- [code] Player entering liquid -> death + splash, no gravity. Below map -> death. Tile 9/10 ('^'/'E') -> win.

### Mines (mine_action 0x43dcc0, mine_anim 0x4250c0)
- [code] Event 5 with tile[2]==0: tile[2]=1, spawn type-4 at tile centre, fuse 45. Beep when 0x89 % 8 == 0.
- [code] Global same-tick guard 0x541efc: one mine beep/explode per tick.
- [code] At 0: shake +5; tile[2]=0 (re-armable). For each non-mine thing: d = thing - mine, dy -= 1;
  d^2 <= 1024 (32 px): v += normalize(d)*3072/(d^2+512) (6 at centre, 2 at 32 px); d^2 < 576 (24 px) and 0x7c==0:
  health = 0. Swords also vy -= 0.5 and 0x88 = 0. Statues within 32 px shatter. Fuse thing frees itself.
- [code] Triggers: player vertical collision with tile 6 only; sword/spike-ball bounce > 0.3 or sword-sword hit.
- [inf] A lying sword launched by a blast at >= 0.707 px/tick becomes a lethal projectile (0x89 is 0 for long-lying swords).

### Spike ball (hazard_update_movement L23837)
- [code] Gravity 0.075; wall/floor restitution -0.125; floor vx *= 0.75; kills players within 10 px (d^2 <= 100) with
  0x7c == 0 and health > 0, pushing them 2 px/tick; triggers mines; despawns outside room; mutual push with players.
- [inf] Pushing a spike ball is only survivable during the 15-tick respawn invuln.

### Glyph table
Full table: `/home/user/loafiieee/yule/eggnoggplus-win/MAP_FORMAT.md` L604-676. Gameplay-relevant (mapgen_plot_room
L28859-29121 [code] tile ids): `*` sword spawner (tile 0x1c, arg 2), `K` spike ball, `m` mine, `X` floor spikes /
`v` ceiling spikes (solid 5), `w`/`W` water/high water (0x0f/0x0e), `~` waterfall (0x10, adds decorative tile above),
`1`/`2` teamnogg goals (0x1e, arg = team), `^`/`E` eggnogg (9/10), `!` one-way platform (3), `#` wall (0x15),
`C`/`c` chandelier, `A` spinny (not hazards as far as read [?] actions not fully read), default = empty (0x14).

---------------------------------------------------------------------------------------------------
## 6. "Random" map generation (L28454-29317)

- [code] Not procedural layout. Each map is a list of fixed ASCII room templates (33x12 chars) registered by
  roomdef() (L28454; stores template ptr and lighting colours). mapdef_start L28587 resets, sets armed limit 4.
- [code] mapgen_init L29168: map index DAT_0055a2f4 % 5 selects mapdef1 (CLASSIC) / mapdef2 / bigsmelly /
  bubblebattle / basketsword; if DAT_0055a2f4 < 0 -> SWORDSKETBRAWL (one room, armed limit 2, random hue colours).
- [code] mapgen_build_map L29247: room_w 33, map_h 12, map_w = (roomdef_count-1)*66 + 33 tiles; rooms plotted
  mirrored around the centre: mapgen_room_info L29308 returns template |i - (count-1)|; plot_room (L28805) flips the
  template horizontally on one side (ECX) and can flip vertically (param_1).
  [inf] Map is left-right symmetric, centre room = last template; e.g. CLASSIC has 6 templates -> 11 rooms.
- [code] Only random parts: '+' decoration variant rnd(0,2) (L28893), waterfall-top variant rnd5050 (L29118), hue
  rnd in SWORDSKETBRAWL (L29198), per-room optional callback at 0x55a490.
- [inf] Hazard positions are deterministic for a given map; training mod can hard-code tile coords.

---------------------------------------------------------------------------------------------------
## 7. Testable tech hypotheses

Format: recipe in per-tick inputs (bits as above, facing right unless stated).

1. **Aimed throw (up/down angle).** Run right (0x04) >= 1 tick, hold up (0x24|0x01 ...) : ticks 0..: hold 0x04|0x20,
   press+hold 0x01 for 15 ticks (aim saturates after ~5 ticks while winding). Expected release v ~ (3.06, -5.14) + player v;
   down (0x10 with 0x04) gives (3.06, +5.14) -> sword hits floor near feet and ricochets (vy*-0.5). Neutral: (3.97,-1.04).
   Note: down+jump-buffer triggers duck, so don't press jump. Code: player_anim_throw 0x427000, update_sword_arm_angle
   L17959, calc_xy L15998. Confidence: high (angle formula ordering medium).
2. **Jump throw adds momentum.** Jump (0x02) with 0x04, press 0x01 airborne and hold 15 ticks. vx/vy include player
   velocity at release (horizontal braked during wind-up). Code: 0x429485, 0x427000. High.
3. **Throw feint.** Start throw (run + 0x01), release 0x01 on wind-up tick 6..14 -> becomes stab (0x91=1) instead of
   throw. Tap (<=5 ticks) also stab. Code: player_anim_throw cancel branch. High.
4. **Throw timing fixed at 15 ticks.** Throw cannot be released early/late; sword appears exactly 15 ticks after the
   throw starts; total anim 30 ticks with facing locked. Code: 0x427000 (0x89=30, release at 15). High.
5. **Wall ricochet kill.** Neutral throw at a wall <~ 8 px... any distance: after bounce |vx| ~ 1.98 still >= 0.707,
   lethal on return; includes the thrower (no owner check). Recipe: stand ~40 px from wall facing it, run+throw neutral,
   then stand still facing away: expect self-kill. Code: sword_update_movement L23588-23831. High.
6. **Block a thrown sword.** Be armed, not ducking/throwing, face the incoming sword, keep hand y (0x58 = y + 5a/40)
   within 4 px of sword y (use up/down to tune a: +-5 px range). Expected: deflect at 0.35x speed, knockback +0.5*sword.vx.
   Code: player_check_opponent_hit L21947-22076, player_block_sword_at_ex. High.
7. **Ducking/sliding under a throw fails.** Duck or slide into a dangerous sword -> death, not block, IF the sword
   overlaps the (shorter) sprite bbox. Code: L21947-22076 (state 3 excluded from block). Medium (bbox height of duck
   sprite not measured; a high neutral throw may pass over).
8. **Water/goal/E disposal.** Throw into 'w'/'W' -> sword freed; into goal '1'/'2' -> scores; into 'E' area -> sword
   decays permanently (harmless). Code: game_update L24648-24787, L25230-25249. High.
9. **Slide pickup.** Unarmed, run (|vx| > 1), hold 0x10 + press 0x02 (after state timer > 4) -> slide; any sword within
   13 px below feet line picked up every tick with no speed loss (vx *= 0.975 slide friction only).
   Code: try_duck 0x41eed0, player_anim_duck 0x4262b0, try_pickup L22204. High.
10. **Duck pickup only on entry.** Standing duck picks up within 13 px only on the duck-entry tick; staying ducked next
    to a sword that lands later does not pick it up. Code: duck event 1 path. Medium.
11. **Mid-air catch.** Unarmed and airborne, sword below feet, within 9 px, not lying, and relative-velocity rule
    passes (for a moving catcher, sword moving relative opposite to your vx; a stationary-x catcher always passes).
    Recipe: jump straight up (0x02 only) over an incoming throw so it passes under the feet. Code: player_anim_jump,
    try_pickup L22204. Medium-high.
12. **Mine via thrown sword.** Throw so the sword bounces (|v| component > 0.3) on/near a mine; mine arms; 45 ticks
    later explodes: kill r < 24 px, push r <= 32 px (6 -> 2 px/tick). Code: sword_update_movement trigger_mine_pos,
    mine_action 0x43dcc0, mine_anim 0x4250c0. High.
13. **Mine sword launcher.** Lying sword within 32 px of an exploding mine gets impulse + vy -0.5; if it reaches
    |v| >= 0.707 and 0x89 == 0 it is lethal. Code: mine_anim 0x4250c0. Medium (danger depends on distance: at 32 px
    impulse 2 -> lethal).
14. **Mine re-arm and one-per-tick.** Same mine can be re-triggered after it explodes; two mines triggered same tick
    explode on different ticks. Code: mine_anim (tile[2]=0; guard 0x541efc). High / medium.
15. **Floor-spike walking.** Walking on X spikes safe; landing from any jump/fall (vy > 0.45) kills; jumping into v
    ceiling spikes kills. Code: L21594-21734, consts 0x44af40/0x44ae34. High.
16. **Respawn invulnerability.** For 15 ticks after respawn: immune to swords, mines, spike balls; can push a spike
    ball. Code: player_respawn L22446-22612 (0x7c=15), checks in L21947, mine_anim, L23837. High.
17. **Armed-respawn denial.** With limit 4: if loose swords + armed players (incl. you) > 4, respawn unarmed. E.g. 3
    loose swords + armed opponent -> unarmed respawn. Throwing/dropping swords to stock the room denies the opponent's
    armed respawn. Code: L22446-22612, L28606. High.
18. **Dropped/disarmed swords harmless 120 ticks.** After that a falling sword is lethal once |v| >= 0.707
    (~9.4 ticks / ~3.3 px of free fall from rest at g=0.075). Code: player_die L20816-20907, try_disarm_sword L22661.
    High (0x89 decrements only in sword_update_movement).
19. **Throw into next room = lost sword.** Sword despawns on leaving active room (x/528). Code: sword_update_movement
    end. High.
20. **Sword-sword clash.** A flying sword hitting another sword moving with speed^2 >= 2 halves both speeds and can
    trigger mines. Code: L23588-23831. Medium.

Negative findings (code):
- No sticking of swords in walls/floors; swords only bounce (vx*-0.5, vy*-0.5, rest when slow).
- Lying swords never hurt (danger requires speed).
- No owner protection: own throw is lethal on return.
- No punch/kick code path interacts with thing swords; sword-thing interaction is only via player_check_opponent_hit
  inside sword_update_movement and via mines.
- Horizontal contact with spikes harmless; map layouts are not random.

Open items [?]: airborne brake 0x44ae80; player_anim_stab (0x4272f0) details of the 0x91 stab; chandelier/spinny
actions; duck sprite bbox height.
