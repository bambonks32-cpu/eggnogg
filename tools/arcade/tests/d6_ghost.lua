-- The ghost: a first run, then a second one that starts late, so the ghost of
-- the first runs ahead. Screenshots along the way; the second run must take
-- exactly as long as the same inputs took without a ghost.
return function(dev)
  local A, game, things = dev.arcade, dev.game, dev.things
  local function p0() return game.player(0) end
  A.settle_ticks = nil
  dev.wait_until(function() return A.state == "hub" end)
  A.go("t_line")
  dev.wait_until(function() return A.state == "card" end, 300)
  dev.wait(20)
  dev.hold("jump", 2)
  dev.wait_until(function() return A.state == "ready" end, 20)

  local function run(lazy, shots)
    dev.wait(4)
    if lazy > 0 then dev.hold("left", lazy) end
    dev.set("right")
    for _ = 1, 900 do
      if A.state ~= "run" and A.state ~= "ready" then break end
      local p, hop = p0(), false
      for _, e in ipairs(things.eggs) do
        local ahead = e.x - p.x
        if e.alive and e.y < p.y - 12 and ahead > 14 and ahead < 34 and p.grounded then hop = true end
      end
      dev.set(hop and "right jump" or "right")
      if shots and shots[A.tick] then dev.shot(shots[A.tick]) end
      dev.step()
    end
    dev.set(nil)
    local r = A.result
    dev.log("run ended: state", A.state, "ticks", r and r.ticks, "record", r and tostring(r.record))
    return r and r.ticks
  end

  local first = run(0)
  dev.wait(60)
  dev.hold("jump", 2)
  dev.wait_until(function() return A.state == "ready" end, 60)
  dev.wait(20)
  dev.shot("g_ready")
  local e1 = game.pose(1)
  dev.log("player 1 while a ghost shows (its true state is restored before every tick): x", e1 and e1.x, "y", e1 and e1.y)
  local second = run(14, { [20] = "g_20", [40] = "g_40", [60] = "g_60", [90] = "g_90", [110] = "g_110" })
  dev.wait(8)
  dev.shot("g_won_a")
  dev.wait(30)
  dev.shot("g_won_b")
  dev.log("first", first, "second (14 ticks late)", second, "difference", second and first and second - first)

  -- no ghost influence: the fast inputs again must give the first time again
  dev.wait(40)
  dev.hold("jump", 2)
  dev.wait_until(function() return A.state == "ready" end, 60)
  local third = run(0)
  dev.log("third (same inputs as the first, now with a ghost in the room)", third, third == first and "SAME" or "DIFFERENT")
end
