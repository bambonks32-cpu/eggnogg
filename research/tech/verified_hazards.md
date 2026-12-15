# Stage hazards in EGGNOGG+ (measured)

Status: IN PROGRESS (partial report, updated after each batch). Instance 9.
Scripts: `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/hazards/` (outputs in
`/home/user/eggnogg/.game/inst/9/out/`).

## Measured so far (batch 1-4)

- Tile table (h01): solid tiles are ids 1-6 (wall, floor, `!` platform, ceiling, spikes, mine); liquids are 0x0e `W`,
  0x0f `w`, 0x1e goals. Chandelier (`C`/`c`, id 8), spinny (`A`, 0x0b), tentacle (`T t s`, 0x13), waterfall (`~`, 0x10)
  are neither solid nor liquid: decoration. `X` (ground) and `v` (hanging) spikes are the same tile id 5.
- Mine (h02-h04): lit when a grounded body's feet x is inside the mine tile [x0, x0+16); blast 44 ticks after the
  lighting tick; pip on fuse%8==0 (lighting+4, +12, +20, +28, +36), boom +44. Blast centre = tile centre x, tile
  centre y + 1 (9.15 px below standing feet). Kill if feet distance < 24, push if <= 32, push speed
  3072/(d^2+512) (5.0 at centre, 2.0 at edge). Standing: killed if |dx| <= 22, pushed (vx 1.9-2.6, vy -0.45..-0.86)
  for 22.5 <= |dx| <= 30.5. Directly above: killed below 15 px feet height, pushed up to 22.5 px.
  Invulnerability prevents the kill, not the push.
- Spikes (h06): a body dies when it collides vertically with a spike tile at vertical speed > 0.45 (falling) or
  any upward speed (rising into it). Feet x decides (tile range exactly). Walking, running, sliding, ducking,
  standing, attacking on spikes is safe. Any drop of 0.8 px or more kills. Invulnerability does NOT protect.
