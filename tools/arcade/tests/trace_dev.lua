-- Pictures of the developer runs: every room that has one, with the run's path
-- drawn into it (a dot per tick, a bigger one every 10th, a mark where a button
-- is pressed: red = jump, blue = attack, green = down) and a dotted line from
-- the player to every egg on the tick it pops (white = the body popped it,
-- blue = the sword in the hand, orange = a thrown sword). For looking at what
-- the solver found:
--   tools/arcade/run.sh tools/arcade/tests/trace_dev.lua     -> .game/inst/0/shots/trace_<room>.png
-- ROOMS (a list of ids put in front of this file) limits it to those rooms.
return function(dev)
  local bit = require("bit")
  local A, game, tape, ghost, rooms, things, draw = dev.arcade, dev.game, dev.tape, dev.ghost, dev.rooms, dev.things, dev.draw
  local only = rawget(_G, "ROOMS")
  dev.wait_until(function() return A.state == "hub" end)
  dev.wait(10)
  local ids = {}
  for id, room in pairs(rooms) do
    if id ~= "_maps" and room.tape then ids[#ids + 1] = id end
  end
  table.sort(ids)
  local path, presses, pops
  local BY = { body = { 1, 1, 1 }, blade = { 0.3, 0.8, 1 }, sword = { 1, 0.6, 0.2 } }
  local plain = things.draw
  things.draw = function(clock)
    plain(clock)
    if not path then return end
    for _, pop in ipairs(pops) do
      local from, c = path[pop.t], BY[pop.by] or BY.body
      local dx, dy = pop.x - from.x, pop.y - from.y
      local n = math.max(1, math.floor(math.max(math.abs(dx), math.abs(dy)) / 2))
      for i = 0, n do draw.pixel(from.x + dx * i / n, from.y + dy * i / n, 1, c[1], c[2], c[3], 1) end
      draw.rect(math.floor(pop.x) - 1, math.floor(pop.y) - 1, 3, 3, c[1], c[2], c[3], 1)
    end
    for t, p in ipairs(path) do
      if t % 10 == 0 then draw.rect(math.floor(p.x) - 1, math.floor(p.y) - 1, 3, 3, 1, 0.85, 0.2, 1)
      else draw.pixel(p.x, p.y, 1, 1, 1, 1, 0.9) end
    end
    for _, m in ipairs(presses) do
      local p = path[m.t]
      local r, g, b = 1, 0.3, 0.3                                   -- jump: red
      if m.what == "attack" then r, g, b = 0.3, 0.8, 1 end          -- attack: blue
      if m.what == "down" then r, g, b = 0.4, 1, 0.4 end            -- down: green
      draw.rect(math.floor(p.x), math.floor(p.y) - 14, 1, 6, r, g, b, 1)
    end
  end
  for _, id in ipairs(ids) do
    if not only or only[id] then
      local room = rooms[id]
      A.go(id)
      dev.wait_until(function() return A.room_id == id and A.state == "card" end, 2000)
      dev.wait(30)
      dev.hold("jump", 2)
      dev.wait_until(function() return A.state == "ready" end, 60)
      local poses, n = ghost.unpack(ghost.load(game.path("dev/" .. id .. ".txt")), id, room)
      local list = tape.unpack(room.tape)
      if poses and list then
        -- play the run once more, to learn which egg popped when and by what
        local found, seen = {}, {}
        A.sim_begin()
        for t = 1, n do
          A.sim_tick(t, list[t])
          for i, e in ipairs(things.eggs) do
            if not e.alive and not seen[i] then
              seen[i] = true
              found[#found + 1] = { t = t, x = e.x, y = e.y, by = e.by }
            end
          end
        end
        A.sim_end()
        local told = {}
        for _, pop in ipairs(found) do told[#told + 1] = ("t%d %s"):format(pop.t, pop.by) end
        path, presses, pops = poses, {}, found
        local was = 0
        for t = 1, n do
          for what, b in pairs({ jump = 0x02, attack = 0x01, down = 0x10 }) do
            if bit.band(list[t], b) ~= 0 and bit.band(was, b) == 0 then presses[#presses + 1] = { t = t, what = what } end
          end
          was = list[t]
        end
        A.hud, A.whole_room = false, true
        dev.wait(40)
        dev.shot("trace_" .. id)
        A.hud, A.whole_room = nil, nil
        dev.log(("%s: %d ticks, tape %s, eggs: %s"):format(id, n, room.tape, table.concat(told, ", ")))
      else
        dev.log(id .. ": no ghost file")
      end
      path = nil
    end
  end
end
