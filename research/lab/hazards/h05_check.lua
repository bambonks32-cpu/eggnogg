-- Close looks: crawling over a mine, a sword sliding over one. ENV=hazards
return function(lab)
  local C = lab.include("common")
  lab.reset()
  lab.place(1, { x = 820, facing = -1 })
  lab.place(0, { x = 570, facing = 1 })
  lab.run(1, nil, nil, { log = false })
  lab.section("duck at 570 then down+right")
  lab.run(60, { { 1, 120, "down" }, { 3, 3, "jump" }, { 6, 120, "right" } }, nil, { events = true })
  lab.reset()
  lab.place(1, { x = 820, facing = -1 })
  lab.place(0, { x = 565, facing = 1 })
  lab.run(1, nil, nil, { log = false })
  lab.section("down+right from 565")
  lab.run(30, "down+right", nil, { events = true })
  lab.reset()
  lab.place(0, { x = 760 }) lab.place(1, { x = 820 })
  lab.run(1, nil, nil, { log = false })
  local s = lab.spawn_sword(570, 143.85, 1, 0, 0)
  lab.poke(s, 0x89, "u8", 0)
  lab.section("sword slide vx=1")
  lab.run(20, nil, nil, { log = false, each = function(t)
    local q
    for _, th in ipairs(lab.things()) do if th.ptr == s then q = th end end
    if q then lab.note(("t=%d sword %.2f,%.3f v %.3f,%.3f st=%d lit=%s"):format(t, q.x, q.y, q.vx, q.vy, q.state, tostring(C.thing(lab, 4) ~= nil))) end
  end })
end
