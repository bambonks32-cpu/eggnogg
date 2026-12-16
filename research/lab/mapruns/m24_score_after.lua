-- Map 4: what happens after the first point (parked opponent and idle opponent): events for 500 ticks while
-- player 0 walks right into the floor mines.
return { map = 4, settle_ticks = 0, run = function(lab)
  local C = lab.include("common")
  local function far()
    lab.poke(1, 0x78, "u8", 8); lab.poke(1, 0x18, "i32", 100); lab.poke(1, 0x0D, "u8", 0)
    lab.poke(1, 0x24, "f32", 20); lab.poke(1, 0x2C, "f32", 20); lab.poke(1, 0x28, "f32", 400); lab.poke(1, 0x30, "f32", 400)
    lab.poke(1, 0x34, "f32", 0); lab.poke(1, 0x38, "f32", 0); lab.poke(1, 0x12, "u8", 1)
  end
  for _, mode in ipairs({ "parked", "killonly" }) do
    C.start(lab, {}); lab.kill(1)
    lab.note("MODE " .. mode)
    local opp = mode == "parked" and function() far() return "" end or nil
    lab.run(600, function(t)
      if t == 6 then return "right+jump" end
      if t >= 16 and t <= 30 then return "right+attack" .. (t >= 29 and "+up" or "") end
      return "right" end, opp, { events = true, log = false })
    for _, th in ipairs(lab.things()) do lab.note(("thing ty %d x %.0f y %.0f st %d"):format(th.type, th.x, th.y, th.state)) end
  end
end }
