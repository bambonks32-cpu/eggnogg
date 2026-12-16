-- WORKS 06: dropped exactly over the head (dx 0) with no input: keeps bouncing (3+ bounces in 90 ticks). (2.4)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 600, 200, false, false)
  lab.place(0, { x = 800, y = D.FY - 30, vx = 0, vy = 0 })
  local n, pv = 0, 0
  D.run(lab, 90, nil, nil, function() local p = lab.p(0); if pv > 0 and p.vy < 0 then n = n + 1 end; pv = p.vy end)
  return D.ok(lab, 6, "pogo", n >= 3, n .. " bounces")
end
