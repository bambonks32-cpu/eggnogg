# EGGNOGG+ technique catalogue

Every entry here was measured in the real game (EGGNOGG+ under Yule 2.1.2) by scripted
inputs, tick by tick. A tick is one game update, 60 a second. Distances are game pixels
(a tile is 16). "Gap" is the distance between the two players' centres.

Difficulty: 1 = anyone, 2 = needs practice, 3 = a small window, 4 = a window of a few
ticks, 5 = one or two ticks. The full tables, the scripts that produced them and the
demo inputs are in `research/tech/` (one report per area, named in each heading) and
`research/lab/`.

## 1. Numbers worth knowing by heart

| What | Value |
| --- | --- |
| Run speed | 2.52 px/tick unarmed, 2.10 armed (90% of it after 22 ticks) |
| Jump | fixed height: apex 23.85 px (1.5 tiles) after 19 ticks, 36 ticks in the air; holding the button longer changes nothing |
| Running jump | 60 px from the press (57 px from the last step to the landing, 35 ticks); the takeoff halves your speed, so every jump costs about 14 ticks against running |
| Standing stab | hits from tick 1, kills up to a gap of 43 px, 23 ticks long |
| Throw | the sword leaves 15 ticks after the press |
| Punch or kick | punch at a gap of 22 px or less, kick beyond |
| Death | the game freezes 6 ticks on every kill; the dead player is back 120 ticks later |
| Fresh spawn | cannot be hurt for 15 ticks (44 after the leader enters a new room) |
| Fencing range | within 58 px of a facing opponent you walk (1.4 px/tick) instead of running |
| Press buffer | a jump pressed up to 9 ticks before landing fires on the landing tick |
| Fall | 16 ticks for one tile, 22 for two, then 5 more per tile; no landing lag from any height |

## 2. Movement (`verified_movement.md`, `verified_momentum.md`, `verified_cancels.md`)

| Technique | What it does | How | Window | Diff. |
| --- | --- | --- | --- | --- |
| Coyote jump | jump after leaving a ledge | jump | the leave tick and 5 more after a run, a walk, a glide or a backward fencing step; 5 ticks after sliding off; 2 ticks in a running kick; none after a stab or a fleche | 2 |
| Landing buffer | the next jump fires on the landing tick | press jump before landing | 10 ticks | 1 |
| Buffered hop | a hop out of the landing buffer is always the same: 54.4 px in 36 ticks, whatever the run-up; a chain of them moves at 1.5 px/tick | jump again before you land | 10 ticks | 1 |
| Air control | the direction steers the whole jump: a full-run jump lands anywhere from 31 px behind its takeoff to 57 px ahead | let go to land short (at takeoff: 12 px; after 8 ticks: 26; after 16: 39; after 24: 50); hold back to stop or turn | - | 2 |
| Coyote turn-back | undoes a run off a ledge: back on top 37 to 40 ticks after leaving | back + jump in coyote time, keep holding back | press 1 to 5 ticks after leaving, hold back 16 ticks or more | 2 |
| Platform save | walk off a platform one tile wide and land on it again | back + jump in coyote time, hold back 4 to 12 ticks, let go | 5 ticks | 3 |
| Far-wall jump | a dry pit of 5 tiles: the jump meets the far wall 19 px below its lip and one wall jump lifts you out | jump in coyote time or within 4 px before the edge, hold toward, press jump again at the wall (mashing works) | 6 ticks for the takeoff; 6 tiles never (0 of 700 tries) | 2 |
| Run off | the fastest way down any drop or stairs: a jump down costs 14 ticks | hold the direction | - | 1 |
| Kick dive | the only fast fall: an unarmed kick in the air lifts the cap on falling speed (6 tiles in 46 ticks instead of 51, 10 tiles in 47 instead of 62) | attack while falling | the first 20 ticks of the fall | 1 |
| Kick edge cancel | a running kick that goes off a drop ends on landing: the next jump is 7 ticks earlier | unarmed, attack about 6 px before the edge | - | 2 |
| Fleche leap | a fleche off a drop keeps its 3.2 px/tick in the air: 62 px out after a drop of one tile (running off: 29), 107 px after eight (80) | armed, tap attack about 12 px before the edge | onto lower ground only: it never rises | 2 |
| Step hop | a step one tile high at full speed costs 14 ticks and its face is never touched | jump 16 to 48 px before it | a band of 33 px (29 armed) | 1 |
| Step kick | a step two tiles high: 27 ticks at best | jump 2 to 24 px before the face and wall jump as you touch it | the wall jump while still rising | 2 |
| Shove | walking into a standing body pushes it along at 0.7 px/tick; at a ledge it falls and you stay | hold toward it, let go 3 to 16 ticks after contact | 14 ticks (later, you follow it down) | 2 |
| Slide | low and fast: passes under mid and high guards and through bodies; 61 px long unarmed, 45 armed | from a run, hold down and press jump | from run tick 6 (8 armed) | 2 |
| Slide cancel | out of the slide straight into a run, keeping 1.67 px/tick | release down and press jump | from slide tick 15 | 2 |
| Landing slide | slide 5 ticks after landing with the speed of the jump | hold toward + down, press jump around the landing | from 4 ticks before the landing to 3 after | 2 |
| Neutral-tick turn | turning around is 2 ticks faster with one tick of no direction in between | direction, nothing for one tick, other direction | exactly 1 tick | 3 |
| Jump turn | the fastest way back to where you turned: 14 ticks (12 armed) | jump and hold back | - | 1 |
| Forced run | run although an opponent is in fencing range | down + direction + jump from a stance | same tick | 2 |
| Fleche | a hopping stab out of a run: 3.2 px/tick for 10 ticks, 8.8 px gained over 20 ticks | tap attack while running armed | let go within 6 ticks | 2 |
| Glide stab | an instant stab out of a full run, with no wind-up: 4.6 px in its first tick | let go of the direction and press attack on the same tick | 1 tick for the fastest | 2 |
| Landing stab | a ground stab at once on landing, instead of the air attack's wind-up | attack on the landing tick of a running jump | exactly 1 tick | 4 |
| Stab to jump | jump on the first free tick after a stab | jump on stab ticks 15 to 24 | 10 ticks | 1 |
| Throw-away sprint | throwing the sword makes you 20% faster; it pays off beyond about 400 px | hold attack 17 ticks while running | - | 2 |

Not worth doing (measured, and slower than running): bunny hopping (1.5 px/tick on
average), air kicks for distance, any chain of attacks over a long stretch, jumping down
a drop, hops under a low ceiling, stutter steps of any kind.

There are no pivots: a jump, slide or attack pressed together with the other direction
still goes the old way (the turn takes 6 to 7 ticks). An attack in the air never shortens
a jump. A ceiling one tile above the floor stops a jump at 15.7 px, halves its speed and
ends it after 23 ticks and about 35 px. Corpses are not solid.

## 3. Walls (`verified_walls.md`)

| Technique | What it does | How | Window | Diff. |
| --- | --- | --- | --- | --- |
| Wall jump | up and 2.0 px/tick away; three per air time, each weaker (vy -2.60, -2.05, -1.68) | jump in the air with a wall within 6 px of your feet | from jump tick 6; presses on ticks 3 to 5 are kept | 1 |
| Wall climb | one wall is enough for 3 tiles (41 ticks) or 4 tiles (64 ticks); 5 are impossible | hold toward the wall, jump on tick 1, wall jumps on ticks 6 and 22 | 719 of 1024 timings work for 3 tiles | 3 |
| Chimney climb | in a shaft one tile wide an armed player climbs without end (8 tiles in 437 ticks) | wall jump, attack on the next tick (it resets the count of three), buffered jump at the other wall | attack 1 or 2 ticks after the jump | 5 |
| Ledge kick | a wall jump off the side of the ledge you just ran off: forward at 2.0, up at 2.6 | jump 6 or more ticks after leaving, feet within 6 px of the edge | - | 3 |
| Flat wall kick | a level dash off a wall (vx 2.0, no height) | hold down on the tick you press jump | the press tick | 2 |
| Wall hang | hang on a wall for as long as you like; catches any fall | hold toward the wall while falling against it | the first contact tick | 1 |
| Hang attack | unarmed: a kick that lands 33 px out; armed: tap = stab, hold = the fastest and highest throw in the game | attack while hanging | - | 2 |
| Wall jump over a guard | passes over an armed opponent 24 to 64 px from the wall, whatever its guard | wall jump and hold toward | - | 2 |
| Pit recovery | wall jumps off the pit's wall bring you back up; falling into a pit 1 or 2 tiles wide with the direction held you hang 13 to 18 px below the lip by yourself | hold toward the wall and jump | by mashing: the first jump up to 38 px below the edge; with the best timing 56 px (pits 1 or 2 tiles wide) or 32 px (3 or 4 wide) | 2 |
| Hang step | lowers a hang as far as the wall goes; the three wall jumps stay unused | hold down to slide, let go: you hang again 3 to 7 ticks later | - | 1 |

A player hanging 24 px up cannot be reached by any standing stab, and only swords flying
9 to 27 px above its feet hit it. A one-tile lip on top of a wall stops every climb.

## 4. Sword against sword (`verified_swords.md`)

| Technique | What it does | How | Window | Diff. |
| --- | --- | --- | --- | --- |
| Guard height | a stab is blocked only by a guard at the same height | hold up, nothing or down | full height after 5 ticks | 1 |
| Mid skewer | a sword held still kills: mid beats a high or low guard on contact; high against low kills both | walk into the opponent at mid | - | 1 |
| Stab chain | the next stab with no pause | press attack again on stab ticks 15 to 24 | 10 ticks | 2 |
| Press | in a bind (blades touching), knocks the opponent back 36 px and stuns it 30 ticks | hold up or down where the opponent is not, then attack | - | 2 |
| Press disarm | as the press, and the opponent's sword flies off | attack 2 to 8 ticks after you start holding up or down | 7 ticks | 3 |
| Reversal | turns a press against the presser: disarm or stun | hold the direction opposite to their press, then attack | about 6 ticks for the disarm | 3 |
| Low punish | kills an opponent who stunned itself by attacking from mid into a high or low bind | low stab 5 to 33 ticks into its stun | 29 ticks | 2 |
| Whiff punish | kills during the recovery of a missed stab | stab some ticks after their press | gap 46: ticks 12 to 22; gap 58: ticks 2 to 10 | 3 |
| Last-moment block | block by changing to the attacker's height as the stab arrives | switch guard | on the press tick at gap 30, up to 2 ticks later at gap 40 | 3 |
| Low jump stab | beats a high guard from the air | jump toward, hold down, tap attack | gap 30 to 90, wide | 2 |
| Round-start fleche | kills a passive mid guard on tick 25 of the round | hold toward + up from tick 1, tap attack on ticks 7 to 14 | 8 ticks | 2 |
| Pit push | a block, press or disarm next to a pit sends the victim in | any of them with the pit behind the victim | gap 20 to 30 | 2 |
| Slide under a guard | passes a mid or high guard; an armed slider kills on the way at 14 to 20 px | slide | dies to a low guard | 3 |
| Fast runner | an unarmed runner at full speed slips past an idle high or low guard | run from 80 px or more | mid guard always kills | 2 |
| Block punish | kills a stabber whose mid stab you blocked, while it is still in its 32 ticks of recoil | hold down or up and stab, 12 ticks or more after the block at a gap of 20 px (11 at 26, 10 at 36) | up to 30 ticks after the block; at gaps of 30 and 40 the block pushes the stabber out of reach | 2 |
| Step-down stab | from the top of a one-tile step, a low stab carries you off the edge and kills a standing player below on tick 10 or 11 | stand 8 px or less from the edge, hold down, attack | gap 24 to 46; from 24 px back it never connects | 2 |
| Jump read | a jump toward a low stab kills the stabber on tick 7 to 10 | mid guard, jump toward 1 to 3 ticks before the stab comes | gap 16 to 24; on the same tick or later it fails | 4 |
| Jump-over skewer | a jump over a high stab, then walking on with the sword at mid, kills the stabber | jump toward on the stab's tick or up to 3 ticks before it, keep holding toward | gap 16 to 26 (from 22 on the window narrows) | 3 |

Trades: two stabs at different heights pressed close together kill both: within 1 tick
of each other at a gap of 30 px, 2 at 38, 3 at 46 (outside that the earlier press wins).
Stabs at the same height never kill. A stab beats every unarmed strike it meets. After a
double kill nobody has the GO: both come back 132 ticks later in the middle of the room,
as at the start of a round. So a trade is a win for whoever was behind, and the leader's
answer to a different height is to match it or step back, not to stab.

Height: a step of one tile is a wall for the player below. None of its ground attacks
(stabs, fleches, fists) ever touches the player on top; only a jump stab (gap 20 to 56)
or an air kick does. With two tiles of height nothing reaches up at all. Low ceilings
change only jump attacks: a tunnel one tile high still fits a standing player.

Who acts first (ticks after the contact, measured; minus = the attacker is slower):
blocked stab -25 to -30, blocked fleche -28, blocked jump stab -13; punch +1 on hit and
-16 blocked; kick +9 on hit and -17 blocked; hop kick +10 and -16; air kick +22 on hit
and -4 blocked; a press that takes the sword +4.

## 5. Thrown swords (`verified_things.md`)

| Technique | What it does | How | Window | Diff. |
| --- | --- | --- | --- | --- |
| Throw | the sword leaves 15 ticks after the press | hold attack while running or in the air (from a stance: hold a direction first) | hold through tick 14 | 1 |
| Feint | the wind-up becomes a fleche | let go on ticks 6 to 14 | - | 1 |
| Aim | 11 angles from 45 degrees up to 45 degrees down | hold up or down during the last 5 ticks of the wind-up; each tick is one step | 1 tick per step | 2 |
| Far lob | kills at 208 to 392 px | up on the last tick of the wind-up only | 1 tick | 2 |
| Wall throw | the fastest and highest throws (apex 240 px) | attack while hanging on a wall or after a wall jump | - | 3 |
| Bank shot | a lob comes back off a wall and kills a guarding target from behind | for example: jump, attack on jump tick 2, from 160 px | per position | 4 |
| Window shot | a throw through a hole one tile high | the right angle from a band 24 px wide | 24 px | 4 |
| Wall return | throw at a wall and catch your own sword on the way back | wall 70 px away: jump 32 to 39 ticks after the press | 8 ticks | 3 |
| Double throw | the fastest way to throw twice: 55 ticks between the two | throw, slide over a spare sword 16 px ahead, throw | - | 3 |
| Reload on the spot | a second throw from a sword at your feet: 52 ticks between the two | down + jump pressed 11 to 19 ticks after the sword leaves and held (the pickup happens 20 ticks after it leaves), then direction, attack | a short tap before tick 19 becomes a jump | 2 |
| Duck-flat throw | a flat throw straight after a duck pickup leaves dead level (4.00 px a tick, no rise): it flies 5 to 7 px lower than the usual flat throw, along the floor | duck pickup, then throw with no aim at once | gone after a jump or some ticks of up before the throw; one tick of up on the ninth tick of the wind-up gives the usual flight back; full up and full down are not changed | 3 |
| Throw block | a guard at the height the sword arrives at knocks it down | face it, right height | per distance | 3 |
| Jump reflect | an armed jump toward a flying sword deflects it; the jump goes on to kill the thrower | jump toward and hold toward | 80 px: jump ticks 5 to 25 | 3 |
| Shoot-down | two swords within 8 px of each other collide; the faster one stops | throw into a throw | - | 4 |
| Sword on a mine | a sword that lands on a mine is launched again and again; swords lying near a blast fly off and kill | bounce a sword onto a mine | no fixed cycle: 62 to 231 ticks under an open sky, 97 to 101 under a ceiling 112 px up; the launched sword cannot be caught in the air | 2 |

A neutral throw kills an unarmed standing target at 70 to 200 px (in 29 to 66 ticks); a
flat throw out of a run kills one from 42 to 246 px. Ducking dodges a flat throw only when
it is pressed within about 100 px, a jump within about 114 px: further out the sword has
sunk into the box. Armed guards block a flat throw in bands of distance (mid at 114 to 138
and 174 to 198 px, high at 66 to 114, low from 138 on). Your own throw kills you off a wall
12 to 80 px in front of you.

## 6. Picking up and catching (`verified_pickups.md`)

| Technique | What it does | How | Window | Diff. |
| --- | --- | --- | --- | --- |
| Duck pickup | takes a sword within 13 px of your feet | down + jump, standing still | armed on that tick | 1 |
| Slide pickup | takes a sword on any tick of a slide, without losing speed | slide over it | every slide tick | 2 |
| Slide stab | the first stab after a slide pickup keeps the slide's speed (4.3 px/tick) | attack on slide ticks 7 to 16 | 10 ticks | 2 |
| Air catch | an unarmed jumper takes a flying sword that passes within 9 px under its feet | be in the air | - | 3 |
| Catch a throw | jump onto an enemy's throw and you hold it | jump so that your feet pass just above it | 2 to 6 ticks, by distance | 4 |
| Volley | catch and throw back from the same jump | attack one tick or more after the catch | earlier is a kick, and the catch is lost | 3 |
| Punch disarm | a punch at 10 to 30 px knocks the sword out of an idle hand, toward the puncher | punch, then jump (ticks 6 to 45) to take it | - | 2 |
| Steal a death drop | an unarmed player takes the sword a dying one drops | jump at once, or duck from tick 21 | - | 1 |

## 7. Fists (`verified_unarmed.md`)

Punch: 12 damage, 12 ticks of stun. Kick: 25 damage, 27 ticks. Both double from behind.

| Technique | What it does | How | Window | Diff. |
| --- | --- | --- | --- | --- |
| Height block | a standing unarmed player blocks a strike at its guard height | hold up, nothing or down | within 3 ticks of a punch, 7 of a kick | 3 |
| Height mixup | changing height just before a punch cannot be reacted to | up or down 2 ticks or more before attack | - | 3 |
| Hop kick | a hopping kick with 24 to 36 px of reach | from a run: toward + attack; from a stance: down + toward + jump + attack | - | 2 |
| Hop-kick lock | the victim never leaves its stun; a passive one is dead on tick 79 | press again on each landing tick | the landing tick or later | 3 |
| Lock breaker | holding up blocks the third hop | hold up | from the second hit | 1 |
| Cross-up | jump over the opponent and hop-kick its back twice: dead on tick 64, whatever its guard, armed or not | toward + jump, then hop on landing | the landing tick | 2 |
| Ring-out | a struck player slides a fixed distance and falls if the edge is closer | strike near an edge | edge within 12 px (punch), 26 (kick), 30 (hop kick), 22 (air kick) | 2 |
| Mine kick | kick the victim across a mine: it lights while the victim is stunned | kick toward the mine | within 26 px of it | 2 |
| Stun exit jump | a jump pressed in the last 10 ticks of a stun fires on its last tick | jump | 10 ticks | 2 |
| Edge save | survive a kick toward a pit | walk into the kick (your own speed is added to the knock), or a buffered jump back | - | 3 |
| Air kick | 25 damage and disarms a mid or low guard | jump toward, attack 13 to 31 ticks later | gap 32 to 52 | 2 |
| Slide cross-up | slide through and punch from behind for double damage | slide, then back + attack | - | 2 |
| Corner kick combo | with the victim's back to a wall, a second strike after an up kick cannot be blocked or escaped: the only true combo in the game | hold up, kick; then toward + attack 10 to 24 ticks after the hit | 15 ticks; the second hit lands on tick 27 at best | 2 |
| Air kick chain | an air kick that hits a mid guard, then hop kicks from the landing on: kills most answers by tick 127 | jump toward from 44 px, attack on air tick 14, then hop kicks | passive mid guard, mashed jump and mashed attack survive | 3 |

An unarmed player who runs away is never caught on open ground. A stunned player has no
safe tick and cannot block, yet on open floor nothing is guaranteed after a hit: walking
away beats every follow-up (a kicked victim slides 55 px, out of reach). There is no
infinite in the corner either: mashing jump gets out of every loop tried.

## 8. In the air (`verified_aerial.md`, `verified_crossgame.md`; flat ground so far)

| Technique | What it does | How | Window | Diff. |
| --- | --- | --- | --- | --- |
| Air fleche | a stab from the air | tap attack in the air | comes out 6 ticks after the press; at least 7 ticks before landing | 2 |
| Blade jump-in | a sword held out kills on contact with no press at all | jump at the opponent | gap 50 to 56 against a mid guard | 2 |
| Head bounce | landing on a head squashes the victim (15 ticks in which it cannot block) and bounces you 11 px up | fall onto it, within 8 px | - | 2 |
| Bounce jump | a running jump that comes down on a standing head gets a second arc: it lands 90 to 105 px out in 62 ticks (a plain jump: 58 px) | jump 48 to 60 px before the body and hold the direction | 13 px | 2 |
| Bounce stab | kills an armed, guarding opponent | head bounce, drift 2 to 6 px past, attack | tap 12 to 14 ticks after the bounce | 3 |
| Pogo lock | standing on a head squashes it again and again (60% of the time) | stay over it | 4 px of tolerance | 3 |
| Pogo escape | the victim gets out by mashing attack (28 ticks) | attack | - | 1 |
| Anti-air | a high guard blocks the air fleche and kills an unarmed kicker | hold up | before the hit | 1 |
| Air against air | the one who jumped earlier wins | jump 4 ticks or more before the opponent | - | 2 |

## 9. Spawns, freezes and buffers (`verified_spawns.md`, `verified_iframes.md`)

| Fact or technique | What it does | How | Window | Diff. |
| --- | --- | --- | --- | --- |
| Respawn place | the dead player comes back 64 to 96 px in front of the leader; the spot is decided by the game's random numbers at the death | - | - | - |
| Meaty respawn stab | a stab whose tip arrives as the spawn's safe ticks end kills it one tick later (16 ticks after it appeared); so does a sword simply held out while walking in | from a gap of 30 px, stab 5 to 7 or 11 to 12 ticks after it appears | 5 ticks of 14; a stab pressed earlier pushes the safe body away and misses, and from 16 px no press kills | 3 |
| Lethal while safe | a fresh spawn's own sword kills during its 15 safe ticks | (the spawn) stab or run at the camper | - | 2 |
| Freeze buffer | a press during the 6 frozen ticks of a kill comes out on the first tick after | press during the freeze | 7 ticks | 1 |
| Hold through respawn | jump held through your own respawn jumps on the landing tick; attack held throws at once | hold | - | 1 |
| Hold through the countdown | whatever is held when the round starts acts on its first tick | hold | - | 1 |
| Room-entry buffer | a spawn frozen by the leader's room change keeps its presses for its first free tick | press during the 30 frozen ticks | - | 1 |
| Border speed | running into the edge of the screen keeps your full speed for the moment the way opens | hold toward the edge | - | 1 |
| Ledge spawn kill | a spawn that appears 8 px from a drop is pushed off it by one strike while it is still safe: pits and water do not care about safe ticks | lead so that it appears at an edge (the room the karate map starts in: as the first player stand at x 1800 to 1832 and it appears at 1896, at the end of a floor over the water), then one stab, punch or kick toward the drop, or walk into it | a stab 8 ticks or more after it appears, a punch or kick from 4 on; a spawn 24 px from the edge never falls | 2 |
| ... and the answer | a spawn that walks toward the leader, or jumps as it lands, is never pushed in | hold toward the leader from the first tick | - | 1 |
| Border revive | a leader killed on the very tick its body crosses into the next room is back after 7 ticks instead of 120 (frozen 30, safe 15), 160 px behind the new leader: it loses the GO, not the two seconds | (the killer) stab a runner as it crosses any room border | 1 tick | 5 |

## 10. Hazards (`verified_hazards.md`)

| Fact or technique | What it does | How | Window | Diff. |
| --- | --- | --- | --- | --- |
| Mine | lights when feet stand on its tile, or a sword or spike ball bounces on it; five beeps, then the blast 44 ticks after it lit; kills within 24 px, pushes out to 32; walls do not shield | - | - | - |
| Mine high jump | 52 px high instead of 24 | stand on the mine, hold no direction, jump on the fifth beep | 32 to 37 ticks after it lit (6 ticks) | 3 |
| Mine long jump | the same height, landing 66 to 84 px away: crosses 4 tiles of water or pit | the same; hold the direction only from the blast on | 5 ticks | 3 |
| Mine wall climb | with a mine at its foot a wall of 5 tiles can be climbed (4 is the limit without) | mine jump, then three early wall jumps | 5 tiles: wide; 6 tiles: one exact timing | 4 |
| Mine push | standing 24 to 30 px from a blast throws you 15 to 20 px, alive | stand there | 6 px | 1 |
| Coyote pit jump | a pit of 4 tiles by a plain jump | jump 6 to 10 px past the edge | 3 ticks | 4 |
| Boosted coyote jump | a pit of 5 tiles with no far wall to kick (with one, the far-wall jump of section 2 does it without a mine) | run over a lit mine at the edge; coyote jump 5 or 6 ticks before the blast | 1 or 2 ticks | 5 |
| Water | kills when the feet enter it, and there is no coyote time over water: a running jump crosses 3 tiles, no more | - | - | - |
| Spikes | kill only landings (any fall of more than 0.6 px) and feet rising into them; walking, running, sliding and being knocked across them is safe; safe ticks do not protect | - | - | - |
| Spike take-off | a jump may start on spikes: only where it comes down counts. One stone tile in a field of spikes is hit from 7 takeoff ticks in a row; a buffered hop on from it clears 3 more tiles of spikes only from the stone's last 6 px | - | - | 2 |
| Spike sides | the side of a spike tile, standing or hanging, is an ordinary wall: you hang on it, wall jump off it and kick off it. A spiked post 2 tiles high, 2 tiles past the end of a block of teeth, is crossed by two kicks (post, then the block's back face, then over): 150 to 370 working pairs of kick ticks for each of 9 takeoff ticks, none of them deadly | - | wide | 2 |
| Spike ceiling | only the feet count, so running under it is always safe; 1 tile of room: no jump at all (it dies on its ninth air tick, 15.7 px up), but at a full run the last 12 px under the teeth are safe to leave from (the feet are out before the ninth tick). Jumping toward a mouth of teeth at a full run: from 13 px or less before it you rise into it; from 15 to 41 px you hang on the side of the first tooth (letting go drops you on the mouth's first tile); from 43 to 46 px you bump the tooth and drop in 1.1 tiles deep; from 48 px or more you land under the teeth or before them. Between two mouths, a gap of 4 tiles takes a full-hold running jump on 7 ticks in a row and a gap of 3 tiles on one tick at best: there the direction is let go in the air (anywhere from the 2nd to the 24th air tick) or tapped back on the press. 2 tiles of room: plain jumps; 3 tiles: a mine jump dies; 4 tiles: only wall-jump chains die | - | - | 3 |
| Thrown fuse | a thrown sword lights a far mine when one of its bounces lands on the mine's tile | throw from the right distance (bands 10 to 20 px wide, 140 to 320 px away) | blast 76 ticks or more after the release | 4 |
| Mine chase | a chaser 90 to 120 px behind you (40 to 80 if it is armed) dies in the blast of the mine you ran over | run over the mine | a band of 30 to 40 px | 2 |
| Blast ring-out | a body 23 to 30 px from the blast is thrown into water or a pit that begins 40 px from the mine | light the mine and step back | 8 px | 2 |
| Blast on spikes | on spikes the blast kills out to 30 px: the pushed body dies when it lands from the small hop | - | - | 1 |
| Safe ride | a fresh spawn survives any blast and is thrown by it | be in your safe ticks | - | 2 |
| Spike ball | kills feet within 10 px; lies still until a blast throws it; lights the mines it bounces on (built-in map 2 has a ball over a mine that fires every 89 ticks) | hop over it: 4 px of air are enough | - | 1 |

Not worth doing (measured): mines for speed along the ground (a run through the push
is at best 1 tick faster, every boosted jump is slower), a second mine for a second
boost, holding a direction during a mine jump (it lowers the jump to 40 to 45 px).

## 11. Oddities and bugs (`verified_glitches.md`, `verified_walls.md`, `verified_swords.md`)

- In a bind of high against low only one player's stab stuns; the other's is blocked.
  With the second player on the left it is always the left one. With the first player
  on the left it is the first player in the left half of the room, nobody for a strip of
  16 px at the middle, and the second player (on the right) in the right half.
- Holding left and right together runs right, but an attack then faces left if the
  opponent is on the left.
- A stab into a wall while moving freezes you 3 ticks and lasts 35 ticks instead of 23.
- A wall jump followed by a throw back toward the wall kills the thrower.
- Swords vanish at the borders of the room in play. A throw toward the exit disappears
  a few pixels before the border, so a throw at a runner who is about to cross is wasted,
  and every sword left lying in the old room is gone the moment the leader crosses.
- A leader killed on the tick it crosses a border (any border, not only the last one) is
  back 7 ticks later (the row in section 9).
- Dying in the last room before touching the pool leaves the match stuck: both dead, no
  leader. It takes a hazard in the last room; none of the built-in maps has one.
- Nobody walks on a roof. A body that comes down on the top row of a room from above is
  pulled into the roof and pushed out below, into the room.
- With 13 swords lying about, every new one (a throw, a sword dropped in death, a mine's
  fuse) deletes the oldest. A throw never fails for lack of room. No built-in room has
  that many swords.
- Where no plain stone floor lies between 32 px behind the leader and the end of the
  room, the respawn finds no place: the dead player appears in mid-air and, over a pit,
  dies again every two seconds for as long as the leader stands there. Built-in maps have
  no such spot; a map maker can build one, or has to avoid it.
- No clips: two tiles that touch only at a corner let nothing through (0 of 4,312
  bodies, 0 of 256 swords), and no sword crosses a wall one tile thick at any speed.
- The built-in CPU opponent is a guard that matches your height and never walks or
  attacks. No standing stab kills it, at any height or with any late change of height.
  What does: a jump attack (attack let go 20 ticks after the jump, from 40 to 56 px), a
  jump over it and a stab on landing, a stab in the back from 20 px, a push into a pit.
  Low kicks and high punches take its sword.
- A strike by the second player knocks the first 2 px less far than the other way round.

## 12. What kills you (traps to know)

- Attacking from mid while the opponent holds a high or low bind stuns you for 30 ticks.
- Sliding into a low guard.
- Running into any sword that is not at your own guard height, however still it is held.
- Throwing at a wall 12 to 80 px away.
- A wall jump followed by a throw back toward the wall.
- A throw in the air with a wall 1 to 8 px in front of your feet: the sword starts inside
  the wall and kills you on the tick it leaves (from 12 px on it flies).
- Standing still after a respawn next to a drop: one punch pushes you in, safe or not.
- A full-run jump taken 16 to 40 px before the mouth of a tunnel one tile high (44 px
  armed): the feet meet the face of its roof and you hang there until you press down.
- Down and jump pressed 5 to 12 ticks before a landing: nothing happens when you land,
  not the slide and not the jump either (4 ticks or less before it: the slide).
- A hit that knocks you off a ledge leaves you stunned in the air for 27 ticks: no
  coyote jump saves you from that.
