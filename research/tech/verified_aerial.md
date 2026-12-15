# Verified aerial combat (EGGNOGG+) -- PARTIAL, being written

Author: aerial agent, instance 14. Scripts and outputs: `lab/aerial/` (`aNN_*.lua`, outputs `out_aNN_*.txt`).
All numbers measured in the real game through the lab unless marked "code only". Tick 1 = the jump press tick.
A standing jump from flat floor is airborne ticks 1..36 and lands on tick 37; apex at ticks 18-19, feet 23.85 px up.
"gap" = p1.x - p0.x (feet points) at the jump press. p0 jumps right toward p1, who faces left.

## Early findings (batches 1-3, flat floor)

### What comes out in the air (a01, a02, a02b)
- **Armed, attack pressed in the air = throw wind-up** (state 0x427000, sprite 16), never a direct stab.
  - tap, or hold 1..6 ticks: becomes an **air stab ("air fleche")** on wind-up tick 7 (press + 6).
  - hold r = 7..14 ticks: stab starts at press + r. Hold 15+: sword is **thrown** at press + 15.
  - The air stab lasts exactly 23 ticks (thrust flag 0x10 for 23 ticks, retract flag 0x04 on the last 7).
    It does NOT change velocity (vx keeps decaying x0.975 if you were drifting forward; vy follows gravity).
    **Landing does not end it**: a stab started in the air runs its 23 ticks on the ground.
  - If the stab would start on or after the landing tick (press 6 ticks or less before landing), it starts on the
    ground as a normal lunging stab (moves ~39 px forward).
  - The passive-blade flag 0x400 (see below) is on in jump and stance, OFF during the throw wind-up.
- **Unarmed, attack pressed in the air = air kick** (state 0x424680, sprite 18). Hit flag 0x20 from press + 1 until
  landing; retract flag 0x04 from press + 21. Ends on the landing tick (back to stance that tick, no landing lag).
  If you land 4 or fewer ticks after the press you get the **kick-hop**: a 33 px forward hop, kick lasts to press + 23.
- **Held direction never changes which attack comes out.** Up/down only aim the armed blade (aim +-40 -> tip +-5 px).
  Forward/back only drift. Facing away and holding toward the opponent turns you (air control does it) before the attack.
- Holding down on the jump tick turns the jump press into a duck (no jump), so "down" variants must press down after.

### Passive blade (a04, a06): a held sword always kills on contact
- An armed player in stance or in the air (not during the throw wind-up) kills the opponent whose body touches his
  sword tip, without pressing anything. Jumping with no attack toward an armed mid guard: at gap 50-56 the jumper's
  tip enters the defender's body while falling -> defender dies; at gap 62 the defender's tip enters the falling
  jumper's body -> jumper dies. A high guard (tip 5 px up) kills a jumper falling onto it at gap 50.
- Unarmed jumpers die to any armed guard they fall into unless they kick at the right time (below).

### Jump-in tables (a04): see section "Jump-in tables" below (moved there when complete).

### Head bounce and pogo (a05, a07)
- Falling onto the head: needs |dx| <= 8 px and feet at least 12 px above the victim's feet when touching.
  Bouncer vy = -2.0 (-1.85 after gravity), vx unchanged. Victim: duck state, sprite 35, 15 ticks, no damage.
- Same result armed or unarmed, victim armed (any guard) or unarmed: the passive blade never hits from directly above.
- **Pogo**: landing again on the same head re-squashes. With dx = 0 (or steering toward the victim each tick, even with
  4 px tolerance) the bounce repeats forever: period 25 ticks, victim squashed 15 of every 25 (345/600 ticks).
  At |dx| = 4..8 without steering: one bounce only (the body push separates the two).
- Squashed victim: presses made 6..15 ticks into the squash fire on the exit tick (10-tick buffer); presses on squash
  ticks 1..5 are lost. Holding a direction during the squash walks out on exit (pogo ends after 2 bounces);
  a buffered punch on exit ends it after 1 bounce; a buffered jump ends it after 3; ducking keeps you pogo-locked.
- Unarmed kick on a squashed victim right below: 25 damage and a **disarm** (kick pressed 6..25 ticks after a bounce).
- Armed pogo kill: drop 4-6 px in front of the victim, air fleche pressed 13..21 ticks after the bounce kills a mid guard
  (high guard: 23..26); the squashed (duck-state) victim cannot block. Straight above (dx 0) the forward stab misses.

(Full sections follow as experiments complete.)
