-- WORKS 02: unarmed jump toward an armed mid guard 40 px away, attack on tick 15: 25 damage and his sword is knocked away. (2.3, 7.1)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 760, 40, false, true)
  D.run(lab, 45, function(t) if t == 1 then return "jump+right" end; if t == 15 then return "attack+right" end; return t < 36 and "right" or "" end)
  return D.ok(lab, 2, "air kick disarm", D.hp(lab, 1) == 75 and not D.armed(lab, 1), ("p1 hp %d armed %s"):format(D.hp(lab, 1), tostring(D.armed(lab, 1))))
end
