-- WORKS 17: same loop against an idle ARMED victim: the first kick disarms, p0 catches the sword in the air (~tick 45) and his
-- held tip kills the victim (~tick 85). (10.2)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 760, 40, false, true)
  local J, caught = 1, nil
  D.run(lab, 200, function(t)
    local p = lab.p(0)
    if t == J then return "jump+right" end
    if (J == 1 and t == 15) or (J > 1 and t == J + 12) then return "attack+right" end
    if t > J + 3 and p.grounded then J = t + 1; return "jump+right" end
    return "right"
  end, nil, function(t) if not caught and D.armed(lab, 0) and not lab.p(0).grounded then caught = t end end, function() return D.dead(lab, 1) end)
  return D.ok(lab, 17, "air steal", caught ~= nil and D.dead(lab, 1), ("caught in the air at t%s, p1 dead %s"):format(tostring(caught), tostring(D.dead(lab, 1))))
end
