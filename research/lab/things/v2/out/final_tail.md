## 4. Myths and negative results
- "Holding attack while running throws" is incomplete: it needs the direction on the press tick, and fencing range
  stops it from stance. Releasing the direction after the press does not cancel.
- Run speed barely matters (+0.42 px/tick at most: a run throw flies the same arc about 12-25 px further).
- A ground full-down throw does not go down: it lobs (45 deg, apex 44 px, lands 175 px).
- Ducking does not block, and it only dodges throws that pass over its 9 px box.
- Punch/kick do not deflect swords.
- **Swords never stick** in walls, floors or ceilings: every surface bounces them (walls x-0.5, floors/ceilings
  y-0.5 and x0.75). There is no "pick a sword out of a wall": a sword that hits a wall falls to the floor below it
  and is picked up there like any lying sword (duck or slide, verified_pickups).
- A one-way `!` platform is solid for swords from below and from the side.
- A sword cannot be thrown into the next room: it is freed at the active room's edge (c7).
- A flying sword does not move a lying sword, and a lying sword does not stop a flying one.
- Respawn invulnerability does protect from swords (unlike poking 0x7C by hand): 13 ticks.
- A blocked sword is rarely a reflect kill when you stand still; the kill comes from jumping forward (2.10).
- Self-catch on flat ground: impossible (pickups); off a wall: possible (2.7).

## 5. Challenge ideas (room sizes in tiles of 16 px; times in ticks at 60/s; "press" = first attack press)
1. **Three-target gallery** (flat 33x7 room): unarmed dummies at 8, 14 and 21 tiles from the start mark; a spare
   sword lies 1 tile ahead of each throwing mark. Aims: N (kills 8-224 px: tile 8 = 128 px, dies press+41..45),
   then slide-pickup and D (ground lob) or U1 for tile 21 (336 px, U1 band 208-392). Best time about
   17 + 55 + 55 + 95 = ~220 ticks (two re-arm loops at 55 ticks, last flight ~95).
2. **Far lob** (= reference shot 1, flat 33x7): one dummy 300 px (19 tiles) away, one sword, one throw. Only U1
   (up on the LAST wind-up tick) or U2+ from a jump hit it; par press+94. Medal: gold = first try.
3. **Window shot** (= reference shot 2, map `maps/window`): wall at tile 22 with a one-tile hole 1 tile above the
   floor, dummy 2.5 tiles behind it. Solutions: stand at x 684..708 and aim U1 (24 px wide, press+67..72); stand
   at x 780..804 and lob D3 (down on the last 3 wind-up ticks, press+54..61); jump tick 10 neutral from 812..832
   (press+35..39, fastest). Gold = under 45 ticks from the first press (needs the jump shot).
4. **Bank shot** (= reference shot 3, map `maps/box`, 33x7 closed): a guarding dummy 1 tile from the right wall
   blocks every direct throw. From 10 tiles: jump, attack on jump tick 2, neutral: kills from behind at press+61.
   Alternatives: stand U1 from 160 px (press+67). Gold under 65 ticks.
5. **Wall return** (map box): throw at the wall from 70 px, jump on press+32..39, catch your own sword; or walk at
   the wall from 100 px and jump on press+21..36 (16-tick window). Chain: catch, run, throw at a dummy behind you.
6. **Deflect drill** (flat): an AI throws neutral from 80/120/160/220 px at random; the player must survive using
   the guard that matches the arrival height (up at 80, mid-stab at 120, down at 160-220), 5 in a row.
7. **Jump-forward punish** (flat): the AI throws from 80-160 px; kill it with an armed jump forward started in the
   R band (80 px: tick 5-25 after its press; 120 px: 5-40; 160 px: 11-52).
8. **Low ceiling alley** (lanes map, 1-tile tunnel 20 tiles long): every aim becomes a floor skimmer that kills
   8-148 px; dummies at 5 and 9 tiles: one throw each with a re-arm between.
9. **Mine fountain** (hazards): drop a sword on a mine (any floor bounce > 0.3 on it); 44 ticks later it is launched
   straight up (vy -3.56, lethal) and repeats every 141-147 ticks. A lying sword 12-20 px from the mine is fired
   sideways at 3.3-4.5 px/tick and kills a dummy about 150 px away (mine launcher).
10. **Shoot it down** (flat): the AI lobs (U1) from 260 px; throw neutral to hit its sword in the air (swords collide
    within 8 px: the faster one stops dead, 2.6).

## 6. Coverage (what was swept, with ranges, and what was not)
| mechanic | swept | not swept |
|---|---|---|
| throw rule / inputs | run length 1-30, press tick vs jump phase 1-36, release tick 1-15, re-press gap, direction on/after press, stance lead, fencing gap 12-400, facing, p0 and p1 (b1) | throws out of hitstop, out of a parry/clash |
| aim | all 11 aims x 75 performer states (stand, run 1-40, back, standing/running jump ticks 1-36, fall, cling, wall jump, slide, duck, landing -1..+2) (b2, c3) | aim changes mid wind-up beyond "last 5 ticks count" (predecessor B1) |
| trajectories / kill ranges | 14 performer states x 11 aims, positions every 16 px, kill bands for targets on the floor and on ledges +16/+32/+48, in open sky, a 7-tile room, and 1/2/3-tile ceilings (c3, c4) | ledges drawn as real tiles (computed from the free trajectory), targets below the thrower (pits) |
| surfaces | wall speeds 0.8-8, floor vy 0.3-6, ceilings, block corners +-4 px, pillar heights, one-way platform each side, water, spikes, mine (drop, skid, low drop, launcher 12-40 px), corpse, other swords (head-on, offsets 0-10 px, speeds 0.5-5, crossing, overtaking), lying sword (c1, c2) | spike ball vs sword, chandeliers, `E` tiles, goal tiles, high water `W` |
| target response | 9 armed responses x response tick 1-70 x 4 distances x 3 aims (c5 R1); hit box dy -12..+12 x target state (b3); 8 target states x 13 throws x 12 distances, p0 and p1 (b4) | slide under a throw (armed slide = no slide), responses of an unarmed target other than catch (pickups) |
| bounces vs thrower | 13 throws x 11 wall distances; self-catch k 16-110 x 13 distances x 2 holds (b5, c2) | ceiling rebounds onto the thrower |
| bank shots | 17 throws x 4 gaps x 3 distances x 4 target guards (c2) | bank off a ceiling, off a pillar |
| exchange | 6 aim pairs x 7 distances, offsets 0..+12 (c5 X) | negative offsets (script bug), jump vs ground exchanges |
| re-arm | spare sword 16-160 px, slide vs duck, own sword, wall return (c6, c5) | pickup tiles in ENV=swords, catch-and-return (in verified_pickups) |
| border / respawn | border both sides x 3 leader states (c7); respawn front/back/above x arrival -2..+30 (c2 R) | throwing from inside the end room |
| environments run | flat (ENV), box, sky, surf, lanes, window maps | ENV walls/shafts/ledges/pits/hazards as such (their features are covered by surf/lanes/window), built-in maps |

## 7. Cross-game hypotheses (projectiles)
- XG-SWD-7 (stab deflects a throw): **confirmed**, stab blocks with the mid window in all phases; a stab is not
  better than a held guard of the right height (2.10).
- XG-THR-2 (glide toss / momentum throw): **partly**: player velocity adds to the sword (2.2), but brakes during the
  wind-up leave at most +0.42 from a run; the fastest swords come from wall-jump and falling down-throws
  (vy up to +7.3, speed ~8 px/tick) (c3).
- XG-THR-4 (catch-return): see verified_pickups 3.3 (volley: air throw starts the tick after the catch). A catch on
  the landing tick (wall return late band) is a ground pickup and needs a run start for the next throw (2.13).
- XG-THR-5 (Z-drop / plant a sword): full down from a jump at the apex lands the sword 12-16 px ahead on release+1
  and it stays lethal to 350-370 px of skidding (c3 sjump18 D); from the ground it lobs instead. Not a drop.
- XG-THR-6 (two-shot vs catcher): the fastest second throw is 55 ticks later on the ground (2.13), so two-shot
  pressure is not possible without the catch-volley.

## 8. Open questions and lab problems
- Negative offsets of the throw exchange (P1 earlier) were mis-scripted (c5 X2): the o > 0 half is valid.
- Throws as P1 for every aim (p0/p1 vy asymmetry measured only for neutral): edge cells flip (b4).
- `lab.place` followed by only 5 settle ticks left a player still falling at x 1000 in ENV=flat (dbg_border): use
  10+ ticks.
- Not measured: spike ball vs sword, throwing down a shaft or across a pit (code: a sword below the map is freed),
  ceilings bouncing a sword back onto the thrower, the natural walk-off throw (ledge), throws during hitstop.
- Lab: b5's front/back detection and W5 setup were wrong (replaced by c2); H1-H3 in c1 hit the map (redone in c2).
