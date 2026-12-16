-- WORKS 04: armed jump toward a mid guard 56 px away with NO attack: the held tip kills on contact. (2.2)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 760, 56, true, true)
  D.run(lab, 60, function(t) local s = t <= 36 and "right" or ""; if t == 1 then s = s .. "+jump" end; return s end)
  return D.ok(lab, 4, "passive blade", D.dead(lab, 1) and not D.dead(lab, 0), "p1 dead=" .. tostring(D.dead(lab, 1)))
end
