-- MAP=tools/cloud/test_arena (karate). Hop-kick chain from 28 px kills a passive mid-guard dummy in 79 ticks.
return function(lab)
  stand(lab, 760, 1, 788, -1)
  local dead
  lab.run(120, function(t) return (t % 2 == 1) and "down+right+jump+attack" or "down+right" end, nil,
    { log = false, stop = function(t) if lab.p(1).dead then dead = t; return true end end })
  verdict(lab, "t03 hop chain", dead and dead <= 80, ("victim died t%s (expected 79)"):format(tostring(dead)))
end
