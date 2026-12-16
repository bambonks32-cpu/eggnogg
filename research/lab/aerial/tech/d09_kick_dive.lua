-- WORKS 09: air kick pressed at the top of a 128 px fall: no speed cap (vy passes 3.14, reaches ~6). (7.2)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 600, 400, false, false)
  lab.place(0, { x = 700, y = D.FY - 128, vx = 0, vy = 0 })
  local vmax = 0
  D.run(lab, 80, function(t) return t == 2 and "attack" or "" end, nil, function() vmax = math.max(vmax, lab.p(0).vy) end, function() return lab.p(0).grounded end)
  return D.ok(lab, 9, "kick dive", vmax > 5, ("max vy %.2f"):format(vmax))
end
