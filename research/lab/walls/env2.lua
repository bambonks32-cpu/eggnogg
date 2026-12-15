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

  ---------------------------------------------------------------- D ceilings
  lab.section("D ceilings: clearance c tiles over the whole room (ceiling one tile thick), id 1 or 4")
  for _, id in ipairs({ 1, 4 }) do
    lab.table("ceiling id " .. id .. ": standing jump apex/land tick/vy after bonk | running jump air ticks, dx, vx after", { 1, 2, 3, 4, 9 }, { "stand", "run", "stand-right" }, function(c, kind)
      local draw = c < 9 and function() C.box(0, 32, 21 - c, 21 - c, id) end or nil
      if kind == "run" then
        setup(560, draw, { from_y = 345 })
        local x0
        local rec = tr(140, function(t) if t == 60 then return "jump+right" end; return "right" end)
        local tl = C.first(rec, function(r, t) return t > 61 and r.grounded end)
        local bonk = C.first(rec, function(r, t) return t > 60 and bit.band(r.col, 2) ~= 0 end)
        return ("%s air%s dx%.1f vxb %s st%s"):format(rec[61].st, tl and tostring(tl - 60) or "-", tl and rec[tl].x - rec[60].x or 0,
          bonk and ("%.2f"):format(rec[bonk].vx) or "-", rec[140].st)
      end
      setup(760, draw, { from_y = 345 })
      local rec = tr(80, { {1, 1, "jump"}, {1, 80, kind == "stand-right" and "right" or ""} })
      local m, mt = C.apex(rec)
      local tl = C.first(rec, function(r, t) return t > 2 and r.grounded end)
      local bonk = C.first(rec, function(r) return bit.band(r.col, 2) ~= 0 end)
      return ("ap%.1f@%d land%s vyb %s dx%.1f"):format(FL - m, mt, tostring(tl), bonk and ("%.2f"):format(rec[bonk].vy) or "-", rec[80].x - 760)
    end, { corner = "c" })
  end
  lab.table("wall jump under a ceiling (wall cols 25-26, ceiling clearance c): hang h / wj apex / landing dx from face / air ticks", { 2, 3, 4, 9 }, { "jump", "jump+hold away", "kick" }, function(c, kind)
    local draw = function() C.box(25, 26, 0, 21); if c < 9 then C.box(0, 24, 21 - c, 21 - c) end end
    setup(926, draw, { from_y = 345 })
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
    setup(826, function() C.box(20, 21, 19, 21); if lip then C.box(19, 19, 19, 19) end end, { from_y = 345 })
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


  lab.section("G wall jump press during a fall from a ledge (no hold until the press, then hold toward): press tick k")
  local kk = {}; for k = 1, 20 do kk[#kk + 1] = k end
  lab.table("fall then press: vx,vy on the press tick / count / state", kk, { "x786", "x788" }, function(k, xs)
    setup(tonumber(xs:sub(2)), function() C.box(0, 15, 12, 21) end, { y = 191.85, vx = 0, vy = 0 })
    local r = tr(k + 2, function(t) if t == k then return "jump+left" end; if t > k then return "left" end; return "" end)
    return ("%.2f,%.2f wj%d %s jb%d y%.1f"):format(r[k].vx, r[k].vy, r[k].wj, r[k].st, r[k].jump_buf, r[k].y - 191.85)
  end, { corner = "k" })
  lab.section("H spike tile (id 5) wall and floor, mine tile (id 6) floor")
  for _, id in ipairs({ 5, 6 }) do
    setup(846, function() C.box(20, 21, 16, 21, id) end)
    local r = C.trace(lab, 60, { {1, 1, "jump"}, {1, 60, "right"} })
    lab.note(("id %d: hang %s hp %d; then mount attempt:"):format(id, tostring(r[60].cling ~= 0), r[60].hp))
    setup(846, function() C.box(20, 21, 20, 21, id) end)
    r = C.trace(lab, 90, { {1, 1, "jump"}, {1, 90, "right"} })
    local top = C.first(r, function(x) return x.grounded and x.y < 330 end)
    lab.note(("id %d 2-tile block: stood on top t%s, hp at end %d, state %s, things %d"):format(id, tostring(top), r[90].hp, r[90].st, #lab.things()))
  end
end
