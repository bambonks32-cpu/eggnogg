-- Reference climb 1 (easy): 3-tile wall (48 px), start standing against its face (x 846, face 848).
-- Inputs: hold right; jump on t1, t6, t22. Goal: stand on top. Expected ~41 ticks.
return function(lab) local L = lab.include("twlib")
  lab.reset(); L.box(20, 21, 19, 21); lab.place(0, { x = 846, facing = 1, from_y = 345 }); L.park(lab); lab.run(6, nil, nil, { log = false })
  local top
  lab.run(90, function(t) if t == 1 or t == 6 or t == 22 then return "jump+right" end; return "right" end, nil,
    { log = false, each = function(t) local p = lab.p(0); if not top and p.grounded and math.abs(p.y - 303.85) < 1 then top = t end end })
  return L.ok(lab, "ref_step_up", top ~= nil, ("on top at t%s"):format(tostring(top))) end
