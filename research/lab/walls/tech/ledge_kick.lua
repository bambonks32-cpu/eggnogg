-- Armed glide off a ledge (edge x 784), jump at leave+6: wall jump off the ledge face, vx +2.0 forward.
return function(lab) local L = lab.include("twlib")
  lab.reset(); L.box(0, 15, 12, 21); lab.place(0, { x = 754, facing = 1, sword = true, from_y = 100 }); L.park(lab)
  lab.run(6, nil, nil, { log = false })
  local Lt, res
  lab.run(60, function(t, lab) local p = lab.p(0)
    if not Lt and not p.grounded and t > 2 then Lt = t end
    if Lt and t == Lt + 6 then return "jump" end
    if p.x < 778 and t < 40 then return "right" end
    return "" end, nil, { log = false, each = function(t) if Lt and t == Lt + 6 then local p = lab.p(0); res = { p.vx, p.vy, L.wj(lab) } end end })
  return L.ok(lab, "ledge_kick", res and math.abs(res[1] - 2) < 1e-3 and res[3] == 1, res and ("leave t%d vx %.2f vy %.2f wj %d"):format(Lt, res[1], res[2], res[3]) or "no leave") end
