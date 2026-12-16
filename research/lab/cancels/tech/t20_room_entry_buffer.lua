-- Room-entry buffer (MAP=map_rooms): the respawned frozen loser taps attack on freeze tick 2 -> air throw on the first live tick (E+30)
return { run = function(lab) local D = lab.include("D").init(lab)
  lab.reset(); lab.place(0, { x = 1540, facing = 1, sword = true }); lab.place(1, { x = 1300, facing = 1, sword = true })
  lab.run(5, nil, nil, { log = false }); lab.kill(1); lab.run(5, nil, nil, { log = false })
  local r0, E = lab.active_room(), nil
  local r = D.rec(80, "right", function(t) return (E and t == E + 2) and "attack" or nil end, 1)
  -- find E from the record: first tick p1 is alive again
  E = D.first(r, function(x) return not x.dead end)
  lab.reset(); lab.place(0, { x = 1540, facing = 1, sword = true }); lab.place(1, { x = 1300, facing = 1, sword = true })
  lab.run(5, nil, nil, { log = false }); lab.kill(1); lab.run(5, nil, nil, { log = false })
  r = D.rec(80, "right", function(t) return (t == E + 2) and "attack" or nil end, 1)
  local s = D.first(r, function(x) return x.l == "t" end)
  D.res("t20_room_entry_buffer", E and s == E + 30, ("entry %s, throw wind-up %s"):format(tostring(E), tostring(s)))
end }
