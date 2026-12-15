-- The Arcade's flow: the hall, entering a room, the run, the result.
--
-- A run in a room:
--   leaving  the cover closes over the place being left
--   settle   the players are in the new room, under the cover; after a few
--            ticks the room's first tick is saved (every attempt starts there)
--   card     (first time in) the room's card: name, goal, medals; a press closes it
--   ready    the game is held still until the player presses something
--   run      the clock counts game ticks; the room's objects are checked
--   won      the clock has stopped; the medal falls, the result is shown
--   dead     the player died: a short moment, then the room starts over
-- The hall ("hub") is a room without a clock, where doors lead to the others.

return function(game, draw, rooms, things, fx, hud, ghost, art)
  local bit = require("bit")
  local A = {
    state = "off", room = nil, room_id = nil, tick = 0, clock = 0, since = 0, view = nil,
    best = {}, result = nil, things = things,
    PRIZE_FALLS = 16, PRIZE_LANDS = 28,       -- ticks into the result: the medal sword starts to fall, lands
  }

  local FEET = 0.15                       -- a standing player's y is this far above the floor's top edge
  local SEED = 20261224
  local SETTLE_SAME, SETTLE_NEW_LOOK = 8, 36   -- the game takes 32 ticks to fade to another big room's colours
  local ACTION = 0x3F                     -- the six play buttons
  local ATTACK, JUMP, UP = 0x01, 0x02, 0x20

  local wanted, selector = false, 5       -- launched from the menu; map selector being tried
  local start_blob, rec, pending
  local settle, released, input_now = 0, false, 0
  local cam = { x = 0, y = 0, zoom = 1 }
  local want_retry, want_back = false, false
  local held = false                      -- this tick's game update is being held still
  local tier_shown = 0

  local function log(...) if A.log then A.log(...) end end

  -- From the main menu (or the test driver): start a match on the Arcade's map.
  function A.launch()
    wanted, selector = true, 5
    return game.start_match(selector)
  end

  local function is_our_map()
    local size = game.map_size()
    return size and size.w == rooms._map.w and size.h == rooms._map.h
  end

  local function spot_of(mark, facing, sword)
    return { x = mark[1] + 8, y = mark[2] + 16 - FEET, facing = facing, sword = sword }
  end

  ---------------------------------------------------------------- camera

  -- Where the view wants to be: on the player, a little ahead, never past
  -- the room's walls; a room smaller than the screen is simply centred.
  local function fit(target, low, size, view)
    if size <= view then return low + size / 2 end
    return math.max(low + view / 2, math.min(low + size - view / 2, target))
  end

  local function aim_camera(snap)
    local room, p = A.room, game.player(0)
    if not room or not p or not p.x then return end
    local vw, vh = game.view()
    local tx = fit(p.x + (p.facing or 1) * 20, room.x, room.w, vw / cam.zoom)
    local ty = fit(p.y - 16, room.y, room.h, vh / cam.zoom)
    if snap then cam.x, cam.y = tx, ty
    else cam.x, cam.y = cam.x + (tx - cam.x) * 0.1, cam.y + (ty - cam.y) * 0.1 end
    -- whole screen pixels, so the mod's drawings never shimmer against the game's
    local scale = draw.unit() * cam.zoom
    local x = math.floor((cam.x + fx.shake_x) * scale + 0.5) / scale
    local y = math.floor((cam.y + fx.shake_y) * scale + 0.5) / scale
    A.view = { x = x, y = y, zoom = cam.zoom, vw = vw, vh = vh }
    game.set_camera(x, y, cam.zoom)
  end

  ---------------------------------------------------------------- rooms

  -- Time limits of the five medals in ticks, best first, from the room's
  -- developer time (a room file may name any of them itself).
  function A.medals(room)
    local dev = room and room.dev
    if not dev then return nil end
    local function t(k) return math.floor(dev * k + 0.5) end
    return { dev, room.platinum or t(1.1), room.gold or t(1.3), room.silver or t(1.75), room.bronze or t(2.6) }
  end

  -- 5 developer ... 1 bronze, 0 none.
  function A.medal_for(room, ticks)
    local m = A.medals(room)
    if not m then return 0 end
    return (hud.reachable(m, ticks))
  end

  local function begin_attempt(first)
    things.reset(A.room)
    fx.clear()
    A.tick, A.result, A.since, A.prize = 0, nil, 0, nil
    rec = ghost.recorder()
    released, input_now = false, 0
    tier_shown = 5
    A.state = A.room_id == "hub" and "hub" or (first and "card" or "ready")
  end

  -- Put the players into a room at once (no cover). Use A.go from play.
  function A.enter(id)
    local room = assert(rooms[id], "no room " .. tostring(id))
    local marks = room.marks
    local right, left = marks[">"], marks["<"]
    local armed = room.sword ~= "no"
    local spots = { [0] = right and spot_of(right[1], 1, armed) or spot_of(left[1], -1, armed) }
    local park = rooms._park[room.room + 1]
    spots[1] = marks.d and spot_of(marks.d[1], -1, true) or { x = park[1], y = park[2] - FEET, facing = 1, sword = false }
    local new_look = not A.room or A.room.room ~= room.room
    local ok, err = game.place(room.room, spots)
    log("enter", id, ok, err)
    game.hide_body(1, marks.d == nil)
    A.room, A.room_id = room, id
    A.ghost = A.best[id] and A.best[id].ghost or nil
    A.state, settle = "settle", A.settle_ticks or (new_look and SETTLE_NEW_LOOK or SETTLE_SAME)
    cam.zoom = 1
    game.read()
    aim_camera(true)
  end

  -- Go to a room behind the cover.
  function A.go(id)
    if A.state == "off" or A.state == "boot" or not rooms[id] then return end
    pending = id
    A.state = "leaving"
    fx.shut()
  end

  function A.retry()
    if not start_blob or A.state == "off" or A.state == "hub" or A.state == "leaving" or A.state == "settle" then return end
    game.load(start_blob)
    begin_attempt()
  end

  -- The floor under a spot, if the spot itself is free.
  local function floor_under(x, y)
    if game.solid(x, y - 6) then return nil end
    for fy = math.floor(y) - 5, math.floor(y) + 48 do
      if game.solid(x, fy) then return fy end
    end
    return nil
  end

  local function win()
    local id, ticks = A.room_id, A.tick
    local before = A.best[id]
    local result = { ticks = ticks, before = before and before.ticks or nil, medal = A.medal_for(A.room, ticks) }
    result.record = not before or ticks < before.ticks
    if result.record then
      local text = rec:finish()
      A.best[id] = { ticks = ticks, text = text, ghost = ghost.decode(text) }
      if A.on_record then A.on_record(id, ticks, text) end
    end
    A.result, A.state, A.since, released = result, "won", 0, false
    things.splash()
    fx.flash(0.4, 8)
    fx.shake(2)
    if result.medal > 0 then
      -- the medal is a sword that falls from above and sticks in the floor beside the player
      local p = game.player(0)
      local side = -(p.facing or 1)
      for _, dx in ipairs({ side * 13, -side * 13, 0 }) do
        local x = math.floor(p.x + dx) + 0.5
        local fy = floor_under(x, p.y)
        if fy then A.prize = { x = x, floor = fy, tier = result.medal } break end
      end
    end
    log("won", id, ticks, "medal", result.medal, result.record and "record" or "")
  end

  ---------------------------------------------------------------- per tick

  local function hold()
    held = true
    game.freeze()
  end

  -- Requests from outside (keys bound in main.lua).
  function A.ask_retry() want_retry = true end
  function A.ask_back() want_back = true end

  -- Before the game's own update. Holds the game still when the state calls for it.
  function A.before()
    if A.state == "off" then
      if not wanted or not game.playing() then return end
      if not game.read() then return end
      if is_our_map() then
        A.state, wanted = "boot", false
        fx.shut(true)
        log("on the arcade map, selector", selector)
      elseif selector + 1 < game.map_count() then
        selector = selector + 1
        game.start_match(selector)
      else
        wanted = false
        mod.warn("the Arcade map is not installed (maps/arcade)")
      end
      return
    end
    if not game.playing() then A.leave() return end
    if not game.read() then return end
    held = false
    A.clock = A.clock + 1
    A.player = game.player(0)
    fx.tick()
    things.tick(A.clock)
    local buttons = bit.band(game.buttons(0), ACTION)

    if want_back then
      want_back = false
      if A.state ~= "hub" then A.go("hub") end
    end
    if want_retry then
      want_retry = false
      A.retry()
    end

    local state = A.state
    if state == "boot" then
      -- the game's own start countdown is skipped under the cover
      local countdown = game.countdown()
      if countdown > 0 then game.skip(countdown) end
      A.enter("hub")
    elseif state == "leaving" then
      hold()
      if fx.covered() then
        A.enter(pending)
        pending = nil
      end
    elseif state == "settle" then
      settle = settle - 1
      if settle <= 0 then
        game.pin_clock(SEED)
        start_blob = game.save()
        begin_attempt(true)
        fx.open()
      end
    elseif state == "card" then
      hold()
      if buttons == 0 then released = true
      elseif released and fx.uncovered() then A.state, released = "ready", false end
    elseif state == "ready" then
      -- the run starts on the first press after every button was let go
      if buttons == 0 then released = true
      elseif released then A.state = "run" end
      if A.state == "ready" then hold() end
    elseif state == "won" then
      A.since = A.since + 1
      hold()
      if A.prize and A.since == A.PRIZE_LANDS then
        local z = A.prize
        fx.shake(3)
        fx.ring(z.x, z.floor, 2, 14, 12)
        fx.burst(z.x, z.floor - 1, 12, { speed_lo = 0.6, speed_hi = 2.2, up = 0.7, life_lo = 12, life_hi = 24, arc_from = math.pi, arc_to = math.pi * 2 })
      end
      if buttons == 0 then released = true
      elseif released and A.since > 14 then
        if bit.band(buttons, JUMP) ~= 0 then A.retry()
        elseif bit.band(buttons, ATTACK) ~= 0 then A.go(A.room.next or "hub") end
      end
    elseif state == "dead" then
      A.since = A.since + 1
      if buttons == 0 then released = true end
      if A.since > 45 or (released and A.since > 12 and buttons ~= 0) then A.retry() end
    elseif state == "hub" then
      if buttons == 0 then released = true
      elseif released and bit.band(buttons, UP) ~= 0 then
        local p, room = game.player(0), A.room
        for sym, list in pairs(room.marks) do
          local target = room["door" .. sym]
          if target and rooms[target] then
            local m = list[1]
            if p.grounded and p.x >= m[1] - 2 and p.x <= m[1] + 18 and math.abs(p.y - (m[2] + 16)) < 6 then
              A.go(target)
              break
            end
          end
        end
      end
    end
    if A.state == "run" then
      A.tick = A.tick + 1
      input_now = buttons
      -- a medal whose time has just run out drops off the clock
      local medals = A.medals(A.room)
      if medals and A.view then
        local tier = hud.reachable(medals, A.tick)
        if tier < tier_shown then
          local v = A.view
          fx.chunk("arcade", hud.sword_cell(tier_shown), v.x - 18, v.y - v.vh / 2 + 29, { vx = fx.range(-0.5, 0.5), vy = -1.3, spin = fx.range(-14, 14), life = 46 })
          tier_shown = tier
        end
      end
    end
    if held then aim_camera(false) end
  end

  -- After the game's own update (not called for a tick that was held still).
  function A.after()
    if held or A.state == "off" or A.state == "boot" then return end
    if not game.read() then return end
    if A.state == "run" then
      local p = game.player(0)
      rec:add(p.x, p.y, p.sprite, p.facing, p.sword, input_now)
      if things.update(p, A.tick) then
        win()
      elseif p.dead then
        A.state, A.since, released = "dead", 0, false
        fx.shake(3)
        log("dead", A.room_id, A.tick)
      end
    end
    aim_camera(false)
  end

  function A.leave()
    if A.state == "off" then return end
    A.state, A.room, A.view, start_blob, pending = "off", nil, nil, nil, nil
    fx.open(true)
    game.free_camera()
    game.hide_body(1, false)
    game.release(0)
    game.release(1)
  end

  ---------------------------------------------------------------- per frame

  -- A recorded run's pose on one tick, drawn with the game's own sprites.
  local function draw_ghost(g, t)
    if not g or g.n == 0 then return end
    local fade = 1
    if t < 1 then t = 1 end
    if t > g.n then
      fade = 1 - (t - g.n) / 30
      t = g.n
      if fade <= 0 then return end
    end
    local x, y = math.floor(g.x[t] + 0.5), math.floor(g.y[t]) - 2
    local flip = g.facing[t] < 0
    draw.sprite("sprites", g.sprite[t], x, y, { flip = flip, a = 0.42 * fade })
    draw.sprite("sprites", g.sprite[t] + 64, x, y, { flip = flip, r = 0.6, g = 0.6, b = 0.6, a = 0.42 * fade })
  end

  -- The medal sword: falls, sticks in the floor point down, quivers.
  local SWORD_DOWN, HALF_BLADE = 90, 5.5
  local function draw_prize()
    local z = A.prize
    if not z or A.state ~= "won" or A.since < A.PRIZE_FALLS then return end
    local tip_y, lean = z.floor + 4, 0
    if A.since < A.PRIZE_LANDS then
      local k = (A.since - A.PRIZE_FALLS) / (A.PRIZE_LANDS - A.PRIZE_FALLS)
      tip_y = tip_y - 150 * (1 - k * k)
    else
      local q = A.since - A.PRIZE_LANDS
      lean = 15 * math.exp(-q / 10) * math.sin(q * 0.85)
    end
    local a = math.rad(lean)
    draw.sprite("arcade", hud.sword_cell(z.tier), z.x - math.sin(a) * HALF_BLADE, tip_y - math.cos(a) * HALF_BLADE, { angle = SWORD_DOWN + lean })
    if A.since >= A.PRIZE_LANDS and (A.clock % 50) < 8 then draw.sprite("misc", 36, z.x + 1, z.floor - 9) end
  end

  function A.frame()
    if A.state == "off" or not A.view or not game.playing() then return end
    if not draw.begin(A.view) then return end
    local room, state = A.room, A.state
    if state ~= "hub" and state ~= "settle" and state ~= "leaving" and state ~= "boot" then
      things.draw(A.clock)
      if A.ghost and (state == "run" or state == "won" or state == "dead") then draw_ghost(A.ghost, A.tick) end
      draw_prize()
    end
    fx.draw()
    if A.debug then
      draw.rect(room.x, room.y, room.w, 1, 1, 0, 0, 0.8)
      draw.rect(room.x, room.y + room.h - 1, room.w, 1, 1, 0, 0, 0.8)
      draw.rect(room.x, room.y, 1, room.h, 1, 0, 0, 0.8)
      draw.rect(room.x + room.w - 1, room.y, 1, room.h, 1, 0, 0, 0.8)
    end
    if A.hud ~= false then hud.draw(A) end
    fx.draw_screen()
    draw.finish()
  end

  return A
end
