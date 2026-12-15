# glitches agent notes (instance 12) — stopped by shutdown
Report: research/verified_glitches.md (G1-G6, "not tested yet" list).

Script -> result
- g1_embed.lua: ejection from solids. Left wall lock at x<=540 (G3).
- g2_push.lua: push into walls, max 6 px, no clip (G6). g3_slide/g4_float: helpers (g4 shows the head-bounce pogo).
- g5_border.lua: pinned momentum (G5), wrong-room lock (G3), sword deleted at border (G4), leader dies past clamp.
- g6_endroom.lua: forced end-room softlock (G1).
- g8_endkill.lua + g8b.lua: border-kill quick revive (G2), the table of start x vs attack tick.
- maps/map0-4.lua (+scan.lua): tile dumps of the built-in maps.
- tech/endroom_softlock.lua: natural G1 attempt (P0 kills, runs into the arena end room onto the floor mine at x~1408-1424).
  RESULT: SOFTLOCK (works). P0 died on tick 592 in room 2. Uses tech/common.lua and tech/common_kill.lua.
- g7_slots.lua: slot overflow, written and NOT RUN.

Next steps
1. (done) G1 natural confirmed. Still to do: confirm the mine was the cause of death.
2. Run g7_slots.lua. Then a mine with a full pool under ENV=hazards.
3. Real throws across the border (G4), corpse crossing, both players on the border.
4. Same-tick: jump on the landing tick or the ledge tick, actions in hitstop, L+R / U+D.
5. Demo scripts in tech/ for G2, G4, G5. Rerun the key tests under ENV=walls/shafts/ceilings.
