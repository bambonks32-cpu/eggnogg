return function(lab)
  lab.reset()
  lab.place(1, { x = 624.6, facing = 1, sword = false, from_y = 100 })
  lab.place(0, { x = 638.6, facing = -1, sword = false, from_y = 100 })
  lab.run(3, nil, nil, { log = false })
  lab.section("float")
  lab.run(140, "left", function(t) if t == 2 then return "down+jump" end return "down" end, { each = function(t, L) L.poke(1, 0x7C, "u8", 200) end })
end
