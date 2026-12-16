-- HIGH AND LOW: when can the duck pick up after a throw, and what does the throw after it do?
return function(dev)
  local A, game, things = dev.arcade, dev.game, dev.things
  local id = "r1_highlow"
  dev.wait_until(function() return A.state == "hub" end)
  dev.wait(20)
  A.go(id)
  dev.wait_until(function() return A.room_id == id and A.state == "card" end, 2000)
  dev.wait(20)
  dev.hold("jump", 2)
  dev.wait_until(function() return A.state == "ready" end, 60)
  local room = A.room
  local AIM = { N = "right attack", U = "right attack up", D = "right attack down" }
  local function fresh()
    A.ask_retry()
    dev.wait(3)
    dev.wait_until(function() return A.state == "ready" end, 60)
    dev.wait(10)
  end
  local trace
  local function tick(mask)
    dev.hold(mask, 1)
    local p = game.player(0)
    if trace then
      local sw = game.loose_swords()
      local fly = ""
      for _, s in ipairs(sw) do
        if math.abs(s.vx) + math.abs(s.vy) > 0.3 then fly = fly .. (" fly %.0f,%.0f"):format(s.x - room.x, room.y + 144 - s.y) end
      end
      trace[#trace + 1] = ("%d:s%d x%.1f %s%s"):format(A.tick, p.state, p.x - room.x, p.sword and "A" or "-", fly)
    end
  end
  local function hold(mask, n) for _ = 1, n do tick(mask) end end
  -- 1. the earliest duck after a throw that picks a sword up
  for wait = 12, 24, 2 do
    fresh()
    hold("right", 1)
    hold(AIM.D, 16)
    hold("", wait)
    hold("down jump", 2)
    local got = game.player(0).sword
    hold("", 6)
    dev.log(("duck %2d ticks after the release tick: sword %s (state %d, x %.1f)"):format(wait + 1, tostring(got), game.player(0).state, game.player(0).x - room.x))
  end
  -- 2. a whole sequence, traced
  local function sequence(order, w1, w2)
    fresh()
    trace = {}
    for i = 1, 3 do
      local aim = order:sub(i, i)
      hold("right", 1)
      hold(AIM[aim], 16)
      if i < 3 then
        hold("", w1)
        hold("down jump", 2)
        hold("", w2)
      end
    end
    hold("", 60)
    local left = {}
    for _, e in ipairs(things.eggs) do if e.alive then left[#left + 1] = ("%d,%d"):format((e.x - room.x - 8) / 16, (e.y - room.y - 8) / 16) end end
    dev.log(("%s (wait %d, duck, wait %d): left %d: %s"):format(order, w1, w2, things.left, table.concat(left, " ")))
    dev.log("   " .. table.concat(trace, " | "))
    trace = nil
  end
  sequence("UDN", 22, 15)
  dev.log("## DONE")
end
