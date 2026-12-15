
## 13. Frame data and constants (unarmed)
| move | startup (first hit tick) | active | total (miss / hit / blocked) | lunge | damage F/B | victim stun | slide | attacker hitstop |
|---|---|---|---|---|---|---|---|---|
| punch | t2 | to t7-t8 | 19 / 14 / 19 | vx +2.0 | 12 / 24 | 12 | 13.7-14.5 | 1 |
| standing kick | t3 (t5-t10 by distance) | to t11 | 22 / 24 / 24 | vx +2.56 | 25 / 50 | 27 | 25-27 | 2 |
| run kick / hop from run | ~t4-t8 | - | ~20 | vx 3.0 | 25 / 50 | 27 | 28-30 | 2 |
| hop kick (stance entry) | t8 at 28 px | until landing (t20) | 20, chain on t21 | rises 6.8, travels 33-43 | 25 / 50 | 27 | 28-30 | 2 |
| air kick | press+1 | until landing | ends on landing | none | 25 / 50 | 27 | 21-23 | - |
| duck attack | as punch/kick | | | | 12-25 / 24-50 | | | |
| slide kick | slide tick 16 (buffer 6..15) | | | vx 2.70 | 25 / 50 | 27 | | |
| walk push | contact | while held | - | 0.69 px/tick | 0 | none | - | - |

| constant | value |
|---|---|
| punch/kick switch | gap 22 / 23 px |
| kick reach | 31 standing, 36 from run, hop 24-36 vs mid guard |
| guard hand y (up / mid / down) | 138.9 / 143.6 / 148.8; block tolerance 4 px; aim moves 10 units/tick |
| knock decay | x0.925 per tick; no input influence during stun |
| corpse slide after a killing kick | 40.8 px |
| body radius / contact gap | 6 / 11.86 px |
| walk push speed | 0.69 px/tick; runner into body: speed halved on contact |
| unarmed run speed | 2.52 px/tick (armed 2.0) |
| stun exit | jump buffered from stun end-9, fires on the exit tick; attack only from exit+1 |
| pit fall | feet x past the edge tile boundary; death at y > 192, ~25-34 ticks after leaving |

## 14. Myths and negative results
- "Hold back to reduce knockback" (Smash DI): no influence at all during the stun; only the velocity you had at the
  hit counts.
- "Push a body by running into it hard": the run is halved and turns into a walk push; no burst.
- "A corpse blocks a doorway / can be kicked": corpses do not collide and cannot be hit.
- "Mashing attack breaks a stun": attack presses during a stun are discarded every tick.
- "Ducking or sliding attacks are special moves": the duck attack is an ordinary punch/kick aimed by the held
  direction; the slide attack is an ordinary kick.
- "A wall behind a mine pins the victim": at the distances a kick reaches, the wall changed nothing (uhzA = uhzB).
- "The hop chain is inescapable": holding up blocks it after two hits (answer: switch to mid punches).
- "You can catch a runner with hop kicks": no; the hop travels ~2 px/tick, a runner does 2.52.
- The run kick with up aim from 40-60 px did not connect in c1/c4: it only reaches 36 px (it needs closer starts).
- "Same tick at the same x, the first player (p0) wins": no, both get hit (10).
- The slide cross-up in c6 C failed only because the slide stopped short of the victim (setup error); verified_crossgame
  2.5 measures it working (24 per punch).

## 15. Coverage
| mechanic | swept | not swept |
|---|---|---|
| punch/kick selection, reach, frame data | gap 6..50 by 1, both facings, 4 directions (b1) | ceilings, platforms |
| guard / block / mixups | switch tick -6..+8, 3x3 heights, reaction delay 0..12 (b2, b3) | p1 as defender in mixups |
| trades | offset -4..+4, gaps 14-31, both slots (b3); same-x overlap, back-to-back (c7) | trades in the air |
| hop kick | entry 10 inputs x 4 start states, chain press tick 8..30, gap 10..60 x 6 postures x front/behind (b5); armed guards (c5) | hop on slopes/steps |
| lock escapes | 7 victim behaviours x 6 relaunch inputs (c7) | mixed relaunch policies |
| stun / exits | 5 hit types x 5 actions x press tick -4..+32 (c3); held input x 7 (c3b) | squash exits (aerial agent has them) |
| knock into hazards | d 0..70 by 2 x 14 methods x p0/p1 (pit); d 0..40 x 7 methods x 3 victim behaviours x p0/p1 x 4 hazards x 2 maps (c4) | ledge drops that survive (plat3), hanging spikes, ceilings, the room border |
| pushing | walk/run x hold length 5..80 x d 0..60 (c2); 4 other contacts; 5 victim answers | pushing an armed player (blade), pushing up/down steps |
| unarmed vs armed | 18 approaches x 3 guards x gap 6..80 by 2 (c5); 6 approaches x 3 guards x stab tick 0..36 (c10); whiff punish k 1..40 x 2 gaps | p1 as the unarmed attacker; armed dummy that turns |
| kill routes | 6 dummy behaviours x 3 starts, beam search depth 6 width 8, 157 macros (c8) | random dummies, starts at walls/edges |
| corpses | slide, walk/run/slide/kick/hop through (c7) | corpse vs thrown sword, corpse on pickups |
| modes | karate arena vs swords map: damage, respawn (c7) | built-in maps 0-4 |
| environments | flat (karate arena, ENV=flat), pits, own hazard maps | walls/ceilings/shafts ENVs for strikes (only the room border at x~1048 in session 1) |
Slot (p0/p1) was swapped for every hazard sweep; all other tables use p0 as the attacker.

## 16. For the mod: solo drills against a scripted dummy
All ticks count from the first tick the player can act; "dies" ticks are the dummy's death tick in the lab (the mod can
detect the ring-out earlier by the dummy leaving the floor over a pit). Dummy "passive" = holds nothing (mid guard).
| # | drill | start | dummy | goal | bronze | gold | perfect (measured) |
|---|---|---|---|---|---|---|---|
| 1 | **Ring-out** (teaches knock distance) | pits map; dummy 20 px from the pit edge facing the player, player 100 px from the dummy | passive | knock it into the pit without falling in | any method, dies by t110 (walk-push t94) | t85 (needs a run kick or hop) | **t80**: run 37 ticks, toward+attack (hop from run); 28 of 60 run lengths work |
| 1b | Ring-out, spike pit | uhzA; same distances, 16 px spike pit | passive | onto the spikes | t100 | t74 | **t69** |
| 2 | **Edge geometry** | dummy at d = 12, 20, 26, 30 from a pit edge (4 rounds), player 28 px away | passive | pick the strike that reaches: punch (d<=12), kick (<=26), hop (<=30) | 2 rounds | 4 rounds | 4 rounds with no wasted strike |
| 3 | **Mine kick** | uhzB; dummy 10 px left of a mine, player 28 px behind it | passive | kick it across the mine and stay alive | dies by t70 | t62 | **t59** (up held 2 ticks, up+attack on t3; lit t15) |
| 4 | **Push, don't follow** | pits; dummy 20 px from the edge, player touching it (13 px) | passive | push it off and stay on the ledge | done | release within 3 ticks of the drop | release on the drop tick (t38 in `tech/t02`) |
| 5 | **Hop lock** | flat; dummy 28 px away, facing you | passive | kill without it ever leaving stun | dies by t100 | t79 (4 chained hops) | t79 |
| 6 | **Guard breaker** | flat; dummy 28 px away | holds up during the stun (or copies your aim) | kill it | t160 (hop + up punches) | t135 (hop, then mid punches) | **t64-65** (jump over, 2 hops in the back) |
| 7 | **Back stab, fists** | dummy 28 px away facing away | passive | kill | t45 | t33 | **t30** (hop on t1, hop on landing) |
| 8 | **Get out of the hole** (defence) | uhzA; player 20-22 px from the spike pit; dummy kicks (up aim) from 28 px | kicks once | survive | press jump toward the dummy in hit+19..+29 (11-tick window) | d 20 (window 11) | d 22 with the press on hit+19..+31 |
| 9 | **Read the hand** (defence) | dummy 14 px away changes height 2-6 ticks before punching | random heights (seeded) | block 10 in a row | 5 | 10 | 10 vs 2-tick changes (copy within 3 ticks) |
| 10 | **Punish the block** | dummy punches mid into your mid guard | punches every 40 ticks | counter-hit 5 times | counter in 3..17 after its press | 5 | 5 hits each within 4 ticks of the window start |
| 11 | **Swordless** | flat; armed dummy guarding mid (or up/low) 28 px away, player unarmed | holds its guard | kill it | disarm by air kick (gap 32-52, kick 15-25 ticks after the jump) | kill by t80 | **t63-64** (jump over, 2 hops in the back) |
| 12 | **Whiff punish** | armed dummy 50 px away stabs once on t1 | one stab | punish it | any hit without dying (hop/kick at k 7..10 after its press: 25) | disarm: air kick (jump at any k 1..40, kick 14 later) | disarm + kill before it re-arms (route not timed) |
| 13 | **Run for it** (defence) | player unarmed 60 px from an armed dummy | chases and stabs | survive 300 ticks | survive | survive without being within 43 px after t30 | (running away always works on open floor: 2.52 vs 2.0 px/tick; needs room) |
Design notes: drills 1-4 are the requested environment kills (easy to understand: "put it in the hole"; hard to
master: the run length or the press tick decides). The dummy can be placed anywhere and scripted tick by tick; no
randomness is involved in any of these numbers (seeded RNG not used by unarmed combat). For p1 as the player, knock
ranges are 2 px shorter: place the dummy 2 px closer or always make the player p0.

How a mod can tell (Yule API): victim HP drop and state (stun = state id of 0x427CA0; the lab sees it as "stun"),
sprite 60 for the hop kick, sprite 18 for the air kick, has_sword going 1 -> 0 for disarms, who died and the death y
(> 180 = pit), a mine fuse thing appearing (type 4), positions for push distances, command bits for the buffered jump.

## 17. Open questions and lab notes
- Ledges that the victim survives (falls onto a lower floor): not swept (ENV=ledges plat3/stairs); ceilings and walls
  ENVs not run for strikes. Hanging spikes and the room border as a "wall" for knock not measured.
- Why the knock is ~2 px shorter when p1 attacks (update order: the victim updates before/after the hit) is not traced.
- Hop chain into a pit with an attacker that survives: needs a "last hit = standing kick" policy; not searched.
- Unarmed vs armed with p1 as the unarmed attacker, and against an armed dummy that turns around after a cross-up.
- Same-x stacked bodies (10): can it happen in play (landing exactly on the same x)? Not tested.
- Lab: `lab.place` in the pits env with x inside the 4-tile wall at 672..704 puts the player in the wall (c2 D cells
  d >= 150 invalid). Run kick "not connecting" in c1/c4 was range, not a bug.

## 18. Evidence index (session 2)
c1 pit sweep (p0/p1, 14 methods); c2 push trace, push-and-stop, victim escapes, chain into pit; c3/c3b/c3c stun exits
and knock; c4 hazards on uhzA/uhzB; c5 unarmed vs armed guard table and stab-whiff punish; c6 duck/slide/air attacks,
cross-ups, head bounce; c7 corpses, overlap, lock escapes, modes (karate and swords); c8 kill-route search; c9 drill
numbers (ring-out, edge save); c10 armed counters; c11 mine drill and unarmed-kills-armed; c12 pit-wall cling trace.
