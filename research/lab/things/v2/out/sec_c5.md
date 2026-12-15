### 2.10 Armed defender against a real throw, by response and timing (c5 R1, map box)
P0 armed, mid guard, at x 600; P1 runs 1 tick and throws at it from D px (P1 press = tick 2, release = tick 17,
the sword arrives about tick 33 at D 80, 43 at D 120, 54 at D 160, 70-77 at D 220). P0 starts its response on tick k.
Codes: B = deflected and P0 lives; R = deflected and then P1 died (reflect kill or P0's blade); K = P1 killed with no
deflection (P0 reached it during the wind-up); x = P0 died; . = sword missed. "idle" = P0 does nothing.

| D, aim (idle result) | best responses (k ranges) | everything else |
|---|---|---|
| 80 N (dies t33) | guard up k1-32; duck k1-33; stab up k1-70 (R15-16); jump B5-27; **jump forward R5-25** | stab mid/down, guard down, back off die |
| 80 D2 (lives) | guard up any; stab mid/up mostly B; jump forward R20-70 | duck/back off/guard down before k38 die |
| 80 U1 (dies t74) | back off k1-52; jump forward R25-68; jump B47-70 | all guards, stabs and duck die |
| 120 N (lives) | stab mid k1-38 B; jump forward R5-40; duck/back off from k44 B | guard up/down before k41 die |
| 120 D2 (dies t53) | stab down B1-50; guard down B1-53; back off k1-43 (miss); jump k23-51 (miss) | guard up, duck die |
| 120 U1 (dies t89) | duck k1-70 B (!); back off B1-39; jump forward R1-10, R31-70 | guards and stabs die |
| 160 N (lives) | guard down any; stab down B1-47; jump forward R11-52 | guard up before k55 dies |
| 160 D2 (dies t73) | guard down / stab down any k; back off k1-69 (miss); jump k43-70 (miss) | others die |
| 160 U1 (dies t101) | jump forward R1-23, R47-63 | guards, stabs, duck die |
| 220 N (dies t77) | guard down / stab down any; back off any (miss); jump k48-70 | mid/up die |
| 220 D2 (lives, stops short) | anything | - |
| 220 U1 (dies t70) | guard up k1-69; stab up B1-46; jump forward R1-29 | others die |

- The guard that blocks is the one whose window matches the sword's height on arrival (b3: high -9..-1, mid -4..+4,
  low +1..+6), not the aim name: a neutral throw arrives mid-high at 80 px (up blocks), low at 160-220 (down blocks).
- **Jump forward is the universal answer**: an armed jump toward the thrower deflects almost every throw at almost
  every distance and then kills the (now unarmed) thrower: R ranges of 20-60 ticks. Jumping in place only blocks.
- A stab blocks with the mid window during all its phases (b3); stab up/down use the high/low windows.
- Ducking only saves against throws arriving above its 9 px box (N at 80, U1 descending at 120).

### 2.11 Throw exchanges (c5 X, both press on the same tick, P0 right, P1 left)
| P0 vs P1 | 80 | 100 | 120 | 160 | 200 | 260 | 320 |
|---|---|---|---|---|---|---|---|
| N vs N | both die (t39) | P1 dies | both die | P0 dies | both live | both live | both live |
| N vs U1 | P1 dies t33 | P1 | P1 | P1 t54 | P1 t67 | P0 t81 | P0 t102 |
| U1 vs U1 | both live | P0 t71 | P0 t112 | both t73 | both live | P1 t121 | both live |
| D2 vs N | both live (the swords meet and stop each other) at every distance |
| N vs D (lob) | P1 dies t33 ... t67 up to 200 px | | | | | P0 t136 at 260 | both live |
- Same-tick N vs N is decided by the p0/p1 vy asymmetry (2.2) and by the swords colliding (2.6): unpredictable for
  a designer, avoid it. At 160 px, a throw pressed 1 to 12 ticks earlier always wins (c5 X2).
- A flat throw beats a lob up to 200 px (it arrives first, the lobber is still in wind-up/recovery).

### 2.12 What a blocked sword does next (c5 B)
- After a mid-guard block the sword reverses at 0.35x and comes to rest **between the two players**, 24..53 px in
  front of the blocker (N at 120 px: rests 53 px in front; N at 160: 24 px; D2 at 80: 47; D2 at 100: 28).
- It does not reach the thrower at these distances (reflect kills need the blocker to be close or jumping, 2.10).
- The unarmed thrower cannot air-catch it: jumping in place or backward never takes it; running/jumping toward it
  runs onto the blocker's blade (X) except one case: D2 blocked at 80 px, jump toward at press+23..37 catches it.
  The re-arm route is a slide pickup once it lies (2.13), but the blocker stands next to it.

### 2.13 Throwing twice: re-arm loops (c6 L, ENV=flat; first press tick 2, release 17)
| route to the 2nd sword | re-armed (tick) | 2nd release (tick) | gap between releases |
|---|---|---|---|
| spare lying sword 16 px ahead, slide pickup | 38 | 72 | **55** |
| 16 px, walk + duck pickup | 45 | 76 | 59 |
| 30 px slide / duck | 48 / 49 | 75 / 83 | 58 / 66 |
| 40 px slide / duck | 52 / 53 | 81 / 87 | 64 / 70 |
| 60 px | 60 / 67 | 91 / 98 | 74 / 81 |
| 80 px | 68 / 75 | 99 / 106 | 82 / 89 |
| 120 px | 85 / 91 | 115 / 122 | 98 / 105 |
| 160 px | 100 / 107 | 131 / 138 | 114 / 121 |
| your own sword (stand N, wait until it lies, ~226 px) | 183 / 185 | ~213 (2nd press 198 / 204) | ~196 |
- The slide always beats walk+duck by 6-8 ticks; after the pickup the next throw needs the run state (slide lock
  ends, then direction, then attack): about 15 ticks from pickup to the 2nd press.
- Fastest possible double throw on flat ground: 55 ticks between releases (sword 16 px ahead). Catching the
  opponent's throw in the air and throwing it back (volley, verified_pickups 3.3) is faster: 1 + 15 ticks.
- Wall return (c5 L): with the wall 70 px ahead the late band catches the rebound on the jump's landing tick
  (press+67..73); the catch then counts as a ground pickup, so the next throw needs a run start (not an air throw).
- After a stab (tap on tick 1), right held: attack presses on ticks 2..25 give no throw at all (they are eaten by
  the stab); a press on tick 26 or later starts the wind-up that same tick (c5 S1).

### 2.14 Room border, clinging targets (c7, c5 C)
- A flying sword is freed the moment its x leaves the active room (x < 528 or >= 1056 here), with no leader, P0
  leader or P1 leader alike (c7). A throw can never cross into the next room, and a sword thrown at the border is
  lost (the thrower must re-arm elsewhere).
- Clinging target (right wall, feet 24 px above the floor): from 100 px only U1 kills (t39 from the press); U2
  rebounds off the wall and kills the thrower; N, U3, D2, D pass under or over it. From 160 and 220 px nothing
  standard hits it (U2/U3 kill the thrower at 160). A clinging player is a hard target.

