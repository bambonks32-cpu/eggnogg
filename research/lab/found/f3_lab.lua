-- Checks the lab additions: include, env + spots, events, table.
return function(lab)
  local h = lab.include("helper")
  lab.note("include: " .. h.hello() .. " | env=" .. tostring(lab.env.name) .. " | spots.w3.left.x=" .. tostring(lab.spots.w3 and lab.spots.w3.left.x))
  lab.section("events: run right, jump, throw")
  lab.reset()
  lab.run(140, { {1, 140, "right"}, {30, 30, "jump"}, {70, 95, "attack"} }, nil, { log = false, events = true })
  lab.note("first thing event: " .. tostring((lab.find_event("thing", "new") or {}).t))
  lab.section("events: kill and respawn")
  lab.reset()
  lab.kill(1)
  lab.run(200, nil, nil, { log = false, events = true })
  lab.section("table: jump from walls env")
  lab.table("apex height by run-up ticks x direction", lab.range(0, 30, 10), { "right", "left" }, function(runup, dir)
    lab.reset()
    lab.place(0, { x = lab.spots.open and lab.spots.open.x or 792 })
    lab.run(5, nil, nil, { log = false })
    if runup > 0 then lab.run(runup, dir, nil, { log = false }) end
    local y0, best = lab.p(0).y, 0
    lab.run(60, { {1, 60, dir}, {1, 1, "jump"} }, nil, { log = false, each = function() best = math.max(best, y0 - lab.p(0).y) end })
    return ("%.1f"):format(best)
  end, { corner = "runup" })
end
