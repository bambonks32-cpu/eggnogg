return function(lab)
  local C = lab.include("c2"); C.init(lab)
  lab.reset(); C.put(0, 1300, 1, true); C.put(1, 1400, -1, false)
  lab.run(22, nil, nil, { log = false })
  lab.kill(1)
  local R = 0
  lab.run(200, nil, nil, { log = false, stop = function(t) R = t; return not lab.p(1).dead end })
  lab.note(("R %d p1 x %.1f y %.1f sw %s unarmed %s"):format(R, lab.p(1).x, lab.p(1).y, tostring(lab.p(1).sword), tostring(lab.p(1).unarmed)))
  lab.place(1, { x = 1316, from_y = 120, facing = -1, sword = false })
  lab.run(30, { { 1, 1, "attack" } }, nil, { log = false, each = function(t)
    lab.note(("t%d p0 %s x%.1f | p1 %s x%.1f y%.1f inv %d hp %d sw %s"):format(t, C.stname(0), lab.p(0).x, C.stname(1), lab.p(1).x, lab.p(1).y, C.inv(1), C.hp(1), tostring(lab.p(1).sword))) end })
end
