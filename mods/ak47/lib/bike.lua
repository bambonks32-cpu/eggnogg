-- The sportbike: very fast, low and red. It drops in like the weapons. Jump
-- into its seat to get on (empty-handed, or holding the G-17), like dropping
-- into the tank's hatch; down + jump gets off. Left / right ride, jump jumps, jump again in the air is a double jump
-- with a full backflip. Land the flip badly and the rider is thrown off. At
-- speed it runs people down. The rider is exposed: shots and blasts hit them.
-- With the G-17 in hand: up / down aim, attack fires, the reload key reloads.
-- The tail light leaves a long red streak. lib/draw.lua draws it from
-- assets/bike.png.

return function(native, fx, sound, is_solid, lib)
  local bit = native.bit
  local CMD_ATTACK, CMD_JUMP, CMD_RIGHT, CMD_LEFT, CMD_DOWN, CMD_UP = 0x01, 0x02, 0x04, 0x08, 0x10, 0x20
  local CMD_RELOAD = 0x100

  -- Shape, from the point under the middle of the bike on the ground, facing
  -- right. The sprite's centre is CENTRE pixels above that point.
  local CENTRE = 15
  local REAR_X, FRONT_X = -14.5, 16.5       -- wheel axles, from the centre
  local AXLE_Y = 8.5                        -- axles below the centre
  local NOSE, TAIL, HEIGHT = 19, -23, 20    -- reach in front, behind, and height
  -- The motor's sound: which grains play from which speed, and how loud.
  local ENGINE_TICKS = 12                 -- must match art/ak47/make_sounds.py
  local ENGINE = {
    { name = "idle", from = 0, volume = 0.22 }, { name = "low", from = 0.6, volume = 0.24 },
    { name = "mid", from = 1.8, volume = 0.26 }, { name = "high", from = 3.2, volume = 0.28 },
  }
  local TAIL_LIGHT = { -22.5, 3.5 }         -- in sprite coordinates from the centre

  local GRAVITY, MAX_FALL = 0.18, 7
  local ACCEL, BRAKE, MAX_SPEED, AIR_ACCEL = 0.13, 0.28, 4.2, 0.04
  local JUMP, DOUBLE_JUMP, FLIP_TICKS = 4.3, 3.9, 34
  local TRAIL = 30                          -- tail light positions kept for the streak

  local function rnd(a, b) return a + math.random() * (b - a) end
  local function ease(t) t = math.max(0, math.min(1, t)) return t * t * (3 - 2 * t) end

  local function new(settings, is_armed, find_g17)
    local B = { kind = "bike", spec = { label = "BIKE", bike = true }, cfg = settings, rotate = lib.rotate }
    local s = {
      mode = "hidden", timer = 0, x = 0, y = 0, vx = 0, vy = 0, face = 1, grounded = false,
      angle = 0, pitch = 0, flip = 0, jumps = 0, rider = nil, holder = nil, gun = nil,
      sf = 0, sfv = 0, sr = 0, srv = 0,      -- suspension: front fork and rear shock (pixels compressed)
      spin = 0, hum = 0, age = 0, aim = 0, nomount = 0, tumble = 0, trail = {},
      ammo = 1, reload = 0, bullets = {}, hitstop = 0, crash = 0,
    }
    B.state = s
    local players = {}

    function B.holds(index) return s.rider == index end
    function B.replaces_body(index) return s.rider == index end

    -- A point in the sprite's frame (x forward, y down, from its centre) -> world.
    local function to_world(lx, ly)
      local wx, wy = lib.rotate(lx, ly, s.face, s.angle)
      return s.x + wx, s.y - CENTRE + wy
    end
    B.to_world = to_world

    -- ------------------------------------------------------------ dropping in
    local function pick_drop_x(view)
      local room_w = view.room_w
      local rooms = math.max(1, math.floor(view.map_w / room_w + 0.5))
      local room = math.floor(view.cam_x / room_w)
      if settings.drop_anywhere then room = math.random(0, rooms - 1) end   -- else the room being played
      room = math.max(0, math.min(rooms - 1, room))
      return room * room_w + math.random(50, room_w - 50)
    end
    local function reset()
      s.vx, s.vy, s.angle, s.pitch, s.flip, s.jumps, s.rider, s.holder, s.gun = 0, 0, 0, 0, 0, 0, nil, nil, nil
      s.sf, s.sfv, s.sr, s.srv, s.tumble, s.trail, s.crash = 0, 0, 0, 0, 0, {}, 0
    end
    function B.drop(view) reset(); s.mode, s.timer, s.tx = "warning", 120, pick_drop_x(view) end
    function B.force_drop(x) reset(); s.mode, s.timer, s.tx = "warning", 90, x end

    -- ------------------------------------------------------------ ground
    local function solid(x, y) return lib.solid_any(x, y) end

    -- First solid pixel at column x between `from` and `from + depth`.
    local function ground_at(x, from, depth)
      for y = from, from + depth do
        if solid(x, y) then return y end
      end
      return nil
    end

    local function wheels_x()
      return s.x + s.face * REAR_X, s.x + s.face * FRONT_X
    end

    -- ------------------------------------------------------------ the rider
    local function rider_player() return s.rider ~= nil and players[s.rider] or nil end

    local function let_go(throw_vx, throw_vy, sound_name)
      local index = s.rider
      local p = rider_player()
      local g = s.gun
      s.rider, s.holder, s.gun, s.nomount = nil, nil, nil, 40
      if p and not p.dead then
        p.x, p.y = s.x, s.y - 8
        native.set_position(p.ptr, p.x, p.y)
        native.set_velocity(p.ptr, throw_vx, throw_vy)
        if g then g.stop_riding() end
      elseif g then
        g.drop_from_ride(s.x, s.y - 12, rnd(-1, 1), -2)
      end
      if sound_name then sound.play(sound_name, 0.8) end
      return index
    end

    local function get_on(index, p)
      s.rider, s.holder, s.seat_x = index, index, nil
      s.gun = find_g17 and find_g17(index) or nil
      if s.gun then s.gun.start_riding() end
      s.sr, s.sf = 2, 1.5                        -- the bike sinks under the rider
      s.hum, s.aim = 6, 0
      fx.dust(s.x, s.y, 6)
      sound.play("bike_rev", 0.6)
    end

    -- Thrown off: a botched landing or a crash.
    local function bail(why)
      local vx = s.vx * 0.9 + s.face * 1.2
      let_go(vx, -3.6, "bike_crash")
      s.tumble = 40
      native.shake(5 * fx.shake_scale, 0.86)
      fx.burst(s.x, s.y - 6, 18, 3.5, 12, 1, 0.9, 0.4, { gravity = 0.12, bounce = 0.3 })
      fx.dust(s.x, s.y, 12)
      lib.request_freeze(4)
    end

    -- ------------------------------------------------------------ hitting things
    local function run_over(p)
      native.kill(p)
      p.dead = true
      native.add_velocity(p.ptr, s.vx * 1.3, -3)
      fx.burst(p.x, p.y - 6, 22, 3.5, 18, 0.85, 0.05, 0.05, { gravity = 0.18, bounce = 0.2 })
      native.shake(5 * fx.shake_scale, 0.86)
      sound.play("tank_crush", 0.8)
      lib.request_freeze(6)
      s.vx = s.vx * 0.75
      s.sf = s.sf + 2
    end

    -- Blasts toss the bike.
    function B.solid_at() return false end
    function B.bullet_hit() return nil end
    function B.blast(x, y)
      if s.mode ~= "active" then return end
      local dx = s.x - x
      local dist = math.sqrt(dx * dx + (s.y - 8 - y) ^ 2)
      if dist < 60 then
        s.vx = s.vx + (dx >= 0 and 1 or -1) * 2.5
        s.vy, s.grounded = -3.5, false
        s.tumble = math.max(s.tumble, 20)
      end
    end

    -- ------------------------------------------------------------ per tick
    local function suspension()
      -- Two springs: a front fork and a rear shock. In the air the wheels droop;
      -- on the ground the body settles and bounces.
      local rest = s.grounded and 0 or -1.5
      s.sfv = s.sfv * 0.74 + (rest - s.sf) * 0.22
      s.srv = s.srv * 0.74 + (rest - s.sr) * 0.22
      s.sf = math.max(-2, math.min(4, s.sf + s.sfv))
      s.sr = math.max(-2, math.min(4, s.sr + s.srv))
    end

    local function land(impact)
      s.grounded, s.vy, s.jumps = true, 0, 0
      local tilt = ((s.angle % 360) + 360) % 360
      local off = math.min(tilt, 360 - tilt)
      if s.rider ~= nil and off > 55 then
        bail("landing")                           -- botched the flip
      elseif off > 30 then
        s.crash = 10
      end
      s.angle, s.flip, s.pitch = 0, 0, 0
      -- the shocks take it: the rear first if it came down nose up
      s.srv = s.srv + impact * 0.8
      s.sfv = s.sfv + impact * 0.6
      fx.dust(s.x - 14, s.y, 4 + math.floor(impact * 2))
      fx.dust(s.x + 14, s.y, 4 + math.floor(impact * 2))
      if impact > 3.5 then
        native.shake(3 * fx.shake_scale, 0.85)
        fx.burst(s.x, s.y, 10, 3, 8, 1, 0.9, 0.5, { gravity = 0.15, from = math.pi, to = 2 * math.pi })
        lib.request_freeze(2)
      end
      sound.play("bike_land", math.min(0.8, 0.3 + impact / 8))
    end

    local function physics(cmd, press)
      local dir = 0
      if s.rider ~= nil then
        dir = (bit.band(cmd, CMD_RIGHT) ~= 0 and 1 or 0) - (bit.band(cmd, CMD_LEFT) ~= 0 and 1 or 0)
      end
      local accel = 0
      if s.grounded then
        if dir ~= 0 and dir ~= s.face then
          if math.abs(s.vx) < 0.6 then
            s.face = dir                           -- swing round
            s.sfv = s.sfv + 1
            sound.play("bike_skid", 0.3)
          else
            s.vx = s.vx - (s.vx > 0 and 1 or -1) * BRAKE
            s.sfv = s.sfv + 0.4                    -- braking dives the front
            if s.age % 2 == 0 then
              local rx = select(1, wheels_x())
              fx.burst(rx, s.y, 2, 2, 6, 1, 0.85, 0.4, { gravity = 0.1 })
              fx.dust(rx, s.y, 1)
            end
            if s.age % 12 == 0 then sound.play("bike_skid", 0.4) end
          end
        elseif dir ~= 0 then
          local before = math.abs(s.vx)
          s.vx = math.max(-MAX_SPEED, math.min(MAX_SPEED, s.vx + dir * ACCEL))
          accel = math.abs(s.vx) - before
          s.srv = s.srv + accel * 2.5              -- accelerating squats the rear
          if before < 0.8 and math.abs(s.vx) >= 0.8 then sound.play("bike_rev", 0.45) end
          if s.age % 3 == 0 then fx.dust(select(1, wheels_x()), s.y, 1) end
        else
          s.vx = s.vx * 0.985
          if math.abs(s.vx) < 0.03 then s.vx = 0 end
        end
      elseif dir ~= 0 then
        s.vx = math.max(-MAX_SPEED, math.min(MAX_SPEED, s.vx + dir * AIR_ACCEL))
      end

      -- Jump, and the double jump with a backflip.
      if s.rider ~= nil and bit.band(press, CMD_JUMP) ~= 0 and bit.band(cmd, CMD_DOWN) == 0 then
        if s.grounded then
          s.vy, s.grounded, s.jumps = -JUMP, false, 1
          s.srv, s.sfv = s.srv - 1.5, s.sfv - 2
          fx.dust(s.x - 14, s.y, 8)
          fx.dust(s.x + 14, s.y, 5)
          sound.play("bike_jump", 0.6)
        elseif s.jumps < 2 then
          s.vy, s.jumps, s.flip = -DOUBLE_JUMP, 2, FLIP_TICKS
          for _ = 1, 3 do fx.ring(s.x, s.y - 4, 0.47, 0.94, 1, 1.4) end
          fx.burst(s.x, s.y - 4, 14, 3, 10, 0.47, 0.94, 1, { gravity = 0.05 })
          sound.play("bike_flip", 0.7)
          sound.play("bike_jump", 0.5)
        end
      end

      -- Falling, flipping and landing.
      local rx, fx_x = wheels_x()
      if not s.grounded then
        s.vy = math.min(s.vy + GRAVITY, MAX_FALL)
        if s.flip > 0 then
          s.flip = s.flip - 1
          s.angle = -360 * ease(1 - s.flip / FLIP_TICKS)
        elseif s.tumble > 0 then
          s.angle = s.angle - 9 * s.face
        else
          local want = math.max(-18, math.min(22, s.vy * 4))   -- nose up rising, down falling
          s.pitch = s.pitch + (want - s.pitch) * 0.15
          s.angle = s.pitch
        end
        if s.vy < 0 and solid(s.x, s.y + s.vy - HEIGHT) then s.vy = 0.5 end
        local ny = s.y + s.vy
        local gr, gf = ground_at(rx, math.floor(s.y), math.ceil(s.vy) + 2), ground_at(fx_x, math.floor(s.y), math.ceil(s.vy) + 2)
        local g = gr and gf and math.min(gr, gf) or gr or gf
        if s.vy > 0 and g and ny >= g then
          local impact = s.vy
          s.y = g
          land(impact)
        else
          s.y = ny
        end
      else
        -- Riding along: stay on the ground, fall off ledges, hop small lips.
        local gr = ground_at(rx, math.floor(s.y) - 6, 10)
        local gf = ground_at(fx_x, math.floor(s.y) - 6, 10)
        local g = gr and gf and math.min(gr, gf) or gr or gf
        if not g then
          s.grounded, s.vy, s.jumps = false, 0, 1
        else
          s.y = g
        end
        s.pitch, s.angle = 0, 0
      end

      -- Walls: stop, and crash if it was fast.
      if s.vx ~= 0 then
        local d = s.vx > 0 and 1 or -1
        local reach = (d == s.face) and NOSE or -TAIL
        local nx = s.x + s.vx
        local hit = solid(nx + d * reach, s.y - 5) or solid(nx + d * reach, s.y - 14)
        if hit then
          if math.abs(s.vx) > 2.6 and s.rider ~= nil then
            bail("wall")
          elseif math.abs(s.vx) > 1 then
            fx.burst(nx + d * reach, s.y - 8, 6, 2, 8, 1, 0.9, 0.5, { gravity = 0.1 })
            sound.play("bike_land", 0.5)
          end
          s.vx = -s.vx * 0.25
        else
          s.x = nx
        end
      end
      s.spin = s.spin + s.vx * s.face * 0.25
      if s.tumble > 0 then s.tumble = s.tumble - 1 end
      if s.crash > 0 then s.crash = s.crash - 1 end
    end

    local function tick_active(cmds, pressed, out)
      s.age = s.age + 1
      if s.nomount > 0 then s.nomount = s.nomount - 1 end
      local cmd, press = 0, 0
      local p = rider_player()
      if s.rider ~= nil and (not p or p.dead) then
        let_go(0, 0, nil)                          -- shot off the bike
        p = nil
      end
      if p then
        cmd, press = cmds[s.rider] or 0, pressed[s.rider] or 0
        out[s.rider] = 0                           -- the game gets no input from the rider
        if bit.band(cmd, CMD_DOWN) ~= 0 and bit.band(press, CMD_JUMP) ~= 0 and s.grounded then
          let_go(s.vx * 0.6, -3, "bike_land")       -- step off
          p = nil
          cmd, press = 0, 0
        end
      end

      physics(cmd, press)
      suspension()

      -- Keep the (hidden) rider on the seat, where shots and swords can reach them.
      p = rider_player()
      if p then
        -- Where the game would not let the rider go (a room they may not enter
        -- yet), the bike stops too.
        if s.seat_x and math.abs(p.x - s.seat_x) > 0.5 then
          s.x, s.vx = s.x + (p.x - s.seat_x), 0
        end
        local sx, sy = to_world(-5, 4)
        s.seat_x = sx
        native.set_position(p.ptr, sx, sy + 4)
        native.set_velocity(p.ptr, 0, 0)
        -- the G-17, out in front over the cowl
        if s.gun then
          local target = 0
          if bit.band(cmd, CMD_UP) ~= 0 then target = -40 elseif bit.band(cmd, CMD_DOWN) ~= 0 then target = 30 end
          s.aim = s.aim < target and math.min(target, s.aim + 8) or math.max(target, s.aim - 8)
          local hx, hy = to_world(3, -3 + (s.sf + s.sr) / 2)
          local gx, gy = lib.rotate(3.5, -0.5, s.face, s.aim + s.angle)
          s.gun.ride_tick(p, cmd, press, hx + gx, hy + gy, s.aim + s.angle, s.face)
        end
      end

      -- Getting on: drop into the seat from above, like into the tank's hatch.
      if s.rider == nil and s.nomount <= 0 and s.tumble <= 0 then
        local seat_x, seat_y = to_world(-3, 2)
        for index = 0, 1 do
          local q = players[index]
          if q and not q.dead and q.vy > 0.4 and not q.has_sword
             and math.abs(q.x - seat_x) < 7 and q.y >= seat_y - 4 and q.y <= seat_y + 6 then
            local g = find_g17 and find_g17(index)
            if not is_armed(index) or (g and g.holds(index)) then
              get_on(index, q)
              break
            end
          end
        end
      end

      -- Running people down.
      if s.grounded and math.abs(s.vx) > 2.2 then
        local d = s.vx > 0 and 1 or -1
        for index = 0, 1 do
          local q = players[index]
          if q and not q.dead and index ~= s.rider and (q.x - s.x) * d > -6 and (q.x - s.x) * d < 22
             and q.y > s.y - HEIGHT and q.y - 15 < s.y then
            run_over(q)
          end
        end
      end

      -- The tail light's streak.
      local lx, ly = to_world(TAIL_LIGHT[1], TAIL_LIGHT[2] + s.sr)
      table.insert(s.trail, 1, { lx, ly })
      if #s.trail > TRAIL then s.trail[#s.trail] = nil end

      -- The motor: a soft hum at rest that rises to a turbine with speed. It is
      -- a stream of overlapping grains, one every ENGINE_TICKS, each twice that
      -- long and faded in and out so that two together hold a steady level
      -- (art/ak47/make_sounds.py); a change of speed fades into the next one.
      if p then
        s.hum = s.hum - 1
        if s.hum <= 0 then
          s.hum = ENGINE_TICKS
          local speed = math.abs(s.vx)
          if not s.grounded and bit.band(cmds[s.rider] or 0, CMD_RIGHT + CMD_LEFT) ~= 0 then speed = MAX_SPEED end
          local tier = ENGINE[1]
          for i = #ENGINE, 1, -1 do
            if speed >= ENGINE[i].from then tier = ENGINE[i] break end
          end
          s.take = (s.take or 0) % 3 + 1
          sound.play("bike_" .. tier.name .. s.take, tier.volume)
        end
      end

      if s.y > 2000 then                            -- fell out of the world
        if s.rider ~= nil then let_go(0, 0, nil) end
        s.mode = "hidden"
      end
    end

    local function tick_warning(view)
      if s.timer == 120 or s.timer == 60 then sound.play("warn", 0.35) end
      s.timer = s.timer - 1
      if s.timer > 0 and s.ty then return end
      -- Same as the tank: onto a real floor inside the map, near the players.
      local view_top = view.cam_y - view.cam_h / 2
      local x, floor, top = lib.find_landing(s.tx, 22, HEIGHT + 4, view)
      if not x then x, floor, top = s.tx, view.cam_y, view_top end
      s.tx, s.ty = x, math.min(floor - 1, math.max(top + HEIGHT + 2, view_top))
      if s.timer > 0 then
        s.ty = math.max(s.ty - HEIGHT - 4, view_top + 10)
        return
      end
      s.mode, s.x, s.y, s.vy, s.grounded, s.face = "active", s.tx, s.ty, 1, false, math.random() < 0.5 and -1 or 1
      s.ty = nil
    end

    function B.tick(ps, cmds, pressed, view, out)
      players = ps
      if s.mode == "warning" then tick_warning(view)
      elseif s.mode == "active" then tick_active(cmds, pressed, out)
      end
    end

    return B
  end

  return { new = new }
end
