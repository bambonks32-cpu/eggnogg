-- Mid skewer: in stance, a MID guard tip kills a high/low-guard opponent on contact; walk in with mid guard.
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  C.duel(40, { pre1 = "up" })
  local r = C.go(60, "right", "up")
  lab.note(("RESULT t08_mid_skewer %s (high-guard victim died at %s, walker died %s)"):format((r.d1 and not r.d0) and "ok" or "FAIL", tostring(r.d1), tostring(r.d0)))
end
