# momentum agent notes (instance 11) -- session stopped, report is PARTIAL
Report: research/verified_momentum.md (all findings so far, open items in section 7).
Setup tips: use ENV=flat; common.lua C.setup settles 20 ticks; C.sn reads real state from 0x158; C.trace(lab,n,in0,in1,stop).
Scripts -> results:
- run1.lua (ENV=flat): accel/brake/reverse/fencing/force-run (force-run E is invalid: P1 at 60 px, redo at 30 px)
- slide1.lua (flat): slide table, button order, exits
- src1.lua (flat): lunges, fleche, standing attacks, punch, air attacks
- air1.lua (MAP=map_ledge): run-off, coyote; air2.lua (flat): bhop, jump cost, halving
- duck1.lua (flat): duck entry/exit, brake compare, crawl (D3 duck-walk invalid: used force-run input)
- trans1.lua (flat): waveland, turnaround, room-edge pinning, attack ends
- slide2.lua (MAP=map_ledge / m_wall4 / m_tun1 / ENV=flat): slide at ledge, wall, tunnel, vs opponent
- feat.lua (MAP=m_*): obstacle strategy sweeps (outputs feat_*.out here)
- fast1.lua (flat): fastest movement table (standstill rows contaminated by P1 9 px behind -> fencing walk)
- lead1.lua (flat): leader-mode probe for 1000 px runs; finished but output (inst/11/out/lead1@flat.txt) NOT read yet
- genmaps.py builds m_* maps.
Next steps: read lead1 output, measure 1000 px run/throw-away; redo force-run in range, duck-walk/turn; wall-jump launch,
throw recoil, push; fastest standstill with P1 far; demo scripts in tech/ (none yet).
