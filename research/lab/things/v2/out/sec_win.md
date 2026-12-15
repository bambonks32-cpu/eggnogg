### 2.15 One-tile window (c8, map `maps/window`: wall x 880..896, hole 16..32 px above the floor)
Unarmed target at x 920 (24 px behind the wall) / 960 (64 px). Thrower x ranges that kill (kill tick from press):
- target 920: stand U1 684..708 (67-72); stand D3 764..804 (54-71); jump t10 N 812..832 (35-39, fastest);
  jump t2 N 712..732 (59-64); jump t14 U1 792..812 (41-45); run U1 660..684 (67-71); stand U2/U3 at 840..860 (30-36,
  the lob drops just past the hole).
- target 960: stand D3 764..844 (80 px wide, 54-93); jump t10 N 796..860 (37-60); jump t14 U1 776..852 (41-66);
  jump t18 U2 768..844 (44-71); stand U1 668..712 and 808..820.
- Full lists: `v2/out/c8_window.notes`.

### 2.16 Demo scripts (`<scratch>/lab/things/tech/`, all PASS)
`run_flat.lua` (ENV=flat): ground_throw, air_throw, throw_feint, ground_lob, guard_block, jump_reflect, rearm_double,
respawn_immune, ref1_far_lob. `run_box.lua` (MAP=maps/box): self_ricochet, wall_return, ref3_bank.
`run_window.lua` (MAP=maps/window): ref2_window. Each prints `PASS|FAIL <name>: <detail>`; helpers in `tk.lua`.

### 2.17 How a mod can tell
Throw start: state 4 on the press tick; release: a new type-2 thing 15 ticks later near the hand and has_sword 0.
Bounce: sign change of the sword's vx (wall) or vy (floor/ceiling) with |v| scaled by 0.5 / 0.75. Block: the sword's
velocity reverses at 0.35x while the target stays alive. Self-catch / pickup: has_sword 0->1 and the loose sword
disappears. Bank kill: the victim dies with the sword's vx pointing toward the thrower. Lethal: speed^2 >= 0.5.

