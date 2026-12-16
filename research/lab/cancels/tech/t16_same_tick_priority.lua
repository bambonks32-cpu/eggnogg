-- Same-tick priorities: stance attack+jump = stab; stance down+attack+jump = duck; landing tick jump+attack = jump
return function(lab) local D = lab.include("D").init(lab)
  D.setup(600, 1, true, 1040, -1, true)
  local a = D.rec(2, function(t) return t == 1 and "attack+jump" or nil end)
  D.setup(600, 1, true, 1040, -1, true)
  local b = D.rec(2, function(t) return t == 1 and "down+attack+jump" or "down" end)
  D.setup(560, 1, true, 1040, -1, true)
  lab.run(40, "right", nil, { log = false })
  local c = D.rec(40, function(t) if t == 1 then return "right+jump" end if t == 37 then return "right+jump+attack" end return "right" end)
  D.res("t16_same_tick_priority", a[1].l == "b" and b[1].l == "d" and c[37].l == "j", ("aj=%s daj=%s land_ja=%s"):format(a[1].l, b[1].l, c[37].l))
end
