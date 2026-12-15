return { wait_ticks = 1, run = function(lab)
  lab.section("countdown: hold right from the first tick")
  local a, b = lab.p(0), lab.p(1)
  lab.note(("p0 at %.1f,%.1f  p1 at %.1f,%.1f"):format(a.x, a.y, b.x, b.y))
  lab.run(400, "right", nil)
  lab.section("jump in place")
  lab.run(80, {{5, 5, "jump"}}, nil)
  local snap = mod.game.snapshot(0, false)
  local keys = {}
  for k, v in pairs(snap) do keys[#keys + 1] = k .. "=" .. tostring(v) end
  table.sort(keys)
  lab.note("snapshot: " .. table.concat(keys, " | "))
end }
