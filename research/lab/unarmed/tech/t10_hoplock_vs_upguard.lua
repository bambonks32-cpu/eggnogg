-- MAP=tools/cloud/test_arena. A dummy that holds up during the hop chain blocks hop 3+; relaunching with
-- right+jump+attack (punches at mid) kills it anyway at tick 135.
return function(lab)
  stand(lab, 700, 1, 728, -1)
  local dead
  lab.run(240, function(t) if t == 1 then return "down+right+jump+attack" end
      return (t % 2 == 1) and "right+jump+attack" or "right" end,
    function(t) if t > 10 then return "up" end end,
    { log = false, stop = function(t) if lab.p(1).dead then dead = t; return true end end })
  verdict(lab, "t10 hop lock vs up guard", dead and dead <= 140, ("victim died t%s (expected 135)"):format(tostring(dead)))
end
