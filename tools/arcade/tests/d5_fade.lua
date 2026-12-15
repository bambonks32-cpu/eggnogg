-- How long does the game take to fade from one big room's colours to another's?
return function(dev)
  local A = dev.arcade
  dev.wait_until(function() return A.state == "hub" end)
  A.hud = false
  dev.wait(60)
  A.settle_ticks = 200
  A.enter("t_line")
  local at = 0
  for _, t in ipairs({ 1, 5, 10, 15, 20, 30, 40, 60, 90, 120, 160 }) do
    dev.wait(t - at)
    at = t
    dev.shot(("f_%03d"):format(t))
  end
end
