return function(lab)
  local C = lab.include("common")
  for _, rel in ipairs({30, 40, 60}) do
    lab.reset()
    lab.place(1, { x = 624.6, facing = 1, sword = false })
    lab.place(0, { x = 744.6, facing = -1, sword = false })
    lab.run(3, nil, nil, { log = false })
    lab.section("slidejump rel " .. rel)
    lab.run(rel + 30, function(t) if t < 20 then return "left" elseif t == 20 then return "left+down+jump" elseif t < rel then return "down" elseif t == rel then return "down+jump" end return nil end, nil, { each = function(t, L) L.poke(1, 0x7C, "u8", 200) end })
  end
end
