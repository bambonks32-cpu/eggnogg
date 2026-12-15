sec("LR repro sweep")
local function rep(x0, inp, frozen, p1x)
  L.reset()
  L.place(1, { x = p1x or 60, y = 143.85, facing = 1 }); if frozen then L.poke(1, 0x0D, "i8", 120) end
  L.place(0, { x = x0, facing = 1, sword = false })
  local fr = function() if frozen then L.poke(1, 0x0D, "i8", 120) end end
  L.run(5, nil, nil, { log = false, each = fr })
  L.run(30, function(t) if t == 20 then return inp end return "left+right" end, nil, { log = false, events = "quiet", each = fr })
  local d = L.find_event("p0", "st", 8)
  return d and ("D%d@%.0f"):format(d.t, L.p(0).x) or "ok"
end
for _, inp in ipairs({ "left+right+attack", "attack", "left+attack" }) do
  local r = {}
  for x0 = 700, 800, 10 do r[#r+1] = x0 .. ":" .. rep(x0, inp, true) end
  note(inp .. " frozen P1@60: " .. table.concat(r, " "))
  r = {}
  for x0 = 700, 800, 10 do r[#r+1] = x0 .. ":" .. rep(x0, inp, false, 1000) end
  note(inp .. " free P1@1000: " .. table.concat(r, " "))
end
sec("LR raw")
L.reset()
L.place(1, { x = 60, y = 143.85, facing = 1 }); L.poke(1, 0x0D, "i8", 120)
L.place(0, { x = 780, facing = 1, sword = false })
L.run(5, nil, nil, { log = false, each = function() L.poke(1, 0x0D, "i8", 120) end })
L.run(22, function(t) if t == 20 then return "left+right+attack" end return "left+right" end, nil, { raw = true, each = function() L.poke(1, 0x0D, "i8", 120) end })
note(("p1 x=%.1f y=%.1f"):format(L.p(1).x, L.p(1).y))
