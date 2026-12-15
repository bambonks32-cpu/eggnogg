-- The Arcade's flow: the hall, entering a room, the run, the result.

return function(game, draw, rooms)
  local A = { state = "off", room = nil, tick = 0, cam = nil }
  local FEET = 0.15                       -- a standing player's y is this far above the floor's top edge
  local SEED = 20261224

  local wanted, selector = false, 5       -- launched from the menu; map selector being tried
  local start_blob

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

  -- The camera for a chamber: still and whole when it fits, else following.
  local function frame_room(room)
    local zoom = 1
    if room.camera == "fixed" then
      local fit = math.min(240 / room.w, 160 / room.h)
      zoom = fit >= 1 and 1 or fit >= 0.75 and 0.75 or 0.5
    end
    A.cam = { x = room.x + room.w / 2, y = room.y + room.h / 2, zoom = zoom, follow = room.camera ~= "fixed" }
  end

  function A.enter(id)
    local room = assert(rooms[id], "no room " .. tostring(id))
    local marks = room.marks
    local right, left = marks[">"], marks["<"]
    local spots = { [0] = right and spot_of(right[1], 1, true) or spot_of(left[1], -1, true) }
    local park = rooms._park[room.room + 1]
    spots[1] = marks.d and spot_of(marks.d[1], -1, true) or { x = park[1], y = park[2] - FEET, facing = 1, sword = false }
    local ok, err = game.place(room.room, spots)
    log("enter", id, ok, err)
    game.hide_body(1, marks.d == nil)
    A.room, A.room_id, A.tick = room, id, 0
    frame_room(room)
    A.state = "settle"
    A.settle = 6
  end

  -- Before the game's own update.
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
    if A.state == "boot" then
      if game.countdown() == 0 then A.enter("hub") end
    elseif A.state == "settle" then
      A.settle = A.settle - 1
      if A.settle <= 0 then
        game.pin_clock(SEED)
        start_blob = game.save()
        A.state = "play"
      end
    elseif A.state == "play" then
      A.tick = A.tick + 1
    end
    if A.cam then
      local cam, room = A.cam, A.room
      if cam.follow then
        local p = game.player(0)
        local half_w, half_h = 120 / cam.zoom, 80 / cam.zoom
        cam.x = math.max(room.x + half_w, math.min(room.x + room.w - half_w, p.x))
        cam.y = math.max(room.y + half_h, math.min(room.y + room.h - half_h, p.y - 24))
        if room.h <= 160 / cam.zoom then cam.y = room.y + room.h / 2 end
      end
      game.set_camera(cam.x, cam.y, cam.zoom)
    end
  end

  function A.after() end

  function A.retry()
    if start_blob then game.load(start_blob) A.tick = 0 end
  end

  function A.leave()
    if A.state == "off" then return end
    A.state, A.room, A.cam, start_blob = "off", nil, nil, nil
    game.free_camera()
    game.hide_body(1, false)
    game.release(0)
    game.release(1)
  end

  function A.frame()
    if A.state == "off" or not A.cam or not game.playing() then return end
    if not draw.begin(A.cam) then return end
    mod.ui.begin_overlay()
    local room = A.room
    if A.debug then
      -- calibration: the chamber's outline and every marker cell
      draw.rect(room.x, room.y, room.w, 1, 1, 0, 0, 0.8)
      draw.rect(room.x, room.y + room.h - 1, room.w, 1, 1, 0, 0, 0.8)
      draw.rect(room.x, room.y, 1, room.h, 1, 0, 0, 0.8)
      draw.rect(room.x + room.w - 1, room.y, 1, room.h, 1, 0, 0, 0.8)
      for sym, list in pairs(room.marks) do
        for i = 1, #list do
          draw.rect(list[i][1], list[i][2], 16, 16, 0, 1, 0, 0.25)
          local sx, sy = draw.w2s(list[i][1] + 4, list[i][2] + 4)
          draw.label(sym, sx, sy, 2, 1, 1, 0)
        end
      end
      local p = game.player(0)
      if p and p.x then draw.rect(p.x - 1, p.y - 1, 2, 2, 1, 0, 1, 1) end
    end
    local w = draw.screen()
    draw.label(("%s  %d"):format(A.room_id or "", A.tick), w / 2, 12, 3, 1, 1, 1, 1, 0.5)
    mod.ui.end_overlay()
  end

  return A
end
