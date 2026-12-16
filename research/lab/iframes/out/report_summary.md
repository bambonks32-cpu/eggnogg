## 1. Summary table

Rows 1-18 session 1 (flat), rows 19-40 session 2. Use = fight / speedrun, 1-5.

| # | Technique / fact | One-line effect | Input | Window (ticks / px) | Diff 1-5 | Use | Status |
|---|---|---|---|---|---|---|---|
| 1 | Respawn invulnerability | 15 ticks immune to all attacks, mines, spike balls; not to spikes, water, pits | (automatic) | R .. R+14; first vulnerable tick R+15 | - | 5/1 | confirmed |
| 2 | Room-entry freeze + invulnerability | the respawned opponent is frozen 30 ticks, then invulnerable 15 more | (automatic) | E .. E+43; first vulnerable E+44 | - | 5/3 | confirmed |
| 3 | Invulnerable but lethal | an invulnerable player's held sword, stab and thrown sword still kill | stand / stab / run at the attacker | whole invulnerability | 2 | 5/1 | confirmed |
| 4 | Kill hitstop | every death freezes the world 6 ticks (12 for a double KO) | - | 6 | - | 3/2 | confirmed |
| 5 | Hitstop buffer | a press during the hitstop comes out on the first live tick | press during freeze | 6 frozen ticks + first live tick | 1 | 3/2 | confirmed |
| 6 | Freeze buffers do not decay | a press during a freeze stays valid 10 live ticks after it | press during freeze | freeze + 9 live ticks | 2 | 3/2 | confirmed |
| 7 | Hold through respawn | jump held through the respawn jumps on landing; attack held throws on R+1 | hold | any time before R+1 | 1 | 4/2 | confirmed |
| 8 | Hold through countdown | anything held acts on the first live tick | hold | hold before tick 90 | 1 | 2/4 | confirmed |
| 9 | Room-entry buffer | the frozen player's presses fire on the first live tick | press during freeze | E+1 .. E+35 | 1 | 4/2 | confirmed |
| 10 | Held sword is lethal | a held tip kills whoever walks, runs, jumps or slides into it | none | always | 1 | 5/1 | confirmed |
| 11 | Same-height clash | stab vs stab at the same height never kills; other heights within 2 ticks = double KO | stab | +-2 trade, 3 lead wins | 3 | 5/1 | confirmed |
| 12 | Sword kills resolve first | a loose/thrown sword kill applies on the contact tick, a stab kill one tick later | - | 1 tick | - | 4/1 | confirmed |
| 13 | Posthumous throw | a sword released before the thrower dies still kills | throw | release >= 0 ticks before death | 2 | 4/1 | confirmed |
| 14 | Duck under high | ducking dodges every high stab, and flat running throws pressed within ~100 px **[corrected s2]** | down+jump | duck box y-3..y+7 | 2 | 5/1 | confirmed |
| 15 | Slide under mid/high | sliding dodges mid and high stabs, mid throws, jump stabs, held tips at mid | run, down+jump | slide box y+1..y+7 | 2 | 5/2 | confirmed |
| 16 | Unarmed slide eats swords | an unarmed slider picks up any loose sword it touches | run, down+jump | whole slide | 2 | 4/1 | confirmed |
| 17 | Airborne unarmed catch | an unarmed jumper catches swords in the lower half of its box | jump | rows y-0..y+7 | 3 | 3/1 | confirmed |
| 18 | Meaty stab on the first vulnerable tick **[corrected s2]** | a stab whose tip ARRIVES at R+15 kills on R+16; a tip that arrives earlier pushes the invulnerable body away and misses | gap 30, stab pressed R+5..R+7 or R+11..R+12 | 5 ticks of 14 | 3 | 4/1 | confirmed (d08) |
| 19 | Height wall (1 step) | 16 px of height: no ground attack of the LOWER player ever touches the upper one; only jump stabs and air kicks | - | any gap | - | 5/1 | confirmed (e02 up1) |
| 20 | Step-down stab | the UPPER player's low stab from <= 8 px of the step edge carries it off the edge and kills a standing lower player | down held, attack | gap 24-46 (kill tick 10-11) | 2 | 5/1 | confirmed (d01) |
| 21 | Two steps = fortress | 32 px of height: the lower player cannot hit the upper one at all (armed or unarmed); the upper one wins by fleche or jump stab | - | - | - | 5/1 | confirmed (e02 up2) |
| 22 | Tunnels change only jumps | under a 1-, 2- or 3-tile ceiling every ground attack is identical to flat; a 1-tile ceiling cuts jump attacks to almost nothing | - | - | - | 3/1 | confirmed (e02 t1-t3) |
| 23 | Wall changes jumps and pushes | a wall behind either player changes no ground stab, walk-in or fist cell; it changes short-gap jump stabs / air kicks / hop kicks and long fleches, and stops knockback (corner) | - | - | - | 3/1 | confirmed (e02 wall, 35/133 rows differ) |
| 24 | Corner kick combo (true combo) | victim's back to a wall: after an up-kick hit, a second strike pressed h+10..h+24 lands before the victim can act, whatever it does | toward+attack again | 15 ticks; second hit on tick 27 at best | 2 | 5/1 | confirmed (d02, e06, e09) |
| 25 | Stunned players cannot block | a strike that lands during the stun hits even at the guarded height | - | stun ticks | - | 5/1 | confirmed (e06 wall A) |
| 26 | No corner infinite | no single attack policy kills all 9 victim strategies; mashing jump escapes every corner loop tried | - | - | - | 3/1 | confirmed negative (e08 L) |
| 27 | Air kick +22 | an air kick that hits leaves the kicker 22 ticks ahead | jump toward, kick on air tick 14 | - | 2 | 4/1 | confirmed (e03) |
| 28 | Air kick -> hop chain | air kick then hop kicks re-pressed from landing kill a victim holding up, down, toward or ducking by tick 127-137 | see 16.3 | press from landing | 3 | 4/1 | confirmed (d06; passive mid / mash jump / mash attack survive) |
| 29 | Blocked stab is -25..-30 | the stabber acts on tick 33, the blocker on contact+1 | - | - | - | 5/1 | confirmed (e03) |
| 30 | Block punish | after blocking a mid stab, a stab at another height kills the stabber | hold down/up, attack at contact+12 (gap 20) / +11 (26) / +10 (36) or later | to contact+30 at least | 2 | 5/1 | confirmed (d05, e09); fails at gaps 30 and 40 |
| 31 | Bind side rule **[corrects verified_swords #9]** | in a high-vs-low bind only one side's stab offbalances; it is the left player's in the left half of the room, with player 0 on the left at x 1328-1336 nobody's does, and from x 1344 player 1's (right) does | stab at the other height in a bind | gap 8-26 | 3 | 4/1 | confirmed (e07, e07b, d04) |
| 32 | Hits from behind unblockable | every stab, jump stab and walk-in tip kills a back at every guard; unarmed blows vs an armed back disarm (never kill, never die) | - | stabs 8-42, jump stabs 20-72 | 1 | 5/1 | confirmed (e05 C) |
| 33 | Sword beats fists in trades | an armed stab beats every unarmed strike pressed -6..+6 ticks around it at 12-44 px | - | - | - | 4/1 | confirmed (e05 B) |
| 34 | Jump read vs low stab | jumping toward 1-3 ticks BEFORE a low stab at gap 16-24 kills the stabber on tick 7-10 | jump+toward | 3 ticks | 4 | 3/1 | confirmed (d10, e09) |
| 35 | Jump-over skewer vs high stab | jumping toward at press-3..press+0 clears a high stab at 16-24 px; walking on into the high guard kills (t57-60) | jump+toward, keep holding toward | 2-12 ticks by gap | 2 | 3/1 | confirmed (d03, e09) |
| 36 | No hidden i-frames | stun, landing, turning, ducking, sliding, wall hang, squash: never invulnerable; only respawn/room entry/death protect | - | - | - | 5/1 | confirmed (e04) |
| 37 | Squash shrinks the box | head-bounce squash: box top y-5 for 15 ticks (it also cannot block, verified_crossgame) | - | 15 ticks | - | 3/1 | confirmed (e04) |
| 38 | Thrown-sword table | flat running throws kill standing players at 40-250 px; armed guards block in distance bands; up/down throws hit only at 170-260 px | hold attack while running | see 19 | 2 | 4/1 | confirmed (e06d) |
| 39 | Player slot = player slot | P1 as attacker equals P0 in all 133 attack x victim rows on 7 maps except the bind rule and a few unarmed-into-armed-tip cells | - | - | - | 3/1 | confirmed (e02, e05) |
| 40 | Frame advantage table | startup / active / recovery / advantage for every attack | - | section 13 | - | 5/1 | measured (e03) |
