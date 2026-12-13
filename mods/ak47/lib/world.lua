-- What weapons and vehicles share: who is riding inside a vehicle, solid things
-- that are not map tiles, freeze-frame requests, the put-down lock, explosions
-- and the craters they leave, and where something dropped in can land.
-- One instance for the whole mod; main.lua resets it at the start of a match.

return function(native, fx, sound, is_solid)
  local bit = native.bit
  local CMD_JUMP, CMD_DOWN = 0x02, 0x10
  local BLAST_RADIUS = 30

  local W = {}

  -- Small helpers every module uses.
  local function rnd(a, b) return a + math.random() * (b - a) end
  W.rnd = rnd
  function W.sign(v) return v > 0 and 1 or (v < 0 and -1 or 0) end
  function W.ease(t)                                        -- smoothstep, t clamped to 0..1
    t = math.max(0, math.min(1, t))
    return t * t * (3 - 2 * t)
  end
  -- A player's colour (clothing, or skin), as r, g, b.
  function W.player_colour(index, clothing)
    local c = mod.game.player_colour(index, clothing and 1 or 0)
    if type(c) == "table" then return c[1] or 1, c[2] or 1, c[3] or 1 end
    return 1, 1, 1
  end

  -- Players riding inside a vehicle: no bullet or blast reaches them.
  W.crew = { [0] = false, [1] = false }
  -- Solid things that are not map tiles (each has solid_at(x, y), and blast(x, y,
  -- hole) if a blast should push it). Same table for the whole session.
  W.obstacles = {}

  -- Freeze-frames: anything can ask, main.lua takes the longest each tick.
  local freeze_request = 0
  function W.request_freeze(ticks)
    if ticks > freeze_request then freeze_request = ticks end
  end
  function W.take_freeze()
    local ticks = freeze_request
    freeze_request = 0
    return ticks
  end

  function W.obstacle_at(x, y)
    local obstacles = W.obstacles
    for i = 1, #obstacles do
      if obstacles[i].solid_at(x, y) then return obstacles[i] end
    end
    return nil
  end
  function W.solid_any(x, y) return is_solid(x, y) or W.obstacle_at(x, y) ~= nil end

  -- After putting a weapon down (down + jump) a player cannot pick anything up
  -- until they let go of down or jump, so a weapon is never swapped for another
  -- one lying underneath it in the same move.
  W.locks = { [0] = false, [1] = false }
  function W.update_locks(cmds)
    for index = 0, 1 do
      local cmd = cmds[index] or 0
      if bit.band(cmd, CMD_DOWN) == 0 or bit.band(cmd, CMD_JUMP) == 0 then W.locks[index] = false end
    end
  end

  -- Hit by a thrown weapon: no input for a while, sliding for the first part of
  -- it. main.lua applies it after every weapon has ticked, so nothing undoes it.
  W.stun, W.stun_dir = { [0] = 0, [1] = 0 }, { [0] = 1, [1] = 1 }
  function W.tick_stun(players, out)
    for index = 0, 1 do
      local left = W.stun[index]
      if left > 0 then
        W.stun[index] = left - 1
        out[index] = 0
        local p = players[index]
        if p and not p.dead and left > 15 then native.set_velocity(p.ptr, W.stun_dir[index] * 2.4, p.vy) end
      end
    end
  end

  -- Tiles a blast is about to remove, and smoke left hanging over the hole.
  local pending, smokers = {}, {}
  local rubble_quiet = 0                                    -- ticks until the rubble sound may play again

  -- Blow one map tile to pieces: chunks in the tile's own colour thrown away
  -- from the blast, grit, dust and a puff of smoke.
  local function shatter(job)
    local id, _, r, g, b = native.destroy_tile(job.col, job.row)
    if not id then return false end
    local dx, dy = job.x - job.bx, job.y - job.by
    local dist = math.max(1, math.sqrt(dx * dx + dy * dy))
    dx, dy = dx / dist, dy / dist
    for _ = 1, 7 do                                         -- big chunks
      local shade = rnd(0.62, 1)
      fx.pixel(job.x + rnd(-6, 6), job.y + rnd(-6, 6),
        dx * rnd(1.2, 5) + rnd(-1.4, 1.4), dy * rnd(1, 4) - rnd(1.5, 5.5),
        math.random(90, 170), r * shade, g * shade, b * shade,
        { size = math.random(2, 4), gravity = 0.17, bounce = 0.34 })
    end
    for _ = 1, 6 do                                         -- grit
      fx.pixel(job.x + rnd(-7, 7), job.y + rnd(-7, 7), dx * rnd(0.5, 6) + rnd(-2, 2), -rnd(0.5, 6.5),
        math.random(40, 110), r, g, b, { gravity = 0.15, bounce = 0.4 })
    end
    fx.dust(job.x, job.y, 5)
    if math.random() < 0.6 then fx.smoke(job.x, job.y, 1) end
    return true
  end

  -- Carve a ragged hole of about `radius` pixels around a blast. The middle goes
  -- at once and the rest crumbles outward over the next few ticks.
  function W.crater(x, y, radius)
    local cols, rows, tw, th = native.map_cells()
    if tw <= 0 or th <= 0 then return end
    for row = math.max(0, math.floor((y - radius) / th) - 1), math.min(rows - 1, math.floor((y + radius) / th) + 1) do
      for col = math.max(0, math.floor((x - radius) / tw) - 1), math.min(cols - 1, math.floor((x + radius) / tw) + 1) do
        local tx, ty = (col + 0.5) * tw, (row + 0.5) * th
        local dist = math.sqrt((tx - x) ^ 2 + (ty - y) ^ 2)
        if dist < radius + rnd(-5, 5) then
          pending[#pending + 1] = { col = col, row = row, x = tx, y = ty, bx = x, by = y + 6, delay = math.floor(dist / 7) }
        end
      end
    end
    for _ = 1, 4 do                                         -- the hole keeps smoking for a while
      smokers[#smokers + 1] = { x = x + rnd(-radius, radius) * 0.7, y = y + rnd(-6, 10), life = math.random(60, 130) }
    end
  end

  -- Once per gameplay tick (main.lua).
  function W.tick()
    local keep, broke = 0, 0
    for i = 1, #pending do
      local job = pending[i]
      job.delay = job.delay - 1
      if job.delay <= 0 then
        if shatter(job) then broke = broke + 1 end
      else
        keep = keep + 1
        pending[keep] = job
      end
    end
    for i = #pending, keep + 1, -1 do pending[i] = nil end
    if rubble_quiet > 0 then rubble_quiet = rubble_quiet - 1 end
    if broke > 0 then
      native.shake(1.6 * broke * fx.shake_scale, 0.9, 14)
      if rubble_quiet == 0 then sound.play("rubble", 0.9); rubble_quiet = 30 end   -- one crumble per crater
    end
    keep = 0
    for i = 1, #smokers do
      local m = smokers[i]
      m.life = m.life - 1
      if m.life % 7 == 0 then fx.smoke(m.x, m.y, 1) end
      if m.life % 11 == 0 then fx.pixel(m.x, m.y, rnd(-0.3, 0.3), -rnd(0.4, 1.1), 30, 1, 0.6, 0.15, { gravity = -0.01 }) end
      if m.life > 0 then
        keep = keep + 1
        smokers[keep] = m
      end
    end
    for i = #smokers, keep + 1, -1 do smokers[i] = nil end
  end

  -- Start of a match: nobody inside anything, no obstacles (main.lua adds the
  -- vehicles again), no pending blasts. Tables are cleared in place because
  -- weapons and vehicles keep references to them.
  function W.reset()
    W.crew[0], W.crew[1] = false, false
    W.locks[0], W.locks[1] = false, false
    W.stun[0], W.stun[1] = 0, 0
    for i = #W.obstacles, 1, -1 do W.obstacles[i] = nil end
    for i = #pending, 1, -1 do pending[i] = nil end
    for i = #smokers, 1, -1 do smokers[i] = nil end
    freeze_request = 0
  end

  -- Everything near a blast dies or gets thrown; mines go off; the screen jumps.
  -- hole: radius in pixels of map to destroy (rockets), or nil. Returns how many
  -- ticks the game should freeze for.
  function W.explode_at(x, y, hole, players)
    local big = hole and 1.35 or 1
    -- A blocky white flash, then the fireball: fat squares that shrink as they fly.
    fx.pixel(x - 9 * big, y - 9 * big, 0, 0, 3, 1, 1, 1, { size = math.floor(18 * big), gravity = 0 })
    fx.pixel(x - 13 * big, y - 5 * big, 0, 0, 2, 1, 1, 1, { size = math.floor(26 * big), gravity = 0 })
    fx.pixel(x - 5 * big, y - 13 * big, 0, 0, 2, 1, 1, 1, { size = math.floor(10 * big), gravity = 0 })
    fx.pixel(x - 5 * big, y + 3 * big, 0, 0, 2, 1, 1, 1, { size = math.floor(10 * big), gravity = 0 })
    for _ = 1, math.floor(16 * big) do
      local a, v = rnd(0, math.pi * 2), rnd(0.6, 3.4) * big
      local hot = math.random() < 0.5
      fx.pixel(x + math.cos(a) * 4, y + math.sin(a) * 4, math.cos(a) * v, math.sin(a) * v - 0.4,
        math.random(10, 22), 1, hot and 0.84 or 0.5, hot and 0.25 or 0,
        { size = math.random(4, 7), gravity = -0.02, drag = 0.88, shrink = true })
    end
    fx.ring(x, y, 1, 1, 1, 3.6 * big)
    fx.ring(x, y, 1, 0.55, 0, 2.5 * big)
    fx.burst(x, y, math.floor(40 * big), 6.5, 26, 1, 0.75, 0.2, { gravity = 0.1, bounce = 0.3 })   -- embers
    fx.burst(x, y, 20, 4, 30, 1, 1, 1, { gravity = 0.06, drag = 0.95 })
    fx.smoke(x, y, math.floor(10 * big))
    native.shake(12 * big * fx.shake_scale, 0.92, 16)
    sound.play("boom", 1)
    fx.flash(hole and 0.55 or 0.4)
    local freeze = hole and 10 or 7                       -- freeze-frame: the whole game flinches
    if hole then W.crater(x, y, hole) end
    for index = 0, 1 do
      local p = players and players[index]
      if p and not p.dead and not W.crew[index] then
        local dx, dy = p.x - x, (p.y - 7) - y
        local dist = math.sqrt(dx * dx + dy * dy)
        local away = dx >= 0 and 1 or -1
        if dist < BLAST_RADIUS * big then
          native.kill(p)
          native.add_velocity(p.ptr, away * 3.5, -3.2)
          p.dead = true
          freeze = 12
        elseif dist < BLAST_RADIUS * 2.2 then              -- outside the kill zone: thrown, not killed
          native.set_velocity(p.ptr, away * 3, -2.4)
        end
      end
    end
    for ox = -32, 32, 16 do                               -- (mines sit one per 16-pixel tile)
      for oy = -32, 32, 16 do
        if native.mine_at(x + ox, y + oy) then native.trigger_mine(x + ox, y + oy) end
      end
    end
    native.each_loose_thing(function(_, ptr, tx, ty)
      if math.abs(tx - x) < 56 and math.abs(ty - y) < 56 then
        native.add_velocity(ptr, (tx >= x and 1 or -1) * 2.8, -2.8)
      end
    end)
    local obstacles = W.obstacles
    for i = 1, #obstacles do
      if obstacles[i].blast then obstacles[i].blast(x, y, hole) end
    end
    return freeze
  end

  -- Where a drop comes in: a random x in the room being played (or a
  -- neighbour, with `nearby`; any room, with `anywhere`), `margin` pixels in
  -- from the room's edges.
  function W.pick_drop_x(view, anywhere, nearby, margin)
    local room_w = view.room_w
    local rooms = math.max(1, math.floor(view.map_w / room_w + 0.5))
    local room = math.floor(view.cam_x / room_w)
    if anywhere then room = math.random(0, rooms - 1) elseif nearby then room = room + math.random(-1, 1) end
    room = math.max(0, math.min(rooms - 1, room))
    return room * room_w + math.random(margin, room_w - margin)
  end

  -- Local offset -> world offset for something facing `face` (1 or -1), turned
  -- `degrees` (negative = front end up).
  function W.rotate(lx, ly, face, degrees)
    local a = math.rad(degrees)
    local c, s = math.cos(a), math.sin(a)
    return face * (lx * c - ly * s), lx * s + ly * c
  end

  -- Where something dropped in near world x comes down: a floor with open space
  -- `height` pixels high over it, `half` pixels either side, inside the map (so
  -- never up on the map's roof). Of the floors under x, the one nearest the
  -- players (focus_y). Returns the floor's y and the top of the open space.
  local function floor_under(x, half, height, focus_y, map_h)
    local c1, c2, c3 = x - half, x, x + half
    local best_y, best_top, best_d, top
    for y = 0, map_h - 1, 2 do
      if not (is_solid(c2, y) or (half > 0 and (is_solid(c1, y) or is_solid(c3, y)))) then
        top = top or y
      elseif top then
        if y - top >= height then
          local d = math.abs(y - focus_y)
          if not best_d or d < best_d then best_y, best_top, best_d = y, top, d end
        end
        top = nil
      end
    end
    return best_y, best_top
  end

  -- If x has no such floor, the nearest x in the same room (view.room_w wide)
  -- that has one. Returns x, the floor's y and the top of the open space, or nil.
  function W.find_landing(x, half, height, view)
    local room_w = view.room_w or 528
    local left = math.floor(x / room_w) * room_w
    for k = 0, 12 do
      for sign = 1, -1, -2 do
        local cx = x + sign * k * 40
        if (k > 0 or sign == 1) and cx >= left + half + 6 and cx <= left + room_w - half - 6 then
          local y, top = floor_under(cx, half, height, view.focus_y or 144, view.map_h or 192)
          if y then return cx, y, top end
        end
      end
    end
  end

  -- A vehicle's drop warning (s.timer counts down, s.tx is where it was
  -- announced): two soft blips, the arrow hovering over where it will land, and
  -- on the last tick the spot it comes in at, returned as x, y (its bottom
  -- centre). It lands on a real floor with room for half x height, found again
  -- on that last tick in case the map was blown apart meanwhile, falling from
  -- the top of the view, or from under the ceiling if that is lower.
  function W.tick_vehicle_warning(s, view, half, height)
    if s.timer == 120 or s.timer == 60 then sound.play("warn", 0.35) end
    s.timer = s.timer - 1
    if s.timer > 0 and s.ty then return nil end
    local view_top = view.cam_y - view.cam_h / 2
    local x, floor, top = W.find_landing(s.tx, half, height + 4, view)
    if not x then x, floor, top = s.tx, view.cam_y, view_top end
    s.tx, s.ty = x, math.min(floor - 1, math.max(top + height + 2, view_top))
    if s.timer > 0 then
      s.ty = math.max(s.ty - height - 4, view_top + 10)     -- where the arrow hovers
      return nil
    end
    local y = s.ty
    s.ty = nil
    return x, y
  end

  return W
end
