# Thrown swords agent (instance 4) running log

Scripts now in v2/ (tl.lua helpers, run.sh wrapper: ./run.sh script.lua <ENV|/map/dir> [timeout]); outputs v2/out/*.notes.
Predecessor scripts t1..t5 in build/ (notes there) - results reused.

## Established
- b1: hold attack >=15 ticks -> sword released exactly press+15 (ground and air, p0 and p1, every run length).
  Attack must be held on ticks press+6..press+14; ticks +1..+5 free (re-press by +6 still throws). Cancel -> state 1 at max(6, release tick).
  Ground: direction must be held on the press tick (in run state, or 1+ tick before in stance). Same-tick dir+attack from stance = stab.
  Fencing mode (opponent facing you, gap <=57) -> no throw from stance. Opp facing away: only gap<15 blocks.
  Air: any press while airborne (from jump tick+1) throws; press on the jump tick of a running jump releases at +16.
  Facing locked after the press. Facing away from the opponent: direction held on the press chooses the throw side.
- predecessor: grounded full-down throw bounces off the floor on its first tick -> 45 deg lob (2.6,-2.6). Aim = last 5 ticks before release.
  speed threshold 0.70..0.72; block windows guard mid dy[-4,3/4], up [-9,-2], down [1,..]; kill box dy -9..+6 rel feet.

## Next
b2 aim/launch vectors per performer state; b3 bounces; b4 deflect/catch; b5 rooms; b6 sword-vs-x; b7 inventions; target table.
