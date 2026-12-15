-- shared: P0 kills P1 with a high stab from the base state (both armed, mid guard)
return function(lab)
  local fired = false
  lab.run(80, function(t, L) if fired then return "up" end if L.p(1).x - L.p(0).x <= 34 and t > 6 then fired = true return "up+attack" end return "right+up" end, nil,
    { log = false, stop = function(t, L) return L.p(1).dead end })
  return lab.p(1).dead
end
