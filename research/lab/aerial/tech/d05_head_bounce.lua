-- WORKS 05: fall onto a standing head from 30 px: bounce vy -1.85 and the victim is squashed (duck, 0x88 = 2). (2.4, 7.1)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 600, 200, false, false)
  lab.place(0, { x = 800, y = D.FY - 30, vx = 0, vy = 0 })
  local vb, sq, pv = nil, false, 0
  D.run(lab, 30, nil, nil, function() local p = lab.p(0); if not vb and pv > 0 and p.vy < 0 then vb = p.vy end; pv = p.vy; sq = sq or D.squashed(lab, 1) end)
  return D.ok(lab, 5, "head bounce", vb and math.abs(vb + 1.85) < 0.01 and sq, ("vy after bounce %s, squashed %s"):format(tostring(vb), tostring(sq)))
end
