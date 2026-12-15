# Verified: picking up swords and re-arming (EGGNOGG+ lab, instance 8)

Status: PARTIAL (session stopped). Scripts are in `<scratch>/lab/pickups/` and use the shared helpers in `common.lua`.
Outputs are in `/home/user/eggnogg/.game/inst/8/out/<script>@<env>.txt`. `<scratch>` = `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad`.
Custom map: `<scratch>/lab/pickups/maps/pkenv`. It has a corner, a tunnel 1 tile high, a tunnel 2 tiles high, a 1-tile step, a platform, a pit, water, spikes and a mine (run it with `MAP=`).
Lab problem: `lab.reset()` does not restore the second RNG (0x496DA0). `C.reset` in common.lua pokes it back to 12345. Without that, one early run gave a different result.

## 1. Summary table

| Technique | Effect | Input | Window | Diff | Use fight/speed | Status |
|---|---|---|---|---|---|---|
| Duck pickup | take a sword within 13 px below your feet | down held + jump press, standing still, no left/right held | only on the duck's first tick; armed that same tick | 1 | 5/3 | confirmed |
| Slide pickup | take a sword on any slide or crawl tick, with no speed loss | run 5+ ticks (\|vx\|>1), down held + jump | every slide tick | 2 | 5/5 | confirmed |
| Air catch | an unarmed jumper takes a flying (not lying) sword within 9 px below the feet | be airborne in the jump state | from the takeoff tick to landing | 3 | 4/2 | confirmed |
| Catch an enemy throw | stop a neutral throw by jumping onto it | jump so your feet pass just above the sword as it arrives | 2-6 ticks per band (tables in 3.3) | 4 | 4/1 | confirmed (flat floor) |
| Duck-catch an enemy throw | duck on the tick a low neutral throw arrives | down+jump | 3 ticks (D 150 and 200) | 5 | 2/1 | confirmed |
| Catch then throw (volley) | after an air catch, an air throw starts the next tick | press attack 1+ tick AFTER the catch | attack on the catch tick or before = kick, and the catch is lost | 3 | 4/1 | confirmed |
| Steal a death drop | an unarmed opponent takes the sword a dying player drops | jump at once (ticks 1..42) or duck from tick 21 | see 3.6 | 1 | 4/1 | confirmed |
| Punch disarm and steal | a punch at 10-30 px disarms an idle armed player; the sword flies toward the attacker | punch, then jump at tick 6..45 or duck from tick 39 | the victim never got it back (60 ticks) | 2 | 5/1 | confirmed vs idle victim |
| Slide stab after pickup | the first attack after a slide pickup keeps the slide speed | slide pickup, attack on slide tick 7..16 | stab on slide tick 16, vx 4.29 | 2 | 4/2 | confirmed |

## 2. Shared rule (code try_pickup, measured)
- The sword must be strictly below the feet line: sword.y > feet.y. A sword at the feet level or higher is never taken.
- Distance from feet to sword <= 13.0 px for the duck and the slide, and <= 9.0 px for the air catch (both limits inclusive: dx 12 with dy 5 is taken).
- A lying sword rests at y = feet + 6.08 (149.93..150.00 on the 143.85 floor). So a duck or slide reaches +-11.4 px of horizontal distance, the same for both facings. p10_duck.
- An air catch never takes a lying sword (byte +2 = -2). A sword at rest becomes lying on its first update, so jumping over a sword on the floor never takes it. Sword pickup tiles and death drops lie too. p30_air.
- The game does not run pickups while you are armed. The second of two swords on a slide path stays on the floor. p20.
- Moving swords: when the sword is dangerous (speed^2 > 0.5 and harmless timer 0), it is skipped when sign(sword.vx - player.vx) == sign(player.vx). A player who is still or moves toward the sword catches it. A player who moves away from it never catches it (and dies). This matches verified_crossgame.md XG-THR-1.
- Order within a tick: the player moves, then runs its logic (pickup), and swords update after the players. A sword is tested where it was at the end of the previous tick.

## 3. Techniques

### 3.1 Duck pickup (p10_duck@flat)
- Recipe: stand unarmed and idle with stance timer > 4. Hold down and press jump on the same tick, or press jump on any later tick while down is still held. Do not hold left or right: down + direction + jump from stance starts a RUN (and attack then gives a kick).
- Window: armed on the press tick (tick 1). The pickup happens only on the duck's first tick. A sword that arrives during the duck (placed on ticks 1..20) is never taken.
- Button order table (12x12): down held from tick d and jump at tick j works whenever d <= j. Jump 1+ tick before down gives a jump. Down tapped for 1 tick works only when it falls on the jump tick.
- Radius map (floating still sword, dy rows -1..15, dx -14..14): taken where dy > 0 and dx^2+dy^2 <= 169. The fine boundary matches sqrt(169-dy^2) to 0.1 px. dy 0 is never taken, dy 0.0001 is taken.
- Recovery: duck lock of 15 ticks. Attack pressed on ticks 7..16 gives a stab on tick 16. Attack pressed on ticks 1..6 is lost (the 10-tick buffer runs out first). Jump pressed during the lock gives stance on tick 16. A throw needs the run state, so it comes about 3 ticks later.
- Mod detection: state goes stance -> duck (id 3) and has_sword 0->1 on the same tick, and a loose sword disappears.

### 3.2 Slide pickup (p20_slide@flat)
- Start: unarmed run speed by tick is 0.25, 0.48, 0.68, 0.87, 1.03 (tick 5), ... 2.21 (tick 20), 2.41 (tick 30). A slide needs \|vx\| > 1 and a run older than 4 ticks, so run tick 5 is the earliest. Down held + jump on that tick gives a slide. Jump 1 tick before down gives a jump. Releasing the direction on the slide tick still slides.
- Every slide tick picks up: the entry tick, the glide, and the prone crawl that follows (0.244 px/tick while down and the direction are held, after a 30-tick pause at speed 0). A sword 112 px ahead was taken on crawl tick 388.
- Speed: vx *= 0.975 per tick while \|vx\| > 1, then it brakes to 0 in about 17 ticks. The vx traces with and without a sword are identical, so the pickup costs no speed.
- Reach: the sword is taken when it is 10.2..11.5 px ahead of the feet (after this tick's move). A sword 8 px behind the slide start is taken on tick 1, one 11 px behind is not (the player has already moved forward that tick).
- Recovery: lock of 15 ticks. Attack pressed on ticks 7..16 gives a stab on slide tick 16 with vx 4.29 (from a 20-tick run-up), a lunging stab. After releasing down: 3 ticks of duck, then stance, then run. With attack held, the first throw came on slide tick 22.
- Sliding off a ledge ends the slide: the player falls (jump state), and on landing goes into RUN even with down held. A lying sword just below the ledge is not taken. A slide or crawl into a pit falls in. p41_env2.

### 3.3 Air catch (p30_air, p32_catchthrow, p33_self @flat)
- Radius: dy in (0, 9] and dx^2+dy^2 <= 81 (fine boundary within 0.1 px). It works on every jump tick from the takeoff tick to landing. Not during an air kick: an unarmed air attack replaces the catch.
- Unarmed jump: vy -2.6, gravity 0.15, apex 23.85 px at tick 19, lands on tick 37.
- Catching P1's throw (P1 runs left and holds attack; release at tick 17 from 13 px in front of P1). P0 is unarmed and idle at x 600. k = tick of P0's jump press, counted from the start of P1's run. C windows:

| D | aim | stand+jump | jump holding toward | duck | walk toward then jump | no response |
|---|---|---|---|---|---|---|
| 100 | neutral | k5-6, 8-9, 35-36 | k1-2, 33-36 | none (ducking at k<=38 makes it MISS) | k1-2, 23-25 | killed t38 |
| 150 | neutral | k17-21, 51-52 | k6-11, 51-52 | k50-52 | k5-9, 31-33 | killed t52 |
| 200 | neutral | k34-39, 69 | k18-23, 69 | k67-69 | k12-14, 41-42 | killed t69 |
| 300 | neutral | none (the sword stops at x 666) | none | none | k31-33, 59-60 | safe |
| 150 | up | none | k65, 68-69 | none | none | safe |
| 200 | up | k68-70 | k42-44, 69-70 | none | none | safe |
| 300 | up | none | none | none | k41-44, 59-61 | safe |
| 150 | down | k55-61 | none | none | none | safe |
| 200 | down | k66-70 | k52-55 | none | none | killed t100 |
| 300 | down | none | none | none | k55-59 | safe |
| 100 | up/down | none | none | none | none | safe |

  Jumping away from the sword never catches it (it overtakes you from behind and kills you). There are two bands per throw: an early jump timed so your feet come down onto the sword as it arrives, and a late jump (jump ticks 2-4) whose rising feet pass over it. Each band is 2-6 ticks; one tick outside is usually death.
- Volley (p33 volley): P0 catches on tick 41. Attack held from 42 starts an air throw on 42, releases on 57, and kills P1 on 75. Attack pressed on ticks 30..41 gives an unarmed air kick and no catch.
- Self-catch on flat ground (p33): up, neutral and down throws, none caught when standing still or moving back. Chasing your own throw (right held) killed the thrower in every trial (no owner protection). One late catch at jump k126-132 after a down throw. Self-catch is NOT practical on flat ground. Off a wall: not tested yet.
- A falling harmless sword (timer 120) is caught by jumping into it (jump at tick 10 or 20, caught on tick 33 at dx 0..6). The same lethal falling sword (timer 0) at dx 0 kills when standing, jumping or ducking, and misses at dx 6 and 10.

### 3.4 Ground cases (p40_env, p41_env2 on pkenv)
- Corner (sword against the wall): duck from dx 3..11 works. Tunnel 1 tile high and tunnel 2 tiles high: the duck works as on open floor (+-10, the player stands inside the 1-tile tunnel). Slides go in, but the slide slowed to a crawl at the mouth of the 1-tile tunnel (momentum issue; taken on tick 145).
- Foot of a 1-tile step: duck from the floor side dx -10..+2. A player standing on the step cannot reach a sword on the floor beside it (dy 22). A sword on the step top with the player on the floor is above the feet: never taken. Sword on a platform with the player below: never. Player on the platform with the sword on the floor below: never. Sword on the floor under the platform with the player on the floor: normal reach.
- Pit edge: a sword at 845 (edge at 848) rests on the edge and is taken from dx -12..+2. A sword over the pit falls and vanishes below the map.
- Water: a sword in water vanishes. A sword on the floor at the water's edge is taken normally.
- Spikes: a sword rests on spikes. Ducking on spikes is safe and takes it. Sliding or crawling onto spikes from the side is safe and takes it.
- Mine: a sword dropped onto a mine (even a harmless one) arms the mine. It explodes 44 ticks later and relaunches the sword, which arms it again when it lands. A lying sword 12/20/30 px from an exploding mine is launched at 4.76/3.44/2.27 px/tick and is lethal (harmless timer 0). The one at -12 px travelled about 280 px.
- A death-drop sword lies after 42 ticks.

### 3.5 Sword pickup tiles (p50_tiles@swords)
- A `*` tile spawns an ordinary loose sword lying at the tile centre (y 149.93, lie -2, flag 0x88 = 1, timer 0) when the room is set up. All rules are the same as for any lying sword: duck from +-11, slide, no air catch (jump and slide over were tested: no air pickup, slide pickup works).
- No refill over time: one sword taken, 1800 ticks later still 5 of 6. Teleporting the players out of the room did not change the active room (no leader, the x clamp holds). Refill on a room change is code only (reset_room): not tested yet.
- Respawn: with the 6 map swords present, a killed P0 respawned UNARMED at tick 120 (6 loose + armed P1 + respawner > 4), and its death drop added a 7th sword.

### 3.6 Losing the sword and re-arming (p70_lose@flat)
- Death: the sword drops at the hand (feet x + 10) with vy -0.75 and a random vx of about +-0.5, and is harmless for 120 ticks. Over 12 seeds it came to rest 42 ticks later at -8..+33 px from the death x. Respawn armed at tick 120 when the count allows.
- An unarmed opponent 12 px away steals the drop by jumping at k 1..42 or ducking at k 21..60.
- Punch disarm: an unarmed punch disarmed an idle armed P1 at 10, 22, 26 and 30 px (at 14-18 px P0 died on P1's blade). The run kick disarmed at 10, 22-38 px, the late air kick at 34-54 px. The sword goes toward the attacker (40-80 px from the victim after 80 ticks). The victim never got it back with a duck or jump at k 1..60. The attacker gets it by jumping at k about 6..45 or ducking at k 39-60.
- Throw: the sword is lost into flight. A thrower chasing it dies (see 3.3). Disarm by sword clash (armed vs armed) and the round-end drop: code only, not tested yet.

## 4. Frame data: time until armed and able to attack

| Method | Armed at | First stab | First throw |
|---|---|---|---|
| Duck pickup (standing) | press tick | tick 16 | about 19+ (needs run) |
| Slide pickup | first slide tick in reach | slide tick 16 (or the tick after pickup if taken while crawling past tick 15) | slide tick 22 |
| Air catch | the catch tick | air throw starts the next tick, releases 15 later | same |
| Death respawn | tick 120 (armed only if the count allows) | | |

## 5. Myths and negative results
- A duck held next to a sword does not pick it up later. Jumping over a lying sword never catches it. A standing duck with a direction held is a run, not a duck.
- Pickups cost no speed. Two swords on a slide path: only one is taken.
- You cannot catch your own throw by chasing it on flat ground (you die).
- Pressing attack before or on the catch tick ruins an air catch (it becomes a kick).

## 6. Challenge ideas
- Duck: "Five swords, one breath": swords at +-11 px marks, re-arm then stab a target, 5 times under a par time.
- Slide: a corridor of swords each followed by a target that needs the slide stab (tick 16).
- Air catch: an AI thrower at 150 px, catch 5 throws in a row (jump band k17-21).
- Volley: catch and throw back to kill the thrower before landing.
- Death-drop steal: the opponent dies next to you, re-arm within 20 ticks by jumping.
- Mine launcher: set off a mine to launch a lying sword into a target.

## 7. Coverage and open
- Done: flat floor for the radius maps, button orders and timings. Envs: the custom pkenv for the duck and slide. Throw catches at 4 distances x 3 aims x 5 responses x 70 timings, as P0 only.
- p60_race (same-tick races, stab vs the picker, moving lying swords) was launched but its output was not read: see `.game/inst/8/out/p60_race@flat.txt`.
- Not tested yet: P1-as-picker mirror, pickup under opponent attack at each timing (p60 partly), throw->run->slide loop, buffered pickups through hitstop/landing (verified_crossgame has the landing slide buffer), armed vs unarmed movement (Q8), wall-return self-catch, room-change refill, armed-vs-armed disarm, round-end drop.
