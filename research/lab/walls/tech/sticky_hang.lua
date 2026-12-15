-- A settled hang survives 600 ticks with nothing held; down drops it.
return function(lab) local L = lab.include("twlib")
  L.hang(lab, false); local y0 = lab.p(0).y
  lab.run(600, nil, nil, { log = false }); local y1 = lab.p(0).y
  lab.run(40, "down", nil, { log = false }); local p = lab.p(0)
  return L.ok(lab, "sticky_hang", math.abs(y1 - y0) < 0.01 and p.grounded, ("hang %.1f px, after 600 t %.1f, after down grounded %s"):format(L.FL - y0, L.FL - y1, tostring(p.grounded))) end
