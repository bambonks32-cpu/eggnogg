-- Rules for the guns: drop, pickup, aiming, firing, reloading, throwing, bullets.
-- Each gun in a match is its own instance (weapons.new). Runs once per gameplay
-- tick; lib/draw.lua reads the visual state (pose, kick, reload progress).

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

  -- Aim: the gun swings toward its target angle a little each tick, the way a
  -- rapier changes height, and can be fired at any point of the swing.
  local AIM_UP, AIM_DOWN, AIM_SPEED = -45, 90, 11

  -- What makes each gun different. Cells index assets/ak47.png.
  local KINDS = {
    ak = {
      label = "AK", auto = true, pellets = 1, spread = 0, life = 150,
      recoil = 0.5, lift = 1.8, kick = 1, shake = 2.4, shot = "shot",
      cell = 0, cell_open = 1, cell_item = 2, casing_on_fire = true, reload_tilt = -35,
    },
    shotgun = {
      label = "SG", auto = false, pellets = 8, spread = 16, life = 18,
      recoil = 2.6, lift = 4.6, kick = 1.6, shake = 5, shot = "blast",
      cell = 8, cell_open = 9, cell_item = 10, casing_on_fire = false, reload_tilt = 0,
      cell_barrels = 11, hinge_x = -4, hinge_y = 0,   -- hinge, relative to the sprite centre
      -- Shells go in one at a time: open, then this many ticks per shell, then close.
      shell_ticks = 45, open_ticks = 15, close_ticks = 15,
    },
  }

  local function rnd(a, b) return a + math.random() * (b - a) end

  -- Gun-space offset -> world offset for a gun facing `face`, rotated `degrees`
  -- (negative = muzzle up).
  local function rotate(lx, ly, face, degrees)
    local a = math.rad(degrees)
    local c, s = math.cos(a), math.sin(a)
    return face * (lx * c - ly * s), lx * s + ly * c
  end

  -- kind: "ak" or "shotgun". settings: magazine, fire_ticks, reload_ticks,
  -- bullet_speed, drop_min_seconds, drop_max_seconds, drop_anywhere.
  -- is_armed(index): does that player already hold another gun?
  local function new(kind, settings, is_armed)
    local W = { kind = kind, spec = KINDS[kind], cfg = settings, rotate = rotate }
    local spec = W.spec

    W.state = {
      mode = "hidden",
      timer = math.random(settings.drop_min_seconds * 60, math.max(settings.drop_min_seconds, settings.drop_max_seconds) * 60),
      x = 0, y = 0, vx = 0, vy = 0, angle = 0, spin = 0, resting = false,
      holder = nil, thrower = nil, nograb = 0, face = 1, aim = 0,
      ammo = settings.magazine, cool = 0, reload = 0,
      kick = 0, flash = 0, age = 0, jitter = 0, hitstop = 0, dip = 0, reload_total = 1,
      bullets = {}, stun = { [0] = 0, [1] = 0 }, stun_dir = { [0] = 1, [1] = 1 },
    }

    -- Visual tilt of a held gun: the aim angle plus recoil, rattle and reload.
    function W.held_angle()
      local s = W.state
      local angle = s.aim - s.kick * 9
      if s.jitter > 0 then angle = angle + (s.jitter % 2 == 0 and 7 or -7) end   -- dry-fire rattle
      if s.reload > 0 then
        local elapsed = s.reload_total - s.reload
        local tilt = math.min(1, elapsed / 9, s.reload / 9)        -- ease in and out over 9 ticks
        angle = angle * (1 - tilt) + spec.reload_tilt * tilt
      end
      return angle
    end

    function W.reload_progress()
      local s = W.state
      if s.reload <= 0 then return nil end
      return 1 - s.reload / s.reload_total
    end

    -- How far the barrels are folded down, in degrees (0 = shut, 90 = fully open).
    -- They swing down as the gun is broken open, stay down while shells go in,
    -- and are slammed shut in the last few ticks.
    function W.hinge_angle()
      local s = W.state
      if s.reload <= 0 or not spec.cell_barrels then return 0 end
      local elapsed = s.reload_total - s.reload
      if elapsed < spec.open_ticks then
        local t = elapsed / spec.open_ticks
        return 90 * (1 - (1 - t) * (1 - t))                  -- fast at first, easing in
      end
      if s.reload <= 6 then return 0 end                      -- shut
      if s.reload <= 10 then return 90 * (s.reload - 6) / 4 end   -- the slam: 90 degrees in 4 ticks
      return 90
    end

    -- Shell-by-shell reload (shotgun): which step is playing and how far along.
    -- Returns "open" | "shell" | "close", 0..1 within the step.
    function W.shell_step()
      local s = W.state
      if s.reload <= 0 or not spec.shell_ticks then return nil end
      local elapsed = s.reload_total - s.reload
      if elapsed < spec.open_ticks then return "open", elapsed / spec.open_ticks end
      if s.reload <= spec.close_ticks then return "close", 1 - s.reload / spec.close_ticks end
      return "shell", ((elapsed - spec.open_ticks) % spec.shell_ticks) / spec.shell_ticks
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
      -- The whole body dips a pixel on each slap, shell and rack.
      local dip = s.dip > 0 and 1 or 0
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

    function W.held_centre(p)
      local pose = W.pose(p)
      return pose.cx, pose.cy, pose.angle
    end

    -- Should the mod draw this player's body itself (and the game hide its own)?
    function W.replaces_body(index, p)
      local s = W.state
      return s.mode == "held" and s.holder == index and p ~= nil and not p.dead
         and ANCHORS[p.sprite] ~= nil
    end

    function W.holds(index) return W.state.mode == "held" and W.state.holder == index end

    local function release(x, y, vx, vy, spin)
      local s = W.state
      s.mode, s.holder = "loose", nil
      s.x, s.y, s.vx, s.vy = x, y, vx, vy
      s.spin, s.resting, s.reload, s.kick, s.jitter, s.aim = spin or 0, false, 0, 0, 0, 0
    end

    local function pick_drop_x(view)
      local room_w = view.room_w
      local rooms = math.max(1, math.floor(view.map_w / room_w + 0.5))
      local room = math.floor(view.cam_x / room_w)
      if settings.drop_anywhere then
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
      s.ammo = settings.magazine
      release(s.tx, y, 0, 0.5, 13)
    end

    local function knock_back(victim, dir)
      local s = W.state
      native.set_velocity(victim.ptr, dir * 3.5, -2.6)
      s.stun[victim.index], s.stun_dir[victim.index] = 26, dir
      fx.ring(victim.x, victim.y - 7, 1, 1, 1, 1.4)
      fx.burst(victim.x, victim.y - 8, 10, 2.2, 10, 1, 1, 1, { gravity = 0.1 })
      native.shake(3 * fx.shake_scale, 0.85)
      sound.play("thud", 1)
    end

    -- Picked up exactly the way rapiers are: duck or slide on it, which in both
    -- cases means holding down and jump together. Running over it does nothing.
    local function wants_pickup(cmd)
      return bit.band(cmd, CMD_DOWN) ~= 0 and bit.band(cmd, CMD_JUMP) ~= 0
    end

    local function tick_loose(players, cmds)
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
            if s.vy > 2.5 then native.shake(1.2 * fx.shake_scale, 0.8) end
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
      elseif not is_solid(s.x, s.y + 4) then
        s.resting = false                    -- the floor went away
      end

      for index = 0, 1 do
        local p = players[index]
        if p and not p.dead and math.abs(p.x - s.x) < 9 and s.y > p.y - 16 and s.y < p.y + 4 then
          if s.thrower ~= nil and s.thrower ~= index and not s.resting then
            knock_back(p, s.vx >= 0 and 1 or -1)
            s.thrower, s.nograb = nil, 30
            s.vx, s.vy, s.spin = -s.vx * 0.3, -2, -s.spin
          elseif s.nograb <= 0 and not p.has_sword and not is_armed(index) and wants_pickup(cmds[index] or 0) then
            s.mode, s.holder, s.thrower = "held", index, nil
            s.face = p.facing ~= 0 and p.facing or 1
            s.kick, s.cool, s.angle, s.spin, s.aim = 0.6, 10, 0, 0, 0
            -- No sparkle: just the game's own pickup ring, pitched down, and the
            -- gun being racked.
            sound.pickup()
            return
          end
        end
      end
    end

    local function fire(p)
      local s = W.state
      local cx, cy, angle = W.held_centre(p)
      local mx, my = rotate(MUZZLE_X, MUZZLE_Y, s.face, s.aim)
      mx, my = cx + mx, cy + my
      local ax, ay = rotate(1, 0, s.face, s.aim)             -- where the barrel points right now
      for _ = 1, spec.pellets do
        local a = s.aim + (spec.spread > 0 and rnd(-spec.spread, spec.spread) or 0)
        local dx, dy = rotate(1, 0, s.face, a)
        local speed = settings.bullet_speed * (spec.pellets > 1 and rnd(0.8, 1.15) or 1)
        s.bullets[#s.bullets + 1] = {
          x = mx, y = my, vx = dx * speed, vy = dy * speed,
          owner = s.holder, life = spec.life + (spec.pellets > 1 and math.random(-4, 4) or 0),
          angle = a, face = s.face, pellet = spec.pellets > 1,
        }
      end
      s.ammo, s.cool, s.kick, s.flash = s.ammo - 1, settings.fire_ticks, spec.kick, 3
      s.flash_x, s.flash_y, s.flash_angle = mx, my, s.aim

      if spec.casing_on_fire then
        local ex, ey = rotate(EJECT_X, EJECT_Y, s.face, angle)
        fx.debris(6, cx + ex, cy + ey, -s.face * rnd(0.6, 1.4) + p.vx * 0.5, rnd(-2.6, -1.6), 70, {
          bounce = 0.45, spin = 25 * s.face,
          on_bounce = function(c) if not c.tinked then c.tinked = true; sound.play("casing", 0.5) end end,
        })
      end
      fx.burst(mx, my, 5 + spec.pellets, 2.4 + spec.kick, 5, 1, 0.84, 0.25, { gravity = 0.02, drag = 0.9 })
      fx.burst(mx, my, 6, 3.2, 4, 1, 1, 1, { gravity = 0, drag = 0.85 })
      fx.ring(mx + ax * 3, my + ay * 3, 1, 0.9, 0.5, 0.5 + spec.kick * 0.3)
      fx.smoke(mx + ax * 2, my + ay * 2, spec.pellets > 1 and 3 or 1)
      native.shake(spec.shake * fx.shake_scale, 0.82)

      -- Recoil pushes the shooter away from where the barrel points. Fired
      -- downward it lifts them: hold the trigger and you briefly fly.
      if ay > 0.3 then
        native.set_velocity(p.ptr, p.vx - ax * spec.recoil, math.min(p.vy, 0) - spec.lift * ay)
      else
        native.add_velocity(p.ptr, -ax * spec.recoil, -ay * spec.recoil)
      end
      sound.play(spec.shot, 1)
    end

    -- Pulling the trigger on an empty gun: it rattles, clicks and coughs smoke.
    -- That is the only "out of ammo" signal; reloading is the player's job.
    local function dry_fire(p)
      local s = W.state
      local cx, cy, angle = W.held_centre(p)
      local mx, my = rotate(MUZZLE_X, MUZZLE_Y, s.face, s.aim)
      local ex, ey = rotate(EJECT_X, EJECT_Y, s.face, angle)
      s.jitter, s.kick, s.cool = 10, 0.4, math.max(12, settings.fire_ticks)
      fx.smoke(cx + mx, cy + my, 2)
      fx.smoke(cx + ex, cy + ey, 1)
      sound.play("dry", 1)
    end

    local function start_reload(p)
      local s = W.state
      if spec.shell_ticks then                             -- open + one step per missing shell + close
        s.reload_total = spec.open_ticks + spec.shell_ticks * (settings.magazine - s.ammo) + spec.close_ticks
      else
        s.reload_total = settings.reload_ticks
      end
      s.reload = s.reload_total
      local cx, cy = W.held_centre(p)
      if spec.casing_on_fire then                          -- the AK drops its magazine
        fx.debris(spec.cell_item, cx, cy + 2, -s.face * 0.3 + p.vx * 0.5, 0.4, 90, { bounce = 0.35, spin = 9 * s.face,
          on_bounce = function(c) if not c.tinked then c.tinked = true; sound.play("mag_out", 0.6) end end })
      else                                                 -- the shotgun kicks out its spent shells
        for i = 1, settings.magazine - s.ammo do
          fx.debris(spec.cell_item, cx, cy - 1, -s.face * (0.8 + i * 0.4) + p.vx * 0.5, -1.8, 80, { bounce = 0.4, spin = 20 * s.face,
            on_bounce = function(c) if not c.tinked then c.tinked = true; sound.play("casing", 0.6) end end })
        end
        fx.smoke(cx, cy - 2, 2)
      end
      sound.play("mag_out", 0.8)
    end

    local function tick_held(players, cmds, pressed, out)
      local s = W.state
      local p = players[s.holder]
      s.kick = s.kick * 0.72
      if s.kick < 0.06 then s.kick = 0 end                -- settle exactly, not almost
      if s.flash > 0 then s.flash = s.flash - 1 end
      if s.cool > 0 then s.cool = s.cool - 1 end
      if s.jitter > 0 then s.jitter = s.jitter - 1 end
      if s.dip > 0 then s.dip = s.dip - 1 end

      if not p or p.dead then                -- holder died: the gun pops out of their hands
        release(s.x, s.y - 2, rnd(-0.8, 0.8), -2.6, 17)
        s.nograb = 15
        return
      end
      if p.facing ~= 0 then s.face = p.facing end
      if p.has_sword then                    -- one weapon at a time
        release(p.x, p.y - 8, -s.face * 1.2, -2, -14 * s.face)
        s.nograb = 40
        return
      end

      local cmd, press = cmds[s.holder] or 0, pressed[s.holder] or 0
      local target = 0
      if bit.band(cmd, CMD_UP) ~= 0 then target = AIM_UP elseif bit.band(cmd, CMD_DOWN) ~= 0 then target = AIM_DOWN end
      if s.aim < target then s.aim = math.min(target, s.aim + AIM_SPEED)
      elseif s.aim > target then s.aim = math.max(target, s.aim - AIM_SPEED) end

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
        local before = 1 - s.reload / s.reload_total
        if bit.band(press, CMD_ATTACK) ~= 0 then            -- attack mid-reload: throw it
          s.thrower, s.nograb = s.holder, 18
          release(cx + s.face * 4, cy - 2, s.face * 4.2 + p.vx, -2.1, 22 * s.face)
          sound.play("throw", 0.9)
          return
        end
        local other = players[1 - s.holder]
        if other and not other.dead and math.abs(other.x - p.x) < 12 and math.abs(other.y - p.y) < 12 then
          s.nograb = 30                      -- touched while reloading: fumble
          release(cx, cy - 2, -s.face * 1.6, -2.6, -16 * s.face)
          sound.play("mag_out", 0.8)
          return
        end
        s.reload = s.reload - 1
        if spec.shell_ticks then
          -- Each shell is pushed home three quarters of the way through its step,
          -- and counts from that moment: an interrupted reload keeps what went in.
          local elapsed = s.reload_total - s.reload
          local into = elapsed - spec.open_ticks
          if into > 0 and s.reload > spec.close_ticks and into % spec.shell_ticks == math.floor(spec.shell_ticks * 0.75) then
            s.ammo = math.min(settings.magazine, s.ammo + 1)
            s.kick, s.dip = 0.4, 5
            sound.play("mag_in", 0.9)
          end
          if s.reload == 6 then                             -- slammed shut, with force
            s.kick, s.dip = 1.6, 6
            native.shake(1.6 * fx.shake_scale, 0.8)
            fx.dust(s.x, s.y, 4)
            sound.play("bolt", 1)
            sound.play("thud", 0.6)
          end
          if s.reload <= 0 then s.cool = 4 end
          return
        end
        local after = 1 - s.reload / s.reload_total
        if before < 0.55 and after >= 0.55 then sound.play("mag_in", 0.9); s.kick, s.dip = 0.5, 5 end
        if before < 0.85 and after >= 0.85 then sound.play("bolt", 0.9); s.kick, s.dip = 1, 5 end
        if s.reload <= 0 then s.ammo, s.cool = settings.magazine, 4 end
        return
      end

      local trigger
      if spec.auto then trigger = bit.band(cmd, CMD_ATTACK) ~= 0 else trigger = bit.band(press, CMD_ATTACK) ~= 0 end
      if bit.band(press, CMD_RELOAD) ~= 0 and s.ammo < settings.magazine then
        start_reload(p)                                   -- reloading is a deliberate action
      elseif s.ammo <= 0 then
        if trigger and s.cool <= 0 then
          dry_fire(p)
        else
          s.age = s.age + 1
          if s.age % 20 == 0 then                         -- an empty barrel keeps smoking
            local mx, my = rotate(MUZZLE_X, MUZZLE_Y, s.face, s.aim)
            fx.smoke(cx + mx, cy + my, 1)
          end
        end
      elseif trigger and s.cool <= 0 then
        fire(p)
      end
    end

    local function bullet_impact(b, nx, ny)
      local back = math.atan2(-b.vy, -b.vx)
      fx.burst(nx, ny, b.pellet and 4 or 12, 3.2, 8, 1, 0.9, 0.5, { from = back - 1.2, to = back + 1.2, gravity = 0.08, bounce = 0.3 })
      if not b.pellet then fx.ring(nx, ny, 1, 1, 1, 0.6); fx.smoke(nx, ny, 1) end
      native.shake(0.8 * fx.shake_scale, 0.8)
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
                local toward = math.atan2(b.vy, b.vx)
                fx.burst(b.x, b.y, 16, 4.2, 18, 1, 0.1, 0.1, { from = toward - 0.7, to = toward + 0.7, gravity = 0.14, bounce = 0.2 })
                native.shake(6 * fx.shake_scale, 0.88)
                native.kill(p)
                native.add_velocity(p.ptr, b.vx * 0.45, -1.4)     -- the body is thrown by the hit
                p.dead = true
                s.hitstop = 4                                      -- freeze a few ticks on a kill
                alive = false
              end
            end
            if alive then
              native.each_loose_thing(function(what, ptr, x, y)
                if alive and math.abs(x - b.x) < 6 and math.abs(y - b.y) < 6 then
                  if what == "sword" then    -- swords get knocked out of the air
                    native.add_velocity(ptr, b.vx * 0.35, 1.2)
                    sound.play("casing", 0.9)
                    alive = false
                  else                       -- corpses get shoved; the bullet carries on
                    native.add_velocity(ptr, b.vx * 0.06, -0.15)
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
    -- Fills `out` with command masks to force for this tick.
    function W.tick(players, cmds, pressed, view, out)
      local s = W.state
      if s.mode == "hidden" then tick_hidden(view)
      elseif s.mode == "warning" then tick_warning(view)
      elseif s.mode == "loose" then tick_loose(players, cmds)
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
    end

    return W
  end

  return { new = new, rotate = rotate }
end
