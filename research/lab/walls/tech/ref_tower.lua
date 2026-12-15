-- Reference climb 2 (hard): 4-tile wall (64 px), start against the face. Hold right; jump t1; wall jump when vy >= -1.3,
-- then >= -0.5, then >= -0.1 (i.e. near each apex). Expected ~64 ticks.
return function(lab) local L = lab.include("twlib")
  lab.reset(); L.box(20, 21, 18, 21); lab.place(0, { x = 846, facing = 1, from_y = 345 }); L.park(lab); lab.run(6, nil, nil, { log = false })
  local top, presses = nil, {}
  lab.run(120, function(t, lab) local p = lab.p(0); local th = ({ -1.3, -0.5, -0.1 })[L.wj(lab) + 1]
    if t == 1 then return "jump+right" end
    if t > 6 and th and p.vy >= th and t % 2 == 0 and L.st(lab, 0) == "jump" then presses[#presses + 1] = t; return "jump+right" end
    return "right" end, nil,
    { log = false, each = function(t) local p = lab.p(0); if not top and p.grounded and math.abs(p.y - 287.85) < 1 then top = t end end })
  return L.ok(lab, "ref_tower", top ~= nil, ("on top at t%s (presses %s)"):format(tostring(top), table.concat(presses, ","))) end
