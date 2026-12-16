-- WORKS 18: armed jump with no air attack toward a HIGH guard 82 px away, down+attack on the landing tick (37): the low stab kills. (10.4)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 700, 82, true, true, "up")
  D.run(lab, 80, function(t) local s = t <= 36 and "right" or ""; if t == 1 then s = s .. "+jump" end; if t == 37 then s = s .. "+down+attack" end; return s end, "up")
  return D.ok(lab, 18, "empty jump low", D.dead(lab, 1) and not D.dead(lab, 0), "p1 dead=" .. tostring(D.dead(lab, 1)))
end
