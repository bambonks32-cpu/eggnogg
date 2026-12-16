-- b9: corner (diagonal gap) clips for bodies and swords; swords against 1-tile walls; point-blank throws
return function(lab)
  local C = lab.include("common")
  local n = lab.note
  local function park() lab.place(1, { x = 560, y = 12, sword = false }); lab.poke(1, 0x0D, "u8", 250) end
  local function keep() lab.poke(1, 0x0D, "u8", 250) end
  local function clear() C.rbox(1, 2, 30, 2, 8, 20); for c = 2, 30 do C.rt(1, c, 9, 2) end end
  -- geometry: A = (col15,row8) on the floor, B = (col16,row7). Corner point (784,128).
  local CX, CY = 528 + 16 * 16, 128
  local function corner() clear(); C.rt(1, 15, 8, 2); C.rt(1, 16, 7, 1) end
  lab.section("A body through the corner: engine sweep (place with velocity)")
  local hits, tot = {}, 0
  for _, armed in ipairs({ false }) do
    for dx0 = 0.5, 6.5, 1 do
      for dy0 = 0.5, 6.5, 1 do
        for _, vx in ipairs({ -1, -2, -2.5, -3, -4, -5 }) do
          for _, vy in ipairs({ -1, -2, -2.6, -3, -4, -6 }) do
            lab.reset(); corner(); park()
            lab.place(0, { x = CX + dx0, y = CY + dy0, vx = vx, vy = vy, facing = -1, sword = armed })
            local clip = false
            local tr = C.trace(lab, 6, function() return "left" end, nil, 0, { each = keep })
            for _, s in ipairs(tr) do if s.x < CX and s.y < CY and not s.solid then clip = true end end
            tot = tot + 1
            if clip then hits[#hits + 1] = ("(%.1f,%.1f v%.1f,%.1f)->%.1f,%.1f"):format(dx0, dy0, vx, vy, tr[#tr].x, tr[#tr].y) end
          end
        end
      end
    end
  end
  n(("corner clips: %d of %d: %s"):format(#hits, tot, table.concat(hits, " ", 1, math.min(#hits, 30))))
  lab.section("A2 natural: stand under B right of A, jump holding left, start x sweep and jump delay")
  local nat = {}
  for x0 = 785, 799, 1 do
    for _, hold in ipairs({ "left", "right", "none" }) do
      lab.reset(); corner(); park()
      lab.place(0, { x = x0, y = 143.85, facing = -1 })
      lab.run(3, nil, nil, { log = false, each = keep })
      local tr = C.trace(lab, 40, function(t) local h = hold ~= "none" and hold or nil if t == 1 then return (h and h .. "+" or "") .. "jump" end return h end, nil, 0, { each = keep })
      local clip = false
      for _, s in ipairs(tr) do if s.x < CX and s.y <= CY and not s.solid then clip = true end end
      if clip then nat[#nat + 1] = ("x%d/%s->%.1f,%.1f"):format(x0, hold, tr[#tr].x, tr[#tr].y) end
    end
  end
  n("natural corner clips: " .. (#nat > 0 and table.concat(nat, " ") or "none"))
  lab.section("A3 mirrored geometry: A=(col16,row8), B=(col15,row7), moving right")
  hits = {}; tot = 0
  for dx0 = 0.5, 6.5, 1 do for dy0 = 0.5, 6.5, 1 do for _, vx in ipairs({ 1, 2, 2.5, 3, 4, 5 }) do for _, vy in ipairs({ -1, -2, -2.6, -3, -4, -6 }) do
    lab.reset(); clear(); C.rt(1, 16, 8, 2); C.rt(1, 15, 7, 1); park()
    lab.place(0, { x = CX - dx0, y = CY + dy0, vx = vx, vy = vy, facing = 1 })
    local tr = C.trace(lab, 6, function() return "right" end, nil, 0, { each = keep })
    local clip = false
    for _, s in ipairs(tr) do if s.x > CX and s.y < CY and not s.solid then clip = true end end
    tot = tot + 1
    if clip then hits[#hits + 1] = ("(%.1f,%.1f v%.1f,%.1f)"):format(dx0, dy0, vx, vy) end
  end end end end
  n(("mirrored corner clips: %d of %d: %s"):format(#hits, tot, table.concat(hits, " ", 1, math.min(#hits, 30))))
  lab.section("A4 falling down-left through the corner (A=(15,7) B=(16,8)): from above-right to below-left")
  hits = {}; tot = 0
  for dx0 = 0.5, 6.5, 1 do for dy0 = 0.5, 6.5, 1 do for _, vx in ipairs({ -1, -2, -3, -5 }) do for _, vy in ipairs({ 1, 2, 3, 4 }) do
    lab.reset(); clear(); C.rt(1, 15, 7, 1); C.rt(1, 16, 8, 2); park()
    lab.place(0, { x = CX + dx0, y = CY - dy0, vx = vx, vy = vy, facing = -1 })
    local tr = C.trace(lab, 6, function() return "left" end, nil, 0, { each = keep })
    local clip = false
    for _, s in ipairs(tr) do if s.x < CX and s.y > CY and not s.solid then clip = true end end
    tot = tot + 1
    if clip then hits[#hits + 1] = ("(%.1f,%.1f v%.1f,%.1f)"):format(dx0, dy0, vx, vy) end
  end end end end
  n(("falling corner clips: %d of %d: %s"):format(#hits, tot, table.concat(hits, " ", 1, math.min(#hits, 30))))
  -- swords
  local function swordrun(sx, sy, vx, vy, T)
    local a = lab.spawn_sword(sx, sy, vx, vy, 0)
    local tr = {}
    for t = 1, T do
      lab.run(1, nil, nil, { log = false, each = keep })
      local f
      for _, th in ipairs(lab.things()) do if th.ptr == a then f = th end end
      tr[#tr + 1] = f and { x = f.x, y = f.y, vx = f.vx, vy = f.vy } or false
    end
    return tr
  end
  lab.section("B swords at a 1-tile wall (col 16 rows 2..8), from the right, speeds 2..8")
  for _, vx in ipairs({ -2, -4, -6, -7.5 }) do
    for _, vy in ipairs({ -2, 0, 1 }) do
      for _, sy in ipairs({ 100, 120, 136 }) do
        lab.reset(); clear(); C.rbox(1, 16, 16, 2, 8, 1); park()
        local tr = swordrun(CX + 16 + 20, sy, vx, vy, 40)
        local crossed, inside, lastp = false, 0, nil
        for _, s in ipairs(tr) do if s then lastp = s; if s.x < CX then crossed = true end; if lab.solid(s.x, s.y) then inside = inside + 1 end end end
        n(("vx%.1f vy%.1f y%d: crossed=%s ticks inside wall=%d last %s"):format(vx, vy, sy, tostring(crossed), inside, lastp and ("%.1f,%.1f v%.2f,%.2f"):format(lastp.x, lastp.y, lastp.vx, lastp.vy) or "gone"))
      end
    end
  end
  lab.section("C swords through the diagonal gap (A=(15,8), B=(16,7)) moving up-left from below-right")
  local sc = {}
  for dx0 = 1, 15, 2 do for dy0 = 1, 15, 2 do for _, v in ipairs({ { -3, -3 }, { -5, -5 }, { -6, -3 }, { -3, -6 } }) do
    lab.reset(); corner(); park()
    local tr = swordrun(CX + dx0, CY + dy0, v[1], v[2], 8)
    for _, s in ipairs(tr) do if s and s.x < CX and s.y < CY and not lab.solid(s.x, s.y) then sc[#sc + 1] = ("(%d,%d v%d,%d)"):format(dx0, dy0, v[1], v[2]) break end end
  end end end
  n(("sword corner passes: %d of %d: %s"):format(#sc, 8 * 8 * 4, table.concat(sc, " ", 1, math.min(#sc, 40))))
  lab.section("D point-blank throw into a wall (wall col 14 rows 2..8, face x 768)")
  for _, gap in ipairs({ 1, 4, 8, 12, 16, 24, 32, 48 }) do
    for _, how in ipairs({ "run", "air" }) do
      lab.reset(); clear(); C.rbox(1, 13, 14, 2, 8, 1); park()
      lab.place(0, { x = 768 + gap, y = 143.85, facing = -1, sword = true })
      lab.run(3, nil, nil, { log = false, each = keep })
      local inp
      if how == "run" then inp = function(t) if t == 1 then return "left" elseif t <= 16 then return "left+attack" end end
      else inp = function(t) if t == 1 then return "jump" elseif t >= 3 and t <= 18 then return "attack" end end end
      local ev = {}
      local died
      local swords = {}
      lab.run(60, inp, nil, { log = false, each = function(t, L) keep()
        for _, th in ipairs(L.things()) do if th.type == 2 then swords[#swords + 1] = { t = t, x = th.x, y = th.y, vx = th.vx } end end
        if L.p(0).dead and not died then died = t end end })
      local first, minx, insideT = swords[1], 1e9, 0
      for _, s in ipairs(swords) do minx = math.min(minx, s.x); if lab.solid(s.x, s.y) then insideT = insideT + 1 end end
      n(("gap %2d %s: sword first %s, min x %.1f, ticks inside solid %d, thrower died %s, p0 x %.1f"):format(gap, how,
        first and ("t%d %.1f,%.1f v%.2f"):format(first.t, first.x, first.y, first.vx) or "none", minx, insideT, tostring(died), lab.p(0).x))
    end
  end
end
