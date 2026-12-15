-- MAP=maps/hzD. 5-tile wall beside the mine: hold right, jump lighting+34, wall jumps at vy >= -1, -2, -2. Mount the top.
return function(lab)
  local C = lab.include("common")
  lab.reset() C.park(lab, 1) C.set(22, 9, C.SOLID) C.set(24, 9, C.SOLID) C.box(21, 4, 21, 8, C.SOLID)
  lab.place(0, { x = 760, facing = 1, sword = false }) lab.run(20, nil, nil, { log = false, each = function() lab.poke(1, 0x0D, "i8", 120) end })
  local lit, n, prev, th, done = nil, 0, false, { -1, -2, -2 }, nil
  lab.run(300, function(t, L) local p = L.p(0) local press = false
    if lit and t - lit == 34 then press = true n = 1
    elseif n >= 1 and n <= 3 and not prev and not p.grounded and p.vy >= th[n] then press = true n = n + 1 end
    prev = press return press and "right+jump" or "right" end, nil, { log = false, each = function(t)
      lab.poke(1, 0x0D, "i8", 120) if not lit and C.thing(lab, 4) then lit = t end
      local p = lab.p(0) if not done and p.grounded and p.y <= 64.5 and not p.dead then done = t end end, stop = function() return done ~= nil end })
  lab.note(("t02 mine wall 5 tiles: mounted at tick %s -> %s"):format(tostring(done), done and "WORKS" or "FAILS"))
end
