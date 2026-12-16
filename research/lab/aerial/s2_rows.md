| Bounce window | the head bounce needs the feet to cross a band 12 px above the victim's feet at dx 0, narrowing to ~9.7 px at dx 7; at fast falls the 3.14 px/tick step can skip it | fall onto the head | dx 0-2: ~90% of drop heights bounce, dx 4: ~75%, dx 6: ~45%, dx 7: ~28%, dx 8: only drops < 20 px | 2 | 3 | confirmed (s2 7.1) |
| Fall height does not matter | bounce vy -1.85 (after the tick), kick 25 dmg + stun 27/30, kill or not: same from 14 to 160 px | - | - | - | - | confirmed (s2 7.1) |
| Kick dive | the air kick has no fall-speed cap (+0.15/tick to 7.5) and no air control (vx x0.975) | attack in a long fall | hits while contact speed <= ~6 px/t; pressed earlier it passes through the target | 2 | 3 | confirmed (s2 7.2) |
| Bounce resets wall jumps | a head bounce sets the wall-jump count to 0 | bounce | always | 1 | 2 | confirmed (s2 7.3) |
| Head-step climb | bounce off a partner/opponent who is jumping next to a wall, then 3 wall jumps: feet 92 px up (one wall alone: 72) | see 7.3 | partner jumps 0-12 ticks before the bounce | 4 | 1 (speed/co-op 4) | confirmed (height); landing on a 5-tile top not yet run |
| Mid-air bounce | you can bounce off a jumping opponent's head in the air (he is not squashed by it) | fall onto a rising/falling head | his jump 1..33 ticks before contact | 3 | 2 | confirmed (s2 7.4, demo d12) |
| Kick ring-out | an air kick pushes the victim 22-37 px: a victim within 20 px (28 for late kicks) of a pit or water edge dies | air kick toward the hazard | gap 40-56, kick k 13-25 | 2 | 5 | confirmed (s2 9.1) |
| Kick onto a mine | the push lights a mine behind the victim; blast kills him (and you if he was within ~8 px of it) | air kick toward the mine | victim 8-28 px from the mine | 2 | 4 | confirmed (s2 9.1) |
| Air attacks kill your momentum | an air fleche or air kick stops air control: a running jump with an attack falls short (48 px pit: always falls with the fleche) | - | - | - | - | confirmed (trap, s2 9.3) |
| Cling throw | holding attack 16+ while hanging throws from the wall: kills a HIGH guard 56-112 px away | hang, hold attack | D 24 and 56-112 | 2 | 4 | confirmed (s2 8.1) |
| Wall-launch attacks | after wall jump 1/2/3 the kill bands shift (later launches are lower and shorter) | wj, then attack | see 8.2 | 3 | 3 | confirmed |
| 1-tile ceiling | jump capped at 15.7 px, lands t25; air stabs near the ceiling recoil off it; kick still works | jump under a 16 px ceiling | - | 2 | 2 | confirmed (s2 8.3) |
| Pinned double kick | in a 1-tile shaft a falling air kick hits twice (50 dmg) | kick into a pinned victim | k 13-31 of an 80 px drop | 3 | 2 | confirmed (s2 8.4) |
| Landing stab / landing buffers | armed: stab on the landing tick; jump buffered 9 ticks -> airborne L+1; after an air attack the attack press is lost, the jump kept | see 10.1 | attack: exactly L; jump: L-9..L | 3 | 4 | confirmed (s2 10.1) |
| Kick loop | air kick, buffered re-jump on landing, kick 12-15 ticks later: true combo, 4 kicks kill an idle unarmed victim | 10.2 | re-jump L-9..L, kick q 12-15 | 3 | 4 | confirmed (escapable by punch / up) |
| Air steal | kick disarms, the kicker re-jumps, catches the sword in the air 12 ticks later and his tip kills | 10.2 | as the kick loop | 3 | 5 | confirmed |
| Empty jump low | jump without attacking, low stab on landing: kills a high guard 30-40 px away | 10.4 | landing -2..+10 | 2 | 4 | confirmed |
| Air cross-up | jump over, hold back, tap attack: the air stab turns and kills mid/unarmed | 10.5 | back from jump+18..26, attack jump+18..28 | 3 | 3 | confirmed (session 1 data a10) |
| Bounce on the invulnerable | a just-respawned opponent can be squashed (no damage) | fall on the head | his 15 invulnerable ticks | 2 | 2 | confirmed (poked 0x7C) |
| Same-tick jump: armed wins | both jump and attack on the same tick: armed beats unarmed 96/112, armed vs armed never kills | - | - | - | 3 | confirmed |
| Late jump over a long throw | at 200 px a standing player dies to a mid jump-throw; jumping 12-16 ticks after the release catches it (unarmed), 17+ clears it | jump | release+12..+30 | 3 | 3 | confirmed |
