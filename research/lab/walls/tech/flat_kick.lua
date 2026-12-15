-- Down + jump from a hang: vx 2.00, vy 0.15, lands about 16 px out.
return function(lab) local L = lab.include("twlib")
  L.hang(lab, false); local tl
  lab.run(40, { {1, 1, "jump+down"} }, nil, { log = false, each = function(t) if not tl and t > 1 and lab.p(0).grounded then tl = t end end })
  local p = lab.p(0)
  return L.ok(lab, "flat_kick", tl and tl <= 20 and math.abs(p.x - 784 - 16) < 3, ("landed t%s at %.1f px out"):format(tostring(tl), p.x - 784)) end
