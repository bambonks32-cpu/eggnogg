# Sword-duel agent notes (instance 1) -- state at shutdown

## Done
Report complete: research/verified_swords.md (summary table, frame data, 17 technique sections, myths,
challenges, coverage, open questions). Unfinished items are listed under "Coverage -> Not done" there.

## Scripts (all in lab/swords/v2/, run with: v2/run.sh <script.lua> <ENV>; output copied to v2/out_<name>@<ENV>.txt)
- common.lua: shared helpers (C.duel, C.go recorder, C.oc outcome codes)
- v01_frames: guard timeline, stab traces per guard/direction, repeat rate, fleche hold/release rule
- v02_lock: stab chain trace (press during stab chains on tick 24)
- v03_basics: chain window, reach tables vs unarmed/guards, stab-vs-stab trade tables (both sides), from behind
- v04_press: bind range, bind outcome 3x3, fresh-press disarm window, reversal tables
- v05_follow: follow-ups after press (disarm/offbalance) vs escapes; up/down side asymmetry; walk speed; forced run; hitstop
- v06_fleche / v07_ftrace: fleche reach vs targets, vs counter-stab, air attack; traces of odd cells
- v08_postures: duck/jump/slide targets, unarmed vs armed, static-blade approaches
- v09_skewer: skewer 3x3 tables (4 configs), round-start strategies, copy-guard defence
- v10_env: core interactions per placement; run with ENV=flat, walls, ledges, ceilings
- v11_dbg: debug only
- v12_misc: whiff punish, retreat/turn stab, point-blank fleche, stun details, offbalance punish, press push, hitstop buffer
- v13_more: round-start sweep, disarm window vs gap (p0 and p1), fleche guard height, sword landing over 60 seeds
- v14_xg: cross-game items XG-SWD-1 (jump-in), XG-SWD-2 (parry), XG-SWD-6 (landing attack)
- tech/t01..t11 + tech_all.lua: one demo per technique, all print "RESULT ... ok" (tech/out_tech_all@flat.txt)
- Predecessor s01..s06 + lib.lua in lab/swords/ (superseded, results agree)

## In the middle of
Nothing running. Last batch (v14) finished and is in the report.

## Exact next steps (not tested yet)
1. Stab vs a flying thrown sword (deflect / reflect kill), XG-SWD-7.
2. Crawling, squashed, falling and airborne-stunned targets vs each stab height.
3. Duel on a one-tile platform (ENV=ledges plat1) and jump stabs under ceilings (v10 jumpstab test was mis-aimed).
4. Built-in maps (script returning { map = 0..4 }), leader / room-border effects on duels.
5. Presses while walking or while the opponent is mid-stab; presses across a 1-tile step.
6. Explain from code why mid beats high/low in the skewer and the left-side rule in high-vs-low binds (update_sword_arm, E:22300-22330).
