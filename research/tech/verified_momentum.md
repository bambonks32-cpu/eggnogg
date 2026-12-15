# Verified: slide, duck, crawl and momentum (speed tech)

Status: PARTIAL, being written (agent on instance 11). All numbers measured in the lab unless marked "code only".
Scripts: `<scratch>/lab/momentum/*.lua`, outputs `/home/user/eggnogg/.game/inst/11/out/<script>[@env].txt`.
Units: px = pixels, tick = 1/60 s, speeds in px/tick. "Run speed" = 2.52 unarmed, 2.10 armed.

## Early results (to be expanded)

- Run accel from standstill (flat, both directions identical): unarmed vx 0.25, 0.48, 0.68, 0.87, 1.03 ... 50% at tick 7,
  90% at tick 22, 99% at tick 44, 2.52 at tick 75. Armed 0.21, 0.40, 0.57 ... same tick counts, top 2.10.
  Distance after 10/20/30/60/100 ticks: unarmed 8.8/28.3/51.5/126.0/226.8, armed 7.3/23.6/42.9/105.0/189.0. (run1@flat A)
- Release brake (run -> stance, x0.85/tick, never snaps to 0): glide 15.4 px unarmed, 12.8 px armed; |vx| < 0.1 after 19 ticks. (run1@flat B)
- Reverse (hold the other way): vx changes sign on tick 7, facing flips the same tick, overshoot 8.6 px unarmed / 7.2 armed,
  full speed the other way after 65 ticks. (run1@flat C)
- Fencing walk: stance, 1.4 px/tick terminal, only while |dx| < 58 and you face the opponent and (it faces you or |dx| < 15). (run1@flat D)
- Slide: no entry bonus (first slide tick = v*0.975), x0.975/tick while |vx| > 1; from 2.52: 37 ticks and 61.3 px until |vx| <= 1;
  armed from 2.10: 30 ticks, 44.7 px. Then quick stop, crawl 0.244 px/tick starts 30 ticks after |vx| <= 1. (slide1@flat S1)
- Slide input: down must be held on or before the jump-press tick; jump even 1 tick before down = a normal jump. Slide starts on
  the jump-press tick (0 startup). (slide1@flat S2)
