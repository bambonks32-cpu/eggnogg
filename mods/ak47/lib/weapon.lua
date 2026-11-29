-- The AK-47's rules: drop, pickup, aiming, firing, reloading, throwing, bullets.
-- Runs once per gameplay tick. Visual state it exposes (kick, pop, reload
-- progress) is read by lib/draw.lua.

return function(native, fx, sound, is_solid)
  local bit = native.bit
  -- Measured with real key presses: down is 0x10 and up is 0x20. Yule's documented
  -- CMD_UP / CMD_DOWN constants are the other way round, so they are not used here.
  local CMD_ATTACK, CMD_JUMP, CMD_DOWN, CMD_UP = 0x01, 0x02, 0x10, 0x20
  local CMD_RELOAD = 0x100               -- not a game command: the mod's own reload key
  local GRAVITY = 0.15

  -- Gun parts relative to the gun sprite's centre (x forward, y down, game pixels).
  local GRIP_X, GRIP_Y = -3.5, 0.5
  local MUZZLE_X, MUZZLE_Y = 8, -1.5
  local EJECT_X, EJECT_Y = 0, -2

  -- A player's position is at the feet: the 16x16 body cell is centred on x and
  -- ends at the feet (bottom edge 0.15 below y, measured in the game).
  local BODY_TOP = -15.85

  -- For each body frame the game shows (sprite number): the pixel of the cell
  -- where the gun's grip goes, the front shoulder pixel, and the column of that
  -- frame in assets/body.png. Whole pixels only, so the gun always sits on the
  -- body's own pixel grid and moves with the run cycle.
  local ANCHORS = {
    [24] = { gx = 8,  gy = 11, sx = 8,  sy = 7, column = 0 },   -- idle
    [25] = { gx = 9,  gy = 11, sx = 9,  sy = 7, column = 1 },   -- idle, breathing
    [26] = { gx = 8,  gy = 11, sx = 8,  sy = 7, column = 2 },   -- skid / turn
    [8]  = { gx = 8,  gy = 10, sx = 8,  sy = 6, column = 3 },   -- run, rising
    [9]  = { gx = 10, gy = 10, sx = 10, sy = 6, column = 4 },   -- run, falling
    [10] = { gx = 10, gy = 11, sx = 10, sy = 7, column = 5 },   -- run
  }
  local FALLBACK_ANCHOR = { gx = 8, gy = 11, sx = 8, sy = 7 }    -- unknown frame: native body stays
  -- Standing reload: a hunched body frame replaces the idle ones.
  local RELOAD_ANCHOR = { gx = 8, gy = 11, sx = 8, sy = 8, column = 6 }

  local W = { state = nil }

  local function rnd(a, b) return a + math.random() * (b - a) end

  function W.reset(cfg)
    W.cfg = cfg
    W.state = {
      mode = "hidden",
      timer = math.random(cfg.drop_min_seconds * 60, math.max(cfg.drop_min_seconds, cfg.drop_max_seconds) * 60),
      x = 0, y = 0, vx = 0, vy = 0, angle = 0, spin = 0, resting = false,
      holder = nil, thrower = nil, nograb = 0, face = 1, aim = 0,
      ammo = cfg.magazine, cool = 0, reload = 0,
      kick = 0, pop = 0, flash = 0, age = 0, jitter = 0, reload_in = 0,
      bullets = {}, stun = { [0] = 0, [1] = 0 }, stun_dir = { [0] = 1, [1] = 1 },
    }
    fx.clear()
  end

  -- Gun-space offset -> world offset for a gun facing `face`, rotated `degrees`
  -- (negative = muzzle up).
  local function rotate(lx, ly, face, degrees)
    local a = math.rad(degrees)
    local c, s = math.cos(a), math.sin(a)
    return face * (lx * c - ly * s), lx * s + ly * c
  end
  W.rotate = rotate

  -- Visual tilt of a held gun: aim, plus recoil kick and the reload motion.
  function W.held_angle()
    local s = W.state
    local angle = s.aim * 45 - s.kick * 9
    if s.jitter > 0 then angle = angle + (s.jitter % 2 == 0 and 7 or -7) end   -- dry-fire rattle
    if s.reload > 0 then
      local progress = 1 - s.reload / W.cfg.reload_ticks
      local tilt = math.min(1, progress / 0.15)
      if progress > 0.85 then tilt = (1 - progress) / 0.15 end
      angle = angle * (1 - tilt) - 35 * tilt
    end
    return angle
  end

  -- Everything needed to place and draw a held gun for player p.
  -- Cell coordinates are for a body facing right; mirror x for facing left.
  function W.pose(p)
    local s = W.state
    local anchor = ANCHORS[p.sprite]
    if anchor then s.last_anchor = anchor end
    local replace = anchor ~= nil
    anchor = anchor or s.last_anchor or FALLBACK_ANCHOR
    local reloading = W.reload_progress()
    if replace and reloading and reloading > 0.08 and reloading < 0.9 and anchor.column <= 2 then
      anchor = RELOAD_ANCHOR
    end
    local angle = W.held_angle()
    local kick = math.floor(s.kick * 2 + 0.5)                -- recoil in whole pixels
    local jolt = s.jitter > 0 and (s.jitter % 2 == 0 and -1 or 0) or 0
    local gx, gy = anchor.gx - kick, anchor.gy + jolt
    -- The whole body dips a pixel on the magazine slap and the bolt rack.
    local progress = W.reload_progress()
    local dip = (progress and ((progress > 0.52 and progress < 0.60) or (progress > 0.80 and progress < 0.88))) and 1 or 0
    -- Whole game pixels: the armed player is drawn on the world's pixel grid.
    local left = math.floor(p.x + 0.5) - 8
    local top = math.floor(p.y + BODY_TOP + 0.5) + dip
    local grip_x = s.face > 0 and (left + gx + 0.5) or (left + 16 - gx - 0.5)
    local grip_y = top + gy + 0.5
    local ox, oy = rotate(-GRIP_X, -GRIP_Y, s.face, angle)    -- grip -> gun sprite centre
    return {
      replace = replace, column = anchor.column, face = s.face, angle = angle,
      gx = gx, gy = gy, sx = anchor.sx, sy = anchor.sy, left = left, top = top,
      cx = grip_x + ox, cy = grip_y + oy,
    }
  end

  -- Centre of a held gun in world space.
  function W.held_centre(p)
    local pose = W.pose(p)
    return pose.cx, pose.cy, pose.angle
  end

  -- Should the mod draw this player's body itself (and the game hide its own)?
  function W.replaces_body(index, p)
    local s = W.state
    return s ~= nil and s.mode == "held" and s.holder == index and p ~= nil and not p.dead
       and ANCHORS[p.sprite] ~= nil
  end

  function W.reload_progress()
    local s = W.state
    if s.reload <= 0 then return nil end
    return 1 - s.reload / W.cfg.reload_ticks
  end

  local function release(x, y, vx, vy, spin)
    local s = W.state
    s.mode, s.holder = "loose", nil
    s.x, s.y, s.vx, s.vy = x, y, vx, vy
    s.spin, s.resting, s.reload, s.kick = spin or 0, false, 0, 0
    s.jitter, s.reload_in = 0, 0
  end

  local function pick_drop_x(view)
    local room_w = view.room_w
    local rooms = math.max(1, math.floor(view.map_w / room_w + 0.5))
    local room = math.floor(view.cam_x / room_w)
    if W.cfg.drop_anywhere then
      room = math.random(0, rooms - 1)
    else
      room = room + math.random(-1, 1)
    end
    room = math.max(0, math.min(rooms - 1, room))
    return room * room_w + math.random(40, room_w - 40)
  end

  -- Dev hook: announce a drop at world x right now.
  function W.force_drop(x)
    local s = W.state
    s.mode, s.timer, s.tx = "warning", 90, x
  end

  local function tick_hidden(view)
    local s = W.state
    s.timer = s.timer - 1
    if s.timer > 0 then return end
    s.mode, s.timer, s.tx = "warning", 120, pick_drop_x(view)
  end

  local function tick_warning(view)
    local s = W.state
    if s.timer == 120 or s.timer == 60 then sound.play("warn", 0.35) end   -- two soft blips, no more
    s.timer = s.timer - 1
    s.ty = view.cam_y - view.cam_h / 2 + 10
    if s.timer > 0 then return end
    local y = s.ty
    for _ = 1, 12 do
      if not is_solid(s.tx, y) and not is_solid(s.tx, y + 6) then break end
      y = y + 8
    end
    s.ammo = W.cfg.magazine
    release(s.tx, y, 0, 0.5, 13)
  end

  local function knock_back(victim, dir)
    local s = W.state
    native.set_velocity(victim.ptr, dir * 3.5, -2.6)
    s.stun[victim.index], s.stun_dir[victim.index] = 26, dir
    fx.ring(victim.x, victim.y - 7, 1, 1, 1, 1.4)
    fx.burst(victim.x, victim.y - 8, 10, 2.2, 10, 1, 1, 1, { gravity = 0.1 })
    fx.sparkle(victim.x, victim.y - 10, 1, 0.85, 0.25)
    native.shake(3 * fx.shake_scale, 0.85)
    sound.play("thud", 1)
  end

  -- Picked up the way rapiers are: duck on it (down + jump) or slide over it
  -- (down held while moving). Walking over it does nothing.
  local function wants_pickup(p, cmd, press)
    if bit.band(cmd, CMD_DOWN) == 0 then return false end
    return bit.band(press, CMD_JUMP) ~= 0 or bit.band(cmd, CMD_JUMP) ~= 0 or math.abs(p.vx) > 1
  end

  local function tick_loose(players, cmds, pressed)
    local s = W.state
    if s.nograb > 0 then s.nograb = s.nograb - 1 end
    s.age = s.age + 1

    if not s.resting then
      s.vy = math.min(s.vy + GRAVITY, 5)
      local nx = s.x + s.vx
      if s.vx ~= 0 and is_solid(nx + (s.vx > 0 and 7 or -7), s.y) then
        s.vx, nx = -s.vx * 0.4, s.x
        fx.dust(s.x, s.y, 3)
      end
      local ny = s.y + s.vy
      if s.vy > 0 and is_solid(nx, ny + 3) then
        while is_solid(nx, ny + 2.5) and ny > s.y - 8 do ny = ny - 0.5 end
        if s.vy > 1.1 then                 -- bounce
          sound.play("thud", math.min(1, s.vy / 4))
          fx.dust(nx, ny + 3, 4 + math.floor(s.vy * 2))
          if s.vy > 2.5 then
            fx.ring(nx, ny + 2, 0.8, 0.8, 0.8, 1.1)
            native.shake(1.2 * fx.shake_scale, 0.8)
          end
          s.vy, s.vx, s.spin = -s.vy * 0.38, s.vx * 0.6, s.spin * 0.5
        else                               -- settle
          s.vy, s.vx, s.spin, s.angle, s.resting, s.thrower = 0, 0, 0, 0, true, nil
          nx, ny = math.floor(nx + 0.5), math.floor(ny + 0.5)     -- rest on the pixel grid
        end
      elseif s.vy < 0 and is_solid(nx, ny - 3) then
        s.vy = 0
      end
      s.x, s.y = nx, ny
      s.angle = s.angle + s.spin
      if s.age % 2 == 0 and (math.abs(s.vy) > 1.5 or math.abs(s.vx) > 1.5) then
        fx.pixel(s.x + rnd(-3, 3), s.y + rnd(-2, 2), 0, 0, 8, 1, 1, 1, { gravity = 0 })
      end
    elseif not is_solid(s.x, s.y + 4) then
      s.resting = false                    -- the floor went away
    elseif s.age % 50 == 0 then
      fx.glint(s.x + rnd(-6, 6), s.y - rnd(0, 3))
    end

    for index = 0, 1 do
      local p = players[index]
      if p and not p.dead and math.abs(p.x - s.x) < 9 and s.y > p.y - 16 and s.y < p.y + 4 then
        if s.thrower ~= nil and s.thrower ~= index and not s.resting then
          knock_back(p, s.vx >= 0 and 1 or -1)
          s.thrower, s.nograb = nil, 30
          s.vx, s.vy, s.spin = -s.vx * 0.3, -2, -s.spin
        elseif s.nograb <= 0 and not p.has_sword and wants_pickup(p, cmds[index] or 0, pressed[index] or 0) then
          s.mode, s.holder, s.thrower = "held", index, nil
          s.face = p.facing ~= 0 and p.facing or 1
          s.pop, s.kick, s.cool, s.angle, s.spin = 1, 0, 10, 0, 0
          if s.ammo <= 0 then s.ammo = 0 end
          fx.ring(s.x, s.y, 1, 0.85, 0.25, 1.5)
          for _ = 1, 4 do fx.sparkle(s.x + rnd(-8, 8), s.y + rnd(-8, 4), 1, 1, 1) end
          sound.play("pickup", 0.9)
          return
        end
      end
    end
  end

  local function fire(p)
    local s, cfg = W.state, W.cfg
    local cx, cy, angle = W.held_centre(p)
    local aim_angle = s.aim * 45
    local dx, dy = rotate(1, 0, s.face, aim_angle)
    local mx, my = rotate(MUZZLE_X, MUZZLE_Y, s.face, aim_angle)
    mx, my = cx + mx, cy + my
    s.bullets[#s.bullets + 1] = {
      x = mx, y = my, vx = dx * cfg.bullet_speed, vy = dy * cfg.bullet_speed,
      owner = s.holder, life = 150, angle = aim_angle, face = s.face,
    }
    s.ammo, s.cool, s.kick, s.flash = s.ammo - 1, cfg.fire_ticks, 1, 3
    s.flash_x, s.flash_y = mx, my

    -- Casing out of the top, backwards.
    local ex, ey = rotate(EJECT_X, EJECT_Y, s.face, angle)
    fx.debris(6, cx + ex, cy + ey, -s.face * rnd(0.6, 1.4) + p.vx * 0.5, rnd(-2.6, -1.6), 70, {
      bounce = 0.45, spin = 25 * s.face,
      on_bounce = function(c) if not c.tinked then c.tinked = true; sound.play("casing", 0.5) end end,
    })
    fx.burst(mx, my, 5, 2.4, 5, 1, 0.84, 0.25, { gravity = 0.02, drag = 0.9 })
    fx.smoke(mx + dx * 2, my + dy * 2, 1)
    fx.ring(mx + dx * 3, my + dy * 3, 1, 0.9, 0.5, 0.7)
    fx.burst(mx, my, 6, 3.2, 4, 1, 1, 1, { gravity = 0, drag = 0.85 })
    native.shake(2.4 * fx.shake_scale, 0.82)
    if cfg.recoil > 0 then native.add_velocity(p.ptr, -s.face * cfg.recoil, 0) end
    sound.play("shot", 1)
  end

  -- Pulling the trigger on an empty magazine: the gun rattles, clicks and coughs
  -- smoke. That is the only "out of ammo" signal; there is no counter, and the
  -- reload is the player's job (the reload key).
  local function dry_fire(p)
    local s = W.state
    local cx, cy, angle = W.held_centre(p)
    local mx, my = rotate(MUZZLE_X, MUZZLE_Y, s.face, s.aim * 45)
    local ex, ey = rotate(EJECT_X, EJECT_Y, s.face, angle)
    s.jitter, s.kick, s.cool = 10, 0.4, W.cfg.fire_ticks
    fx.smoke(cx + mx, cy + my, 2)
    fx.smoke(cx + ex, cy + ey, 1)
    fx.burst(cx + ex, cy + ey, 3, 1.2, 6, 0.8, 0.8, 0.8, { gravity = 0.03 })
    sound.play("dry", 1)
  end

  local function start_reload(p)
    local s = W.state
    s.reload = W.cfg.reload_ticks
    local cx, cy = W.held_centre(p)
    fx.debris(2, cx, cy + 2, -s.face * 0.3 + p.vx * 0.5, 0.4, 90, { bounce = 0.35, spin = 9 * s.face,
      on_bounce = function(c) if not c.tinked then c.tinked = true; sound.play("mag_out", 0.6) end end })
    sound.play("mag_out", 0.8)
  end

  local function match_smoke_tick(s)
    s.age = s.age + 1
    return s.age % 20 == 0
  end

  local function tick_held(players, cmds, pressed, out)
    local s, cfg = W.state, W.cfg
    local p = players[s.holder]
    s.kick, s.pop = s.kick * 0.72, s.pop * 0.8
    if s.kick < 0.06 then s.kick = 0 end                -- settle exactly, not almost
    if s.pop < 0.04 then s.pop = 0 end
    if s.flash > 0 then s.flash = s.flash - 1 end
    if s.cool > 0 then s.cool = s.cool - 1 end
    if s.jitter > 0 then s.jitter = s.jitter - 1 end

    if not p or p.dead then                -- holder died: the gun pops out of their hands
      release(s.x, s.y - 2, rnd(-0.8, 0.8), -2.6, 17)
      s.nograb = 15
      return
    end
    if p.facing ~= 0 then s.face = p.facing end
    if p.has_sword then                    -- one weapon at a time
      s.x, s.y = p.x, p.y - 8
      release(s.x, s.y, -s.face * 1.2, -2, -14 * s.face)
      s.nograb = 40
      return
    end

    local cmd = cmds[s.holder] or 0
    s.aim = 0
    if bit.band(cmd, CMD_UP) ~= 0 then s.aim = -1 elseif bit.band(cmd, CMD_DOWN) ~= 0 then s.aim = 1 end
    local press = pressed[s.holder] or 0
    -- Everything except attack goes to the game untouched, so movement, jumps
    -- and wall jumps work exactly as they do with a rapier.
    out[s.holder] = bit.band(cmd, 0xFF - CMD_ATTACK)
    local cx, cy = W.held_centre(p)
    s.x, s.y = cx, cy

    -- Down + jump while standing still: put the gun down.
    if bit.band(cmd, CMD_DOWN) ~= 0 and bit.band(press, CMD_JUMP) ~= 0
       and math.abs(p.vx) < 0.3 and math.abs(p.vy) < 0.3 then
      out[s.holder] = bit.band(out[s.holder], 0xFF - CMD_JUMP)   -- and do not hop
      s.nograb = 45
      release(math.floor(p.x + 0.5) + s.face * 6, p.y - 6, s.face * 0.6, -1.2, 0)
      sound.play("mag_out", 0.6)
      return
    end

    if s.reload > 0 then
      local before = 1 - s.reload / cfg.reload_ticks
      if bit.band(pressed[s.holder] or 0, CMD_ATTACK) ~= 0 then   -- attack mid-reload: throw it
        s.thrower, s.nograb = s.holder, 18
        release(cx + s.face * 4, cy - 2, s.face * 4.2 + p.vx, -2.1, 22 * s.face)
        sound.play("throw", 0.9)
        return
      end
      local other = players[1 - s.holder]
      if other and not other.dead and math.abs(other.x - p.x) < 12 and math.abs(other.y - p.y) < 12 then
        s.nograb = 30                      -- touched while reloading: fumble
        release(cx, cy - 2, -s.face * 1.6, -2.6, -16 * s.face)
        fx.sparkle(cx, cy, 1, 1, 1)
        sound.play("mag_out", 0.8)
        return
      end
      s.reload = s.reload - 1
      local after = 1 - s.reload / cfg.reload_ticks
      if before < 0.55 and after >= 0.55 then sound.play("mag_in", 0.9); s.kick = 0.5 end
      if before < 0.85 and after >= 0.85 then sound.play("bolt", 0.9); s.kick = 1 end
      if s.reload <= 0 then s.ammo, s.cool = cfg.magazine, 4 end
      return
    end

    local trigger = bit.band(cmd, CMD_ATTACK) ~= 0
    if bit.band(press, CMD_RELOAD) ~= 0 and s.ammo < cfg.magazine then
      start_reload(p)                                   -- reloading is a deliberate action
    elseif s.ammo <= 0 then
      if trigger and s.cool <= 0 then
        dry_fire(p)
      elseif match_smoke_tick(s) then                   -- an empty barrel keeps smoking
        local mx, my = rotate(MUZZLE_X, MUZZLE_Y, s.face, s.aim * 45)
        fx.smoke(cx + mx, cy + my, 1)
      end
    elseif trigger and s.cool <= 0 then
      fire(p)
    end
  end

  local function bullet_impact(b, nx, ny)
    local back = b.vx >= 0 and math.pi or 0
    fx.burst(nx, ny, 12, 3.2, 8, 1, 0.9, 0.5, { from = back - 1.2, to = back + 1.2, gravity = 0.08, bounce = 0.3 })
    fx.ring(nx, ny, 1, 1, 1, 0.6)
    native.shake(0.8 * fx.shake_scale, 0.8)
    fx.sparkle(nx, ny, 1, 1, 1)
    fx.smoke(nx, ny, 1)
    sound.play("impact", 0.5)
  end

  local function tick_bullets(players)
    local s = W.state
    local keep = 0
    for i = 1, #s.bullets do
      local b = s.bullets[i]
      b.life = b.life - 1
      local alive = b.life > 0
      for _ = 1, 2 do                      -- two sub-steps so fast bullets do not tunnel
        if not alive then break end
        local nx, ny = b.x + b.vx / 2, b.y + b.vy / 2
        if native.mine_at(nx, ny) then
          native.trigger_mine(nx, ny)
          alive = false
        elseif is_solid(nx, ny) then
          bullet_impact(b, b.x, b.y)
          alive = false
        else
          b.x, b.y = nx, ny
          for index = 0, 1 do
            local p = players[index]
            if alive and p and not p.dead and index ~= b.owner
               and math.abs(p.x - b.x) < 5 and b.y > p.y - 15 and b.y < p.y + 1 then
              fx.burst(b.x, b.y, 14, 3, 14, 1, 0.1, 0.1, { gravity = 0.14, bounce = 0.2 })
              fx.ring(b.x, b.y, 1, 1, 1, 1.2)
              fx.burst(b.x, b.y, 16, 4.2, 18, 1, 0.1, 0.1,
                { from = (b.vx >= 0 and 0 or math.pi) - 0.7, to = (b.vx >= 0 and 0 or math.pi) + 0.7, gravity = 0.14, bounce = 0.2 })
              fx.sparkle(b.x, b.y, 1, 1, 1)
              native.shake(6 * fx.shake_scale, 0.88)
              native.kill(p)
              native.add_velocity(p.ptr, b.vx * 0.45, -1.4)     -- the body is thrown by the hit
              p.dead = true
              s.hitstop = 4                                      -- freeze a few ticks on a kill
              alive = false
            end
          end
          if alive then
            native.each_loose_thing(function(kind, ptr, x, y)
              if alive and math.abs(x - b.x) < 6 and math.abs(y - b.y) < 6 then
                if kind == "sword" then    -- swords get knocked out of the air
                  native.add_velocity(ptr, b.vx * 0.35, 1.2)
                  fx.sparkle(x, y, 1, 1, 1)
                  sound.play("casing", 0.9)
                  alive = false
                else                       -- corpses get shoved; the bullet carries on
                  native.add_velocity(ptr, b.vx * 0.06, -0.15)
                  if b.life % 3 == 0 then fx.burst(b.x, b.y, 2, 1.5, 8, 1, 0.1, 0.1) end
                end
              end
            end)
          end
        end
      end
      if alive then
        keep = keep + 1
        s.bullets[keep] = b
      end
    end
    for i = keep + 1, #s.bullets do s.bullets[i] = nil end
  end

  -- cmds/pressed: command masks per player (0 and 1) for this tick.
  -- Returns a table of command masks to force for this tick (may be empty).
  function W.tick(players, cmds, pressed, view)
    local s = W.state
    local out = {}
    if s.mode == "hidden" then tick_hidden(view)
    elseif s.mode == "warning" then tick_warning(view)
    elseif s.mode == "loose" then tick_loose(players, cmds, pressed)
    elseif s.mode == "held" then tick_held(players, cmds, pressed, out)
    end
    tick_bullets(players)
    for index = 0, 1 do                    -- a thrown gun stuns: no input, keep sliding
      if s.stun[index] > 0 then
        s.stun[index] = s.stun[index] - 1
        out[index] = 0
        local p = players[index]
        if p and not p.dead and s.stun[index] > 14 then
          native.set_velocity(p.ptr, s.stun_dir[index] * 2.4, p.vy)
        end
      end
    end
    fx.update(is_solid)
    return out
  end

  return W
end
