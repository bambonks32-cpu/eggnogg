-- Guard switch: hold up 5 ticks -> full high guard (-40); release -> drifts back to middle.
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  C.duel(200)
  lab.run(5, "up", nil, { log=false })
  local g5 = C.guard(0)
  lab.run(15, nil, nil, { log=false })
  lab.note(("RESULT t01_guard_switch %s (guard after 5 held ticks %.1f, 15 ticks after release %.1f)"):format((g5 <= -39.9 and C.guard(0) > -9) and "ok" or "FAIL", g5, C.guard(0)))
end
