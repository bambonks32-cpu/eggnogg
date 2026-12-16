-- Map 1 (karate) vs CPU: slide on tick 1 (right+down+jump), then hold right -> CPU dead on tick 79.
return { map = 1, settle_ticks = 0, run = function(lab)
  local D = lab.include("demo")
  local k = D.opening(lab, function(t) if t == 1 then return "right+down+jump" end return "right" end, true)
  D.result(lab, "m1_cpu_slide_push", k == 79, k, "kill tick " .. tostring(k))
end }
