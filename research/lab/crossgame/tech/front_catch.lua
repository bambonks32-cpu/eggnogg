-- ENV=flat. Front catch: unarmed, jump straight up so the feet pass just over a sword flying at you. XG-THR-1
return function(lab)
  lab.reset()
  lab.place(1, { x = 1000, facing = -1, sword = false })
  lab.place(0, { x = 760, facing = 1, sword = false })
  lab.run(10, nil, nil, { log = false })
  local s = lab.spawn_sword(820, 143.85 - 18, -3.5, 0, 1); lab.poke(s, 0x89, "u8", 0)   -- dangerous at once
  lab.run(50, { { 11, 11, "jump" } }, nil, { log = false, events = "quiet" })
  local c, d = lab.find_event("p0", "sw", 1), lab.find_event("p0", "st", 8)
  lab.note(("front_catch: caught=%s died=%s -> %s"):format(tostring(c and c.t), tostring(d and d.t), (c and not d) and "WORKS" or "FAILED"))
end
