-- b8b: what happens exactly when feet reach the roof from above / from the chimney
return function(lab)
  local C = lab.include("common")
  local function park() lab.place(1, { x = 560, y = 12, sword = false }); lab.poke(1, 0x0D, "u8", 250) end
  local function keep() lab.poke(1, 0x0D, "u8", 250) end
  lab.section("drop from y=-30 onto solid roof, x=700")
  lab.reset(); park()
  lab.place(0, { x = 700, y = -30, facing = 1, sword = true })
  lab.run(40, nil, nil, { each = keep })
  lab.section("drop from y=-30 onto roof 3 tiles thick (rows 0-2 solid)")
  lab.reset(); park(); C.rbox(1, 10, 20, 2, 2, 1)
  lab.place(0, { x = 700, y = -30, facing = 1, sword = true })
  lab.run(40, nil, nil, { each = keep })
  lab.section("standing at y=-0.15 placed exactly on roof top, hold right")
  lab.reset(); park()
  lab.place(0, { x = 700, y = -0.15, facing = 1, sword = true })
  lab.run(30, "right", nil, { each = keep })
  lab.section("jump from inside room under roof? (tile id check of row 0/1)")
  lab.note(("row0 id %d row1 id %d at x700"):format(C.tid(700, 8), C.tid(700, 24)))
end
