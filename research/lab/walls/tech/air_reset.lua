-- Armed: two wall jumps, then an air tap attack resets the count to 0.
return function(lab) local L = lab.include("twlib")
  L.hang(lab, true); lab.run(18, { {1, 1, "jump"}, {2, 18, "left"} }, nil, { log = false })
  lab.run(1, "jump+left", nil, { log = false }); local a = L.wj(lab)
  lab.run(1, "attack", nil, { log = false }); local s = L.st(lab, 0)
  lab.run(30, nil, nil, { log = false })
  return L.ok(lab, "air_reset", a == 2 and L.wj(lab) == 0, ("count before %d, state %s, count after stab %d (%s)"):format(a, s, L.wj(lab), L.st(lab, 0))) end
