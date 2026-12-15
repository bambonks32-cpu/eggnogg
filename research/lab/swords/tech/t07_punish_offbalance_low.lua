-- Punish a self-offbalanced opponent with a LOW stab (opponent attacked from mid into your high guard at gap 20).
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  C.duel(20, { pre1 = "up" })
  local r = C.go(60, C.taps("", {1}), function(t) local h = (t < 2) and "up" or "down"; if t == 10 then h = h .. "+attack" end; return h end)
  lab.note(("RESULT t07_punish_offbalance_low %s (p0 stunned at %s, died at %s)"):format((r.fs0 and r.d0) and "ok" or "FAIL", tostring(r.fs0), tostring(r.d0)))
end
