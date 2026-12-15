-- Fall 20 ticks past a ledge face (top y 192), then hold toward and wall jump at every chance: back on top.
return function(lab) local L = lab.include("twlib")
  lab.reset(); L.box(0, 15, 12, 21); lab.place(0, { x = 786, y = 191.85, vx = 0, vy = 0 }); L.park(lab)
  local press, top = -5, nil
  lab.run(150, function(t, lab) local p = lab.p(0); if t <= 20 then return "" end
    if t == 21 or (p.vy >= -2 and t - press > 1) then press = t; return "left+jump" end; return "left" end,
    nil, { log = false, each = function(t) local p = lab.p(0); if not top and p.grounded and math.abs(p.y - 191.85) < 1 then top = t end end })
  return L.ok(lab, "pit_recovery", top ~= nil, ("back on top at t%s (32 px below the top at the first wall jump)"):format(tostring(top))) end
