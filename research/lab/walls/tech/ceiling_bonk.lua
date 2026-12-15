-- Under a 1-tile ceiling a standing jump bonks at 15.7 px and lands at t25 instead of t37.
return function(lab) local L = lab.include("twlib")
  lab.reset(); L.box(0, 32, 20, 20); lab.place(0, { x = 760, from_y = 345 }); L.park(lab); lab.run(6, nil, nil, { log = false })
  local tl
  lab.run(40, { {1, 1, "jump"} }, nil, { log = false, each = function(t) if not tl and t > 2 and lab.p(0).grounded then tl = t end end })
  return L.ok(lab, "ceiling_bonk", tl == 25, ("landed t%s"):format(tostring(tl))) end
