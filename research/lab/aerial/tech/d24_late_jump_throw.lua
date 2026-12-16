-- WORKS 24: p1 (armed, 200 px away) jump-throws (jump t1, attack held t3-19, release t18). Standing still, unarmed p0 dies;
-- jumping 20 ticks after the release he survives. (12.2)
return function(lab)
  local D = lab.include("dlib")
  local function p1in(t) local x = t == 1 and "jump" or ""; if t >= 3 and t < 20 then x = x .. "+attack" end; return x end
  D.pair(lab, 700, 200, false, true)
  local base = lab.save()
  D.run(lab, 120, nil, p1in)
  local stand = D.dead(lab, 0)
  lab.load(base)
  D.run(lab, 120, function(t) return t == 38 and "jump" or "" end, p1in)
  local jumped = D.dead(lab, 0)
  return D.ok(lab, 24, "late jump over a long throw", stand and not jumped, ("standing dies %s, late jump dies %s"):format(tostring(stand), tostring(jumped)))
end
