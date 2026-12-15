-- Press disarm: blades bound (gap <= 26), start holding up (or down), attack 2..8 ticks later -> opponent disarmed + stunned 30.
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  C.duel(20)
  local r = C.go(60, C.taps("up", {4}), nil)
  lab.note(("RESULT t05_press_disarm %s (victim lost sword at %s, stunned %d ticks)"):format((r.l1 and r.stun1 == 30) and "ok" or "FAIL", tostring(r.l1), r.stun1))
end
