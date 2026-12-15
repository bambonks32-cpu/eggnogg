-- ENV=pits. Walk into a passive dummy 20 px from the pit edge and push it off; release when it leaves the floor.
return function(lab)
  stand(lab, 847, 1, 860, -1)
  local rel
  lab.run(140, function(t) local q = lab.p(1); if q.dead or not q.grounded then rel = rel or t; return nil end
    if rel then return nil end return "right" end, nil, { log = false })
  local p1, p0 = lab.p(1), lab.p(0)
  verdict(lab, "t02 push off", p1.dead and not p0.dead, ("released t%s victim dead=%s attacker dead=%s"):format(tostring(rel), tostring(p1.dead), tostring(p0.dead)))
end
