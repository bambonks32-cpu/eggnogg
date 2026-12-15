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
