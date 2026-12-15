# movement agent running log (instance 3)

v2/ = current scripts (lab.include("common") style). Old e01..e07 + go.sh = predecessor (their parked opponent
was NOT parked: lab.place(x=60) put p1 at x~532 in the centre room -> fencing/contact artefacts near the left edge;
their shaft results e06/e07 include a death and are unreliable).

Parking now: opponent placed inside the solid ceiling (y=12), frozen with 0x0D=120 each tick.

Done: m01 flat basics, m02 attacks/strategies, m03 wall basics, m04 climb search.
Established: run 2.519/2.100, jump apex 23.85 (22.95 unarmed running: |v|<=3 cap), airtime 36, land buffer 0..9,
slide entry tick 6 earliest, slide 61 px to |vx|<=1, crawl 0.244, duck-walk 0.25, glide 15.4/12.8, wall jump
range gap < 6.0 px, coyote 6 ticks, cling hang indefinite, single wall h3 in 41 ticks, h4 not found (max 69 px),
shafts max ~72 px (6-tile shafts unclimbable?).
Next: m05 grid search h4 single wall + shafts with 4/5-tile walls, ceilings, ledges/pits, fall, cross-system.
