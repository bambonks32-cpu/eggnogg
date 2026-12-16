-- WORKS 10: a head bounce sets the wall-jump count (0x90) to 0. (7.3)
return function(lab)
  local D = lab.include("dlib")
  D.pair(lab, 600, 200, false, false)
  lab.place(0, { x = 800, y = D.FY - 30, vx = 0, vy = 0 })
  lab.poke(0, 0x90, "u8", 3)
  local after, pv = nil, 0
  D.run(lab, 30, nil, nil, function() local p = lab.p(0); if not after and pv > 0 and p.vy < 0 then after = lab.peek(0, 0x90, "u8") end; pv = p.vy end)
  return D.ok(lab, 10, "bounce resets wall jumps", after == 0, "count after bounce " .. tostring(after))
end
