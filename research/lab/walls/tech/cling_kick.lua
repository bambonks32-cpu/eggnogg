-- Unarmed attack from a hang: kick vx 2.25, lands about 33 px out, count stays 0.
return function(lab) local L = lab.include("twlib")
  L.hang(lab, false); local tl, d
  lab.run(40, { {1, 1, "attack"} }, nil, { log = false, each = function(t) if not tl and t > 1 and lab.p(0).grounded then tl = t; d = lab.p(0).x - 784 end end })
  return L.ok(lab, "cling_kick", math.abs(d - 33) < 2, ("landed t%s %.1f px out, wj %d"):format(tostring(tl), d, L.wj(lab))) end
