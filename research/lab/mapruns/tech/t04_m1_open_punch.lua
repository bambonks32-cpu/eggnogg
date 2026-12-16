-- Map 1 (karate) vs idle: hold right, punch (right+attack) on tick 24 -> player 1 dead on tick 74.
return { map = 1, settle_ticks = 0, run = function(lab)
  local D = lab.include("demo")
  local k = D.opening(lab, function(t) if t == 24 then return "right+attack" end return "right" end, false)
  D.result(lab, "m1_open_punch", k == 74, k, "kill tick " .. tostring(k))
end }
