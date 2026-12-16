-- Jump-tick slide: from a run, toward+down+jump on one tick gives a slide, not a jump
return function(lab) local D = lab.include("D").init(lab)
  D.setup(600, 1, true, 1040, -1, true)
  lab.run(20, "right", nil, { log = false })
  local r = D.rec(5, function(t) return t == 1 and "right+down+jump" or "right+down" end)
  D.res("t05_jump_tick_slide", r[1].l == "d" and r[1].sub == 1, ("tick1 %s sub %d"):format(r[1].l, r[1].sub))
end
