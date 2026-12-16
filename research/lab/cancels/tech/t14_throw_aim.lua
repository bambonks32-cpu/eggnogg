-- Throw aim until release: up held during the running throw wind-up changes the angle only until tick 15
return function(lab) local D = lab.include("D").init(lab)
  local function go(fromtick)
    D.setup(600, 1, true, 1040, -1, true)
    lab.run(40, "right", nil, { log = false })
    local r = D.rec(20, function(t) local m = "right+attack"; if fromtick and t >= fromtick then m = m .. "+up" end; return m end)
    return r[18].g
  end
  local none, early, late = go(nil), go(5), go(16)
  D.res("t14_throw_aim", math.abs(early - none) > 0.01 and math.abs(late - none) < 0.01, ("angle none %.2f up-from-5 %.2f up-from-16 %.2f"):format(none, early, late))
end
