-- Whiff punish: opponent (high guard) whiffs a stab from gap 50; mid stab 10 ticks after their press kills without trade.
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  C.duel(50, { pre1 = "up" })
  local r = C.go(70, C.taps("", {15}), C.taps("up", {5}))
  lab.note(("RESULT t09_whiff_punish %s (victim death %s, punisher death %s)"):format((r.d1 and not r.d0) and "ok" or "FAIL", tostring(r.d1), tostring(r.d0)))
end
