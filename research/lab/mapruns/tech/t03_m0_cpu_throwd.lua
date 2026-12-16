-- Map 0 vs CPU: right+down from tick 1, attack held ticks 22-39 (down-aimed running throw) -> CPU dead on tick 40.
return { map = 0, settle_ticks = 0, run = function(lab)
  local D = lab.include("demo")
  local k = D.opening(lab, function(t)
    if t >= 22 and t <= 39 then return "right+down+attack" end
    return "right+down" end, true)
  D.result(lab, "m0_cpu_down_throw", k and k <= 41, k, "kill tick " .. tostring(k))
end }
