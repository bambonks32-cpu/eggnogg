-- Standing stab at gap 43 kills a guard of another height (mid stab vs high guard), dies on tick 9.
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  C.duel(43, { pre1 = "up" })
  local r = C.go(40, C.taps("", {1}), "up")
  C.duel(44, { pre1 = "up" })
  local r2 = C.go(40, C.taps("", {1}), "up")
  lab.note(("RESULT t02_stab_max_range %s (gap43 death tick %s, gap44 %s)"):format((r.d1 and not r2.d1) and "ok" or "FAIL", tostring(r.d1), tostring(r2.d1)))
end
