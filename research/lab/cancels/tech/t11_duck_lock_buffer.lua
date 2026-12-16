-- Duck lock buffer: attack pressed on duck ticks 7-16 (down held) stabs on tick 16
return function(lab) local D = lab.include("D").init(lab)
  D.setup(600, 1, true, 1040, -1, true)
  local r = D.rec(20, function(t) return t == 1 and "down+jump" or (t == 10 and "down+attack" or "down") end)
  local s = D.first(r, function(x) return x.l == "b" end)
  D.res("t11_duck_lock_buffer", s == 16, "stab on tick " .. tostring(s))
end
