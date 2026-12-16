-- WORKS 01: armed standing jump toward an idle unarmed opponent 56 px away, tap attack on jump tick 19: he dies. (report 2.3)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 760, 56, true, false)
  D.run(lab, 70, function(t) local s = t <= 36 and "right" or ""; if t == 1 then s = s .. "+jump" end; if t == 19 then s = s .. "+attack" end; return s end)
  return D.ok(lab, 1, "air fleche", D.dead(lab, 1) and not D.dead(lab, 0), "p1 dead=" .. tostring(D.dead(lab, 1)))
end
