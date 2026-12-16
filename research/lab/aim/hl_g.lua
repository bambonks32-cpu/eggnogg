-- The reload, pressed early: down + jump held from so many ticks after the release.
-- On which tick is the sword in the hand, and when can the next throw leave?
return function(dev)
  local A, game = dev.arcade, dev.game
  dev.wait_until(function() return A.state == "hub" end)
  dev.wait(20)
  A.go("r1_highlow")
  dev.wait_until(function() return A.room_id == "r1_highlow" and A.state == "card" end, 2000)
  dev.wait(20)
  dev.hold("jump", 2)
  dev.wait_until(function() return A.state == "ready" end, 60)
  local function try(label, after, hold, buttons)
    A.ask_retry()
    dev.wait(3)
    dev.wait_until(function() return A.state == "ready" end, 60)
    dev.wait(10)
    dev.hold("right", 1)
    dev.hold("right attack down", 16)          -- the sword leaves on tick 17
    dev.wait(after - 1)                        -- the press comes `after` ticks after the release tick
    local armed, states = nil, {}
    for t = 1, 60 do
      dev.set(t <= hold and buttons or 0)
      dev.step()
      local p = game.player(0)
      states[#states + 1] = p.state
      if p.sword and not armed then armed = A.tick end
    end
    dev.set(0)
    -- then the fastest second throw: lead tick, wind-up
    local out = ("%-34s press tick %d: armed on tick %s"):format(label, 17 + after, tostring(armed))
    dev.log(out .. "  states " .. table.concat(states, "", 1, 30))
  end
  for _, after in ipairs({ 3, 7, 9, 11, 13, 15, 17, 18, 19, 21 }) do
    try(("held 12 ticks from release+%d"):format(after), after, 12, "down jump")
  end
  for _, after in ipairs({ 9, 13, 17, 18, 19 }) do
    try(("tap of 2 ticks at release+%d"):format(after), after, 2, "down jump")
  end
  dev.log("## DONE")
end
