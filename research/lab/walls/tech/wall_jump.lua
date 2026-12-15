-- Wall jump from a hang: vx +2.00, vy -2.60, count 1.
return function(lab) local L = lab.include("twlib")
  L.hang(lab, false); lab.run(1, "jump", nil, { log = false }); local p = lab.p(0)
  return L.ok(lab, "wall_jump", math.abs(p.vx - 2) < 1e-3 and math.abs(p.vy + 2.6) < 1e-3 and L.wj(lab) == 1, ("vx %.3f vy %.3f wj %d"):format(p.vx, p.vy, L.wj(lab))) end
