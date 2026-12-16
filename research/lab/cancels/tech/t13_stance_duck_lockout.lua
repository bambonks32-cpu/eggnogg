-- Stance duck lockout: down+jump right after a landing ducks only on stance tick 5 (landing 37 -> duck 42)
return function(lab) local D = lab.include("D").init(lab)
  D.setup(600, 1, true, 1040, -1, true)
  local r = D.rec(50, function(t) if t == 1 then return "jump" end if t == 38 then return "down+jump" end if t > 38 then return "down" end return nil end)
  local s = D.first(r, function(x) return x.l == "d" end)
  D.res("t13_stance_duck_lockout", s == 42, "duck on tick " .. tostring(s))
end
