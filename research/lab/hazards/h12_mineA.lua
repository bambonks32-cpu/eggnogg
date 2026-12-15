-- MAP=maps/hzA. Mines: platform mine col 4 row 6 (x 600, tile y 96..112), floor mine col 8 (x 664),
-- floor mine col 26 (x 952) with a 3-tile wall at col 27 (x 960..976, rows 6-8 = y 96..144).
return function(lab)
  local C = lab.include("common")
  local FL = 143.85
  local function base()
    lab.reset()
    lab.place(0, { x = 760, facing = 1 }) lab.place(1, { x = 800, facing = -1 })
    lab.run(2, nil, nil, { log = false })
  end
  local function preblast(mx, my)
    base()
    C.trigger(mx, my)
    lab.run(44, nil, nil, { log = false })
    return lab.save()
  end
  lab.section("A: blast through the platform (mine at 600,104; blast centre y=105)")
  local pre = preblast(600, 104)
  local rows = {}
  for _, y in ipairs({ 112, 116, 120, 124, 126, 128, 129, 130, 132, 136, 143.85 }) do
    lab.load(pre)
    lab.place(0, { x = 600, y = y, vx = 0, vy = 0 })
    lab.run(1, nil, nil, { log = false })
    local p = lab.p(0)
    rows[#rows + 1] = ("y%.0f:%s(v%.1f,%.1f)"):format(y, p.dead and "K" or "ok", p.vx, p.vy)
  end
  lab.note("player under the platform mine at feet y: " .. table.concat(rows, " "))
  rows = {}
  for _, y in ipairs({ 95.85, 90, 80, 75 }) do
    lab.load(pre)
    lab.place(0, { x = 600, y = y, vx = 0, vy = 0 })
    lab.run(1, nil, nil, { log = false })
    local p = lab.p(0)
    rows[#rows + 1] = ("y%.0f:%s(v%.1f,%.1f)"):format(y, p.dead and "K" or "ok", p.vx, p.vy)
  end
  lab.note("player above the platform mine: " .. table.concat(rows, " "))
  lab.section("B: wall between (mine 952, wall 960..976)")
  pre = preblast(952, 150)
  rows = {}
  for _, x in ipairs({ 976.5, 978, 980, 982, 984, 986 }) do
    lab.load(pre)
    lab.place(0, { x = x, y = FL, vx = 0, vy = 0 })
    lab.run(1, nil, nil, { log = false })
    local p = lab.p(0)
    rows[#rows + 1] = ("x%.1f(dx%.1f):%s v%.2f,%.2f"):format(x, x - 952, p.dead and "K" or "ok", p.vx, p.vy)
  end
  lab.note("behind the wall: " .. table.concat(rows, " "))
  lab.section("C: lying swords launched by a blast (mine 664)")
  for _, dx in ipairs({ -30, -24, -16, -8, -2, 0, 2, 8, 16, 24, 30, 33 }) do
    base()
    lab.place(0, { x = 900 }) lab.place(1, { x = 1000 })
    local s = lab.spawn_sword(664 + dx, 150, 0, 0, 0)
    lab.poke(s, 0x89, "u8", 0)
    lab.run(20, nil, nil, { log = false })     -- let it settle
    C.trigger(664, 150)
    lab.run(44, nil, nil, { log = false })
    local sw0
    for _, th in ipairs(lab.things()) do if th.ptr == s then sw0 = th end end
    lab.run(1, nil, nil, { log = false })
    local sw1
    for _, th in ipairs(lab.things()) do if th.ptr == s then sw1 = th end end
    local danger_ticks, maxx, minx, miny, lethal_len = 0, sw1 and sw1.x or 0, sw1 and sw1.x or 0, 999, nil
    lab.run(120, nil, nil, { log = false, each = function(t)
      local q for _, th in ipairs(lab.things()) do if th.ptr == s and th.type == 2 then q = th end end
      if q then
        if q.vx * q.vx + q.vy * q.vy >= 0.5 and lab.peek(s, 0x89, "u8") == 0 then danger_ticks = danger_ticks + 1 end
        if q.x > maxx then maxx = q.x end if q.x < minx then minx = q.x end if q.y < miny then miny = q.y end
      end
    end })
    lab.note(("sword at dx=%3d rest y=%.1f: after blast v=(%s,%s) fuse89=%d; dangerous for %d ticks; x range %.0f..%.0f, top y %.0f"):format(dx, sw0 and sw0.y or -1, C.f(sw1 and sw1.vx), C.f(sw1 and sw1.vy), lab.peek(s, 0x89, "u8"), danger_ticks, minx, maxx, miny))
  end
  -- does a blast-launched sword kill? sword at dx=8 flies right; put p1 in its path
  lab.section("C2: blast-launched sword vs a standing player")
  for _, px in ipairs({ 700, 720, 740, 760, 800 }) do
    for _, sdx in ipairs({ 8, 16, 24 }) do
      base()
      lab.place(0, { x = 1000 }) lab.place(1, { x = px, facing = -1 })
      local s = lab.spawn_sword(664 + sdx, 150, 0, 0, 0) lab.poke(s, 0x89, "u8", 0)
      lab.run(20, nil, nil, { log = false })
      C.trigger(664, 150)
      local died
      lab.run(120, nil, nil, { log = false, each = function(t) if not died and lab.p(1).dead then died = t end end })
      lab.note(("sword dx=%d, p1 (armed, guard, facing the sword) at %d: died=%s"):format(sdx, px, tostring(died)))
    end
  end
  lab.section("D: mine jump recipes from walking onto the floor mine at 664 (tile 656..672)")
  -- start at 630 facing right; hold right for w ticks; release; press jump at tick J; hold dir after jump
  local function recipe(w, J, dir)
    base()
    lab.place(0, { x = 630, facing = 1 })
    lab.run(1, nil, nil, { log = false })
    local lit, died, apex, landx = nil, nil, 999, nil
    local inp = function(t)
      local s = ""
      if t <= w then s = "right" end
      if t == J then s = s .. "+jump" end
      if dir and t > J and t < J + 60 then s = s .. "+" .. dir end
      return s
    end
    local blast
    lab.run(160, inp, nil, { log = false, each = function(t)
      local p = lab.p(0)
      if not lit and C.thing(lab, 4) then lit = t end
      if lit and not blast and not C.thing(lab, 4) then blast = t end
      if not died and p.dead then died = t end
      if blast and not died and p.y < apex then apex = p.y end
    end })
    if died and (not blast or died <= blast + 1) then return "K", lit end
    if died then return ("k%.0f"):format(FL - apex), lit end
    if apex == 999 then return "-", lit end
    return ("%.0f"):format(FL - apex), lit
  end
  local _, lit8 = recipe(8, 999)
  lab.note("holding right 8 ticks from x=630 lights the mine on tick " .. tostring(lit8))
  for _, w in ipairs({ 6, 8, 10, 12, 14 }) do
    local _, l = recipe(w, 999)
    local cols = {}
    for J = 30, 62, 2 do cols[#cols + 1] = J end
    lab.table(("recipe: hold right %d ticks (lit on tick %s, blast on tick %s), jump on tick J: apex height after the blast (K died in blast, k died later)"):format(w, tostring(l), l and tostring(l + 44) or "-"),
      { "none", "right", "left" }, cols, function(dir, J) return (recipe(w, J, dir ~= "none" and dir or nil)) end, { corner = "dir\\J" })
  end
end
