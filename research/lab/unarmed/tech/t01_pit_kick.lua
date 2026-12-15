-- ENV=pits. Kick an unarmed mid-guard dummy standing 20 px from the pit edge (x=880) into the pit (up-aimed kick).
return function(lab)
  stand(lab, 832, 1, 860, -1)
  lab.run(120, { { 1, 120, "up" }, { 4, 4, "up+attack" } }, nil, { log = false })
  local p1, p0 = lab.p(1), lab.p(0)
  verdict(lab, "t01 pit kick", p1.dead and p1.y > 180 and not p0.dead, ("victim dead=%s y=%.1f attacker dead=%s"):format(tostring(p1.dead), p1.y, tostring(p0.dead)))
end
