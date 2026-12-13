-- Basketball on the AK Court map (maps/ak_court). One-on-one, first to the
-- map's score target (the game's own score mode draws the score and ends the
-- match). lib/draw_court.lua draws all of it from B.state.
--
-- Controls, all on keys the players already use:
--   * Touch a loose ball to grab it.
--   * Tap the dribble key (L for player 1) for each bounce while you move.
--     Without dribbling you get two steps; a third is a TRAVEL. Jumping and
--     landing with the ball is a TRAVEL. Let the dribble die (no tap for a
--     moment) and you may not start again: DOUBLE DRIBBLE.
--   * Hold attack to wind up a shot: a meter fills and falls back; let go in
--     the green band for a perfect arc (a swish). From beyond the line on the
--     floor a basket is worth 3, else 2.
--   * Jump at your hoop with the ball and press attack near the rim: DUNK.
--   * Without the ball, attack swipes: knock away a low dribble, or a ball held
--     with your back to the defender. Jump into a shot on its way up: BLOCK.
--   * Swipe a player while they are shooting: FOUL, free throws (2, or 3 on a
--     three-pointer; 1 more if the shot went in anyway: AND ONE).
-- The fighting is off on the court: attack never punches or kicks there.

return function(native, fx, sound, is_solid, world)
  local bit = native.bit
  local CMD_ATTACK = 0x01
  local CMD_DRIBBLE = 0x200        -- the dribble key (main.lua: L for player 1)
  local BOUNCE_TICKS, BOUNCE_TICKS_RUN = 18, 13
  local DRIBBLE_ALIVE = 40         -- ticks after a bounce to tap again before the dribble ends
  local ROOM_W = 528

  -- Court geometry, from the hoop's rim centre (side: +1 when the backboard
  -- is to the right of the rim).
  local RIM_HEIGHT = 36            -- rim above the floor
  local RIM_HALF = 7               -- rim radius
  local BOARD_GAP = 8              -- rim centre to the backboard's face
  local BOARD_UP, BOARD_DOWN = 24, 3
  local HOOP_IN = 52               -- rim centre from the court's wall
  local THREE = 140                -- the three-point line, from the rim centre
  local FREE_THROW = 84            -- the free-throw line

  -- The ball.
  local R = 3.5
  local G = 0.16
  local FLOOR_BOUNCE, WALL_BOUNCE, RIM_BOUNCE, BOARD_BOUNCE = 0.72, 0.55, 0.45, 0.55

  -- Shooting meter: it rises for METER_TICKS, falls back, and so on.
  local METER_TICKS = 40
  local SWEET, SWEET_HALF = 0.84, 0.055
  local STEPS_ALLOWED = 26         -- pixels a holder may walk without dribbling (two steps)

  local rnd = world.rnd
  local sign = world.sign

  local B = {}
  local s
  local players, tick = {}, 0

  local function clear()
    s = {
      active = false, court = nil, hoops = {}, target = {}, ball = nil, holder = nil, hs = nil,
      swipe = { [0] = 0, [1] = 0 }, swipe_cool = { [0] = 0, [1] = 0 }, pickup_cool = { [0] = 0, [1] = 0 },
      shooting_until = { [0] = -1, [1] = -1 }, banners = {}, popups = {}, ft = nil, dunk = nil,
      pending = {}, hint_ticks = 0, tipoff = 60, game_over = false, keys = {},
      lock = { [0] = false, [1] = false },
      streak = { [0] = 0, [1] = 0 }, fire = nil, last_frame = { [0] = 0, [1] = 0 },
    }
    B.state = s
  end
  clear()

  local function colour(index) return world.player_colour(index, true) end

  local function after(ticks, fn) s.pending[#s.pending + 1] = { at = tick + ticks, fn = fn } end

  -- Words across the screen (lib/draw_court.lua animates them).
  local function banner(text, r, g, b, big)
    s.banners[#s.banners + 1] = { text = text, r = r or 1, g = g or 1, b = b or 1, big = big, t = 0 }
    if #s.banners > 3 then table.remove(s.banners, 1) end
  end
  -- Small words that rise from a point in the world.
  local function popup(text, x, y, r, g, b)
    s.popups[#s.popups + 1] = { text = text, x = x, y = y, r = r or 1, g = g or 1, b = b or 1, t = 0 }
  end

  local function confetti(x, y, count, index)
    for _ = 1, count do
      local r, g, b = 1, 1, 1
      if index and math.random() < 0.7 then r, g, b = colour(index) end
      if math.random() < 0.25 then r, g, b = 1, 0.85, 0.3 end
      fx.pixel(x, y, rnd(-2.2, 2.2), rnd(-3.6, -1.2), math.random(40, 90), r, g, b,
        { gravity = 0.07, drag = 0.97, size = math.random(1, 2), bounce = 0.3 })
    end
  end

  -- ------------------------------------------------------------ the court
  -- The AK Court: three rooms, a score target, and walls at both ends of the
  -- middle room. Anything else is not a court.
  local function find_court(view)
    if native.score_target() <= 0 then return nil end
    local rooms = math.floor(view.map_w / ROOM_W + 0.5)
    if rooms ~= 3 then return nil end
    local left, right, mid = ROOM_W, 2 * ROOM_W, 1.5 * ROOM_W     -- the middle room
    local floor
    for y = 20, view.map_h - 1 do
      if is_solid(mid, y) then floor = y break end
    end
    if not floor then return nil end
    local wall_l = is_solid(left + 8, floor - 40) and not is_solid(left + 24, floor - 40)
    local wall_r = is_solid(right - 8, floor - 40) and not is_solid(right - 24, floor - 40)
    if not (wall_l and wall_r) then return nil end
    return { left = left, right = right, mid = mid, floor = floor, inner_l = left + 16, inner_r = right - 16 }
  end

  local function new_hoop(cx, side, attacker)
    return { cx = cx, y = 0, side = side, attacker = attacker, bend = 0, bend_v = 0, wob = 0, wob_v = 0,
             shake = 0, glow = 0, net = {} }
  end

  -- The net: 5 strings hanging from the rim, 4 knots each, on springs.
  local function net_rest(h, k, j)
    local fxp = h.cx - h.side * RIM_HALF
    local bxp = h.cx + h.side * RIM_HALF
    local t = k / 4
    local x = fxp + (bxp - fxp) * t
    x = x + (h.cx - x) * (j * 0.13)                     -- it narrows toward the bottom
    return x, h.y + 1 + j * 3 + (k == 0 and h.bend * (1 - j * 0.15) or 0)
  end

  local function reset_net(h)
    h.net = {}
    for k = 0, 4 do
      for j = 1, 4 do
        local x, y = net_rest(h, k, j)
        h.net[#h.net + 1] = { k = k, j = j, x = x, y = y, vx = 0, vy = 0 }
      end
    end
  end

  local function setup(view)
    local c = find_court(view)
    if not c then s.active = false return end
    s.active, s.court = true, c
    -- Each player shoots at the hoop at the far end from where they start.
    local p0, p1 = players[0], players[1]
    local zero_left = not (p0 and p1) or p0.x <= p1.x
    s.hoops[1] = new_hoop(c.inner_l + HOOP_IN - 16, -1, zero_left and 1 or 0)
    s.hoops[2] = new_hoop(c.inner_r - HOOP_IN + 16, 1, zero_left and 0 or 1)
    for i = 1, 2 do
      s.hoops[i].y = c.floor - RIM_HEIGHT
      reset_net(s.hoops[i])
      s.target[s.hoops[i].attacker] = s.hoops[i]
    end
    s.ball = { x = c.mid, y = c.floor - 30, vx = 0, vy = 0, spin = 0, squash = 0, trail = {}, rest = false, hidden = true }
    s.keys = {
      [0] = (mod.input.get("dribble_p1") or "L"):upper(),
      [1] = (mod.input.get("reload_p2") or "/"):upper(),
    }
    s.hint_ticks = 60 * 5
  end

  -- ------------------------------------------------------------ possession
  local function face_of(p) return p.facing ~= 0 and p.facing or 1 end
  local function grounded(p) return is_solid(p.x, p.y + 2) end
  local function hand(p) return p.x + face_of(p) * 5, p.y - 8 end

  local function give(index, why)
    local p = players[index]
    if not p then return end
    s.holder = index
    s.hs = { mode = "hold", phase = 0, gathered = false, dist = 0, last_x = p.x, air = false,
             was_grounded = grounded(p), meter = 0, t = 0, hinted = false }
    s.ball.hidden, s.ball.rest, s.ball.shot = false, false, nil
    s.ball.x, s.ball.y = hand(p)
    local trail = s.ball.trail
    for k = #trail, 1, -1 do trail[k] = nil end
    if why == "inbound" then
      fx.burst(s.ball.x, s.ball.y, 10, 1.6, 12, 1, 0.6, 0.2, { gravity = 0.02 })
      fx.ring(s.ball.x, s.ball.y, 1, 0.7, 0.3, 0.9)
    end
    sound.play("bb_catch", 0.6)
  end

  local function loose(vx, vy)
    local b = s.ball
    s.holder, s.hs = nil, nil
    b.vx, b.vy, b.rest = vx, vy, false
  end

  -- A whistle: the ball is taken off `from` and goes to the other player.
  local function violation(from, title)
    sound.play("bb_whistle", 0.9)
    banner(title, 1, 0.35, 0.3, true)
    local p = players[from]
    if s.holder == from and p then loose(face_of(p) * 0.8, -2.5) end
    s.pickup_cool[from] = 60
    s.pickup_cool[1 - from] = 60
    s.dead = true
    after(55, function()
      if s.ft then return end              -- free throws were called meanwhile; they hand the ball out
      s.dead = false
      give(1 - from, "inbound")
    end)
  end

  -- ------------------------------------------------------------ scoring
  local function score(h, points, how)
    local who = h.attacker
    local r, g, b = colour(who)
    native.add_score(who, points)
    h.glow = 40
    if points > 1 then                                -- (a free throw gets the popup alone)
      banner(how == "dunk" and "DUNK!" or how == "swish" and "SWISH!" or points == 3 and "THREE!" or "BUCKET!", r, g, b, true)
    end
    popup("+" .. points, h.cx, h.y - 10, r, g, b)
    confetti(h.cx, h.y + 4, how == "dunk" and 70 or (points * 14 + 8), who)
    native.shake((how == "dunk" and 9 or 3 + points) * fx.shake_scale, 0.86)
    sound.play("bb_cheer", points == 1 and 0.5 or (points == 3 and 1 or 0.8))
    if how == "dunk" then
      world.request_freeze(8)
      fx.flash(0.25)
    elseif points == 3 then
      world.request_freeze(4)
    end
    -- Three baskets in a row and the ball is on fire, until the other one scores.
    s.streak[who], s.streak[1 - who] = s.streak[who] + 1, 0
    if s.fire ~= nil and s.fire ~= who then s.fire = nil end
    if s.streak[who] == 3 and s.fire == nil then
      s.fire = who
      after(40, function() banner("ON FIRE!", 1, 0.55, 0.15, true) sound.play("bb_cheer", 1) end)
    end
    local s0, s1 = native.scores()
    local target = native.score_target()
    if (who == 0 and s0 or s1) >= target then
      s.game_over = true
      after(30, function() banner("GAME!", r, g, b, true) sound.play("bb_buzzer", 1) end)
    end
  end

  -- After a made basket the other player brings it back, unless free throws follow.
  local function next_possession(conceded)
    s.dead = true
    after(70, function()
      if s.ft then return end
      s.dead = false
      if not s.game_over then give(conceded, "inbound") end
    end)
  end

  -- ------------------------------------------------------------ free throws
  local function free_throws(shooter, count, title)
    if s.holder ~= nil then loose(0, -1) end
    s.ball.shot = nil
    s.ft = { shooter = shooter, left = count, total = count, phase = "setup", made_last = false, wait = 0 }
    s.dead = true
    banner(title or "FOUL!", 1, 0.85, 0.3, true)
    sound.play("bb_whistle", 0.9)
    after(60, function()
      local h = s.target[shooter]
      local p, d = players[shooter], players[1 - shooter]
      if not (h and p and d) then s.ft, s.dead = nil, false return end
      local fx_ = h.cx - h.side * FREE_THROW
      local dx_ = math.max(s.court.inner_l + 12, math.min(s.court.inner_r - 12, fx_ - h.side * 60))
      native.teleport(p.ptr, fx_, s.court.floor)
      native.set_velocity(p.ptr, 0, 0)
      native.teleport(d.ptr, dx_, s.court.floor)
      native.set_velocity(d.ptr, 0, 0)
      p.x, p.y, d.x, d.y = fx_, s.court.floor, dx_, s.court.floor
      fx.dust(fx_, s.court.floor, 6)
      fx.dust(dx_, s.court.floor, 6)
      s.ft.phase = "shoot"
      s.dead = false
      give(shooter)
      s.hs.gathered = true                 -- no dribbling at the line
    end)
  end

  -- A fouled shot has ended (in, out, or rebounded): the ball is dead at once,
  -- nobody can pick it up, and the free throws follow.
  local function fouled_shot_over(shooter, count, title, delay)
    if s.holder ~= nil then loose(s.ball.vx, s.ball.vy) end
    s.ball.shot = nil
    s.dead = true
    after(delay, function() free_throws(shooter, count, title) end)
  end

  -- ------------------------------------------------------------ shooting
  local function shoot(i, meter, from_x, from_y)
    local p = players[i]
    local h = s.target[i]
    local b = s.ball
    local dx = h.cx - from_x
    local top = math.min(from_y, h.y) - (16 + 0.11 * math.abs(dx))
    local vy0 = -math.sqrt(2 * G * (from_y - top))
    local t_up = -vy0 / G
    local t_down = math.sqrt(2 * math.max(1, h.y - 2 - top) / G)
    local vx = dx / (t_up + t_down)
    local err = meter - SWEET
    local perfect = math.abs(err) <= SWEET_HALF
    if not perfect then
      vx = vx * (1 + err * 0.42 + rnd(-0.015, 0.015))
      vy0 = vy0 * (1 + err * 0.1)
    end
    local points = s.ft and 1 or (math.abs(p.x - h.cx) >= THREE and 3 or 2)
    s.holder, s.hs = nil, nil
    b.x, b.y, b.vx, b.vy, b.rest = from_x, from_y, vx, vy0, false
    b.shot = { shooter = i, points = points, hoop = h, touched = false, perfect = perfect, age = 0, ft = s.ft ~= nil,
               fouled = false }
    s.pickup_cool[i] = 14
    s.shooting_until[i] = tick + 22
    sound.play("bb_shoot", 0.7)
    if perfect then
      sound.play("bb_perfect", 0.6)
      fx.sparkle(from_x, from_y, 1, 1, 0.6)
    end
    if s.ft then
      s.ft.phase = "wait"
      s.ft.left = s.ft.left - 1
      if s.ft.left <= 0 then                -- the last one: play is live again on the release
        s.ft.last_released = true
      end
    end
  end

  -- ------------------------------------------------------------ dunk
  local function try_dunk(i, p)
    local h = s.target[i]
    if grounded(p) then return false end
    if math.abs(p.x - h.cx) > 26 then return false end
    if p.y - 21 > h.y + 8 then return false end
    s.dunk = { index = i, t = 0, hoop = h, from_x = p.x, from_y = p.y }
    s.holder, s.hs = nil, nil
    s.ball.shot = { shooter = i, points = 2, hoop = h, touched = true, dunk = true, age = 0 }
    s.ball.hidden = false
    return true
  end

  local function tick_dunk(out)
    local d = s.dunk
    local p = players[d.index]
    local h = d.hoop
    d.t = d.t + 1
    out[d.index] = 0
    if not p or p.dead then s.dunk = nil return end
    local hang_x, hang_y = h.cx - h.side * 3, h.y + 20
    if d.t <= 6 then                                   -- reach up to the rim
      local t = d.t / 6
      native.set_position(p.ptr, d.from_x + (hang_x - d.from_x) * t, d.from_y + (hang_y - d.from_y) * t)
      native.set_velocity(p.ptr, 0, 0)
      s.ball.x, s.ball.y = p.x + (h.cx - p.x) * t, (p.y - 20) + (h.y - 6 - (p.y - 20)) * t
      s.ball.vx, s.ball.vy = 0, 0
    elseif d.t == 7 then                               -- slam
      s.ball.x, s.ball.y, s.ball.vx, s.ball.vy = h.cx, h.y - 5, 0, 5.5
      h.bend_v, h.shake = 3.5, 10
      sound.play("bb_dunk", 1)
      sound.play("bb_rim", 0.9)
      for _ = 1, 16 do
        fx.pixel(h.cx + rnd(-7, 7), h.y, rnd(-2.5, 2.5), rnd(-2.5, 0.5), math.random(10, 22), 1, rnd(0.6, 0.9), 0.3,
          { gravity = 0.12, size = 1 })
      end
      fx.ring(h.cx, h.y, 1, 0.8, 0.4, 2.4)
    end
    if d.t > 6 and d.t <= 34 then                      -- hang on the rim
      native.set_position(p.ptr, hang_x, hang_y + math.max(0, h.bend))
      native.set_velocity(p.ptr, 0, 0)
    end
    if d.t > 34 then
      native.set_velocity(p.ptr, -h.side * 0.6, 0.6)
      s.pickup_cool[d.index] = 20
      s.dunk = nil
    end
  end

  -- ------------------------------------------------------------ the held ball
  local function tick_holder(cmds, pressed, out)
    local i = s.holder
    local p = players[i]
    local hs = s.hs
    local b = s.ball
    if not p or p.dead then loose(0, -1) return end
    local cmd, press = cmds[i] or 0, pressed[i] or 0
    local face = face_of(p)
    local on_ground = grounded(p)
    local hx, hy = hand(p)
    local attack = bit.band(cmd, CMD_ATTACK) ~= 0
    local tap = bit.band(press, CMD_DRIBBLE) ~= 0
    local in_ft = s.ft and s.ft.shooter == i

    -- Dunk: attack in the air at the rim.
    if bit.band(press, CMD_ATTACK) ~= 0 and not in_ft and try_dunk(i, p) then return end

    -- Wind up while attack is held; shoot on letting go.
    if hs.mode == "windup" then
      hs.t = hs.t + 1
      local m = (hs.t / METER_TICKS) % 2
      hs.meter = m > 1 and 2 - m or m
      if hs.t % 10 == 0 then sound.play("bb_tick", 0.25) end
      if not attack then
        shoot(i, hs.meter, p.x + face * 1, p.y - 20)
        return
      end
    elseif attack and bit.band(press, CMD_ATTACK) ~= 0 then
      if hs.mode == "dribble" then hs.gathered = true end
      hs.mode, hs.t, hs.meter = "windup", 0, 0
    end

    -- Dribbling: each tap is one bounce. The dribble stays alive for a moment
    -- after the ball comes back up; tap again in time to keep it going.
    if tap and not in_ft and hs.mode ~= "windup" then
      if hs.mode == "hold" then
        if hs.gathered then
          violation(i, "DOUBLE DRIBBLE")
          return
        end
        hs.mode, hs.dist = "dribble", 0
      end
      if hs.mode == "dribble" and not hs.bouncing then
        hs.bouncing, hs.phase = true, 0
      elseif hs.mode == "dribble" and hs.phase > 0.6 then
        hs.queued = true                                   -- tapped a little early: bounce again on the way up
      end
    end
    if hs.mode == "dribble" then
      if hs.bouncing then
        local period = math.abs(p.vx) > 1 and BOUNCE_TICKS_RUN or BOUNCE_TICKS
        local before = hs.phase
        hs.phase = hs.phase + 1 / period
        if before < 0.5 and hs.phase >= 0.5 then
          sound.play("bb_dribble", math.abs(p.vx) > 1 and 0.7 or 0.55)
          b.squash = 1
          fx.dust(b.x, s.court.floor, 1)
        end
        if hs.phase >= 1 then
          hs.bouncing, hs.alive = false, DRIBBLE_ALIVE
          if hs.queued then hs.queued, hs.bouncing, hs.phase = false, true, 0 end
        end
      else
        hs.alive = hs.alive - 1
        if hs.alive <= 0 then hs.mode, hs.gathered, hs.dist = "hold", true, 0 end
      end
      if not on_ground then
        hs.mode, hs.gathered, hs.dist, hs.air, hs.bouncing = "hold", true, 0, true, false   -- picked up to jump
      end
    end

    -- Travelling: steps without a dribble, or landing after jumping with it.
    if hs.mode ~= "dribble" and not in_ft then
      if on_ground then
        if hs.air then
          violation(i, "TRAVEL")
          return
        end
        hs.dist = hs.dist + math.abs(p.x - hs.last_x)
        if hs.dist > STEPS_ALLOWED then
          violation(i, "TRAVEL")
          return
        end
      elseif hs.was_grounded then
        hs.air = true
      end
    end
    hs.was_grounded = on_ground
    hs.last_x = p.x

    -- Free-throw shooters stay at the line.
    if in_ft then out[i] = 0 end

    -- Where the ball is.
    b.rest = false
    if hs.mode == "windup" then
      b.x, b.y = p.x + face * 1, p.y - 20 - hs.meter * 2
    elseif hs.mode == "dribble" and hs.bouncing then
      local d = 1 - math.abs(1 - 2 * hs.phase)
      local floor_y = s.court.floor - R
      b.x = p.x + face * 7 + p.vx * 1.5
      b.y = floor_y - (floor_y - hy) * (1 - d * d)
    else
      b.x, b.y = hx, hy
    end
    b.vx, b.vy = p.vx, p.vy
    b.spin = b.spin + p.vx * 12
  end

  -- ------------------------------------------------------------ the loose ball
  local function hit_point(b, px, py, bounce, what, h)
    local dx, dy = b.x - px, b.y - py
    local d = math.sqrt(dx * dx + dy * dy)
    if d >= R + 1 or d < 0.001 then return false end
    local nx, ny = dx / d, dy / d
    b.x, b.y = px + nx * (R + 1), py + ny * (R + 1)
    local vn = b.vx * nx + b.vy * ny
    if vn < 0 then
      b.vx, b.vy = b.vx - (1 + bounce) * vn * nx, b.vy - (1 + bounce) * vn * ny
      b.spin = b.spin + vn * 30
      if math.abs(vn) > 0.6 then
        sound.play(what, math.min(1, 0.3 + math.abs(vn) / 4))
        if h then h.wob_v = h.wob_v + vn * 0.6 end
      end
    end
    if b.shot then b.shot.touched = true end
    return true
  end

  local function tick_ball()
    local b = s.ball
    if b.hidden then return end
    local c = s.court
    if b.shot then b.shot.age = b.shot.age + 1 end
    if b.rest and math.abs(b.vx) < 0.05 and is_solid(b.x, b.y + R + 1) then   -- lying still on the floor
      b.vx, b.vy = 0, 0
      return
    end
    for _ = 1, 2 do
      local px, py = b.x, b.y
      if b.rest and is_solid(b.x, b.y + R + 1) then b.vy = 0 else b.rest = false; b.vy = b.vy + G / 2 end
      b.x, b.y = b.x + b.vx / 2, b.y + b.vy / 2
      -- floor and ceiling
      if b.vy > 0 and is_solid(b.x, b.y + R) then
        for _ = 1, 16 do                                    -- just on top of the floor
          if not is_solid(b.x, b.y + R) then break end
          b.y = math.floor(b.y - 1)
        end
        b.y = b.y + 0.5
        if b.vy > 0.9 then
          sound.play("bb_bounce", math.min(1, b.vy / 4))
          b.squash = math.min(1, b.vy / 3)
          if b.vy > 2 then fx.dust(b.x, b.y + R, 2) end
        end
        b.vy = -b.vy * FLOOR_BOUNCE
        b.vx = b.vx * 0.9
        if math.abs(b.vy) < 0.5 then b.vy = 0; b.rest = true end
        if b.shot and not b.shot.dunk then b.shot.landed = true end
      elseif b.vy < 0 and is_solid(b.x, b.y - R) then
        b.vy = -b.vy * 0.5
        b.y = py
      end
      if b.rest then b.vx = b.vx * 0.97 end
      -- walls
      if b.vx < 0 and is_solid(b.x - R, b.y) or b.vx > 0 and is_solid(b.x + R, b.y) then
        if math.abs(b.vx) > 0.8 then sound.play("bb_bounce", math.min(1, math.abs(b.vx) / 4)) end
        b.vx = -b.vx * WALL_BOUNCE
        b.x = px
      end
      -- hoops: two rim points, the backboard, the net, and the basket itself
      for k = 1, 2 do
        local h = s.hoops[k]
        local front_x, back_x = h.cx - h.side * RIM_HALF, h.cx + h.side * RIM_HALF
        hit_point(b, front_x, h.y + h.wob, RIM_BOUNCE, "bb_rim", h)
        hit_point(b, back_x, h.y, RIM_BOUNCE, "bb_rim", h)
        local face = h.cx + h.side * BOARD_GAP
        local top, bottom = h.y - BOARD_UP, h.y + BOARD_DOWN
        if b.y > top - R and b.y < bottom + R then
          local into = (b.x - face) * h.side
          if into > -R and into < 3 then
            if b.y < top and b.vy > 0 then             -- landed on top of the board
              b.y, b.vy = top - R, -b.vy * 0.5
            elseif b.vx * h.side > 0 then
              b.x, b.vx = face - h.side * R, -b.vx * BOARD_BOUNCE
              sound.play("bb_board", math.min(1, 0.3 + math.abs(b.vx) / 3))
              h.shake = math.max(h.shake, 5)
              if b.shot then b.shot.touched = true; b.shot.banked = true end
            end
          end
        end
        local inside = math.abs(b.x - h.cx) < RIM_HALF - 1
        if inside and py < h.y and b.y >= h.y and b.vy > 0 and not s.dead then   -- (a dead ball scores nothing)
          -- Through the hoop.
          local how = b.shot and b.shot.dunk and "dunk" or ((b.shot and not b.shot.touched) and "swish" or "make")
          local points = (b.shot and b.shot.hoop == h) and b.shot.points or 2
          for _, n in ipairs(h.net) do n.vy = n.vy + (how == "swish" and 2.4 or 1.4) * (n.j / 4) end
          sound.play(how == "swish" and "bb_swish" or "bb_net", 0.9)
          local shot = b.shot
          b.shot = nil
          b.vx = b.vx * 0.3
          score(h, points, how)
          if s.ft and shot and shot.ft then
            s.ft.made_last = true
          elseif shot and shot.fouled then
            fouled_shot_over(h.attacker, 1, "AND ONE!", 50)
          else
            next_possession(1 - h.attacker)
          end
        end
        if inside and b.y > h.y and b.y < h.y + 12 then   -- the net slows it
          b.vx, b.vy = b.vx * 0.85, b.vy * 0.9
        end
      end
      -- keep it in the court
      if b.x < c.inner_l + R then b.x, b.vx = c.inner_l + R, math.abs(b.vx) * WALL_BOUNCE end
      if b.x > c.inner_r - R then b.x, b.vx = c.inner_r - R, -math.abs(b.vx) * WALL_BOUNCE end
    end
    b.spin = b.spin + b.vx * 14
    if b.squash > 0 then b.squash = math.max(0, b.squash - 0.12) end
    local speed = math.sqrt(b.vx * b.vx + b.vy * b.vy)
    local trail = b.trail                    -- the last six positions while it is fast
    if speed >= 2.6 then
      local pt = #trail >= 6 and table.remove(trail) or {}
      pt[1], pt[2] = b.x, b.y
      table.insert(trail, 1, pt)
    else
      for k = #trail, 1, -1 do trail[k] = nil end
    end

    -- A shot that missed: a fouled shot that missed gets its free throws.
    if b.shot and b.shot.landed then
      local shot = b.shot
      b.shot = nil
      if shot.fouled then fouled_shot_over(shot.shooter, shot.points, nil, 30) end
      if s.ft and shot.ft then s.ft.made_last = false end
    end
  end

  -- Blocks: a shot on its way up into a jumping player's hands.
  local function check_block()
    local b = s.ball
    local shot = b.shot
    if not shot or shot.dunk or shot.ft or shot.age > 30 or b.vy > 0.5 then return end
    local d = players[1 - shot.shooter]
    if not d or d.dead or grounded(d) then return end
    local hx, hy = d.x + face_of(d) * 3, d.y - 17
    if math.abs(b.x - hx) < 7 and math.abs(b.y - hy) < 8 then
      b.vx = face_of(d) * 2.6
      b.vy = 1.2
      b.shot = nil
      sound.play("bb_block", 1)
      banner("BLOCKED!", colour(1 - shot.shooter))
      native.shake(5 * fx.shake_scale, 0.85)
      world.request_freeze(5)
      fx.burst(b.x, b.y, 14, 2.8, 12, 1, 1, 1, { gravity = 0.05 })
      fx.ring(b.x, b.y, 1, 1, 1, 1.4)
      s.pickup_cool[shot.shooter] = 16
      s.pickup_cool[1 - shot.shooter] = 14          -- it flies off the hand, not into it
    end
  end

  -- Pick-ups: a loose ball touching a player.
  local function check_pickup()
    local b = s.ball
    if b.hidden or s.holder ~= nil or s.dead or s.dunk then return end
    if b.shot and b.shot.age < 6 then return end
    if s.ft and not s.ft.last_released then return end   -- between free throws the ball is handed back
    for i = 0, 1 do
      local p = players[i]
      if p and not p.dead and s.pickup_cool[i] <= 0 then
        local dx, dy = b.x - p.x, b.y - (p.y - 8)
        if math.abs(dx) < 8 and math.abs(dy) < 10 then
          if b.shot then
            -- a rebound off the rim: whoever grabs it
            local shot = b.shot
            b.shot = nil
            if shot.fouled then fouled_shot_over(shot.shooter, shot.points, nil, 30) return end
          end
          if s.ft and s.ft.last_released then s.ft = nil end
          give(i)
          return
        end
      end
    end
  end

  -- Swipes: attack without the ball.
  local function tick_swipes(cmds, pressed)
    for i = 0, 1 do
      local p = players[i]
      if s.swipe_cool[i] > 0 then s.swipe_cool[i] = s.swipe_cool[i] - 1 end
      if s.swipe[i] > 0 then s.swipe[i] = s.swipe[i] - 1 end
      if p and not p.dead and s.holder ~= i and not s.lock[i] and bit.band(pressed[i] or 0, CMD_ATTACK) ~= 0
         and s.swipe_cool[i] <= 0 and not s.dead then
        s.swipe[i], s.swipe_cool[i] = 12, 22
        sound.play("throw", 0.45)
      end
      if p and s.swipe[i] == 7 then                    -- the moment the hand is out
        local face = face_of(p)
        local hx, hy = p.x + face * 9, p.y - 9
        local o = players[1 - i]
        local b = s.ball
        if o and not o.dead and (s.shooting_until[1 - i] >= tick or (s.holder == 1 - i and s.hs.mode == "windup"))
           and math.abs(hx - o.x) < 7 and hy > o.y - 17 and hy < o.y + 1 then
          -- Hit the shooter: a foul.
          sound.play("bb_steal", 0.8)
          native.shake(3 * fx.shake_scale, 0.8)
          if s.holder == 1 - i then                    -- still winding up: no shot, free throws now
            local points = math.abs(o.x - s.target[1 - i].cx) >= THREE and 3 or 2
            loose(0, -1.5)
            s.pickup_cool[0], s.pickup_cool[1] = 80, 80
            free_throws(1 - i, points)
          elseif b.shot and b.shot.shooter == 1 - i then
            b.shot.fouled = true                       -- the shot plays out first
            banner("FOUL!", 1, 0.85, 0.3)
            sound.play("bb_whistle", 0.6)
          end
        elseif s.holder == 1 - i and o then
          local low = s.hs.mode == "dribble" and s.hs.bouncing and b.y > o.y - 8
          local behind = face_of(o) ~= sign(p.x - o.x)
          if math.abs(b.x - hx) < 8 and math.abs(b.y - hy) < 9 and (low or behind) then
            loose(face * 1.8, -2.2)
            s.pickup_cool[1 - i], s.pickup_cool[i] = 22, 4
            sound.play("bb_steal", 1)
            banner("STEAL!", colour(i))
            fx.burst(b.x, b.y, 10, 2.4, 10, 1, 1, 1, { gravity = 0.05 })
            world.request_freeze(3)
          elseif math.abs(o.x - hx) < 10 then
            sound.play("casing", 0.4)
          end
        elseif s.holder == nil and math.abs(b.x - hx) < 8 and math.abs(b.y - hy) < 10 then
          b.vx, b.vy, b.rest = b.vx + face * 2.2, math.min(b.vy, -1), false   -- tipped
          sound.play("bb_catch", 0.5)
        end
      end
    end
  end

  -- Springs: rims, boards, nets.
  local function tick_hoops()
    local b = s.ball
    for k = 1, 2 do
      local h = s.hoops[k]
      h.bend_v = h.bend_v * 0.8 - h.bend * 0.25
      h.bend = h.bend + h.bend_v
      h.wob_v = h.wob_v * 0.75 - h.wob * 0.3
      h.wob = h.wob + h.wob_v
      if h.shake > 0 then h.shake = h.shake - 0.5 end
      if h.glow > 0 then h.glow = h.glow - 1 end
      for _, n in ipairs(h.net) do
        local rx, ry = net_rest(h, n.k, n.j)
        n.vx = (n.vx + (rx - n.x) * 0.22) * 0.8
        n.vy = (n.vy + (ry - n.y) * 0.22) * 0.8
        if not b.hidden then
          local dx, dy = n.x - b.x, n.y - b.y
          local d = math.sqrt(dx * dx + dy * dy)
          if d < R + 1 and d > 0.01 then
            n.vx, n.vy = n.vx + dx / d * 0.6 + b.vx * 0.2, n.vy + dy / d * 0.6 + b.vy * 0.2
          end
        end
        n.x, n.y = n.x + n.vx, n.y + n.vy
      end
    end
  end

  -- ------------------------------------------------------------ per tick
  local view = nil                                   -- the court camera (B.camera)
  function B.start_match()
    clear()
    tick = 0
    view = nil
  end

  -- Returns true while the court is in play (main.lua then keeps the weapons out).
  function B.tick(ps, cmds, pressed, view, out)
    players = ps
    tick = tick + 1
    if tick == 2 then setup(view) end
    if not s.active then return false end

    for i = 0, 1 do                                    -- no punches or kicks on the court
      out[i] = bit.band(out[i] or cmds[i] or 0, 0xFF - CMD_ATTACK)
      if s.pickup_cool[i] > 0 then s.pickup_cool[i] = s.pickup_cool[i] - 1 end
      s.lock[i] = false
    end
    if s.hint_ticks > 0 then s.hint_ticks = s.hint_ticks - 1 end

    -- Jump ball to start.
    if s.tipoff then
      s.tipoff = s.tipoff - 1
      if s.tipoff == 30 then banner("TIP OFF!", 1, 0.7, 0.3, true) end
      if s.tipoff <= 0 then
        s.tipoff = nil
        local b = s.ball
        b.hidden, b.x, b.y, b.vx, b.vy = false, s.court.mid, s.court.floor - 24, 0, -4.2
        sound.play("bb_whistle", 0.7)
        fx.ring(b.x, b.y, 1, 1, 1, 1.2)
      end
    end

    -- Timers.
    local due
    for k = #s.pending, 1, -1 do
      if s.pending[k].at <= tick then
        due = due or {}
        due[#due + 1] = table.remove(s.pending, k)
      end
    end
    if due then for k = #due, 1, -1 do due[k].fn() end end

    -- Free throws keep both players where they were put.
    if s.ft and s.ft.phase ~= "setup" and not s.ft.last_released then
      for i = 0, 1 do
        s.lock[i] = true
        if i ~= s.ft.shooter or s.holder ~= i then out[i] = 0 end
      end
    end
    if s.ft and s.ft.phase == "wait" and not s.ft.last_released then
      local b = s.ball
      s.ft.wait = s.ft.wait + 1
      if (b.shot == nil and (b.rest or s.ft.made_last) and #s.pending == 0) or s.ft.wait > 240 then
        s.ft.wait = 0
        s.ft.phase = "between"
        after(40, function()
          if s.ft then s.ft.phase = "shoot"; s.ft.made_last = false; give(s.ft.shooter); s.hs.gathered = true end
        end)
      end
    end
    if s.ft and s.ft.last_released and (s.ball.shot == nil) then
      -- the last free throw is in the air or done: play on
      if s.ft.made_last then next_possession(1 - s.ft.shooter) end
      s.ft = nil
    end

    -- Sneakers squeak when a player skids to turn (the game's skid frame).
    for i = 0, 1 do
      local p = players[i]
      if p and not p.dead then
        if p.sprite == 26 and s.last_frame[i] ~= 26 and grounded(p) then
          sound.play("bb_squeak", 0.5)
          fx.dust(p.x, p.y, 3)
        end
        s.last_frame[i] = p.sprite
      end
    end
    -- On fire: the ball smokes and flames while its player has it or shoots it.
    local b = s.ball
    if s.fire ~= nil and b and not b.hidden and (s.holder == s.fire or (b.shot and b.shot.shooter == s.fire)) then
      if tick % 2 == 0 then
        fx.pixel(b.x + rnd(-2, 2), b.y + rnd(-2, 1), rnd(-0.3, 0.3) - b.vx * 0.2, rnd(-1.2, -0.4), math.random(10, 20),
          1, rnd(0.4, 0.8), 0.1, { gravity = -0.02, size = math.random(1, 2), shrink = true })
      end
      if tick % 7 == 0 then fx.smoke(b.x, b.y - 2, 1) end
    end

    if s.dunk then tick_dunk(out)
    elseif s.holder ~= nil then tick_holder(cmds, pressed, out) end
    if s.holder == nil then tick_ball() end
    check_block()
    check_pickup()
    tick_swipes(cmds, pressed)
    tick_hoops()

    for k = #s.banners, 1, -1 do
      local bn = s.banners[k]
      bn.t = bn.t + 1
      if bn.t > 110 then table.remove(s.banners, k) end
    end
    for k = #s.popups, 1, -1 do
      local pu = s.popups[k]
      pu.t = pu.t + 1
      if pu.t > 60 then table.remove(s.popups, k) end
    end
    return true
  end

  -- The court's camera: the game's own camera, moved after every update so it
  -- frames the ball and the hoop that matters (the one the ball carrier
  -- attacks, else the one nearest the ball), at the game's own size (zooming
  -- out would let the game skip drawing players outside its own view). The
  -- floor sits near the bottom. Eases there. native_cam: mod.game.camera().
  function B.camera(native_cam)
    if not s.active or not s.court then view = nil return nil end
    local c = s.court
    local b = s.ball
    local half_w = native_cam.w / 2
    local focus = c.mid
    local holder = s.holder ~= nil and players[s.holder] or nil
    local hp
    if s.ft then hp = s.target[s.ft.shooter]
    elseif holder then hp = s.target[s.holder]
    elseif b and not b.hidden then
      hp = math.abs(b.x - s.hoops[1].cx) < math.abs(b.x - s.hoops[2].cx) and s.hoops[1] or s.hoops[2]
    end
    local bx = (b and not b.hidden) and b.x or c.mid
    if hp then
      -- between the ball and the hoop, leaning to the ball when they are far apart
      local hx = hp.cx + hp.side * 20
      local span = math.abs(hx - bx)
      local room = native_cam.w - 70
      if span <= room then focus = (hx + bx) / 2
      else focus = bx + (hx > bx and 1 or -1) * room / 2 end
    else
      focus = bx
    end
    local x = math.max(c.left + half_w, math.min(c.right - half_w, focus))
    local y = c.floor + 26 - native_cam.h / 2
    if not view then view = { x = x, y = y } end
    view.x = view.x + (x - view.x) * 0.08
    view.y = view.y + (y - view.y) * 0.08
    return view.x, view.y
  end

  -- Development: hand the ball to a player now.
  function B.dev_give(index)
    if s.active and s.ball then
      s.tipoff = nil
      s.dead = false
      give(index, "inbound")
    end
  end
  function B.court() return s.court end

  B.constants = { R = R, RIM_HALF = RIM_HALF, BOARD_GAP = BOARD_GAP, BOARD_UP = BOARD_UP, BOARD_DOWN = BOARD_DOWN,
                  THREE = THREE, FREE_THROW = FREE_THROW, SWEET = SWEET, SWEET_HALF = SWEET_HALF }
  return B
end
