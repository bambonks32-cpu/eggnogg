# Verified: unarmed and body combat (EGGNOGG+)

Agent: unarmed (lab instance 2), two sessions. Status: COMPLETE for the listed scope (see Coverage, section 15, for what
is not swept). Every number was measured in the real game through the lab unless marked "code only".

- Scripts: `<scratch>/lab/unarmed/` — session 1: `b1..b5.lua` (helpers `H.lua`, `H2.lua`, runner `go2.sh`),
  predecessor `e1..e7.lua`; session 2: `c1..c11.lua` (extra helper `H3.lua`, runner `go3.sh <script> [k|s|env:NAME|map:DIR]`;
  k = karate arena `tools/cloud/test_arena`). Raw outputs: `/home/user/eggnogg/.game/inst/2/out/<script>[@ENV].txt`, copies
  `<scratch>/lab/unarmed/<script>[@ENV].out` (c4 on both own maps: `c4_uhzA.out`, `c4_uhzB.out`; c7 karate: `c7_k.out`).
- Own maps: `<scratch>/lab/unarmed/maps/uhzA` (centre room: 3-tile spike pit 16 px deep at x 624..672, a mine at
  x 832..848 with a 3-tile wall right behind it, a spike ball at x 904, 2-tile water at x 960..992) and `uhzB` (same
  without the wall). Swords mode; players are placed unarmed.
- Demo scripts (one per confirmed technique, all print `... WORKS`): `<scratch>/lab/unarmed/tech/t01..t10_*.lua`,
  run all with `tech/run_all.sh` (it prepends `tech/_pre.lua` and picks each demo's map).
- `<scratch>` = `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad`.

Conventions. "t1" is the tick the first input is pressed (the strike state starts on that tick). gap = victim x -
attacker x at the press (feet, px). Victim "front" = faces the attacker (and, if unarmed, guards mid unless stated);
"behind" = faces away. "d" = distance from the victim's feet to a hazard edge. Codes in tables: P victim died by falling
(pit), D victim died (spikes/water/ball), M victim died in a mine blast, B both died, X attacker died, h victim hurt
(12/25), H hurt 24/50 (from behind), K armed defender killed, E armed defender disarmed + hurt, d/Dd disarmed only,
. nothing. Words coined: **hop kick** = the hopping running kick (sprite 60); **knock** = the slide a hit gives the
victim; **push** = moving a body by walking into it; **exit tick** = first tick after a stun.

## 1. Summary table

| Technique / fact | Effect | Input | Window | Diff | Use (fight/speed) | Status |
|---|---|---|---|---|---|---|
| Punch / kick selection | punch at gap <= 22, kick at >= 23 (standing) | attack | 22/23 px exact | 1 | 5/1 | confirmed |
| Height block (fists) | a standing unarmed player blocks a strike at its guard height | hold up / none / down | guard within 4 px of the fist (1 tick from mid) | 3 | 5/1 | confirmed |
| Strike height locked at press | changing aim after the press changes nothing | - | - | - | - | confirmed |
| Punish a blocked punch | counter at k = 3..17 after the attacker's press hits | attack | 15 ticks | 2 | 5/1 | confirmed |
| Height mixup | change aim >= 2 ticks before the press; punch is effectively unreactable | up/down then attack | defender must copy within 3 (punch) / 7 (kick) ticks | 3 (5 to defend) | 5/1 | confirmed |
| Hop kick | 20-tick hopping kick, 25 / 50, reach 24-36 vs mid guard | stance: down+toward+jump+attack; run: toward+attack | any run tick | 2 | 5/2 | confirmed |
| Hop-kick chain (lock) | victim never leaves stun; passive mid guard dies at t79 | re-press on each landing tick | press on landing tick or later | 3 | 5/1 | confirmed |
| Lock breaker: up guard | holding up during the chain blocks hop 3+ | hold up | from hit 2 | 1 | 4/1 | confirmed |
| Lock breaker breaker | relaunch with toward+jump+attack (mid punches) kills the up-holder at t135 | see 5.3 | - | 3 | 4/1 | confirmed |
| Jump-over cross-up | jump over, hop-kick the back twice: kill at t64-65 vs ANY guard, armed or not | toward+jump, then hop toward on landing | landing tick | 2 | 5/1 | confirmed |
| Ring-out kick | the victim slides a fixed distance; it dies if the edge is closer | strike near an edge | d < 14 (punch), 26 (kick), 30 (hop), 22 (air kick) | 2 | 5/1 | confirmed |
| Push off an edge | walking into a body pushes it at 0.69 px/tick; release when it drops | hold toward, release | release on the drop tick (else you follow) | 2 | 4/1 | confirmed |
| Mine kick | knock the victim across a mine: it lights while stunned and dies at lit+44 | kick toward the mine | d <= 26 from the tile | 2 | 4/1 | confirmed |
| Stun exit jump | a jump pressed in the last 10 stun ticks fires on the exit tick | jump | punch hit+4..+13, kick hit+19..+28 | 2 | 4/1 | confirmed |
| Edge save | after a kick near a spike pit, a buffered jump toward the kicker saves d 20-22 | jump toward | hit+19..+29/31 | 3 | 3/1 | confirmed |
| Momentum vs knock | knock is added to your velocity: walking in cuts it (kick d<=26 -> d<=6) | walk toward the attacker | before the hit | 2 | 3/1 | confirmed |
| Air kick vs armed | 25 damage + disarm vs mid / low guard, gap 32-52 | jump toward, attack 13-31 ticks later | see 6 | 2 | 5/1 | confirmed |
| Jump over / slide under a sword | passes a sword guard; only a stab on tick 0-2 (jump) or a low guard (slide) kills you | jump / slide | - | 2 | 5/1 | confirmed |
| Unarmed kills armed | jump over + 2 hop kicks from behind: armed dummy dead at t63-66, any guard | see 6.4 | - | 3 | 5/1 | confirmed |
| Corpse slide | a killing blow slides the corpse 41 px (alive 27); corpses never collide | - | - | - | 2/1 | confirmed |
| Player-slot knock asymmetry | knock 2 px shorter when p1 hits p0 | - | - | - | 1/1 | confirmed |
| Runner cannot be caught | an unarmed player running away is never caught on open ground | hold away | - | 1 | 3/1 | confirmed (search) |
| Duck dodges high | up-aimed strikes whiff over a ducker | down+jump | - | 1 | 3/1 | confirmed |
| Jump dodges strikes | airborne >= 4 ticks before the press: every standing strike misses | jump | - | 2 | 3/1 | confirmed |
| Simultaneous strikes trade | same-tick presses both hit | - | - | 2 | 4/1 | confirmed |

