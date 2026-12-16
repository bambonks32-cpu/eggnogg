-- WORKS 23: an invulnerable opponent (0x7C kept > 0, as after a respawn) still gets squashed by a head bounce. (11)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 600, 200, false, false)
  lab.place(0, { x = 800, y = D.FY - 30, vx = 0, vy = 0 })
  local sq = false
  D.run(lab, 30, nil, nil, function() lab.poke(1, 0x7C, "u8", 30); sq = sq or D.squashed(lab, 1) end)
  return D.ok(lab, 23, "bounce on the invulnerable", sq, "squashed " .. tostring(sq))
end
