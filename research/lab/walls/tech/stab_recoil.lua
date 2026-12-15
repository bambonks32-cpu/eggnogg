-- 1-tile shaft: wall jump then a forward stab with the tip in the other wall: 3-tick freeze and bounce.
return function(lab) local L = lab.include("twlib")
  lab.reset(); L.box(14, 15, 3, 21); L.box(17, 18, 3, 21); lab.place(0, { x = 785, facing = 1, sword = true }); L.park(lab)
  lab.run(30, { {1, 1, "jump"}, {1, 30, "left"} }, nil, { log = false })
  local mf = 0
  lab.run(20, { {1, 1, "jump"}, {2, 2, "attack"}, {1, 20, "right"} }, nil, { log = false, each = function() mf = math.max(mf, L.frz(lab)) end })
  return L.ok(lab, "stab_recoil", mf == 3, ("max freeze %d"):format(mf)) end
