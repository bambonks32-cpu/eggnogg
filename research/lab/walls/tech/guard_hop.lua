-- From a hang, wall jump + hold toward passes over an armed opponent 40 px out holding a high guard.
return function(lab) local L = lab.include("twlib")
  lab.reset(); L.box(14, 15, 3, 21); lab.place(0, { x = 786, facing = -1 }); lab.place(1, { x = 824, facing = -1, sword = true })
  lab.run(40, { {1, 1, "jump"}, {1, 40, "left"} }, "up", { log = false })
  local dead = false
  lab.run(90, function(t) return t == 1 and "jump+right" or "right" end, "up", { log = false, each = function() if L.st(lab, 0) == "dead" then dead = true end end })
  return L.ok(lab, "guard_hop", not dead and lab.p(0).x > lab.p(1).x, ("p0 x %.1f p1 x %.1f dead %s"):format(lab.p(0).x, lab.p(1).x, tostring(dead))) end
