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

# SESSION 2 (instance 9) running log
- p60 (session 1 output) read: same-tick duck / air / crawl races all go to P0 (both sides). Armed stab beats a duck-picker always at d<=40 (K), d=50 out of reach.
- p71_race@flat: duck race: the earlier duck wins; same tick -> P0 wins whatever side; out of reach (12+ px horiz) -> other. Air race same (P0 on ties). Mirror: duck radius map (251 cells) and air radius map (117 cells) identical for P1; duck->stab tick 16 identical. Slide race part buggy (distances too long -> crawl) -> redo.
- p72_after@flat: slide@21 picked 24: earliest throw wind-up tick 41 (slide tick 20), release 56; attack slide ticks 6..19 = stab; held attack from before pickup never throws (needs new press). Jump out of slide: earliest jump state slide tick 18 (down released >=3 ticks before), air throw release 1 tick earlier than run route. Run after slide at tick 40 with or without a sword (pickup does not change the lock). Duck@1: earliest throw wind-up 18 release 33 (right any time 2..17, down released by 15); jump at 16 then attack 17 -> release 32. Air catch tick c: wind-up c+1, release c+16 (attack held from c-1 or c also worked here at jump tick ~22).
- p73_reload@flat (bot, thrown swords freed on release): steady slide+run cycle 55 ticks for spacing 16-24 px; 32: 55-58; 48: 60-62; 64: 65-72; 96: 78-83; 128: 90-96. Jump route (air throw) is 1 tick faster for a single re-arm (54) but 59+ in chains (landing delays the next slide). Duck route 70-108.
- p74_boom (MAP=maps/box9, out p74_boom.txt in inst 9): full wall-return tables (d 32..192 step 16, stand N/U1/U2/U3/U/D1/D2/D3/D, run N/U1/D2/D, jump2/10/18). Jump presses during the throw state (press+21..30) are buffered and all fire at press+30 -> bands "k21-30" are one band. Most catches happen 2 px above the floor just before landing -> rethrow fails (press lands on the landing tick = stab). Fast loops: stand D1 d32 jump k34-35 catch -> air rethrow, release gap 35; jump10 N d32 k21-32 gap 35; stand D2 d32 k35-38 gap 38; stand N d48 k41-44 gap 43. Thrower is killed by its own rebound (idle) in most short-d cells.
- p75_api (MAP=maps/rooms9): apply_sword_snapshot sets has_sword both ways (works: disarmed attack = kick, armed attack = stab kill), moves swords (pickable), clones/minimal swords pickable; a clone keeps lie byte -2 -> flies but harmless. Respawn in same room: loose swords unchanged, * never refills, death drop added. Room change: old room's loose swords are deleted, new room's * spawn; coming back re-spawns the * swords. Unarmed leader stays unarmed; dead non-leader comes back armed (swords map) at leader+160.
- p75b: karate map: both start unarmed, respawn unarmed, * tiles still spawn swords.
- p76 fuse bands (maps fuse3/4/5, open top): direct bands 2-12 px, identical for 3/4/5 tiles of water (distance from mine): stand U1 234-240 (lit +74), D3 136-142 (+63), D 168-178 (+86), run U1 250-256, run D 184-192, jump2 N 194-200 (+63), jump10 N 106-108 (+41), jump10 D2 172-174, jump2 D2 156; N/D1/D2/run N never (skim into water). Wide 18-54 px bands for high lobs = bounce off the far wall.
- p76b fountain: NOT 144. Open top: cycles 62..231 irregular, launch vy -1.8..-7.2 (apex up to 270 px). Ceiling 128: 107/65 alternating; 112: 97-101 with 62-64; 96: 87-90/97-102; 80: 81/104-110; 64: 71-74/107-121; 48: 65-66/82-85. Air catch of the fountain sword: 0 of ~15000 trials (falling lethal sword kills at |dx|<=4; rising sword too fast; player lands in the water). Design alternative to test: slide pickup during the 44-tick fuse then escape >24 px.
- p77 (flat): disarm sword lands victim-54 (punch/kick/air kick, toward attacker) or victim+23 (press disarm); victim never re-arms; attacker jump k11-35 (punch), 17-60 (kick), 28-46 (air kick). Catch-by-phase table written into report 3.5.
- p78 (flat, runtime tiles): ledge edge rule (x inside edge stays), pillar duck from on top only, no pickup through thin walls/floors, air catch active hang/walljump/kick, landing tick no catch, buffered landing duck -> landing+5, hitstop duck -> K+7, throw recovery duck -> t37, stun: no pickup, SLIDE CATCH of enemy throws (N 200 px: slide k2-40 all caught).
- p79 (box9): re-throw windows (R) per d; d70 N: k32-39 catch but no re-throw; k65-66 (none) / k48-49 (toward) re-throw OK; best loops gap 31 (D1 d26-28, k21-31), 33 (D2 d26-28), 35 (jump10 N d32). 3rd catch of a loop not found by the bot. jump2 D2 d24-28: R for every k 16-110 (suspicious, unexplained).
- p80 (fuse3): relay 300 px 163 vs plain armed 153 (slower); 400 px 199 vs 201 (2 faster); unarmed plain 130/169. Slide through a lit mine: never armed in 186 trials (unexplained). Report written (Status COMPLETE draft); next: demos + run_all.sh.
- tech/run_all.sh fixed (T computed before cd; stale outputs deleted before each run): 11 WORKS / 0 FAILS. Report placeholders filled (3.8 re-throw table, fuse slide, relay, section 6 rooms). Session 2 complete.
