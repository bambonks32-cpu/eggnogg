-- ENV=flat: kill with a throw, duck during the kill freeze next to a spare sword: armed when the freeze ends (K+7)
return function(lab)
  local C = lab.include("common"); C.reset(lab)
  lab.place(0, { x = 700, sword = true, facing = 1 }); lab.place(1, { x = 800, sword = false, facing = -1 }); C.q(lab, 8)
  local K, got
  lab.run(140, function(t)
    if t == 1 then return "right" end
    if t <= 17 then return "right+attack" end
    if K and t == K + 1 then return "down+jump" end
    if K and t > K + 1 then return "down" end
    return ""
  end, nil, { log = false, each = function(t, lab)
    if t == 30 then C.lying(lab, lab.p(0).x + 4) end
    if lab.p(1).dead and not K then K = t end
    if lab.p(0).sword and t > 17 and not got then got = t end
  end })
  lab.note(((K and got == K + 7) and "WORKS" or "FAILS") .. (" t06_hitstop_duck: kill t%s, armed t%s"):format(tostring(K), tostring(got)))
end
