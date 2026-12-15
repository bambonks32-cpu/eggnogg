-- ENV=flat. Down-aimed jump-in: running jump from 40 px holding DOWN, tap attack at air tick 8: kills an idle up-guard. XG-SWD-1
return function(lab)
  lab.reset()
  lab.place(1, { x = 820, facing = -1, sword = true }); lab.place(0, { x = 780, facing = 1, sword = true })
  lab.run(20, nil, "up", { log = false })
  lab.run(80, function(t)
    local s = (t <= 30) and "right+down" or "down"
    if t == 1 then s = s .. "+jump" end
    if t == 8 then s = s .. "+attack" end
    return s end, "up", { log = false, events = "quiet" })
  local d1, d0 = lab.find_event("p1", "st", 8), lab.find_event("p0", "st", 8)
  lab.note(("divekick: P1 died=%s P0 died=%s -> %s"):format(tostring(d1 and d1.t), tostring(d0 and d0.t), (d1 and not d0) and "WORKS" or "FAILED"))
end
