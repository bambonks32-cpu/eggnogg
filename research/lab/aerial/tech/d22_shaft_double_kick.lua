-- WORKS 22: victim in a 1-tile shaft; unarmed p0 dropped 80 px into the shaft 4 px behind his x, kick on tick 13: two hits, 50 damage. (8.4)
return function(lab)
  local D = lab.include("dlib")
  lab.reset(); D.box(13, 14, 16, 21); D.box(16, 17, 16, 21)
  local x0 = 528 + 16 * 15
  lab.place(1, { x = x0 + 10, facing = -1, sword = false }); lab.place(0, { x = 1000, sword = false })
  D.run(lab, 20)
  lab.place(0, { x = x0 + 14, y = D.FY - 80, vx = 0, vy = 0, facing = -1 })
  D.run(lab, 90, function(t) return t == 13 and "attack" or "" end)
  return D.ok(lab, 22, "shaft double kick", D.hp(lab, 1) == 50, "p1 hp " .. D.hp(lab, 1))
end
