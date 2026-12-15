# hazards agent notes (instance 9)
- h01: tile table: solid kinds = tile ids 1..6 (0x0f solid flag), liquids 0x0e W, 0x0f w, 0x1e goal. Chandelier 08, spinny 0b, tentacle 13, waterfall 10: neither solid nor liquid -> decorative.
- lab.place(x) without y drops from y=0: under hanging spikes it puts you ON TOP of them. use from_y.
- h02: fuse: trigger tick T (feet x enters mine tile while grounded), fuse thing spawns T, blast on T+44. pip when fuse%8==0 (T+4,12,20,28,36) and blast T+44.
- h03: blast centre = (tile cx, tile cy+1) ; kill d<24 ; push d<=32 ; push speed 3072/(d^2+512). standing: kill |dx|<=22, push 22.5..30.5 (vx~2-2.6, vy -0.45..-0.86). invuln 15 => no kill, push only (5.2 at centre).
- mine jump: apex up to 51 px vs 23.85 plain (dx +-6..9, jump 9-12 ticks before blast). Landing back on the mine re-triggers it (re-armed) -> later death. hazards env right side has spikes -> use hzA.
- built-in maps dumped: builtin_maps_ascii.txt
