-- ENV=flat: slide pickup, then the earliest throw (attack on slide tick 20 -> release slide tick 35)
return function(lab)
  local C = lab.include("common"); C.reset(lab)
  lab.place(0, { x = 640, sword = false, facing = 1 }); lab.place(1, { x = 545, sword = true, facing = 1 }); C.q(lab, 12)
  local rel, prev, pick = nil, false, nil
  lab.run(80, function(t)
    local b = "right"
    if t >= 21 and t <= 30 then b = b .. "+down" end
    if t == 21 then b = b .. "+jump" end
    if t >= 41 and t <= 60 then b = b .. "+attack" end
    return b
  end, nil, { log = false, each = function(t, lab)
    if t == 20 then C.lying(lab, lab.p(0).x + 20) end
    local p = lab.p(0)
    if p.sword and not pick then pick = t end
    if pick and not p.sword and not rel then rel = t end
  end })
  lab.note(((pick and rel == 56) and "WORKS" or "FAILS") .. (" t02_slide_throw: slide t21, picked t%s, release t%s (want 56)"):format(tostring(pick), tostring(rel)))
end
