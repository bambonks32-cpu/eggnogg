# Sword-duel agent notes

## Session 2 (instance 3) -- running log

Rules: instance 3 only; one lab run at a time; write only in scratchpad. Session-1 notes are below.

How to run (from lab/swords/):
    ./s2_run.sh <s2_script.lua> <ENV|-> [timeout_s]     # output copied to lab/swords/out/<name>@<env>.txt
Helpers: s2_common.lua = v2/common.lua + duel2 (symmetric about x 792), trial (early stop after a death),
sched (input schedules), first_act (earliest actionable tick probe).

Blocks (from the task): A openers, B frame advantage/punish, C sword vs flying swords, D movement,
E environments, F height games, G CPU + built-in maps, H inventions, I drills.

### Progress (session 2 finished; report rewritten)
- All blocks A-I done and written up in research/verified_swords.md (part 1 = s2, part 2 = session 1 verbatim).
- Scripts: s2_a1*/a2 (A), s2_b1*/b2/b3/b4* (B), s2_c1 (C), s2_d1 (D), s2_e1 (E), s2_f1/m1/m3 (F),
  s2_g1/g2* (G), s2_h1 (H). Outputs in out/.
- Demos: tech/s2_*.lua (13), tech/run_all.sh -> last run 13/13 WORKS.
- Bugs found in my own harness: B2a' p1 t24 recovery (probe from post-trial state; B3 shows none);
  G2 stab-vs-high cells had a rising guard; E flat p0 killMvsH30 = b contradicts B4 (suspect).

### Next (open questions)
- Room-half boundary per pixel (760..800); why mid stab into held guard self-stuns at <= 26.
- waterR fast kill cause; map 2 x2512 X44; cross-up blade facing away still blocks.
- C2 rerun with both throwers stopping; latch before a fleche tap; maps 1 and 4; hazards ENV.

## Session 1 notes (instance 1) -- state at shutdown

Report complete: research/verified_swords.md. Scripts in lab/swords/v2/ (v01..v14), demos tech/t01..t11.
Exact next steps left by session 1 (now part of session 2's blocks): stab vs flying sword (C), crawling/falling
targets, 1-tile platform duel (E), built-in maps (G), presses while walking / mid-stab / across a step (E,F),
explaining the mid-skewer and bind side rule from code.
