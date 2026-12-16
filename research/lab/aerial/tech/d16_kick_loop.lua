-- WORKS 16: unarmed vs an idle unarmed victim 40 px away: jump+kick (tick 15); on every landing tick press jump again and kick
-- 12 ticks after it: 4 kicks of 25 kill (about tick 151). (10.2)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 760, 40, false, false)
  local J, hits = 1, 0
  local hp = 100
  D.run(lab, 260, function(t)
    local p = lab.p(0)
    if t == J then return "jump+right" end
    if (J == 1 and t == 15) or (J > 1 and t == J + 12) then return "attack+right" end
    if t > J + 3 and p.grounded then J = t + 1; return "jump+right" end
    return "right"
  end, nil, function() if D.hp(lab, 1) < hp then hits = hits + 1; hp = D.hp(lab, 1) end end, function() return D.dead(lab, 1) end)
  return D.ok(lab, 16, "kick loop", D.dead(lab, 1), ("hits %d, p1 dead %s"):format(hits, tostring(D.dead(lab, 1))))
end
