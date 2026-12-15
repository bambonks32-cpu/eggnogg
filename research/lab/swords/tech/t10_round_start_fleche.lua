-- Round start fastest kill vs a passive mid guard: hold right+up from tick 1 (you run, gap 64 > 57), tap attack on tick 8 -> fleche with high guard kills on tick 25.
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  lab.reset()
  local r = C.go(60, C.taps("right+up", {8}), "")
  lab.note(("RESULT t10_round_start_fleche %s (victim death tick %s)"):format((r.d1 and not r.d0) and "ok" or "FAIL", tostring(r.d1)))
end
