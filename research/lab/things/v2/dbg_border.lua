return function(lab)
  local T = lab.include("tl")
  lab.reset(); lab.place(1, { x = 700, facing = 1 }); T.clear_swords(lab)
  lab.place(0, { x = 1000, facing = 1, sword = true }); lab.run(5, nil, nil, { log = false })
  lab.section("dbg")
  lab.run(60, { {1, 16, "right"}, {2, 21, "attack"} }, nil, { log = false, events = true })
  for _, th in ipairs(lab.things()) do lab.note(string.format("thing ty%d %.0f,%.0f", th.type, th.x, th.y)) end
end
