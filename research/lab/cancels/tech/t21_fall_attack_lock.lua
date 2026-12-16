-- Fall attack lock (ENV=ledges): after running off a ledge, attack pressed on fall ticks 1-5 comes out on fall tick 6
return function(lab) local D = lab.include("D").init(lab)
  D.setup(800, -1, true, 1000, -1, true)
  local F0, at = nil, nil
  local r = D.rec(80, function(t) if F0 and t == F0 + 2 then return "left+attack" end return "left" end)
  F0 = D.first(r, function(x) return x.l == "j" end)
  D.setup(800, -1, true, 1000, -1, true)
  r = D.rec(80, function(t) if t == F0 + 2 then return "left+attack" end return "left" end)
  at = D.first(r, function(x) return x.l == "t" end)
  D.res("t21_fall_attack_lock", at == F0 + 6, ("left ground %s, press %s, wind-up %s"):format(tostring(F0), tostring(F0 + 2), tostring(at)))
end
