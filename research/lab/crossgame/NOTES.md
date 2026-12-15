# Cross-game agent (instance 13) running notes
Reports: research/crossgame_hypotheses.md (v2, lab status block at top), research/verified_crossgame.md (all results so far).
Helper: go.sh <script> <ENV|arena|/abs/map dir> (prepends common.lua). Map: maps/flat5 (5 rooms, centre x 1056..1584).
Demos (all print WORKS): tech/*.lua (squash_break, pogo_lock, front_catch, blast_jump[ENV=hazards], passive_blade, pit_recovery,
landing_slide, slide_crossup, divekick, respawn_buffer[MAP=maps/flat5]); others ENV=flat.

Script -> result:
- b1 (arena): landing slide buffer, squash-break (forced), front catch (spawned sword); slide crossup there was invalid.
- b2 (flat): slide crossup 24 HP, real bounce-stab combo, pogo duty cycle.
- b3/b4 (hazards): mine push band, blast jump table, invulnerable mine ride, water immunity NEGATIVE, real-throw catch; b4 pogo escape INVALID.
- b5 (flat): pogo escape v2, push clip NEGATIVE, L+R; b5/b6 L+R deaths = lab artifact (frozen parked P1 keeps sword points).
- b6/b7 (flat): passive blade + 3x3 matrix, pit recovery (mash), single-jump pit window, L+R re-check. b8: artifact repro.
- b9 (maps/flat5): respawn freeze buffer, squash waits for invulnerability, leader stab vs spawn.
- b10 (flat): trades / port mirror (0 diffs), self-catch NEGATIVE (running throw), armed divekick tables.
- b11 (flat): border speed storage + room-entry snap, infinite climb NEGATIVE, jump-kick disarm, up+down.

Not tested yet / next steps:
1. Pit recovery: trace why a single jump never saves a full-speed run-off but mashing does.
2. Disarm steal routine (catch the disarmed sword in the air), catch-return (XG-THR-4), stab deflects a throw (XG-SWD-7).
3. Stacking / infinite height (XG-UNA-2), top-of-map OOB (XG-GLI-3), entity overflow vs mine fuse (XG-GLI-4).
4. Lunge off a ledge (XG-MOM-7), respawn RNG (XG-SPN-2), window-size warp (XG-SPN-4), standing self-catch.
5. Defender reactions for passive blade / divekick / squash combos; air kick through mine blast (no push seen).
