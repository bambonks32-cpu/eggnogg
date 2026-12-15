# spawns running log (instance 5)

Established (s01/s02 predecessor, s03 me):
- lab.kill -> respawn exactly 120 ticks later; real kill (stab/throw) -> death tick + 126 (6 hitstop).
- Spawn x = centre of tile column floor((Lx + g*d)/16), d = 16*frnd(4,6) uniform [64,96); g = leader goal dir.
  Lx = leader x AFTER the leader's own update on the respawn tick (P0 updates first). y, facing, vx (except via position) irrelevant.
- d is the 3rd RNG draw of the respawn tick (rng.py 60/60 match, k=2). Kill tick changes the outcome chaotically.
- spawn y = floor surface - 16 (128 on 143.85 floor), vy +2.0 if no direction held, lands +7, inv 15 -> vulnerable at +15.
- held up -> vy -2; down -> +2; L/R held -> vy ~ -0.25 and drift (lands much later); attack held -> state 4 (throw) from tick 1;
  jump held -> jumps on landing tick 7.
- behind rule: Lx + d >= roomR - 8 -> spawn at Lx - d/2 (snapped). Lx<=952 never, >=984 always (right edge 1056).
  Ahead spawns clamp at column 31 (x=1032). Mirror for P1 leader: <=600 always, >=632 never.
- Leader standing on a tile boundary (Lx%16==0): only 2 spawn spots (Lx+72, Lx+88), 50/50.

Running: s04_geo across ENVs (background). Next: s05_prim (attack primitives), s06 camping, s07 room entry, s08 armed limit.
