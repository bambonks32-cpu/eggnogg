-- b11: the built-in CPU opponent (P1 CPU flag 0x55A184). Does the lab let it run, what does it do?
return function(lab)
  local C = lab.include("common")
  local n = lab.note
  local function cpu(on) lab.poke(0x55A184, 0, "u32", on and 1 or 0) end
  local function pinfo(i) local p = lab.p(i) return ("p%d %.1f,%.1f %s f%d cmd%02x a4=%.2f a8=%.2f dead=%s"):format(i, p.x, p.y, C.st(lab, i), p.facing, lab.peek(i, 0x9F, "u8"), lab.peek(i, 0xA4, "f32"), lab.peek(i, 0xA8, "f32"), tostring(p.dead)) end
  n(("cpu flags before: p0 %d p1 %d"):format(lab.peek(0x55A180, 0, "u32"), lab.peek(0x55A184, 0, "u32")))
  lab.section("A idle 300 ticks with CPU on, P0 far")
  lab.reset(); cpu(true)
  lab.place(0, { x = 600 }); lab.place(1, { x = 900 })
  lab.run(300, nil, nil, { log = false })
  n("after 300: " .. pinfo(1))
  lab.section("A2 P0 walks toward CPU (armed both), 200 ticks, every 10 ticks")
  lab.reset(); cpu(true)
  lab.place(0, { x = 700 }); lab.place(1, { x = 900 })
  local l = {}
  lab.run(200, function(t, L) if L.p(1).x - L.p(0).x > 30 then return "right" end return nil end, nil, { log = false, each = function(t, L) if t % 10 == 0 then l[#l + 1] = ("t%d x%.0f %s cmd%02x a8=%.2f"):format(t, L.p(1).x, C.st(L, 1), L.peek(1, 0x9F, "u8"), L.peek(1, 0xA8, "f32")) end end })
  n(table.concat(l, " | "))
  lab.section("B stab table vs CPU (aim x gap x hold-aim-from), outcome")
  local AIMS = { mid = "", high = "up", low = "down" }
  for _, aim in ipairs({ "mid", "high", "low" }) do
    for _, pre in ipairs({ 30, 10, 2, 0 }) do
      local cells = {}
      for gap = 20, 44, 4 do
        lab.reset(); cpu(true)
        lab.place(1, { x = 900, facing = -1 }); lab.place(0, { x = 900 - gap, facing = 1 })
        lab.run(2, nil, nil, { log = false })
        local a = AIMS[aim]
        local ev = C.watch(lab, 60, function(t) if t <= 40 - pre then return nil end if t < 41 then return a ~= "" and a or nil end if t == 41 then return (a ~= "" and a .. "+" or "") .. "attack" end return a ~= "" and a or nil end, nil)
        local c = "."
        for _, e in ipairs(ev) do if e.dead then c = e.i == 1 and "K" or "X" end end
        cells[#cells + 1] = c
      end
      n(("aim %-4s held %2d ticks before the press: gaps 20..44 step 4: %s"):format(aim, pre, table.concat(cells, " ")))
    end
  end
  lab.section("B2 late aim change (aim switched k ticks before the press, from opposite)")
  for _, pair in ipairs({ { "high", "low" }, { "low", "high" }, { "mid", "high" }, { "mid", "low" }, { "high", "mid" } }) do
    local cells = {}
    for _, k in ipairs({ 0, 1, 2, 3, 4, 6, 10 }) do
      lab.reset(); cpu(true)
      lab.place(1, { x = 900, facing = -1 }); lab.place(0, { x = 868, facing = 1 })
      lab.run(2, nil, nil, { log = false })
      local a1, a2 = AIMS[pair[1]], AIMS[pair[2]]
      local ev = C.watch(lab, 60, function(t) if t < 41 - k then return a1 ~= "" and a1 or nil end if t < 41 then return a2 ~= "" and a2 or nil end if t == 41 then return (a2 ~= "" and a2 .. "+" or "") .. "attack" end return a2 ~= "" and a2 or nil end, nil)
      local c = "."
      for _, e in ipairs(ev) do if e.dead then c = e.i == 1 and "K" or "X" end end
      cells[#cells + 1] = ("k%d:%s"):format(k, c)
    end
    n(("from %s to %s (gap 32): %s"):format(pair[1], pair[2], table.concat(cells, " ")))
  end
  lab.section("C other approaches vs CPU")
  local function try(name, x0, inp, T, armed0)
    lab.reset(); cpu(true)
    lab.place(1, { x = 900, facing = -1 }); lab.place(0, { x = x0, facing = 1, sword = armed0 ~= false })
    lab.run(2, nil, nil, { log = false })
    local ev = C.watch(lab, T or 120, inp, nil)
    n(("%s: %s | %s"):format(name, C.evs(ev), pinfo(1)))
  end
  try("fleche mid from 120", 780, function(t) if t < 20 then return "right" elseif t == 20 then return "right+attack" end end)
  try("fleche high from 120", 780, function(t) if t < 20 then return "right+up" elseif t == 20 then return "right+up+attack" end return "up" end)
  try("fleche low from 120", 780, function(t) if t < 20 then return "right+down" elseif t == 20 then return "right+down+attack" end return "down" end)
  try("running throw from 200", 700, function(t) if t < 10 then return "right" elseif t <= 26 then return "right+attack" end end)
  try("jump over and stab back", 840, function(t) if t == 1 then return "right+jump" elseif t < 30 then return "right" elseif t == 40 then return "left" elseif t == 41 then return "attack" end end)
  try("walk in with blade out (no attack)", 820, "right")
  try("unarmed walk in + punch", 860, function(t) if t < 10 then return "right" elseif t % 8 == 0 then return "attack" end end, 200, false)
  try("slide in", 800, function(t) if t < 15 then return "right" elseif t == 15 then return "right+down+jump" end return "down" end)
end
