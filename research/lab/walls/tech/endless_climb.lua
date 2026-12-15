-- Armed endless climb in a 1-tile shaft (faces 784 / 800): wj off left, attack+left next tick, buffered wj off the right
-- wall at the end of the stab, wj off the left wall only when touching it. Passes when the feet rise above 200 px.
return function(lab, SIDE) local L = lab.include("twlib")
  lab.reset(); L.box(14, 15, 3, 21); L.box(17, 18, 3, 21); lab.place(0, { x = 785, facing = 1, sword = true }); L.park(lab, SIDE or "L")
  lab.run(8, nil, nil, { log = false }); lab.run(30, { {1, 1, "jump"}, {1, 30, "left"} }, nil, { log = false })
  local wjc, lastside, atk, m, t0 = 0, nil, -1, 1e9, nil
  lab.run(1200, function(t, lab)
    local p = lab.p(0); local w = L.wj(lab); local st = L.st(lab, 0)
    if w > wjc and st == "jump" and not p.grounded then lastside = p.vx > 0 and "L" or "R"; if lastside == "L" then atk = t end end
    wjc = w
    if t == atk then return "attack+left" end
    if st == "jump" then
      local b = (lastside == "L" and t > atk) and "right" or "left"
      if lastside == "R" then b = "left" end
      local nearL = p.x - 784 <= 6
      if (nearL and (lastside ~= "R" or p.x - 784 <= 1)) or (not nearL and lastside ~= "R") then if t % 2 == 0 then b = b .. "+jump" end end
      return b
    end
    return "left" end, nil, { log = false, each = function(t) L.keep(lab); local y = lab.p(0).y; if y < m then m = y end; if not t0 and L.FL - y > 200 then t0 = t end end })
  return L.ok(lab, "endless_climb", t0 ~= nil, ("max feet height %.0f px, passed 200 px at t%s"):format(L.FL - m, tostring(t0))) end
