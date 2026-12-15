-- MAP=maps/hzD. Platform 48 px up (row 6 cols 21-25): run 42 ticks, jump lighting+31, hold right from the blast.
return function(lab)
  local C = lab.include("common")
  lab.reset() C.park(lab, 1) C.set(22, 9, C.SOLID) C.set(24, 9, C.SOLID) C.box(21, 6, 25, 6, C.SOLID)
  lab.place(0, { x = 760, facing = 1, sword = false }) lab.run(20, nil, nil, { log = false, each = function() lab.poke(1, 0x0D, "i8", 120) end })
  local lit, done
  lab.run(300, function(t) local s = t <= 42 and "right" or ""
    if lit then local r = t - lit if r == 31 then s = s .. "+jump" end if r >= 44 then s = "right" end end return s end, nil,
    { log = false, each = function(t) lab.poke(1, 0x0D, "i8", 120) if not lit and C.thing(lab, 4) then lit = t end
      local p = lab.p(0) if not done and p.grounded and p.y <= 96.5 and not p.dead then done = t end end, stop = function() return done or lab.p(0).dead end })
  lab.note(("t05 fifth beep platform: goal tick %s -> %s"):format(tostring(done), done and "WORKS" or "FAILS"))
end
