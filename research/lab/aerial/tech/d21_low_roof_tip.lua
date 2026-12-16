-- WORKS 21: under a 1-tile ceiling the jump is cut (apex 15.7, lands t25); a plain jump toward a mid guard 30 px away kills
-- with the held tip (open floor: 50-56 px). (8.3)
return function(lab)
  local D = lab.include("dlib")
  lab.reset(); D.box(0, 32, 20, 20)
  lab.place(0, { x = 700, from_y = 345, facing = 1, sword = true }); lab.place(1, { x = 730, from_y = 345, facing = -1, sword = true })
  D.run(lab, 20)
  local top = 1e9
  D.run(lab, 60, function(t) local s = t <= 24 and "right" or ""; if t == 1 then s = s .. "+jump" end; return s end, nil, function() top = math.min(top, lab.p(0).y) end)
  return D.ok(lab, 21, "low-roof tip", D.dead(lab, 1) and not D.dead(lab, 0), ("apex %.1f, p1 dead %s"):format(D.FY - top, tostring(D.dead(lab, 1))))
end
