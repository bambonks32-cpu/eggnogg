# Cancel matrix agent notes (instance 15)
- Framework: common.lua (C.matrix: baseline run saving a blob before every action tick, then one 40-tick trial per (tick, input)); actions.lua (action catalogue); go.sh script.lua [ENV] -> out_<name>.txt here.
- Cell code = letter of the first state that differs from the baseline + absolute action tick where it starts; uppercase = same state re-entered (timer reset); v = only position/velocity; g = only guard angle; o = only opponent; f = facing; c = 0x88 sub-flag; w = sword lost/gained.
- Letters: s stance r run j jump d duck p punch k kick b stab t throw/windup n stun X dead e eggnogg z nothing.
- m00 smoke: jump_stand matrix ok (1.8 s for 880 trials).
- m01 armed / m02 unarmed running; m03 probe (death/respawn, hitstop, stun, block, press) written, not run yet.
- 08:50 arena map has obstacles (block at x 608-624, step at x>=960): rerunning m01/m02 on ENV=flat; queue.sh runs f01 flat, m04 flat, m05 walls, m06 ceilings, m07 ledges, m08 pits.
- Findings batch 1 (arena, mostly valid): frozen (0x0D=30) -> any press during freeze fires on first live tick (buffer not decayed). Landing-tick attack (armed) = ground stab (instant, vx 4.44) vs air throw/fleche 1 tick earlier/later. Stab 23 ticks no cancel, buffer from tick 15 -> 24; guard frozen until stab tick 17. Duck/slide lock 15, first input tick 16. Stance duck lockout: 5 ticks after any stance entry (landing duck at landing+5). Same tick: stance down+jump > attack > jump; run: jump > throw.
- 09:10 STOPPED by coordinator. Report written: research/verified_cancels.md (batch 1 analysed: m01/m02 flat, m03 probe, f01 flat).
- Script -> result: m01_armed/m02_unarmed (@flat) = core matrices; m03_probe = death/respawn/block/press timing; f01_attacks@flat = stab/kick start numbers (glide stab, landing stab, slide stab); m04_situations@flat = stun, kill hitstop, respawn, blocked, blocking, squashed, NEAR_, P1_ matrices; m05_walls@walls, m06_ceil@ceilings, m07_ledges@ledges, m08_pits@pits = environment matrices. queue.sh was running m04..m08 (check out_*@*.txt; rerun missing with ./go.sh <script> <env>).
- NEXT: analyse m04-m08 K lines (grep "^# K"), diff NEAR_/P1_ against the flat base; verify freeze buffer with a real room transition; write tech/ demos (glide stab, landing stab, landing slide, freeze buffer) -- tech/ is still empty.

# Session 2 (instance 9), 2026-12-16
- go.sh/queue.sh switched to instance 9. py/tdiff.py fileA nameA fileB nameB = cell diff of two T tables.
- m04..m08 outputs existed; analysed (see report section 7/8).
- n03_speed@flat: odometer with x wrap (x>980 -> -352). RESULT: nothing beats running. U run fly600=239 (2.51), std 90/169/249;
  A run 286 (2.10), std 106/201/296; A throw-away 271/279; slide loops <=2.09; fleche chain 1.93; hop-kick chain 1.87;
  bunny hop 1.53; landing-stab loop 0.96; glide-stab loop 1.06 (stab retracts -2.7 vx on stab ticks 17-23: net ~11 px per stab).
  NOTE timer 0x8C starts at 0 on the entry tick; policy reads the timer of the previous tick (landing tick = jump tm 35 seen).
- NEXT: n01_freeze (room entry/hitstop/countdown matrices), n02 things+hits, n04 env extras, n05 invent, tech demos.
- DONE (session 2): n01/n01b freezes, n02 hits, n03 speed, n04a/c/d env extras, n05 invent, tech/ t01-t29 (29/29 WORKS, run_all.sh).
  Report sections 7-16 written; status COMPLETE. Open: c3/shafts matrices, hit tables at other gaps.
