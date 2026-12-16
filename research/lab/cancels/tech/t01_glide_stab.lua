-- Glide stab: at full run release the direction and press attack on the same tick -> instant stab, vx > 4.4
return function(lab) local D = lab.include("D").init(lab)
  D.setup(600, 1, true, 1040, -1, true)
  lab.run(40, "right", nil, { log = false })
  local r = D.rec(5, function(t) return t == 1 and "attack" or nil end)
  D.res("t01_glide_stab", r[1].l == "b" and r[1].vx > 4.4, ("tick1 state %s vx %.2f"):format(r[1].l, r[1].vx))
end
