-- Guard preset: the guard angle moves from stab tick 17 when up is held during the stab
return function(lab) local D = lab.include("D").init(lab)
  D.setup(600, 1, true, 1040, -1, true)
  local a = D.rec(30, function(t) return t == 1 and "attack" or nil end)
  D.setup(600, 1, true, 1040, -1, true)
  local b = D.rec(30, function(t) return t == 1 and "attack" or "up" end)
  local s = D.first(b, function(x, t) return math.abs(x.g - a[t].g) > 0.01 end, 2)
  D.res("t10_guard_preset", s == 17, "guard differs from tick " .. tostring(s))
end
