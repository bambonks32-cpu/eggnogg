-- Armed: from a hang, wall jump + toward, attack 3 ticks later: kills an opponent 64 px out holding a high guard.
return function(lab) local L = lab.include("twlib")
  lab.reset(); L.box(14, 15, 3, 21); lab.place(0, { x = 786, facing = -1, sword = true }); lab.place(1, { x = 848, facing = -1, sword = true })
  lab.run(40, { {1, 1, "jump"}, {1, 40, "left"} }, "up", { log = false })
  local d1, d0 = false, false
  lab.run(90, function(t) return (t == 1 and "jump+right") or (t == 4 and "attack+right") or "right" end, "up",
    { log = false, each = function() if L.st(lab, 1) == "dead" then d1 = true end; if L.st(lab, 0) == "dead" then d0 = true end end })
  return L.ok(lab, "wj_air_stab", d1 and not d0, ("opponent dead %s, performer dead %s"):format(tostring(d1), tostring(d0))) end
