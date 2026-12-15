-- Single wall: jump, wall jumps 18, 18, 14 ticks after the previous jump, hold toward: 72.28 px.
return function(lab) local L = lab.include("twlib")
  lab.reset(); L.box(14, 15, 3, 21); lab.place(0, { x = 786, facing = -1 }); L.park(lab); lab.run(6, nil, nil, { log = false })
  local cnt, last, ks, m = 0, 1, { 18, 18, 14 }, 1e9
  lab.run(90, function(t, lab) local w = L.wj(lab); if w > cnt then cnt = w; last = t - 1 end
    if t == 1 or (ks[cnt + 1] and t == last + ks[cnt + 1]) then return "jump+left" end; return "left" end,
    nil, { log = false, each = function() m = math.min(m, lab.p(0).y) end })
  return L.ok(lab, "apex_climb", math.abs(L.FL - m - 72.28) < 0.1, ("max feet height %.2f"):format(L.FL - m)) end
