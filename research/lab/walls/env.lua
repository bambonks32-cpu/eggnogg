-- environment batch: wall material, thin platform side, corner snap, ceilings, overhang, falls/recovery. Map blankarmed.
return function(lab)
  local C = lab.include("common")
  local FL = C.FLOOR - 0.15
  local function park() lab.place(1, { x = 1000, y = 12, sword = false }); lab.poke(1, 0x0D, "u8", 250) end
  local function setup(x, draw, o)
    o = o or {}
    lab.reset(); if draw then draw() end
    lab.place(0, { x = x, y = o.y, facing = o.facing or 1, sword = o.sword or false, from_y = o.from_y, vx = o.vx, vy = o.vy })
    park()
    if not o.y then lab.run(o.settle or 6, nil, nil, { log = false }) end
  end
  local function tr(n, inp) return C.trace(lab, n, inp) end

  ---------------------------------------------------------------- A material
  lab.section("A wall material: 1-tile pillar col 20 rows 16..21 of tile id N; hang 40 t then jump")
  lab.table("material: cell = hang y / wj vx,vy / hp end / things", { 1, 2, 3, 4, 5, 6 }, { "L", "R", "L-armed" }, function(id, side)
    local draw = function() C.box(20, 20, 16, 21, id) end
    local x = side:sub(1, 1) == "L" and 846 or 866
    local tow = side:sub(1, 1) == "L" and "right" or "left"
    setup(x, draw, { sword = side == "L-armed" })
    local r1 = tr(40, { {1, 1, "jump"}, {1, 40, tow} })
    local h = r1[40]
    local r2 = tr(30, { {1, 1, "jump"} })
    return ("%s%.1f / %.2f,%.2f / hp%d %s / %d"):format(h.cling ~= 0 and "H" or "-", FL - h.y, r2[1].vx, r2[1].vy, r2[30].hp, r2[30].st, #lab.things())
  end, { corner = "id" })

  ---------------------------------------------------------------- B thin platform side
  lab.section("B side of a 1-tile-thick platform (cols 20..27, row R), jump from floor at x 846, press jump once at tick k")
  local ks = {}; for k = 4, 40, 2 do ks[#ks + 1] = k end
  lab.table("thin platform side: cell = wj (vx) or '-', feet height at k", ks, { 20, 19, "pillar1x1@20" }, function(k, R)
    local draw
    if R == "pillar1x1@20" then draw = function() C.box(20, 20, 20, 20) end
    else draw = function() C.box(20, 27, R, R) end end
    setup(846, draw)
    local rec = tr(45, { {1, 1, "jump"}, {k, k, "jump"} })
    local w = C.first(rec, function(r) return r.wj > 0 end)
    return (w and ("wj t%d vx%.1f"):format(w, rec[w].vx) or "-") .. (" h%.1f"):format(FL - rec[k].y)
  end, { corner = "k" })

  ---------------------------------------------------------------- C corner snap
  lab.section("C ledge corner: wall cols 20-21 rows 20-21 (top y 320). Placed at x=846 (2 px from face), feet d px below the top, vx +1, vy v0, hold right")
  local ds = {}; for d = -3, 14 do ds[#ds + 1] = d end
  lab.table("corner: T = ends standing on top (tick), H = hang, F = floor, W = wall-jumped", ds, { -2.0, -1.0, -0.5, 0, 0.5, 1.5, 3.0 }, function(d, v0)
    setup(846, function() C.box(20, 21, 20, 21) end, { y = 320 - 0.15 + d, vx = 1.0, vy = v0 })
    local rec = tr(40, "right")
    local top = C.first(rec, function(r) return r.grounded and math.abs(r.y - 319.85) < 1 end)
    if top then return ("T%d"):format(top) end
    if rec[40].cling ~= 0 then return ("H%.0f"):format(FL - rec[40].y) end
    return "F"
  end, { corner = "d\\v0" })
  -- same with a real jump: wall heights 1,2 tiles; jump from distance D, hold right; minimal apex margin
  lab.table("jump onto a wall of h tiles from D px (hold right): T tick / H / F", { 0, 4, 8, 16, 24, 32, 40, 48 }, { 1, 2 }, function(D, h)
    setup(848 - D, function() C.box(20, 21, 22 - h, 21) end)
    local rec = tr(60, { {1, 1, "jump"}, {1, 60, "right"} })
    local top = C.first(rec, function(r) return r.grounded and r.y < FL - 1 end)
    if top then return ("T%d"):format(top) end
    return rec[60].cling ~= 0 and "H" or "F"
  end, { corner = "D" })

  ---------------------------------------------------------------- D ceilings
  lab.section("D ceilings: clearance c tiles over the whole room (ceiling one tile thick), id 1 or 4")
  for _, id in ipairs({ 1, 4 }) do
    lab.table("ceiling id " .. id .. ": standing jump apex/land tick/vy after bonk | running jump air ticks, dx, vx after", { 1, 2, 3, 4, 9 }, { "stand", "run", "stand-right" }, function(c, kind)
      local draw = c < 9 and function() C.box(0, 32, 21 - c, 21 - c, id) end or nil
      if kind == "run" then
        setup(560, draw)
        local x0
        local rec = tr(140, function(t) if t == 60 then return "jump+right" end; return "right" end)
        local tl = C.first(rec, function(r, t) return t > 61 and r.grounded end)
        local bonk = C.first(rec, function(r, t) return t > 60 and bit.band(r.col, 2) ~= 0 end)
        return ("%s air%s dx%.1f vxb %s st%s"):format(rec[61].st, tl and tostring(tl - 60) or "-", tl and rec[tl].x - rec[60].x or 0,
          bonk and ("%.2f"):format(rec[bonk].vx) or "-", rec[140].st)
      end
      setup(760, draw)
      local rec = tr(80, { {1, 1, "jump"}, {1, 80, kind == "stand-right" and "right" or ""} })
      local m, mt = C.apex(rec)
      local tl = C.first(rec, function(r, t) return t > 2 and r.grounded end)
      local bonk = C.first(rec, function(r) return bit.band(r.col, 2) ~= 0 end)
      return ("ap%.1f@%d land%s vyb %s dx%.1f"):format(FL - m, mt, tostring(tl), bonk and ("%.2f"):format(rec[bonk].vy) or "-", rec[80].x - 760)
    end, { corner = "c" })
  end
  lab.table("wall jump under a ceiling (wall cols 25-26, ceiling clearance c): hang h / wj apex / landing dx from face / air ticks", { 2, 3, 4, 9 }, { "jump", "jump+hold away", "kick" }, function(c, kind)
    local draw = function() C.box(25, 26, 0, 21); if c < 9 then C.box(0, 24, 21 - c, 21 - c) end end
    setup(926, draw)
    local r1 = tr(40, { {1, 1, "jump"}, {1, 40, "right"} })
    local hy = r1[40].y
    local inp = kind == "kick" and { {1, 1, "jump+down"} } or { {1, 1, "jump"}, {1, 80, kind == "jump" and "" or "left"} }
    local rec = tr(80, inp)
    local m = C.apex(rec)
    local tl = C.first(rec, function(r, t) return t > 1 and r.grounded end)
    return ("h%.1f ap%.1f dx%.1f t%s"):format(FL - hy, FL - m, tl and (928 - rec[tl].x) or -1, tostring(tl))
  end, { corner = "c" })

  ---------------------------------------------------------------- E overhang
  lab.section("E overhang: wall cols 20-21 rows 19..21 (top 304); lip = col 19 row 19 (face 832). Climb: jump, n wall jumps at ks, hold away a ticks after each wj then right")
  local function climbover(lip, ks, a, n)
    setup(846, function() C.box(20, 21, 19, 21); if lip then C.box(19, 19, 19, 19) end end)
    local cnt, last = 0, 1
    local rec = tr(160, function(t, lab)
      local p = C.S(lab, 0)
      if p.wj > cnt then cnt = p.wj; last = t - 1 end
      local b = {}
      if t == 1 then b[#b + 1] = "jump" end
      if cnt < n and ks[cnt + 1] and t == last + ks[cnt + 1] then b[#b + 1] = "jump" end
      b[#b + 1] = (cnt > 0 and t - last <= a) and "left" or "right"
      return table.concat(b, "+")
    end)
    return C.first(rec, function(r) return r.grounded and math.abs(r.y - 303.85) < 1 end)
  end
  for _, lip in ipairs({ false, true }) do
    local okc, tot, best, bestk = 0, 0, 1e9, ""
    for n = 1, 3 do
      local grid = {}
      for k1 = 6, 26, 4 do
        if n == 1 then grid[#grid + 1] = { k1 } else
          for k2 = 6, 26, 4 do
            if n == 2 then grid[#grid + 1] = { k1, k2 } else for k3 = 6, 26, 4 do grid[#grid + 1] = { k1, k2, k3 } end end
          end
        end
      end
      for _, ks in ipairs(grid) do
        for _, a in ipairs({ 0, 4, 8, 12, 16, 20 }) do
          tot = tot + 1
          local t = climbover(lip, ks, a, n)
          if t then okc = okc + 1; if t < best then best = t; bestk = ("n%d ks %s a%d"):format(n, table.concat(ks, ","), a) end end
        end
      end
    end
    lab.note(("overhang lip=%s: %d of %d climbs end on top; fastest t%s (%s)"):format(tostring(lip), okc, tot, best < 1e9 and best or "-", bestk))
  end

  ---------------------------------------------------------------- F falls and recovery
  lab.section("F falls along a ledge face: platform cols 0..15 rows 12..21 (top y 192, face 784, 160 px above floor)")
  setup(786, function() C.box(0, 15, 12, 21) end, { y = 180, vx = 0, vy = 0 })
  local rec = tr(60, nil)
  local s = {}
  for t = 1, 60, 3 do s[#s + 1] = ("%d:%.2f"):format(t, rec[t].vy) end
  lab.note("free fall vy by tick: " .. table.concat(s, " "))
  local mark = {}
  for _, H in ipairs({ 16, 32, 48, 64, 96, 128 }) do
    local t = C.first(rec, function(r) return r.y >= 180 + H end); mark[#mark + 1] = ("%dpx t%s"):format(H, tostring(t))
  end
  lab.note("fall time: " .. table.concat(mark, ", "))
  -- air control from rest
  for _, hd in ipairs({ "right", "left" }) do
    setup(900, nil, { y = 100, vx = 0, vy = 0 })
    local r = tr(40, hd)
    lab.note(("air control from rest holding %s: vx t5 %.2f t10 %.2f t20 %.2f t40 %.2f, dx after 40 %.1f"):format(hd, r[5].vx, r[10].vx, r[20].vx, r[40].vx, r[40].x - 900))
  end
  lab.table("catch while falling: fall k ticks with nothing held, then hold toward (left): cell = cling tick, vy at catch, slid px until hang/fl, count", { 0, 5, 10, 15, 20, 30, 40 }, { "toward", "toward+jump@k" }, function(k, kind)
    setup(786, function() C.box(0, 15, 12, 21) end, { y = 180, vx = 0, vy = 0 })
    local r = tr(120, function(t) if t <= k then return "" end; if kind ~= "toward" and t == k + 1 then return "left+jump" end; return "left" end)
    local ct = C.first(r, function(x, t) return t > k and x.cling ~= 0 end)
    local hang = C.first(r, function(x, t) return ct and t > ct and math.abs(x.vy) < 0.01 end)
    if kind ~= "toward" then
      return ("wj vx%.2f vy%.2f wj%d"):format(r[k + 1].vx, r[k + 1].vy, r[k + 1].wj)
    end
    return ("c%s vy%.2f slid %.1f hang%s"):format(tostring(ct), ct and r[ct].vy or 0, (ct and hang) and (r[hang].y - r[ct].y) or -1, tostring(hang))
  end, { corner = "k" })
  -- pit recovery: fall k ticks next to the face, then climb back reactively; success = standing on top (y 191.85)
  lab.section("F2 pit recovery: start on the ledge top at x 786 (just past the edge), fall k ticks, then wall jumps at vy >= th, hold toward")
  local okmax = {}
  lab.table("recovery: cell = tick standing on top or '-'", { 0, 4, 8, 12, 14, 16, 18, 20, 22, 24, 26, 28, 32 }, { -2.0, -1.0, -0.5, 0.0, 0.5, "hang-first" }, function(k, th)
    setup(786, function() C.box(0, 15, 12, 21) end, { y = 191.85, vx = 0, vy = 0 })
    local press, cnt = -5, 0
    local r = tr(220, function(t, lab)
      local p = C.S(lab, 0)
      if t <= k then return "" end
      local b = { "left" }
      if th == "hang-first" then
        if p.cling ~= 0 and math.abs(p.vy) < 0.01 and p.wj == 0 then b[#b + 1] = "jump"
        elseif p.wj > 0 and p.vy >= -0.1 and t - press > 1 then b[#b + 1] = "jump"; press = t end
      elseif t == k + 1 then b[#b + 1] = "jump"; press = t
      elseif p.vy >= th and t - press > 1 then b[#b + 1] = "jump"; press = t end
      return table.concat(b, "+")
    end)
    local top = C.first(r, function(x) return x.grounded and math.abs(x.y - 191.85) < 1 end)
    return top and ("T%d d%.0f"):format(top, r[k + 1].y - 191.85) or ("- d%.0f"):format(r[k + 1].y - 191.85)
  end, { corner = "k\\th" })
end
