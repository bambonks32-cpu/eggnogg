# iframes agent running notes (state at shutdown)

Report: research/verified_iframes.md (sections 1-9 measured; unfinished parts marked NOT TESTED YET).

Lab quirks:
- lab.place(x without y) searches floor from y=0 (solid) -> players dropped from ceiling. Use C.put (from_y=100) in common.lua.
- 3-room arena: outer rooms are end rooms (win condition) -> no room-entry respawn. Use map_ifr (5 rooms; centre room 2 = x 1056..1584; left wall 1056..1088 top y96; low ceiling x1120..1200 underside y112; step1 x>=1456 y128; step2 x>=1520 y112).
- lab.kill gives no hitstop. lab.spawn_sword sets 0x89=15 (harmless); poke 0x89=0 for lethal.

Scripts -> results:
- t01_timeline.lua (arena): respawn inv timeline, stab gap sweep, stab-kill hitstop detail.
- t02_freezes.lua (MAP=map_ifr): room entry freeze/inv both leaders; hitstop contents.
- t03_hurtbox.lua + postures.lua (MAP=map_ifr): sprite box table, hurtbox ASCII maps for 23 postures.
- t04_hitbox.lua (MAP=map_ifr): tip/hand offsets + flags per state; held-sword walk-into table.
- t05_attack_posture.lua (ENV=flat): attack x posture table.
- t06_buffers.lua (ENV=flat): hitstop/respawn/countdown buffers, double-KO hitstop (section E stun invalid: punch blocked).
- t07_inv.lua (MAP=map_ifr): attacks vs respawn inv, hitting while inv, room-entry buffers and kill windows.
- t08_order.lua (ENV=flat): stab vs stab trades, sword death vs own stab, buffer frozen in hitstop.
- t09_throwdeath.lua (ENV=flat): posthumous throws.
- t10_hazards.lua (ENV=hazards, ENV=pits): invulnerability vs hazards.
- t11_env.lua (MAP=map_ifr): WRITTEN, NEVER RUN: walls/steps/ceiling x attacks x victims, both roles.

Next steps:
1. Run t11_env.lua with MAP=map_ifr; add results as a new section + coverage.
2. Redo stun buffer test with an unblocked punch (attacker aims up 6 ticks first, or hits from behind).
3. Throw range sweep vs postures (throw up/down at longer ranges).
4. Swap roles (P1 attacker) and victims facing away in t05.
5. Demo scripts in tech/ (none written yet): first-vulnerable-tick stab, hitstop buffer jump, hold-through-respawn jump, duck-under-high, slide-under-mid, posthumous throw.
