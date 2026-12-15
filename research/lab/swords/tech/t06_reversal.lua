-- Reversal: opponent presses up; hold the opposite direction (down) and attack a few ticks later -> opponent disarmed.
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  C.duel(20)
  local r = C.go(60, function(t) local s = (t >= 3) and "down" or ""; if t == 7 then s = s .. "+attack" end; return s end, "up")
  lab.note(("RESULT t06_reversal %s (presser p1 lost sword at %s, stun %d)"):format((r.l1 and r.stun1 > 0) and "ok" or "FAIL", tostring(r.l1), r.stun1))
end
