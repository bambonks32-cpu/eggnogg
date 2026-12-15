-- Wall jump 5 px from the face without ever touching it.
return function(lab) local L = lab.include("twlib")
  lab.reset(); L.box(14, 15, 3, 21); lab.place(0, { x = 789, y = 300, vx = 0, vy = 0, facing = 1 }); L.park(lab)
  local touched = false
  lab.run(8, { {8, 8, "jump"} }, nil, { log = false, each = function() if bit.band(lab.p(0).col, 8) ~= 0 then touched = true end end })
  local p = lab.p(0)
  return L.ok(lab, "contactless_wj", math.abs(p.vx - 2) < 1e-3 and not touched, ("x %.2f vx %.2f vy %.2f touched %s"):format(p.x, p.vx, p.vy, tostring(touched))) end
