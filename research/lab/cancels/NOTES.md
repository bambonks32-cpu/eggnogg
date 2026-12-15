# Cancel matrix agent notes (instance 15)
- Framework: common.lua (C.matrix: baseline run saving a blob before every action tick, then one 40-tick trial per (tick, input)); actions.lua (action catalogue); go.sh script.lua [ENV] -> out_<name>.txt here.
- Cell code = letter of the first state that differs from the baseline + absolute action tick where it starts; uppercase = same state re-entered (timer reset); v = only position/velocity; g = only guard angle; o = only opponent; f = facing; c = 0x88 sub-flag; w = sword lost/gained.
- Letters: s stance r run j jump d duck p punch k kick b stab t throw/windup n stun X dead e eggnogg z nothing.
- m00 smoke: jump_stand matrix ok (1.8 s for 880 trials).
- m01 armed / m02 unarmed running; m03 probe (death/respawn, hitstop, stun, block, press) written, not run yet.
- 08:50 arena map has obstacles (block at x 608-624, step at x>=960): rerunning m01/m02 on ENV=flat; queue.sh runs f01 flat, m04 flat, m05 walls, m06 ceilings, m07 ledges, m08 pits.
- Findings batch 1 (arena, mostly valid): frozen (0x0D=30) -> any press during freeze fires on first live tick (buffer not decayed). Landing-tick attack (armed) = ground stab (instant, vx 4.44) vs air throw/fleche 1 tick earlier/later. Stab 23 ticks no cancel, buffer from tick 15 -> 24; guard frozen until stab tick 17. Duck/slide lock 15, first input tick 16. Stance duck lockout: 5 ticks after any stance entry (landing duck at landing+5). Same tick: stance down+jump > attack > jump; run: jump > throw.
