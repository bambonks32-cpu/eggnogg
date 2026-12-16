# Verified: invulnerability, hitboxes, hit resolution, hitstop, stun, frame advantage (EGGNOGG+)

Status: COMPLETE for the scope in the coverage table (section 21); open items in section 22. Session 1 measured the
flat-floor basics (sections 2-11, kept, with corrections marked **[corrected s2]**). Session 2 (same instance 7) added
environments, height differences, both player slots, frame advantage, stun and wake-up, hurtbox timelines, thrown
swords, new techniques and dummy drill designs (sections 12-20).
Scripts: `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/iframes/` (session 1:
`t01`..`t11`, `common.lua`, `postures.lua`, `map_ifr/`; session 2: `e02`..`e09`, helpers `c2.lua`, analysers `summ.py`
`cmp.py` `boxrun.py`, maps `maps/geo_*` built by `maps/build.py`, runner `run_geo.sh <script> <geo>`).
Outputs: session 1 in `/home/user/eggnogg/.game/inst/7/out/`; session 2 copies in `<that folder>/out/<script>@<geo>.txt`.
Demos: `<that folder>/tech/d01..d10_*.lua`, `tech/run_all.sh` prints WORKS / FAILS per demo (all 10 WORKS).

**Conventions.** `x, y` = player feet as reported by the game (`y` = 143.85 on a floor whose top is 144). `gap` = |x
difference| at the attack press. "Tick T" counts from 1 = the first tick of a `lab.run` (for attacks, the press tick
unless stated). Outcome letters in tables, from the point of view of the attack named first: **K** victim died, **R**
attacker died, **X** both died, **D** victim disarmed, **H** victim damaged (unarmed hit), **S** victim stunned or
offbalanced, **h/d/s** the same for the attacker, **B** blocked (victim got the block recoil), **.** nothing, blank =
placement impossible. In range cells "K24-46" = kills at gaps 24..46 (step 2 for stabs, 4 for runs/jumps).
Victim codes: **sA mid/high/low** armed standing with that guard held, **sU** unarmed standing (mid guard), **sU up**
unarmed holding up, **dA/dU** ducking armed/unarmed. Attack codes: **stab M/H/L** standing stab with that guard held
for 22 ticks first; **fleche M/H/L** run from 150 px back, tap attack when the gap reaches the value; **jstab kN**
standing jump toward, attack on air tick N (**jstabL** with down held: the Nidhogg divekick); **walk M/H/L** walk in
with the sword held at that height (no press: the held tip); **fist M/U/D** unarmed attack with that aim (punch at
gap <= 22, kick beyond); **hop** run in and attack (hop kick); **akick kN** jump toward and kick on air tick N.
Coined words: **first actionable tick** = the first tick on which a fresh jump or attack press acts on that same tick;
**advantage** = victim's first actionable tick minus the attacker's (positive = attacker acts first); **true combo** =
a second hit the victim cannot avoid with any input; **meaty** = an attack timed so its active part starts exactly when
the opponent becomes hittable; **corner** = victim's back against a wall.
