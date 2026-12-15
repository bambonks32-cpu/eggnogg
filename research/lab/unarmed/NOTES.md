# NOTES (unarmed agent, instance 2) -- session stopped
Runner: go2.sh <exp> [k|s|env:NAME|map:DIR]; helpers H.lua + H2.lua (setup() waits until grounded; rec() records both players).
Outputs copied as b1.out..b5.out here; raw in /home/user/eggnogg/.game/inst/2/out/.
Done: b1 selection/reach/frame data/traces; b2 guard timing, block counters, follow-up escapes; b3 mixup reaction,
postures, trades; b4 kill search (first run had aim bug; rerun with hop macros was RUNNING at stop -> rerun b4.lua);
b5 hop kick entry/chain/vs guards/escapes. Report: research/verified_unarmed.md (sections 3-7 verified).
Next steps: (b4 finished: see report 4b) 2) hop kick with up/down held from run vs guards.
3) air kick / head bounce damage; slide as attack; stun sources + exit-tick jump (T19). 4) ENV=walls/ledges/hazards/
ceilings: knockback off ledges, into mines/spikes/water, pushing. 5) corpses, respawn iframes, karate rule diffs.
6) tech/ demo scripts (none written yet).

## Session 2 (continuation)
Runner now go3.sh (adds H3.lua: setup2/trial/tcode with T/A direction words). Outputs copied to <name>@<env>.out here.
c1 (ENV=pits, edge x=880: feet x>=880 falls): pit kill iff victim within the knock distance of the edge:
 punch 14.5 px (d<=12), kick 26.7 (p0) / 24.9 (p1 attacker!), hop 29.9/27.9 (d 6..30; d<6 attacker falls too),
 air kick d<=22/20. Same front (aim up vs mid guard) and behind. Slot asymmetry ~2 px in knock distance.
c2: walking into a body pushes it at full walk speed 0.69 (gap 11.86); run into body halves vx then walk push.
 Victim holding toward the attacker: stalemate (no push), and kick knock pit range shrinks to d<=6 (DI!).
 Victim mash jump toward attacker: never falls. Hop chain into pit from d 10..130: works but attacker follows (B).
 pits env: wall4 at x 672..704 -> attacker x must be > 704.
c3/c3b/c3c: stun exits: jump buffered from hit+(stun-9) fires on exit tick (punch hit+13, kick/hop/air hit+28); attack
 cannot be buffered (earliest hit+14 / hit+29). No DI in stun; knock adds to current vx. c4 (maps/uhzA,uhzB): spike pit,
 water, ball, mine kill ranges = knock distances; escapes listed in report section 11. Report section 11 written.
NEXT: c5 unarmed vs armed; then slide/duck attacks; kill routes; corpses; karate vs swords; demos; final rewrite.
c5 unarmed vs armed (ENV=flat) table; c6 duck/slide attacks, air kick vs unarmed; c7 corpses (slide 41 px, no
 collision), overlap, hop-lock escapes (up guard; beaten by mid punches K135), karate respawn unarmed; c8 kill-route
 beam search per dummy (jump-over + hop back: 65 ticks vs any guard; runner never caught); c9 drill numbers (D1, D7).
tech/ t01..t10 + run_all.sh: all 10 WORKS. NEXT: c10 armed counters; then final report rewrite.
c10 armed counters, c11 mine drill + unarmed kills armed (jump over + 2 hops, t63-66), c12 pit-wall cling trace.
REPORT REWRITTEN in full (sections 1-18, surprises in 2, drills in 16). Session-1 report backed up as report_backup_session1.md.
Open: ledges/ceilings/walls ENVs for strikes, p1 as unarmed attacker vs armed, chain-into-pit policy.
