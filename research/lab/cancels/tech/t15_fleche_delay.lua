-- Fleche delay: re-press attack on wind-up tick 6 and hold it through tick 10 -> the lunge starts at release (tick 11) instead of tick 7
return function(lab) local D = lab.include("D").init(lab)
  D.setup(600, 1, true, 1040, -1, true)
  lab.run(40, "right", nil, { log = false })
  local r = D.rec(20, function(t) if t == 1 or (t >= 6 and t <= 10) then return "right+attack" end return "right" end)
  local s = D.first(r, function(x) return x.l == "b" end)
  D.res("t15_fleche_delay", s ~= nil and s > 7, "lunge (stab state) on tick " .. tostring(s) .. " (plain fleche: 7)")
end
