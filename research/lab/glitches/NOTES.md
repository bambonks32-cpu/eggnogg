# glitches agent notes (instance 12)

## Session 1 (predecessor, stopped)
G1-G6 in report. Scripts g1..g8b, maps/ (tile dumps), tech/endroom_softlock.lua.

## Session 2 (this session)
Helpers: common.lua (tile pokes C.rt/C.rbox room-relative, C.watch death/respawn events, C.dumproom), pushlib.lua
(P.trial = kill victim, set seed before appearance, run leader controller; P.once = approach to gap R then one action then retreat).

Established (s2):
- b1_spawnfail: respawn search (find_good_spot) accepts ONLY tile id 2 (top-surface '@') whose tile above is not liquid
  (ids 14/15/30), scans columns forward (leader's direction) to the room end, skips leader col +-1. Three tries
  (L+d, L+d/2, L-d/2; behind case L-d/2, L-d/4, L+d/4). All fail -> victim placed at last try's column centre, y=80, in the air.
  Island of 3 floor tiles in a pit room: victim falls in pit and dies every 120 ticks forever (6 deaths/1000 ticks): KILL LOOP.
  Fail spot inside a wall -> ejected (to the leader side in the 7 cases tried).
- ids/ids0-4.lua + ids/fail.py: tile-id dumps of built-in maps and a model. No natural spawn failure on maps 0-3 outside
  end rooms (where respawn is disabled anyway). Map 4 (score map) predicted fails did not happen in game (b2_map4: goal
  directions differ in the score map; model not valid there). Placing p0 in the map-4 team pool scores a point (b2).
- b3_pitpush/b5_pushedge: behind-rule spawn next to a pit edge (spawn 8 px from edge): one stab/punch/kick/walk-in pushes the
  invulnerable spawn into the pit (passive victim). 8 px edge: kills; 24 px: never (push 3-14 px). Victim escapes: hold toward
  leader, jump at +7, stab at +7 (kills leader). Guard changes (hop/gup/gdown/holdatk) -> killed by the stab after inv.
- b6_map1 (karate start room, map 1): natural: spawns at x 1896 (leader p0 1800-1832) or 1800 (leader p1 1864-1896) next
  to a 4-tile drop into water; a punch/kick/walk/slide drowns the passive spawn (D). b6_map2: no push kill (only stabs).

- b7/b7h (ENV=flat/hazards): 13 loose swords fill the pool; every new sword (spawn, throw, death drop, mine fuse) recycles the
  oldest-created loose sword (FIFO). Throws never fail. Not reachable on built-in maps (<=2 pickups/room, armed cap 4).
- b8/b8b: above-roof player snapped to y 15.85 on landing on row 0, pushed down into the room (roof sink). y<0 reachable only
  by armed chimney climb (min y -14.9). No route over a roof.
- b9: corner clips bodies 0/4312, swords 0/256; swords never cross a 1-tile wall; air throw with feet 1-8 px from a wall face
  kills the thrower (t18); running throws into a wall did not fire.
- b10/b10b (MAP=../spawns/maps/rooms): quick revive at ANY room border (P0 at 1550 running right, P1 stabs at t10: P0 dies
  at 1586 t18, back t25 at P1-160 frozen 30 inv 15; leader P1). Real throws deleted at the borders (~1583 / ~1059). Loose
  swords in the old room deleted the tick the leader crosses. Suicide into a pit with no leader gives the GO to the other.
- b11/b11b (ENV=flat, poke 0x55A184=1): in the lab the CPU never moves/attacks, only matches guard height (a8). Kills on it:
  jump attack mid released t20 (from 40/56), cross-up (from 24/40, attack 20-26), stab its back, push into a pit from 8 px
  (walk/stab). Never: standing stabs any height, throws (did not fire from standing), low/high punches (they disarm it).
- b12/b12b (ENV=flat): same-tick stabs. Same height: blocked (no death) for offsets -3..+3. Different heights: BOTH die on the
  same tick for offsets -1..+1 (gap 30), -2..+2 (gap 38), -3..+3 (gap 46). Double KO: GO goes to nobody, both respawn
  132 ticks later at the neutral spots (760/824) regardless of who led -> a trailing player can erase the lead by trading.
- tech/: 9 demos + run_all.sh, all WORKS (2026-12-16 run). tech/common2.lua, tech/pushlib.lua are copies.

Next: final report + handback.
