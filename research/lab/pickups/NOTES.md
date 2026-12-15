# pickups running log (instance 8) — session stopped

Report: research/verified_pickups.md (partial, everything measured is in it).

Scripts -> results (outputs in /home/user/eggnogg/.game/inst/8/out/):
- common.lua: helpers. C.reset re-pins RNG2 (lab.reset does not). C.float = sword with gravity off. C.lying = sword already lying. C.sname = state name read from the function pointer at 0x158.
- p10_duck (ENV=flat): radius map, rule dist<=13 with the sword below the feet, pickup only on duck entry, attack timing, button-order tables.
- p20_slide (flat): entry rules, vx traces (no speed loss), reach, attack/throw timing, two swords.
- p30_air (flat): air radius 9, active on every jump tick, lying swords excluded, falling swords.
- p31_stuck: drop heights (no glitch; swords settle at 149.93-150).
- p32_catchthrow (flat): catch windows vs P1 throws at D 100/150/200/300, aims neutral/up/down, 5 response modes.
- p33_self (flat): self-catch (fails on flat), volley (attack 1 tick after catch).
- p40_env, p41_env2 (MAP=maps/pkenv): corner, tunnels, step, platform, pit, water, spikes, mine.
- p50_tiles (ENV=swords): `*` tiles, no refill, unarmed respawn with map swords.
- p70_lose (flat): death drop, steals, disarm search, races after a punch disarm.
- p60_race (flat): FINISHED but output NOT READ yet -> read p60_race@flat.txt and add it to report section 3.6/races.

Next steps: read p60; mirror tests (P1 as picker); throw->run->slide loop timing; buffered pickups (hitstop, landing);
Q8 armed vs unarmed movement (unarmed run 2.52 vs armed 2.10 known from code/movement report); wall-return self-catch (ENV=walls);
room-change refill (needs a leader: lab.kill(1), then run P0 out of the room); armed-vs-armed disarm.
