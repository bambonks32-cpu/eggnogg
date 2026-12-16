-- ENV=flat: down held, jump re-pressed 2 ticks before landing -> duck pickup at landing +5 (tick 42)
return function(lab)
  local C = lab.include("common"); C.reset(lab)
  lab.place(0, { x = 760, sword = false, facing = 1 }); lab.place(1, { x = 560, sword = true }); C.q(lab, 8)
  C.lying(lab, 764)
  local got
  lab.run(60, { { 1, 1, "jump" }, { 32, 60, "down" }, { 35, 35, "jump" } }, nil, { log = false, each = function(t, lab) if lab.p(0).sword and not got then got = t end end })
  lab.note(((got == 42) and "WORKS" or "FAILS") .. (" t07_landing_duck: armed t%s (want 42)"):format(tostring(got)))
end
