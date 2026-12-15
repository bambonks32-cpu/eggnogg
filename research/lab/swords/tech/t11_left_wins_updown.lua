-- Up-vs-down bind: only the LEFT player's stab offbalances; the right player's is merely blocked.
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  C.duel(20, { pre0 = "up", pre1 = "down" })
  local a = C.go(50, C.taps("up", {3}), "down")
  C.duel(20, { pre0 = "up", pre1 = "down" })
  local b = C.go(50, "up", C.taps("down", {3}))
  lab.note(("RESULT t11_left_wins_updown %s (left attacks: right stunned=%s; right attacks: anyone stunned=%s)"):format((a.fs1 and not b.fs0 and not b.fs1) and "ok" or "FAIL", tostring(a.fs1 ~= nil), tostring((b.fs0 or b.fs1) ~= nil)))
end
