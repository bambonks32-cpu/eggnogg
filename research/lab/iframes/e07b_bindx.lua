-- what in the position decides the high/low bind winner? sweep base x finely, record angles, leader, camera
return function(lab)
  local C = lab.include("c2"); C.init(lab)
  for bx = 1240, 1440, 8 do
    local cells = {}
    for _, a in ipairs({ 0, 1 }) do
      for _, side in ipairs({ "L", "R" }) do
        local v = 1 - a
        lab.reset()
        local af = side == "L" and 1 or -1
        C.put(a, bx, af, true); C.put(v, bx + af * 16, -af, true)
        lab.run(22, a == 0 and "up" or "down", a == 1 and "up" or "down", { log = false })
        local ang = ("%.0f/%.0f"):format(lab.peek(a, 0xC0, "f32"), lab.peek(v, 0xC0, "f32"))
        local ch = C.trial(60, a, v, function(t) return t == 1 and "up+attack" or "up" end, "down")
        cells[#cells + 1] = ("p%d%s:%s(%s)"):format(a, side, ch, ang)
      end
    end
    local cam = lab.camera and lab.camera() or nil
    lab.note(("X bx %d | %s | leader %s cam %s"):format(bx, table.concat(cells, " "), tostring(lab.leader()), type(cam) == "table" and tostring(cam.x or cam[1]) or tostring(cam)))
  end
  -- midpoint rule check: both players far from 1320, gap 16, attacker left, varying victim x only
end
