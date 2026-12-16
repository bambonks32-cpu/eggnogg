-- G4 with a real throw (MAP=rooms): the leader throws toward the exit from x 1520; the flying sword is deleted at the
-- room border (x ~1580), it never reaches the next room.
return function(lab)
  lab.reset()
  lab.place(0, { x = 1300 }); lab.place(1, { x = 1240 })
  lab.kill(1)
  lab.run(130, nil, nil, { log = false })
  lab.place(0, { x = 1520, y = 143.85, facing = 1, sword = true }); lab.place(1, { x = 1100, y = 143.85, sword = false })
  lab.run(3, nil, nil, { log = false })
  local known, created, gone = {}, nil, nil
  lab.run(80, function(t) if t <= 6 then return "right" elseif t <= 22 then return "right+attack" end end, nil, { log = false, each = function(t, L)
    local now = {}
    for _, th in ipairs(L.things()) do if th.type == 2 then now[th.slot] = th end end
    for sl, th in pairs(now) do if not known[sl] then known[sl] = { x = th.x }; created = created or t end known[sl].x = th.x end
    for sl, k in pairs(known) do if not now[sl] and not k.gone then k.gone = t; gone = gone or k.x end end end })
  lab.note(("sword created t%s, deleted at x %s, p0 room %d"):format(tostring(created), gone and ("%.1f"):format(gone) or "-", lab.p(0).room))
  local ok = created and gone and gone > 1570 and gone < 1590
  lab.note(("RESULT %s"):format(ok and "WORKS" or "FAILS"))
end
