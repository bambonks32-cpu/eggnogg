# Room probes: mines, water, the wall of fire

My own probes for the MINES rooms of the arcade (not an agent's area). Each `*.lua` here is
a script for the arcade's test driver; its output is `out_<name>.txt`.

    tools/arcade/run.sh <absolute path to the script> 0 300
    cat .game/inst/0/out/arcade_<name>.txt

`wf_a` and `wf_b` need the probe room: copy `zz_probe_water4.txt` to
`tools/arcade/rooms/zz_probe.txt` first, delete it afterwards and restore
`tools/arcade/places.json` (`git checkout`, only when it has no changes of its own).
`wt_c` plays WATER FOUR (`d2_water`) by hand. `wl_a` needs WALL OF FIRE built: move
`tools/arcade/rooms/wip/d2_wall.txt` back into `tools/arcade/rooms/`.

A screenshot (`dev.shot`) shifts the tick phase of a hand-played run by one: play a
tick-exact trick before the first shot of a script, never after one.

## The mine long jump (WATER FOUR, built)

A mine lights when grounded feet are on its tile; the blast comes 44 ticks after the fuse
appears. k = how many ticks before the blast the jump is pressed.

Standing on the mine, the direction held from the jump press, four tiles of water at floor
level beyond it (`wf_a`):

| Feet on the mine | k that crosses | Lands past the water by | Top of the arc |
| --- | --- | --- | --- |
| centre | 7 to 11 | 0.03 to 0.45 tile | 44 px |
| 4 px right of centre | 7 to 10 | 0.34 to 0.57 | |
| 7 px right (the edge) | 6 to 10 | 0.43 to 0.74 | 41 px |
| 4 px left | 9 to 12 | | |
| 7 px left | 12 or 13 only | | |

A smaller k (6 or less, 5 or less at the right edge) is killed by the blast; a larger one
is a plain jump and drowns. With the direction held only from the blast on, the jump is
higher (46 to 52 px) but short: it drowns from everywhere but the right edge.

From the room's start (3 tiles left of the mine) a run touches the mine on tick 26. A walk
back to the left within the fuse reaches about one tile.

The errand (`wf_b`), the room's fast line: touch the mine at a run, jump on that very tick
with left held for 16 air ticks, then right: this pops the egg over the tile left of the
mine and lands on the mine 7 ticks before the blast; jump again at once and it crosses.
One tick later is dead at the blast: a window of one tick.

Room: `tools/arcade/rooms/d2_water.txt`. Solved 120 ticks; the taught route 139 (gold);
the errand as a route 125. By hand (`wt_c`): the taught route wins on 139; a jump 4 ticks
before the blast dies; the direction held only from the blast on drowns.

Still to do for the room: its door in the hall (the MINES set, upper floor, column 38: the
floor has to grow to column 47 for two more doors), a result screenshot of a developer
run, the facts above into `docs/eggnogg-tech.md` and the set's rows into
`docs/arcade-challenges.md`.

## The blast jump up a wall (WALL OF FIRE, a draft)

Draft room: `tools/arcade/rooms/wip/d2_wall.txt` (the builder skips that folder). A mine in
the floor at the foot of a wall five tiles high, four eggs up the wall's face, the cup on
top. Its first route does not finish yet.

Measured in that room (`wl_a`), right held throughout: running from the start into the
wall, the mine lights on tick 26 and blasts on tick 70.

The blast jump alone, by k: 6 dies; 7 to 11 rise 47.6 to 51.8 px (the top on blast+20);
12 rises 48.4; 13 is a plain jump (23.9 px).

With wall jumps pressed on blast+t1, +t2, +t3 (1000 timings tried for each k):

| k | Timings that get on top | Fastest | With t1, t2, t3 |
| --- | --- | --- | --- |
| 7 | 538 | blast+50 | 14, 30, 38 |
| 8 | 597 | blast+47 | 12, 28, 36 |
| 9 | 677 | blast+49 | 12, 28, 36 |
| 10 | 742 | blast+46 | 10, 28, 36 |
| 11 | 768 | blast+45 | 10, 26, 34 |

For k 9 the forgiving line (every press may be 2 ticks early or late) is the first wall
jump on blast+12 and the second 16 or 18 ticks later: on top on blast+49 or blast+51,
whatever the third press does, so two wall jumps are enough. Earlier first presses
(blast+4 to +10) also get up, but only on blast+65 to +73.

Next step: a route with those presses, not run yet. With the blast on tick 70:
`right for 59, right jump for 2, right for 20, right jump for 2, right for 14,
right jump for 2, right until land, right` (jump on tick 60, wall jumps on ticks 82 and
98), then the solver, the door (column 42), screenshots, the check and the docs.
