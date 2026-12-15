-- t02 exit-edge camp (ENV=flat): P0 leader on the boundary x=992 (64 px before the exit edge 1056) -> P1 spawns 40 px BEHIND (x=952).
-- P0 turns and stabs high (left+up+attack on one tick, up held). Sweeps the press tick 0..30 after the appearance and prints the window
-- in which a passive armed victim dies.
return function(lab)
  local okk = {}
  local spot952 = true
  for k = 0, 30 do
    lab.reset()
    lab.kill(1)
    lab.run(118, nil, nil, { log = false })
    lab.place(0, { x = 992, facing = 1 })
    lab.run(1, nil, nil, { log = false })
    local spot, dead
    lab.run(70, function(t) if t - 1 == k then return "left+up+attack" end return "up" end, nil, { log = false, each = function(t)
      if not spot and not lab.p(1).dead then spot = lab.p(1).x end
      if spot and not dead and lab.p(1).dead then dead = t - 1 end
    end })
    if spot ~= 952 then spot952 = false end
    if dead then okk[#okk + 1] = ("%d(+%d)"):format(k, dead) end
  end
  lab.note("t02 press ticks that kill (death tick): " .. table.concat(okk, " "))
  lab.note("t02 behind camp " .. ((spot952 and #okk >= 10) and "WORKS" or "FAILED"))
end
