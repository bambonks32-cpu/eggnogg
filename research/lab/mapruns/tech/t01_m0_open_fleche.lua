-- Map 0 vs idle: hold right+up, tap attack on tick 8 -> player 1 dead on tick 25.
return { map = 0, settle_ticks = 0, run = function(lab)
  local D = lab.include("demo")
  local k = D.opening(lab, function(t) if t == 8 then return "right+up+attack" end return "right+up" end, false)
  D.result(lab, "m0_open_fleche_high", k == 25, k, "kill tick " .. tostring(k))
end }
