-- WORKS 13 (map maps/hzpit; pit at x 656..704): idle victim 8 px right of the pit edge, unarmed attacker 48 px further right
-- jumps left and kicks on tick 21: the victim is pushed into the pit and dies; the attacker lives. (9.1)
return function(lab)
  local D = lab.include("dlib")
  if D.tile(680, 152) ~= 20 then lab.note("DEMO 13 kick ringout: SKIPPED (needs maps/hzpit)"); return nil end
  lab.reset()
  lab.place(1, { x = 712, facing = 1, sword = false }); lab.place(0, { x = 760, facing = -1, sword = false })
  D.run(lab, 20)
  D.run(lab, 170, function(t) local s = t <= 36 and "left" or ""; if t == 1 then s = s .. "+jump" end; if t == 21 then s = s .. "+attack" end; return s end)
  return D.ok(lab, 13, "kick ring-out", D.dead(lab, 1) and not D.dead(lab, 0), ("p1 dead %s at x %.1f y %.1f"):format(tostring(D.dead(lab, 1)), lab.p(1).x, lab.p(1).y))
end
