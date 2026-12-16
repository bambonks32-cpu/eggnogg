-- Map 0 vs idle: right on tick 1, right+attack held from tick 2 for 18 ticks -> player 1 dead on tick 29 (thrown sword).
return { map = 0, settle_ticks = 0, run = function(lab)
  local D = lab.include("demo")
  local k = D.opening(lab, function(t) if t >= 2 and t < 20 then return "right+attack" end return "right" end, false)
  D.result(lab, "m0_open_running_throw", k == 29, k, "kill tick " .. tostring(k))
end }
