-- After one wall jump, clinging again slides at 0.428 px/t.
return function(lab) local L = lab.include("twlib")
  lab.reset(); L.box(14, 15, 3, 21); lab.place(0, { x = 786, facing = -1 }); L.park(lab); lab.run(6, nil, nil, { log = false })
  lab.run(36, { {1, 1, "jump"}, {18, 18, "jump"}, {1, 36, "left"} }, nil, { log = false })
  local ys = {}
  lab.run(40, "left", nil, { log = false, each = function(t) ys[t] = lab.p(0).y end })
  local v = (ys[40] - ys[30]) / 10
  return L.ok(lab, "wall_slide", math.abs(v - 0.428) < 0.01, ("slide %.3f px/t, count %d"):format(v, L.wj(lab))) end
