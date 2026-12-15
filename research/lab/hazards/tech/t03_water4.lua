-- MAP=maps/hzD. 4 tiles of water after the mine: run 44 ticks, let go on the mine, jump lighting+34 holding right.
return function(lab)
  local C = lab.include("common")
  lab.reset() C.park(lab, 1) C.box(21, 9, 24, 9, C.WATER) C.set(22, 9, C.WATER) C.set(24, 9, C.WATER)
  lab.place(0, { x = 760, facing = 1, sword = false }) lab.run(20, nil, nil, { log = false, each = function() lab.poke(1, 0x0D, "i8", 120) end })
  local lit, done
  lab.run(300, function(t) local s = t <= 44 and "right" or "" if lit and t - lit >= 34 then s = "right" .. ((t - lit == 34) and "+jump" or "") end return s end, nil,
    { log = false, each = function(t) lab.poke(1, 0x0D, "i8", 120) if not lit and C.thing(lab, 4) then lit = t end
      local p = lab.p(0) if not done and p.grounded and p.x > 928 and not p.dead then done = t end end, stop = function() return done or lab.p(0).dead end })
  lab.note(("t03 mine leap over 4 tiles of water: goal tick %s -> %s"):format(tostring(done), done and "WORKS" or "FAILS"))
end
