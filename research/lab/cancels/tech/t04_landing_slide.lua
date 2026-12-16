-- Landing slide: in a running jump hold toward+down and press jump 3 ticks before landing -> slide on landing+5 (tick 42)
return function(lab) local D = lab.include("D").init(lab)
  D.setup(560, 1, false, 1040, -1, true)
  lab.run(40, "right", nil, { log = false })
  local r = D.rec(60, function(t) if t == 1 then return "right+jump" end if t < 34 then return "right" end
    if t == 34 then return "right+down+jump" end return "right+down" end)
  local s = D.first(r, function(x) return x.l == "d" and x.sub == 1 end)
  D.res("t04_landing_slide", s == 42, ("slide on tick %s, vx %.2f"):format(tostring(s), s and r[s].vx or 0))
end
