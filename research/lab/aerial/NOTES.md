# Aerial agent running notes (instance 14) -- stopped by shutdown

Report: research/verified_aerial.md (partial, findings through a09).
Runner: ./run.sh <script.lua> [ENV] [MAP]  (instance 14; output copied to out_<name>.txt here)

## Scripts -> results
- a01_trace.lua: per-tick traces of air attacks (frame data source)
- a02_frames.lua / a02b_frames.lua: armed/unarmed x direction x press length x press tick sweep
- a04_jumpin.lua -> a04_tables.txt: jump-in tables (stand/run, armed/unarmed, vs mid/hi/lo/duck/una)
- a05_bounce.lua: head-bounce geometry, trace, squash input buffer
- a06_tr.lua: traces of chosen jump-in cells (passive blade, kick disarm)
- a07_pogo.lua: pogo duty, escapes, steering, attacks after a bounce
- a08_antiair.lua -> a08_tables.txt: defender reaction vs fixed jump-ins
- a09_airair.lua: air vs air tables
- a10_airthrow.lua: close air throws + jump-over throws (WAS RUNNING at shutdown; check out_a10_airthrow.txt, else rerun)

## Next steps
1. Read a10 results and add a section to the report.
2. Landing follow-ups: earliest ground stab/punch after air kick/fleche landing; buffer attack 1-10 ticks before landing.
3. ENV runs: walls (wall-jump / cling attack on a dummy below), ledges (drop onto), ceilings, pits; reuse a04 with ENV.
4. Mirror a04/a08 with p1 as the jumper (player order).
5. a04 defenders mid-stab/throw/running (A.def has stab/throw/runin/fleche/kick already).
6. Demo scripts in tech/ (none written yet).

# Session 2 (instance 9) -- runner ./run9.sh <script.lua> [ENV|-] [MAPDIR]; outputs out_<name>.txt here
Helpers: common3.lua (runtime tiles on maps/blank24 = 33x24 blank armed room, floor top 352, room x 528..1056;
G.trial = A.trial with the RNG guard (0x496DA0 put back before every tick); G.plat/G.wall/G.ceil). py/tsum.py summarizes lab.table blocks.
- a11_drops: (A) fall-height probe; (B) ledge drops H=2/4/8, walk/run/jump/coyote, atk none/fleche/kick/throw/flup/fldn vs mid/hi/lo/una.
  Results: bounce vy -1.85 after the tick at any fall speed; kick dmg 25, stun 27 (unarmed) / 30 (disarmed) at any height;
  drop outcomes are decided by the landing point only (same bands as flat jump-ins); H=8 jump-off kicks never hit (dive tunnels).
- a12_bounce: bounce miss map (head window 12 px at dx0 shrinking to ~9.7 at dx7; terminal 3.14 px/t skips it for some heights),
  no bounce-jump (jump press near the bounce does nothing), no bounce on a corpse or a loose sword, mid-air bounce on a jumping
  victim (squash in the air), air kick has no fall-speed cap (vy +0.15/t up to 7.5) and no air control, bounce resets wj count to 0.
- a13_kickdive: kick hits until contact vy ~6.0; pressed earlier it passes through. Bounce on a JUMPING partner next to a wall + 3 wj
  = 92 px top (single wall alone max 72): candidate "head step" climb of a 5-tile wall. Dead body = player struct, no bounce.
Next: a14 walls (wj 1/2/3 launches + attack, cling attacks), ceilings 1/2/3, shafts 1-3; verify 5-tile head-step climb; a15 ENV
pits/hazards ring-outs; a16 landing follow-ups; a17 p1 attacker + same tick; a18 swords in flight / jump-over throws / mines / border; demos.
- a14_walls_ceil / a14b_ceil: wall launches (cling/wj1-3/slide) tables; ceilings 2-3 identical to open; 1-tile ceiling: fleche
  recoils off the ceiling; shafts: 1-wide double kick 50. (a14 part B was invalid: players placed on top of the slab; a14b fixed.)
- a15 (ENV hazards/pits) mostly invalid geometry; a15b_ringout on maps/hz*: kick ring-out pit/water e<=20 (28), spikes no kill,
  mine e 8-28 victim dies; push numbers; air attacks over a pit fall short.
- a16_landing: blocked fleche matrix, empty-jump low table, (F and K parts superseded by a17).
- a17_follow2: F2 landing frame data (correct), K2 kick loop (4 kicks kill an idle unarmed victim; punch/up escapes; vs armed
  a 100-dmg kill appears ~47 ticks after the disarm kick = probably the kicker catches the sword: VERIFY in a18), X2 cross-up,
  M mirror (p1 jumper identical except gap 44 vs high guard no attack: S vs X), S same tick (armed beats unarmed 96/112).
Report assembled by py/assemble.py from report_s1_original.md + s2_rows.md + s2_body.md + s2_tail.md + s2_status.txt.
Next: a18 other systems (flying swords, jump over throws, mine blast tick, border), kick-catch check; demos in tech/.
- a18/a18b/a18c: player 1 mirror, same-tick jumps, invulnerable targets, sword in flight, jump over jump-throws (p1 jump t1,
  attack t3-19, release t18), air throw lights mine 13/72, border single hit. Written to report sections 11-12.
- Demos d01-d24 + tech/run_all.sh: 22/22 blank24, 1/1 hzpit, 1/1 hzmine WORK. d12 renamed (mid-air bounce does NOT squash;
  corrected 7.4 + row).
- a19: ledge stab carries into the air but rarely kills (12.5); 5-tile head-step not found in 2600 timings (12.6).
- Report reassembled (py/assemble.py), status COMPLETE. Next (if resumed): open list in report section 13.
