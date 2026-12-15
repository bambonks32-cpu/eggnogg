-- The Arcade's flow: the hall, entering a room, the run, the result.
--
-- A run in a room:
--   settle   a few ticks after the players are put in place, then the room's
--            first tick is saved (the state every attempt starts from)
--   ready    the game is held still until the player presses something
--   run      the clock counts game ticks; the room's objects are checked
--   won      the clock has stopped; the result is shown
--   dead     the player died: a short moment, then the room starts over
-- The hall ("hub") is a room without a clock, where doors lead to the others.

return function(game, draw, rooms, things, fx, hud, ghost)
  local bit = require("bit")
  local A = { state = "off", room = nil, room_id = nil, tick = 0, clock = 0, view = nil, best = {}, result = nil }

  local FEET = 0.15                       -- a standing player's y is this far above the floor's top edge
  local SEED = 20261224
  local SETTLE_TICKS = 6
  local ACTION = 0x3F                     -- the six play buttons
  local JUMP, ATTACK, UP = 0x02, 0x01, 0x20

  local wanted, selector = false, 5       -- launched from the menu; map selector being tried
  local start_blob, rec
  local settle, released, input_now, since = 0, false, 0, 0
  local cam = { x = 0, y = 0, zoom = 1 }
  local want_retry, want_back = false, false
  local held = false                      -- this tick's game update is being held still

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
    local scale = 960 / vw * cam.zoom
    local x = math.floor((cam.x + fx.shake_x) * scale + 0.5) / scale
    local y = math.floor((cam.y + fx.shake_y) * scale + 0.5) / scale
    A.view = { x = x, y = y, zoom = cam.zoom, vw = vw }
    game.set_camera(x, y, cam.zoom)
  end

  ---------------------------------------------------------------- rooms

  local function begin_attempt()
    things.reset(A.room)
    fx.clear()
    A.tick, A.result, since = 0, nil, 0
    rec = ghost.recorder()
    released, input_now = false, 0
    A.state = A.room_id == "hub" and "hub" or "ready"
  end

  function A.enter(id)
    local room = assert(rooms[id], "no room " .. tostring(id))
    local marks = room.marks
    local right, left = marks[">"], marks["<"]
    local armed = room.sword ~= "no"
    local spots = { [0] = right and spot_of(right[1], 1, armed) or spot_of(left[1], -1, armed) }
    local park = rooms._park[room.room + 1]
    spots[1] = marks.d and spot_of(marks.d[1], -1, true) or { x = park[1], y = park[2] - FEET, facing = 1, sword = false }
    local ok, err = game.place(room.room, spots)
    log("enter", id, ok, err)
    game.hide_body(1, marks.d == nil)
    A.room, A.room_id = room, id
    A.ghost = A.best[id] and A.best[id].ghost or nil
    A.state, settle = "settle", SETTLE_TICKS
    cam.zoom = 1
    game.read()
    aim_camera(true)
  end

  function A.retry()
    if not start_blob or A.state == "off" or A.state == "hub" then return end
    game.load(start_blob)
    begin_attempt()
  end

  -- Time limits of the five medals, in ticks, from the room's developer time.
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
    for i = 1, 5 do if ticks <= m[i] then return 6 - i end end
    return 0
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
    A.result, A.state, since = result, "won", 0
    fx.flash(0.5, 10)
    fx.shake(2)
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

  -- Before the game's own update. Returns nothing; holds the game still when
  -- the state calls for it.
  function A.before()
    if A.state == "off" then
      if not wanted or not game.playing() then return end
      if not game.read() then return end
      if is_our_map() then
        A.state, wanted = "boot", false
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
    fx.tick()
    local buttons = bit.band(game.buttons(0), ACTION)

    if want_back then
      want_back = false
      if A.state ~= "hub" and A.state ~= "boot" then A.enter("hub") return end
    end
    if want_retry then
      want_retry = false
      A.retry()
    end

    local state = A.state
    if state == "boot" then
      if game.countdown() == 0 then A.enter("hub") end
    elseif state == "settle" then
      settle = settle - 1
      if settle <= 0 then
        game.pin_clock(SEED)
        start_blob = game.save()
        begin_attempt()
      end
    elseif state == "ready" then
      -- the run starts on the first press after every button was let go
      if buttons == 0 then released = true
      elseif released then A.state = "run" end
      if A.state == "ready" then hold() end
    elseif state == "won" then
      since = since + 1
      hold()
      if buttons == 0 then released = true
      elseif released and since > 20 and bit.band(buttons, JUMP + ATTACK) ~= 0 then A.retry() end
    elseif state == "dead" then
      since = since + 1
      if buttons == 0 then released = true end
      if since > 45 or (released and since > 12 and buttons ~= 0) then A.retry() end
    elseif state == "hub" then
      if buttons == 0 then released = true
      elseif released and bit.band(buttons, UP) ~= 0 then
        local p, room = game.player(0), A.room
        for sym, list in pairs(room.marks) do
          local target = room["door" .. sym]
          if target and rooms[target] then
            local m = list[1]
            if p.grounded and p.x >= m[1] - 2 and p.x <= m[1] + 18 and math.abs(p.y - (m[2] + 16)) < 6 then
              A.enter(target)
              return
            end
          end
        end
      end
    end
    if A.state == "run" then
      A.tick = A.tick + 1
      input_now = buttons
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
        A.state, since, released = "dead", 0, false
        fx.shake(3)
        log("dead", A.room_id, A.tick)
      end
    end
    aim_camera(false)
  end

  function A.leave()
    if A.state == "off" then return end
    A.state, A.room, A.view, start_blob = "off", nil, nil, nil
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

  function A.frame()
    if A.state == "off" or not A.view or not game.playing() then return end
    if not draw.begin(A.view) then return end
    mod.ui.begin_overlay()
    local room = A.room
    if A.state ~= "hub" and A.state ~= "settle" then
      things.draw(A.clock)
      if A.ghost and (A.state == "run" or A.state == "won" or A.state == "dead") then draw_ghost(A.ghost, A.tick) end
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
    mod.ui.end_overlay()
  end

  return A
end
