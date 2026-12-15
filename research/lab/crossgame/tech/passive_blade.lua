-- ENV=flat. Passive blade: run in mid guard into an idle opponent holding UP: it dies without any attack press. XG-SWD-3
return function(lab)
  lab.reset()
  lab.place(1, { x = 820, facing = -1, sword = true }); lab.place(0, { x = 720, facing = 1, sword = true })
  lab.run(20, nil, "up", { log = false })
  lab.run(100, "right", "up", { log = false, events = "quiet" })
  local d1, d0 = lab.find_event("p1", "st", 8), lab.find_event("p0", "st", 8)
  lab.note(("passive_blade: P1 died=%s P0 died=%s -> %s"):format(tostring(d1 and d1.t), tostring(d0 and d0.t), (d1 and not d0) and "WORKS" or "FAILED"))
end
