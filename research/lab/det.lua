return function(lab)
  lab.section("base")
  local a, b = lab.p(0), lab.p(1)
  lab.note(("p0 %.2f,%.2f sword=%s facing=%d | p1 %.2f,%.2f | leader=%s room=%d"):format(a.x, a.y, tostring(a.sword), a.facing, b.x, b.y, tostring(lab.leader()), lab.active_room()))
  lab.section("thrust both, then fight")
  lab.run(300, {{1, 60, "right"}, {70, 70, "attack"}, {100, 100, "up"}, {130, 130, "attack"}, {160, 240, "right"}},
               {{1, 50, "left"}, {72, 72, "attack"}, {110, 110, "down"}, {135, 300, "left"}}, { globals = true, things = true })
  lab.section("again after reset: must match")
  lab.reset()
  lab.run(300, {{1, 60, "right"}, {70, 70, "attack"}, {100, 100, "up"}, {130, 130, "attack"}, {160, 240, "right"}},
               {{1, 50, "left"}, {72, 72, "attack"}, {110, 110, "down"}, {135, 300, "left"}})
end
