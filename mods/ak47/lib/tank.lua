-- The tank: big, heavy, chunky. It drops in like the weapons. Jump into the
-- hatch on top of the turret to get in; then left / right drive, up / down
-- raise and lower the barrel, attack fires the cannon, and down + jump climbs
-- back out. It does not jump: it tilts and crawls over steps one tile high.
--
-- It is solid: players are pushed away from its sides, can stand and walk on
-- top of it, and die if it drives into them or lands on them. Two RPG rockets
-- or five anti-materiel rounds destroy it; everything else ricochets off.
-- lib/draw.lua draws it from assets/tank.png.

return function(native, fx, sound, is_solid, world, portals)
  local bit = native.bit
  local CMD_ATTACK, CMD_JUMP, CMD_RIGHT, CMD_LEFT, CMD_DOWN, CMD_UP = 0x01, 0x02, 0x04, 0x08, 0x10, 0x20

  -- Shape, in pixels from the point where the tracks touch the ground (bottom
  -- centre), for a tank facing right. Matches art/ak47/make_tank.py.
  local HALF_W = 36                       -- tracks and hull: -36 .. +35
  local DECK = 23                         -- height of the hull's deck
  local TURRET_X0, TURRET_X1 = -18, 15    -- turret, front at +15
  local TURRET_TOP = 34                   -- height of the turret roof
  local HATCH_X = -4                      -- middle of the hatch
  local PIVOT_X, PIVOT_Y = 16, 28         -- where the barrel turns
  local MUZZLE = 36                       -- barrel length from the pivot

  local HP = 10                           -- an RPG rocket takes 5, an anti-materiel round 2
  local GRAVITY, MAX_FALL = 0.17, 7
  local ACCEL, MAX_SPEED, BRAKE = 0.03, 1.1, 0.07
  -- Climbing: the most it leans, how fast it leans and lifts, the tallest step
  -- it can crawl over (a tile is 16 pixels).
  local TILT_MAX, TILT_RATE, LIFT_RATE, STEP_MAX = 24, 1.6, 1.4, 18
  local RELOAD_TICKS = 180                -- 3 seconds
  local AIM_MIN, AIM_MAX, AIM_SPEED = -30, 8, 1.2
  local SHELL_SPEED = 6.5

  local rnd = world.rnd
  -- tan() of every whole-degree lean the tank can settle at.
  local TAN = {}
  for deg = -TILT_MAX, TILT_MAX do TAN[deg] = math.tan(math.rad(deg)) end

  local function new(settings, is_armed)
    local T = { kind = "tank", spec = { label = "TANK" } }
    local s = {
      mode = "hidden", timer = 0, x = 0, y = 0, vx = 0, vy = 0, face = 1, grounded = false,
      hp = HP, aim = 0, reload = 0, ammo = 1, recoil = 0, squash = 0, tilt = 0,
      hull_tilt = 0, hull_tilt_v = 0, bounce = 0, bounce_v = 0, flash = 0,
      track = 0, driver = nil, holder = nil, engine = 0, hum = 0, age = 0, jolt = 0, hit = 0,
      sway = 0, sway_v = 0, bullets = {}, debris = nil, wreck = 0,
      servo = 0, ping = 0, last_hit_tick = -1, tick = 0,
    }
    T.state = s
    local players = {}

    -- Players around it (see interact): standing on it (false, "deck" or
    -- "roof"), where each was last tick (along the tank, and y; nil when not
    -- around), their run-cycle counters and walking speed, and ticks before
    -- they may climb back in.
    local standing = { [0] = false, [1] = false }
    local last_lx, last_y = {}, {}
    local stride = { [0] = 0, [1] = 0 }
    local walk = { [0] = 0, [1] = 0 }
    local nomount = { [0] = 0, [1] = 0 }
    s.standing = standing

    -- ------------------------------------------------------------ shape
    -- The tank leans by s.tilt degrees (positive: nose down). Its tracks rest on
    -- the line through (s.x, s.y) at that slope.
    local slope_tilt, slope_tan = 0, 0
    local function slope()
      if s.tilt ~= slope_tilt then slope_tilt, slope_tan = s.tilt, math.tan(math.rad(s.tilt)) end
      return slope_tan
    end
    local function local_x(px) return (px - s.x) * s.face end      -- along the tank, forward positive
    local function base_at(px) return s.y + slope() * local_x(px) end

    -- Height of the top surface at world x, or nil past the tank's ends.
    local function top_at(px)
      local rel = local_x(px)
      if s.mode ~= "wreck" and rel >= TURRET_X0 and rel <= TURRET_X1 then return base_at(px) - TURRET_TOP end
      if rel >= -HALF_W and rel <= HALF_W - 1 then return base_at(px) - DECK end
      return nil
    end

    local function present() return s.mode == "active" or s.mode == "wreck" end

    function T.solid_at(px, py)
      if not present() then return false end
      local top = top_at(px)
      return top ~= nil and py >= top and py <= base_at(px)
    end

    -- A point given along / above the tank (forward, up negative) -> world.
    local function to_world(lx, ly)
      local wx, wy = world.rotate(lx, ly, s.face, s.tilt)
      return s.x + wx, s.y + wy
    end
    T.to_world = to_world

    function T.holds(index) return s.driver == index end
    T.replaces_body = T.holds

    -- How far the hull sits down on its springs: lowered so the tracks only
    -- ever push up into it, plus bounce and squash. lib/draw.lua draws it there.
    function T.hull_drop()
      local spread = HALF_W * math.abs(slope() - math.tan(math.rad(s.hull_tilt)))
      return math.floor(spread + s.bounce + 0.5) + s.squash
    end

    -- The barrel, as drawn: where it turns, and which way it points.
    local function barrel()
      local px, py = world.rotate(PIVOT_X, -PIVOT_Y + T.hull_drop(), s.face, s.hull_tilt)
      local dx, dy = world.rotate(1, 0, s.face, s.aim + s.hull_tilt)
      return s.x + px, s.y + py, dx, dy
    end

    -- ------------------------------------------------------------ dropping in
    local function reset()
      s.hp, s.aim, s.reload, s.ammo, s.recoil, s.squash, s.tilt, s.flash = HP, 0, 0, 1, 0, 0, 0, 0
      s.hull_tilt, s.hull_tilt_v, s.bounce, s.bounce_v, s.sway, s.sway_v = 0, 0, 0, 0, 0, 0
      s.vx, s.vy, s.driver, s.holder, s.engine, s.debris, s.wreck, s.jolt, s.hit = 0, 0, nil, nil, 0, nil, 0, 0, 0
      s.climbing, s.carry_x, s.seat_x, s.last_y, s.last_vx, s.last_tilt = nil, nil, nil, nil, nil, nil
      for i = #s.bullets, 1, -1 do s.bullets[i] = nil end
      for index = 0, 1 do
        standing[index], last_lx[index], last_y[index] = false, nil, nil
        stride[index], walk[index], nomount[index] = 0, 0, 0
      end
    end

    function T.drop(view)
      reset()
      s.mode, s.timer, s.tx = "warning", 120, world.pick_drop_x(view, settings.drop_anywhere, false, 80)
    end

    function T.force_drop(x)
      reset()
      s.mode, s.timer, s.tx = "warning", 90, x
    end

    -- ------------------------------------------------------------ effects
    local function sparks(x, y, count, speed)
      fx.burst(x, y, count, speed, 8, 1, 0.95, 0.6, { gravity = 0.12, bounce = 0.3 })
      fx.burst(x, y, math.floor(count / 2), speed * 0.7, 5, 1, 1, 1, { gravity = 0.05 })
    end

    local function chunks(x, y, count, burnt)
      for _ = 1, count do
        local shade = rnd(0.6, 1)
        local r, g, b = 0.49 * shade, 0.64 * shade, 0.28 * shade
        if burnt or math.random() < 0.35 then r, g, b = 0.44 * shade, 0.44 * shade, 0.5 * shade end
        fx.pixel(x + rnd(-4, 4), y + rnd(-4, 4), rnd(-2.5, 2.5), rnd(-4.5, -1.5), math.random(50, 110),
          r, g, b, { size = math.random(1, 3), gravity = 0.16, bounce = 0.35 })
      end
    end

    local function kill_player(p, how)
      if not p or p.dead then return end
      native.kill(p)
      p.dead = true
      if how == "crush" then
        fx.burst(p.x, p.y - 4, 24, 3.5, 20, 0.85, 0.05, 0.05, { gravity = 0.18, bounce = 0.2, from = math.pi, to = 2 * math.pi })
        fx.dust(p.x, p.y, 10)
        sound.play("tank_crush", 1)
        native.shake(5 * fx.shake_scale, 0.85)
        native.add_velocity(p.ptr, s.vx * 2, -1)
        world.request_freeze(7)
      end
    end

    -- ------------------------------------------------------------ damage
    local function destroy()
      local d = s.driver
      s.mode, s.wreck, s.vx = "wreck", 420, 0
      if d ~= nil then                                  -- the crew does not make it
        world.crew[d] = false
        s.driver, s.holder = nil, nil
        local p = players[d]
        if p and not p.dead then
          native.set_position(p.ptr, s.x, s.y - 24)
          kill_player(p)
          native.set_velocity(p.ptr, rnd(-1.5, 1.5), -4)
        end
      end
      local ex, ey = s.x, s.y - 16
      world.request_freeze(world.explode_at(ex, ey, 18, players) + 4)
      fx.flash(0.75)
      native.shake(16 * fx.shake_scale, 0.93, 18)
      chunks(ex, ey, 40, true)
      fx.burst(ex, ey, 40, 5, 40, 1, 0.6, 0.1, { gravity = 0.08, bounce = 0.3 })
      fx.smoke(ex, ey - 6, 14)
      sound.play("tank_destroyed", 1)
      -- The turret is blown clean off and comes down somewhere nearby.
      s.debris = { x = s.x - s.face, y = s.y - 30, vx = rnd(-1.4, 1.4), vy = -6, angle = 0, spin = rnd(-12, 12), age = 0 }
    end

    local function damage(amount, x, y, heavy)
      if s.mode ~= "active" then return end
      s.hp = s.hp - amount
      s.hit, s.last_hit_tick = 10, s.tick
      sparks(x, y, heavy and 26 or 16, heavy and 5 or 3.5)
      chunks(x, y, heavy and 14 or 7)
      fx.ring(x, y, 1, 1, 1, heavy and 2.2 or 1.4)
      fx.smoke(x, y, heavy and 4 or 2)
      native.shake((heavy and 7 or 4) * fx.shake_scale, 0.88)
      sound.play("tank_hit", heavy and 1 or 0.8)
      world.request_freeze(heavy and 6 or 4)
      s.vx = s.vx + (x < s.x and 0.4 or -0.4)
      if s.hp <= 0 then destroy() end
    end

    -- Something hit the armour. Rockets and anti-materiel rounds hurt; every
    -- other bullet, pellet or shell bounces off with a ping.
    function T.bullet_hit(b, x, y)
      if s.mode == "wreck" then
        sparks(b.x, b.y, 4, 2)
        sound.play("impact", 0.6)
        return "stop"
      end
      if b.rocket then damage(5, x, y, true) return "explode" end
      if b.hard and not b.pellet then damage(2, x, y, false) return "stop" end
      b.ricochets = (b.ricochets or 0) + 1
      if b.ricochets > 2 then sparks(b.x, b.y, 4, 2) return "stop" end
      -- Off the roof (coming from above) or off the side.
      local top = top_at(x)
      local speed = math.sqrt(b.vx * b.vx + b.vy * b.vy) * 0.8
      local vx, vy = b.vx, b.vy
      if top and b.y < top + 1.5 then vy = -math.abs(vy) else vx = -vx end
      local a = math.atan2(vy, vx) + rnd(-0.3, 0.3)
      b.vx, b.vy = math.cos(a) * speed, math.sin(a) * speed
      b.face = b.vx >= 0 and 1 or -1
      b.angle = math.deg(math.atan2(b.vy, math.abs(b.vx)))
      b.life = math.max(b.life, 30)
      -- The ricochet itself: a spray of sparks along the new path and a white streak.
      sparks(b.x, b.y, 8, 3)
      for k = 1, 4 do
        fx.pixel(b.x + b.vx * k * 0.35, b.y + b.vy * k * 0.35, b.vx * 0.15, b.vy * 0.15, 4 + k, 1, 1, 0.8, { gravity = 0 })
      end
      fx.ring(b.x, b.y, 1, 1, 0.7, 0.5)
      s.jolt = math.max(s.jolt, 2)
      sound.play("ricochet", b.pellet and 0.5 or 0.8)
      return "ricochet"
    end

    -- An explosion nearby. A rocket that bursts close (not on) the armour still
    -- hurts it; grenades only rock it.
    function T.blast(x, y, hole)
      if s.mode ~= "active" or s.last_hit_tick == s.tick then return end
      local nx = math.max(s.x - HALF_W, math.min(s.x + HALF_W, x))
      local ny = math.max(s.y - TURRET_TOP, math.min(s.y, y))
      local dist = math.sqrt((nx - x) ^ 2 + (ny - y) ^ 2)
      if dist > 40 then return end
      s.vx = s.vx + (x < s.x and 0.5 or -0.5)
      s.squash = math.max(s.squash, 2)
      if hole and dist < 14 then damage(3, nx, ny, true) else sparks(nx, ny, 10, 3) end
    end

    -- ------------------------------------------------------------ getting in and out
    local function enter(index, p)
      s.driver, s.holder, s.seat_x = index, index, nil
      world.crew[index] = true
      s.engine, s.squash = 1, 3
      native.set_velocity(p.ptr, 0, 0)
      fx.dust(s.x, s.y, 8)
      local hx, hy = to_world(HATCH_X, -TURRET_TOP - 2)
      fx.smoke(hx, hy, 2)
      sound.play("tank_ready", 0.9)                   -- the hatch slams
      sound.play("tank_start", 0.9)                   -- and the engine turns over
      s.hum = 50
      for _ = 1, 6 do local ex, ey = to_world(-HALF_W + 4, -DECK - 3); fx.smoke(ex, ey, 1) end
    end

    local function leave(p)
      local d = s.driver
      world.crew[d] = false
      s.driver, s.holder, s.engine = nil, nil, 0
      if p and not p.dead then
        local hx, hy = to_world(HATCH_X, -TURRET_TOP - 2)
        p.x, p.y, p.vx, p.vy = hx, hy, 0, -3.2
        native.set_position(p.ptr, p.x, p.y)
        native.set_velocity(p.ptr, p.vx, p.vy)
        s.climbing = { index = d, ticks = 12 }       -- left alone by the collision for a moment
        nomount[d] = 40                               -- and not straight back down the hatch
      end
      sound.play("tank_ready", 0.8)
      fx.smoke(p and p.x or s.x, (p and p.y or s.y) - 2, 2)
    end

    -- ------------------------------------------------------------ the cannon
    local function fire()
      local px, py, dx, dy = barrel()
      local mx, my = px + dx * MUZZLE, py + dy * MUZZLE
      s.bullets[#s.bullets + 1] = { x = mx, y = my, vx = dx * SHELL_SPEED, vy = dy * SHELL_SPEED, life = 160, age = 0 }
      s.reload, s.ammo, s.recoil, s.jolt = RELOAD_TICKS, 0, 5, 4
      s.vx = s.vx - s.face * 0.9
      s.squash = 2
      -- A muzzle blast you can feel.
      fx.ring(mx + dx * 4, my + dy * 4, 1, 1, 1, 2.6)
      fx.ring(mx + dx * 2, my + dy * 2, 1, 0.6, 0.1, 1.8)
      fx.burst(mx, my, 30, 6, 10, 1, 0.85, 0.3, { gravity = 0.03, drag = 0.88 })
      fx.burst(mx, my, 14, 4, 6, 1, 1, 1, { gravity = 0, drag = 0.85 })
      for _ = 1, 8 do
        fx.sprite(25, mx + dx * rnd(2, 10), my + dy * rnd(2, 10), math.random(30, 50), 0.3, 0.9, 0.82, 0.82, 0.82,
          { vx = dx * rnd(0.3, 1.2) + rnd(-0.3, 0.3), vy = dy * rnd(0.3, 1.2) - rnd(0.1, 0.4), drag = 0.95, spin = rnd(-4, 4) })
      end
      fx.dust(s.x - s.face * 20, s.y, 12)                -- the shockwave kicks up the ground
      fx.dust(s.x + s.face * 30, s.y, 12)
      s.flash_x, s.flash_y, s.flash = mx, my, 4
      native.shake(10 * fx.shake_scale, 0.9, 14)
      world.request_freeze(5)
      fx.flash(0.25)
      sound.play("tank_fire", 1)
    end

    local function tick_shells()
      local keep = 0
      for i = 1, #s.bullets do
        local b = s.bullets[i]
        b.life, b.age = b.life - 1, b.age + 1
        b.vy = b.vy + 0.03                            -- a slight drop over distance
        local alive = b.life > 0
        if b.age % 2 == 0 then fx.smoke(b.x - b.vx, b.y - b.vy, 1) end
        fx.pixel(b.x - b.vx * 0.5, b.y - b.vy * 0.5, 0, 0, 5, 1, 0.7, 0.2, { gravity = 0, size = 2, shrink = true })
        local steps = math.max(2, math.ceil(math.sqrt(b.vx * b.vx + b.vy * b.vy) / 3))
        for _ = 1, steps do
          if not alive then break end
          local nx, ny = b.x + b.vx / steps, b.y + b.vy / steps
          local px, py, pvx, pvy = portals.carry_point(b.x, b.y, nx, ny, b.vx, b.vy)
          if px then nx, ny, b.vx, b.vy = px, py, pvx, pvy end     -- through a portal
          local hit = is_solid(nx, ny) or native.mine_at(nx, ny)
          if not hit then
            for index = 0, 1 do
              local p = players[index]
              if p and not p.dead and not world.crew[index] and math.abs(p.x - nx) < 5 and ny > p.y - 15 and ny < p.y + 1 then
                hit = true
              end
            end
          end
          if hit then
            if native.mine_at(nx, ny) then native.trigger_mine(nx, ny) end
            world.request_freeze(world.explode_at(b.x, b.y, 26, players))
            alive = false
          else
            b.x, b.y = nx, ny
          end
        end
        if alive and b.life <= 0 then world.request_freeze(world.explode_at(b.x, b.y, 26, players)) alive = false end
        if alive then keep = keep + 1; s.bullets[keep] = b end
      end
      for i = keep + 1, #s.bullets do s.bullets[i] = nil end
    end

    -- ------------------------------------------------------------ moving
    -- The tank is a rigid body resting on the ground under its tracks, sampled
    -- every 3 pixels from nose to tail. At a given tilt it sits as low as it can
    -- without any sample poking into the tracks, so it is never drawn into the
    -- floor. It leans toward the tilt that lets it sit lowest (the stable one):
    -- at a one-tile step it rears up against the edge, crawls over it and
    -- settles on top; off a ledge it tips nose down once its middle is past the
    -- edge. Anything taller than STEP_MAX stops it, and it never moves into a block.
    local OFFSETS = {}
    for o = -HALF_W, HALF_W, 3 do OFFSETS[#OFFSETS + 1] = o end

    -- First solid pixel in column x from `from` down `depth` pixels. If `from`
    -- itself is solid: a wall or step rising above it when it is solid all the
    -- way down (returns `from`), or a ceiling with air under it (skipped).
    -- nil: no floor in reach.
    local function ground_at(x, from, depth)
      if is_solid(x, from) then
        local y = from
        while y < from + depth and is_solid(x, y) do y = y + 2 end
        if y >= from + STEP_MAX + 2 then return from end     -- solid down to the tracks: a wall
        from = y
      end
      local y = from
      while y < from + depth do
        if is_solid(x, y + 3) then
          for yy = y + 1, y + 3 do
            if is_solid(x, yy) then return yy end
          end
        end
        y = y + 3
      end
      return nil
    end

    -- The ground under each offset (one table, refilled: only one is in use at a time).
    local H = {}
    local function sample_ground(x, depth)
      local t = slope()
      for i = 1, #OFFSETS do
        local o = OFFSETS[i]
        H[i] = ground_at(x + s.face * o, math.floor(s.y + t * o) - STEP_MAX - 2, depth + STEP_MAX + 2)
      end
      return H
    end

    -- How low the middle of the tracks can sit with slope t (nil: nothing under it).
    local function rest_height(h, t)
      local best = nil
      for i = 1, #OFFSETS do
        if h[i] then
          local c = h[i] - t * OFFSETS[i]
          if not best or c < best then best = c end
        end
      end
      return best
    end

    local function stable_tilt(h)
      local best_tilt, best_c = s.tilt, rest_height(h, slope())
      if not best_c then return 0 end
      for deg = -TILT_MAX, TILT_MAX do
        local c = rest_height(h, TAN[deg])
        if c and c > best_c + 0.05 then best_tilt, best_c = deg, c end
      end
      return best_tilt
    end

    -- Is the ground ahead too tall to crawl over, or would the hull hit a block?
    local CEILING = { { TURRET_X1, -TURRET_TOP }, { TURRET_X0, -TURRET_TOP }, { HALF_W - 6, -DECK }, { -HALF_W + 4, -DECK } }
    local function blocked_at(x, h, dir)
      local t = slope()
      for i = 1, #OFFSETS do
        local o = OFFSETS[i]
        if h[i] and o * dir * s.face > 0 and h[i] < s.y + t * o - STEP_MAX then return true end
      end
      for i = 1, #CEILING do
        local wx, wy = world.rotate(CEILING[i][1], CEILING[i][2], s.face, s.tilt)
        if is_solid(x + wx, s.y + wy) then return true end
      end
      return false
    end

    local function land(impact)
      s.grounded, s.vy = true, 0
      s.squash = 0
      s.bounce_v = s.bounce_v + math.min(3.5, impact * 0.9)    -- the hull sinks onto its springs
      fx.dust(s.x - 28, s.y, 6 + math.floor(impact * 3))
      fx.dust(s.x + 28, s.y, 6 + math.floor(impact * 3))
      fx.dust(s.x - 12, s.y, 4 + math.floor(impact * 2))
      fx.dust(s.x + 12, s.y, 4 + math.floor(impact * 2))
      if impact > 1.5 then
        native.shake(math.min(14, impact * 3) * fx.shake_scale, 0.9, 14)
        sound.play("tank_land", math.min(1, impact / 4))
        if impact > 3 then world.request_freeze(4) end
      else
        sound.play("thud", 0.6)
      end
      -- Anyone underneath is flattened.
      for index = 0, 1 do
        local p = players[index]
        if p and not p.dead and not world.crew[index] and math.abs(p.x - s.x) < HALF_W + 2
           and p.y > base_at(p.x) - 14 and p.y <= base_at(p.x) + 2 then
          kill_player(p, "crush")
        end
      end
    end

    local function physics()
      local depth = 30 + math.max(0, s.vy)
      local old_tilt = s.tilt
      -- Where it is trying to go.
      local x = s.x
      local h
      if s.vx ~= 0 then
        local dir = s.vx > 0 and 1 or -1
        local nx = s.x + s.vx
        h = sample_ground(nx, depth)
        if blocked_at(nx, h, dir) then
          if math.abs(s.vx) > 0.6 then
            local fx_x, fx_y = to_world(dir * s.face * HALF_W, -8)
            native.shake(3 * fx.shake_scale, 0.85)
            sound.play("tank_land", 0.4)
            fx.dust(fx_x, fx_y, 6)
            s.jolt = 3
          end
          s.vx = 0
          h = nil
        else
          x = nx
        end
      end
      h = h or sample_ground(s.x, depth)
      -- Lean toward the stable tilt, a little each tick.
      local want = stable_tilt(h)
      if not s.grounded then want = want * 0.5 end
      s.tilt = s.tilt < want and math.min(want, s.tilt + TILT_RATE) or math.max(want, s.tilt - TILT_RATE)
      local rest = rest_height(h, slope())
      -- Moving there would mean lifting more than the tracks can climb in one
      -- tick: stay put and keep rearing up against the edge instead.
      if x ~= s.x and rest and rest < s.y - LIFT_RATE then
        x = s.x
        h = sample_ground(s.x, depth)
        rest = rest_height(h, slope())
        s.vx = s.vx * 0.85
      end
      if x ~= s.x then
        s.track = s.track + (x - s.x) * s.face
        s.x = x
      end
      -- Up and down.
      if rest == nil then                        -- nothing underneath: falling
        s.grounded = false
        s.vy = math.min(s.vy + GRAVITY, MAX_FALL)
        s.y = s.y + s.vy
      elseif s.grounded and rest <= s.y + 1.5 then
        s.y = math.max(rest, s.y - LIFT_RATE)  -- follow the ground (and crawl up)
        s.vy = 0
      else
        s.grounded = false
        s.vy = math.min(s.vy + GRAVITY, MAX_FALL)
        if s.y + s.vy >= rest then
          local impact = s.vy
          s.y = rest
          land(impact)
        else
          s.y = s.y + s.vy
        end
      end
      -- The tracks grind while it climbs or tips.
      if s.grounded and math.abs(s.tilt - old_tilt) > 0.5 and s.age % 3 == 0 then
        local wx, wy = to_world((s.tilt < old_tilt) and HALF_W - 2 or -HALF_W + 2, 0)
        fx.dust(wx, wy, 2)
        if s.age % 12 == 0 then sound.play("tank_turret", 0.35) end
      end
    end

    -- ------------------------------------------------------------ players around it
    -- Players around the tank. Coming down onto its top (feet crossing the
    -- surface from above, not rising), a player stands on it and keeps standing
    -- while their feet stay on it; they ride along with it, walk over it as it
    -- leans, and jump off it like off the floor (no snapping while they rise).
    -- Feet below the top are pushed back out of the side they came in from: off
    -- the turret's sides onto the deck, off the tank's ends onto the ground. A
    -- low end of a leaning deck can be stepped up onto.
    local STEP_UP = 7
    local JUMP = 2.6                                 -- the game's own jump (measured on the floor)

    -- Put a player on the surface at y.
    local function stand(p, y)
      native.set_position(p.ptr, p.x, y)
      native.set_velocity(p.ptr, p.vx, 0)
      native.set_grounded(p.ptr)
      p.y = y
    end

    -- A thrown rapier that hits the armour bounces off with a ping. One the
    -- tank came down on is pushed out of it without a sound (it is then moving
    -- up and away, so it never pings on its way out).
    local function bounce_sword(what, ptr, tx, ty)
      if what ~= "sword" or not T.solid_at(tx, ty) then return end
      local vx, vy = native.thing_velocity(ptr)
      local away = tx < s.x and -1 or 1
      native.set_velocity(ptr, away * 1.6, -2)
      if s.ping == 0 and (vy > 1 or vx * away < -1) then
        sparks(tx, ty, 8, 3)
        sound.play("ricochet", 0.7)
        s.ping = 6
      end
    end

    local function interact(cmds, pressed)
      if s.climbing then
        s.climbing.ticks = s.climbing.ticks - 1
        if s.climbing.ticks <= 0 then s.climbing = nil end
      end
      if s.ping > 0 then s.ping = s.ping - 1 end
      local moved = s.x - (s.carry_x or s.x)          -- how far the tank went this tick
      s.carry_x = s.x
      local hatch_x, hatch_y = to_world(HATCH_X, -TURRET_TOP)
      for index = 0, 1 do
        local p = players[index]
        if nomount[index] > 0 then nomount[index] = nomount[index] - 1 end
        local was, from = standing[index], last_lx[index]
        local before_y = last_y[index]
        standing[index], last_lx[index], last_y[index] = false, nil, nil
        if p and not p.dead and not world.crew[index] and not (s.climbing and s.climbing.index == index) then
          if was then                                 -- ride along
            p.x = p.x + moved
            native.set_position(p.ptr, p.x, p.y)
          end
          local lx = local_x(p.x)
          from, before_y = from or lx, before_y or p.y
          local rising = p.vy < -0.5
          local base = base_at(math.max(s.x - HALF_W, math.min(s.x + HALF_W - 1, p.x)))
          local near = math.abs(p.x - s.x) < HALF_W + 4 and p.y > base - TURRET_TOP - 2 and p.y - 15 < base
          local in_turret = s.mode ~= "wreck" and lx >= TURRET_X0 and lx <= TURRET_X1
          local under = base_at(p.x)
          local deck = under - DECK
          local surf = in_turret and under - TURRET_TOP or ((lx >= -HALF_W and lx <= HALF_W - 1) and deck or nil)
          local level = in_turret and "roof" or "deck"
          local on = nil                              -- the surface they stand on this tick
          local cmd, press = cmds[index] or 0, pressed[index] or 0

          if not near then
            -- nothing to do
          elseif was and bit.band(press, CMD_JUMP) ~= 0 and bit.band(cmd, CMD_DOWN) == 0 then
            -- The game never sees ground under a player up here, so it would not
            -- let them jump: jump for it, as high as it would from the floor.
            native.set_velocity(p.ptr, p.vx, -JUMP)
            p.vy = -JUMP
          elseif s.driver == nil and s.mode == "active" and nomount[index] == 0 and p.vy > 0.4
             and math.abs(p.x - hatch_x) < 6 and p.y >= hatch_y - 4 and p.y <= hatch_y + 6
             and not p.has_sword and not is_armed(index) then
            enter(index, p)                           -- dropped into the hatch
          elseif surf and not rising and (was and math.abs(p.y - surf) <= 8 or before_y <= surf + 3 and p.y >= surf - 1) then
            on = surf                                 -- still on it, or came down onto it
          elseif surf and (p.y < surf - 1 or (rising and p.y <= surf + 4)) then
            -- in the air over it, or just jumped off it
          elseif in_turret and p.y <= deck + 4 then
            -- At deck height, walking into the turret: back out of the side they came from.
            local mid = (TURRET_X0 + TURRET_X1) / 2
            local edge = (from > TURRET_X1 or (from >= TURRET_X0 and from > mid)) and TURRET_X1 + 4.5 or TURRET_X0 - 3.5
            p.x, p.vx, walk[index] = s.x + s.face * edge, 0, 0
            native.set_position(p.ptr, p.x, p.y)
            native.set_velocity(p.ptr, 0, p.vy)
            if was or p.y >= base_at(p.x) - DECK - 2 then on, level = base_at(p.x) - DECK, "deck" end
          elseif surf and not rising and p.y - surf <= STEP_UP and p.y >= surf then
            on = surf                                 -- stepping up onto a low end of the deck
          elseif not s.grounded and s.vy > 1 and p.y > base - 12 then
            kill_player(p, "crush")                   -- landed on
          elseif s.driver ~= nil and s.grounded and math.abs(s.vx) > 0.35 and (s.vx > 0) == (p.x > s.x) and p.y > base - 10 then
            kill_player(p, "crush")                   -- driven over
          else
            -- Against its side: back out of the end they came from.
            p.x = s.x + s.face * (from >= 0 and 1 or -1) * (HALF_W + 5)
            native.set_position(p.ptr, p.x, p.y)
            if (p.vx > 0) ~= (p.x > s.x) then native.set_velocity(p.ptr, s.vx, p.vy) end
          end
          if on then
            stand(p, on)
            standing[index] = level
            if not was then walk[index] = p.vx end
          end
          last_lx[index], last_y[index] = local_x(p.x), p.y
        end
      end
      native.each_loose_thing(bounce_sword)
    end

    -- After the game's own update. The game thinks a player standing up here is
    -- in the air: gravity has pulled them down a little and it shows a falling
    -- frame. Put them back on the surface and show what they would look like
    -- on a floor: the idle frames standing still, the run cycle walking.
    -- Running on the floor (measured): +0.075 a tick up to 2.5, slowing by 15%
    -- a tick when let go. In the air the game only reaches 1.7, so without this
    -- a player would wade across the tank.
    local IDLE, RUN, DUCK = { 24, 25 }, { 9, 10, 8 }, 11
    local RUN_ACCEL, RUN_MAX, RUN_DRAG = 0.075, 2.5, 0.85
    function T.post_tick()
      if not present() then return end
      for index = 0, 1 do
        local level = standing[index]
        local p = level and native.player(index)
        if p and not p.dead and not world.crew[index] then
          local lx = local_x(p.x)
          local in_turret = s.mode ~= "wreck" and lx >= TURRET_X0 and lx <= TURRET_X1
          local y = base_at(p.x) - (level == "roof" and TURRET_TOP or DECK)
          local fits = lx >= -HALF_W and lx <= HALF_W - 1 and (level == "roof") == in_turret
          if fits and p.vy >= 0 and math.abs(p.y - y) < 4 then
            local cmd = s.cmds and s.cmds[index] or 0
            local ducking = bit.band(cmd, CMD_DOWN) ~= 0
            local dir = (bit.band(cmd, CMD_RIGHT) ~= 0 and 1 or 0) - (bit.band(cmd, CMD_LEFT) ~= 0 and 1 or 0)
            local v = walk[index]
            if dir ~= 0 and not ducking then
              if v * dir < 0 then v = v * RUN_DRAG end
              v = math.max(-RUN_MAX, math.min(RUN_MAX, v + dir * RUN_ACCEL))
            else
              v = v * RUN_DRAG
              if math.abs(v) < 0.05 then v = 0 end
            end
            walk[index] = v
            native.set_position(p.ptr, p.x, y)
            native.set_velocity(p.ptr, v, 0)
            if ducking then
              native.set_sprite(p.ptr, DUCK)
            elseif math.abs(v) > 0.2 then
              stride[index] = stride[index] + math.abs(v)
              native.set_sprite(p.ptr, RUN[math.floor(stride[index] / 10) % #RUN + 1])
            else
              stride[index] = 0
              native.set_sprite(p.ptr, IDLE[math.floor(s.age / 18) % 2 + 1])
            end
          end
        end
      end
    end

    -- ------------------------------------------------------------ the driver
    local function drive(cmds, pressed, out)
      local d = s.driver
      local p = players[d]
      if not p or p.dead then                         -- killed some other way: out of the tank
        world.crew[d] = false
        s.driver, s.holder, s.engine = nil, nil, 0
        return
      end
      local cmd, press = cmds[d] or 0, pressed[d] or 0
      out[d] = 0                                      -- the game gets no input from the driver
      -- Where the game would not let the driver go (a room they may not enter
      -- yet), the tank cannot go either.
      if s.seat_x and math.abs(p.x - s.seat_x) > 0.5 then
        s.x, s.vx = s.x + (p.x - s.seat_x), 0
      end
      s.seat_x = s.x
      native.set_position(p.ptr, s.x, s.y - 1)        -- (hidden inside, on the tracks' middle)
      native.set_velocity(p.ptr, 0, 0)

      if bit.band(cmd, CMD_DOWN) ~= 0 and bit.band(press, CMD_JUMP) ~= 0 then
        leave(p)
        return
      end

      local dir = (bit.band(cmd, CMD_RIGHT) ~= 0 and 1 or 0) - (bit.band(cmd, CMD_LEFT) ~= 0 and 1 or 0)
      if dir ~= 0 and dir ~= s.face then
        if math.abs(s.vx) < 0.25 then                 -- turn round on the spot
          s.face, s.squash = dir, math.max(s.squash, 1)
          s.tilt = -s.tilt                            -- the same slope, seen from the other end
          s.hull_tilt, s.hull_tilt_v = -s.hull_tilt, -s.hull_tilt_v
          s.last_tilt = s.last_tilt and -s.last_tilt
          for index = 0, 1 do                         -- players on it: the same spot, seen from the other end
            if last_lx[index] then last_lx[index] = -last_lx[index] end
          end
          fx.dust(s.x, s.y, 8)
          sound.play("tank_land", 0.3)
        else
          s.vx = s.vx - s.face * BRAKE
        end
      elseif dir ~= 0 and s.grounded then
        s.vx = math.max(-MAX_SPEED, math.min(MAX_SPEED, s.vx + dir * ACCEL))
      end

      local target = s.aim
      if bit.band(cmd, CMD_UP) ~= 0 then target = AIM_MIN elseif bit.band(cmd, CMD_DOWN) ~= 0 then target = AIM_MAX end
      if target ~= s.aim then
        s.aim = s.aim < target and math.min(target, s.aim + AIM_SPEED) or math.max(target, s.aim - AIM_SPEED)
        s.servo = s.servo - 1
        if s.servo <= 0 then sound.play("tank_turret", 0.45); s.servo = 16 end
      else
        s.servo = 0
      end

      if bit.band(press, CMD_ATTACK) ~= 0 then
        if s.reload <= 0 then fire() else sound.play("dry", 0.6) end
      end
    end

    -- ------------------------------------------------------------ per tick
    local function tick_active(cmds, pressed, view, out)
      if s.driver ~= nil then drive(cmds, pressed, out) end
      if s.mode ~= "active" then return end

      -- No driver, or no throttle: tracks grind to a stop.
      local throttle = s.driver ~= nil and bit.band(cmds[s.driver] or 0, CMD_RIGHT + CMD_LEFT) ~= 0
      if not throttle and s.grounded then
        s.vx = s.vx * 0.9
        if math.abs(s.vx) < 0.03 then s.vx = 0 end
      end

      physics()
      interact(cmds, pressed)

      -- Suspension: the hull rides on springs over the tracks. Its lean lags the
      -- tracks' lean, and bumps and landings bounce it. (Drawn in lib/draw.lua,
      -- where the tracks only ever push up into the hull, never pull away.)
      s.hull_tilt_v = s.hull_tilt_v * 0.78 + (s.tilt - s.hull_tilt) * 0.12
      s.hull_tilt = s.hull_tilt + s.hull_tilt_v
      if math.abs(s.hull_tilt - s.tilt) > 5 then s.hull_tilt = s.tilt + (s.hull_tilt > s.tilt and 5 or -5) end
      local lift = (s.last_y or s.y) - s.y                -- climbing pushes the hull down onto the springs
      s.last_y = s.y
      if s.grounded and lift > 0.2 then s.bounce_v = s.bounce_v + lift * 0.35 end
      s.bounce_v = s.bounce_v * 0.8 - s.bounce * 0.18
      s.bounce = math.max(0, math.min(4, s.bounce + s.bounce_v))
      -- Animation state.
      if s.squash > 0 and s.age % 3 == 0 then s.squash = s.squash - 1 end
      if s.recoil > 0 then s.recoil = math.max(0, s.recoil - 0.35) end
      if s.jolt > 0 then s.jolt = s.jolt - 1 end
      if s.hit > 0 then s.hit = s.hit - 1 end
      if s.flash > 0 then s.flash = s.flash - 1 end
      -- whip antenna: a spring pulled by acceleration
      local accel = (s.vx - (s.last_vx or 0)) * 40 + (s.grounded and 0 or s.vy * 0.4) + (s.tilt - (s.last_tilt or 0)) * 0.6
      s.last_tilt = s.tilt
      s.last_vx = s.vx
      s.sway_v = s.sway_v * 0.86 + (-s.sway * 0.18 - accel * s.face * 0.25)
      s.sway = math.max(-4, math.min(4, s.sway + s.sway_v))

      -- Reloading: the loader rams the next shell, then the breech slams shut.
      if s.reload > 0 then
        s.reload = s.reload - 1
        if s.reload == RELOAD_TICKS - 60 then sound.play("tank_reload", 0.9); s.jolt = 1 end
        if s.reload == 0 then s.ammo = 1; sound.play("tank_ready", 1); s.squash = math.max(s.squash, 1) end
        if s.reload > RELOAD_TICKS - 50 and s.age % 6 == 0 then   -- the barrel keeps smoking for a while
          local px, py, dx, dy = barrel()
          fx.smoke(px + dx * MUZZLE, py + dy * MUZZLE, 1)
        end
      end

      -- The engine: idle rumble or revving while moving, exhaust from the back,
      -- dust from the tracks.
      s.age = s.age + 1
      local moving = math.abs(s.vx) > 0.25
      if s.engine > 0 then
        s.hum = s.hum - 1
        if s.hum <= 0 then
          if moving then sound.play("tank_move", 0.55); s.hum = 20 else sound.play("tank_idle", 0.45); s.hum = 26 end
        end
        local every = throttle and 4 or 9
        if s.age % every == 0 then
          local ex, ey = to_world(-HALF_W + 4, -DECK - 3)
          fx.sprite(25, ex, ey, math.random(20, 34), 0.2, throttle and 0.7 or 0.45,
            throttle and 0.45 or 0.7, throttle and 0.45 or 0.7, throttle and 0.48 or 0.72,
            { vx = -s.face * rnd(0.2, 0.6), vy = rnd(-0.6, -0.2), drag = 0.95, spin = rnd(-3, 3) })
        end
      end
      if moving and s.grounded and s.age % 3 == 0 then
        fx.dust(s.x - (s.vx > 0 and 1 or -1) * 32, s.y, 3)
      end

      -- Badly hurt: smoke, then fire and sparks.
      if s.hp <= 4 and s.age % 5 == 0 then
        local sx = s.x - s.face * rnd(10, 26)
        fx.sprite(25, sx, s.y - DECK - 2, math.random(30, 50), 0.3, 0.9, 0.3, 0.3, 0.32,
          { vx = rnd(-0.2, 0.2), vy = rnd(-0.7, -0.35), drag = 0.97, spin = rnd(-3, 3) })
      end
      if s.hp <= 2 and s.age % 3 == 0 then
        fx.pixel(s.x - s.face * rnd(6, 28), s.y - DECK - 1, rnd(-0.2, 0.2), rnd(-1.2, -0.5), math.random(8, 16),
          1, rnd(0.4, 0.9), 0.1, { gravity = -0.02, size = math.random(1, 2), shrink = true })
        if math.random() < 0.15 then sparks(s.x - s.face * rnd(6, 28), s.y - DECK - 1, 3, 2) end
      end

      -- Fell out of the world: gone, and whoever was driving with it.
      if s.y > view.map_h + 64 then
        local d = s.driver
        if d ~= nil then
          world.crew[d], s.driver, s.holder = false, nil, nil
          local p = players[d]
          if p and not p.dead then native.kill(p); p.dead = true end
        end
        s.mode = "hidden"
      end
    end

    local function tick_wreck()
      s.wreck = s.wreck - 1
      s.age = s.age + 1
      if s.age % 4 == 0 then                          -- it burns
        fx.sprite(25, s.x + rnd(-24, 24), s.y - DECK - 1, math.random(40, 60), 0.3, 1.1, 0.22, 0.22, 0.24,
          { vx = rnd(-0.2, 0.2), vy = rnd(-0.8, -0.4), drag = 0.97, spin = rnd(-3, 3) })
      end
      if s.age % 2 == 0 then
        fx.pixel(s.x + rnd(-22, 22), s.y - DECK, rnd(-0.3, 0.3), rnd(-1.4, -0.6), math.random(8, 18),
          1, rnd(0.35, 0.9), 0.05, { gravity = -0.03, size = math.random(1, 3), shrink = true })
      end
      if s.age % 40 == 0 then sound.play("rubble", 0.3) end
      local d = s.debris
      if d and not d.rest then                        -- the flying turret
        d.vy = math.min(d.vy + 0.18, 7)
        d.x, d.y = d.x + d.vx, d.y + d.vy
        d.angle = d.angle + d.spin
        d.age = d.age + 1
        if d.age % 2 == 0 then fx.smoke(d.x, d.y, 1) end
        if d.vy > 0 and is_solid(d.x, d.y + 7) then
          if d.vy > 1.5 then
            d.vy, d.vx, d.spin = -d.vy * 0.25, d.vx * 0.5, d.spin * 0.4
            sound.play("tank_hit", 0.5)
            fx.dust(d.x, d.y + 5, 8)
            native.shake(3 * fx.shake_scale, 0.85)
          else
            d.rest, d.angle = true, math.floor(d.angle / 180 + 0.5) * 180
          end
        end
      end
      if s.wreck <= 0 then
        fx.smoke(s.x, s.y - 8, 10)
        s.mode, s.debris = "hidden", nil
      end
    end

    -- Called by main.lua once per tick, like a weapon.
    function T.tick(ps, cmds, pressed, view, out)
      s.cmds = cmds
      players = ps
      s.tick = s.tick + 1
      if s.mode == "warning" then
        local x, y = world.tick_vehicle_warning(s, view, HALF_W - 2, TURRET_TOP)
        if x then
          s.mode, s.x, s.y, s.vy, s.grounded, s.tilt = "active", x, y, 2, false, 0
          s.face = math.random() < 0.5 and -1 or 1
        end
      elseif s.mode == "active" then tick_active(cmds, pressed, view, out)
      elseif s.mode == "wreck" then
        physics()
        interact(cmds, pressed)
        tick_wreck()
      end
      tick_shells()
    end

    return T
  end

  return { new = new }
end
