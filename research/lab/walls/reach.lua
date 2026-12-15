-- reach tables. Map blankarmed. Open-air trajectories recorded in the game, then each descending crossing of a
-- target level is binned into 8 px cells (half tiles). Cell value = earliest landing tick over all input variants.
return function(lab)
  local C = lab.include("common")
  local FL = C.FLOOR - 0.15
  C.park = function(lab) lab.place(1, { x = 1000, y = 12, sword = false }); lab.poke(1, 0x0D, "u8", 250) end
  local EDGE, TOPY = 784, 192           -- start platform cols 0..15 rows 12..21: top y 192, right edge x 784
  local function plat() C.box(0, 15, 12, 21) end
  local function wallp() C.box(14, 15, 3, 21) end   -- tall wall, right face x 784, floor y 352
  local DXN, DYUP, DYDN = 24, 10, 14

  -- record a trajectory: returns arrays xs, ys (index = tick)
  local function traj(inp, n)
    local xs, ys = {}, {}
    lab.run(n, inp, nil, { log = false, each = function(t) local p = lab.p(0); xs[t] = p.x; ys[t] = p.y end })
    return xs, ys
  end
  -- grid accumulate. x0, y0 = origin (feet). best[dy][dx] = {tick, label}
  local function acc(best, xs, ys, x0, y0, t0, label, dir)
    dir = dir or 1
    for t = 2, #ys do
      if ys[t - 1] > -1e8 and ys[t] > ys[t - 1] then
        for dy = -DYDN, DYUP do
          local Y = y0 - dy * 8
          if ys[t - 1] < Y and ys[t] >= Y then
            local f = (Y - ys[t - 1]) / (ys[t] - ys[t - 1])
            local x = xs[t - 1] + f * (xs[t] - xs[t - 1])
            local dx = math.floor(dir * (x - x0) / 8 + 0.5)
            if dx >= 0 and dx <= DXN then
              best[dy] = best[dy] or {}
              local tt = t - t0
              if not best[dy][dx] or best[dy][dx][1] > tt then best[dy][dx] = { tt, label } end
            end
          end
        end
      end
    end
  end
  local function show(title, best, dymin, dymax)
    lab.note("GRID " .. title .. "  (rows: dy half tiles, + = up; cols: dx half tiles 0..30; cell = earliest landing tick, . = unreachable)")
    local hdr = "  dy |"
    for dx = 0, DXN do hdr = hdr .. ("%3d"):format(dx) end
    lab.note(hdr)
    for dy = dymax, dymin, -1 do
      local s = ("%4d |"):format(dy)
      for dx = 0, DXN do
        local c = best[dy] and best[dy][dx]
        s = s .. (c and ("%3d"):format(c[1]) or "  .")
      end
      lab.note(s)
    end
  end
  local function showlab(title, best, dymin, dymax)
    lab.note("INPUT " .. title .. " (label of the fastest variant per cell)")
    for dy = dymax, dymin, -1 do
      local s = ("%4d |"):format(dy)
      for dx = 0, DXN do
        local c = best[dy] and best[dy][dx]
        s = s .. (c and (" " .. c[2]) or " .")
      end
      lab.note(s)
    end
  end
  local RS = {}; for r = 0, 40 do RS[#RS + 1] = r end; for _, r in ipairs({ 44, 48, 54, 60, 999 }) do RS[#RS + 1] = r end
  local function tail(t, r, mode)
    if t <= r then return "right" end
    if mode == "rev" then return "left" end
    return ""
  end

  local SB
  for _, armed in ipairs({ false, true }) do
    -- S: standing at the edge
    local best = {}
    for _, mode in ipairs({ "neu", "rev" }) do
      for _, r in ipairs(RS) do
        C.setup(lab, EDGE - 1, { draw = plat, sword = armed, from_y = 100 })
        local y0 = lab.p(0).y
        local xs, ys = traj(function(t) return (t == 1 and "jump+" or "") .. tail(t, r, mode) end, 140)
        acc(best, xs, ys, EDGE, y0, 0, ("%s%d"):format(mode == "rev" and "R" or "h", r > 99 and 99 or r))
      end
      -- walk off (no jump)
      C.setup(lab, EDGE - 1, { draw = plat, sword = armed, from_y = 100 })
      local y0 = lab.p(0).y
      local xs, ys = traj(function(t) return tail(t, 999, mode) end, 140)
      acc(best, xs, ys, EDGE, y0, 0, "walk")
    end
    if armed then
      local diff = 0
      for dy, row in pairs(best) do for dx, c in pairs(row) do local o = SB[dy] and SB[dy][dx]; if not o or o[1] ~= c[1] then diff = diff + 1 end end end
      lab.note(("S armed=true vs unarmed: %d cells differ"):format(diff))
    else
      SB = best
      show("S standing jump from the edge (armed and unarmed)", best, -DYDN, DYUP)
      showlab("S", best, -DYDN, DYUP)
    end

    -- R: full-speed run, jump on the last ground tick before the edge (or run off)
    best = {}
    for _, kind in ipairs({ "jump", "off" }) do
      for _, mode in ipairs({ "neu", "rev" }) do
        for _, r in ipairs(RS) do
          C.setup(lab, EDGE - 230, { draw = plat, sword = armed, from_y = 100 })
          local y0 = lab.p(0).y
          local tj
          local xs, ys = {}, {}
          lab.run(200, function(t, lab)
            local p = lab.p(0)
            if not tj then
              if p.x + p.vx >= EDGE then tj = t; return kind == "jump" and "jump+right" or "right" end
              return "right"
            end
            return tail(t - tj, r, mode)
          end, nil, { log = false, each = function(t) local p = lab.p(0); xs[t] = p.x; ys[t] = p.y end })
          -- re-index from takeoff
          local xs2, ys2 = {}, {}
          for t = tj, #ys do xs2[#xs2 + 1] = xs[t]; ys2[#ys2 + 1] = ys[t] end
          acc(best, xs2, ys2, EDGE, y0, 0, ("%s%s%d"):format(kind == "off" and "o" or "", mode == "rev" and "R" or "h", r > 99 and 99 or r))
        end
      end
    end
    show(("R full-speed run, takeoff at the edge, armed=%s (ticks from the takeoff tick)"):format(tostring(armed)), best, -DYDN, DYUP)
    showlab("R armed=" .. tostring(armed), best, -DYDN, DYUP)
  end

  -- W: from a wall hang (count 0) on a wall face (x 784), wall jump away; dy relative to the hang feet
  local best = {}
  for _, mode in ipairs({ "neu", "rev" }) do
    for _, r in ipairs(RS) do
      lab.reset(); wallp(); C.park(lab)
      lab.place(0, { x = 785, y = 180, facing = 1, sword = false })
      lab.run(40, "left", nil, { log = false })
      local y0 = lab.p(0).y
      local xs, ys = traj(function(t) return (t == 1 and "jump+" or "") .. tail(t, r, mode) end, 140)
      acc(best, xs, ys, 784, y0, 0, ("%s%d"):format(mode == "rev" and "R" or "h", r > 99 and 99 or r))
    end
    -- flat kick variant
    lab.reset(); wallp(); C.park(lab)
    lab.place(0, { x = 785, y = 180, facing = 1, sword = false })
    lab.run(40, "left", nil, { log = false })
    local y0 = lab.p(0).y
    local xs, ys = traj(function(t) return (t == 1 and "jump+down+" or "") .. tail(t, 999, mode) end, 140)
    acc(best, xs, ys, 784, y0, 0, "K")
    lab.reset(); wallp(); C.park(lab)
    lab.place(0, { x = 785, y = 180, facing = 1, sword = false })
    lab.run(40, "left", nil, { log = false })
    xs, ys = traj(function(t) return (t == 1 and "attack+" or "") .. tail(t, 999, mode) end, 140)
    acc(best, xs, ys, 784, y0, 0, "A")
  end
  show("W wall jump from a hang (dy from the hang feet, dx from the wall face)", best, -DYDN, DYUP)
  showlab("W", best, -DYDN, DYUP)

  -- G+n: standing at the foot of a wall (face x 784, floor), jump, n wall jumps on that wall, the last one away
  local KS = { [1] = { {6}, {10}, {14}, {16}, {18}, {20}, {24} }, [2] = { {6,6}, {12,12}, {18,12}, {18,18}, {12,18}, {18,15} },
    [3] = { {6,6,6}, {12,12,12}, {18,18,14}, {18,16,12}, {14,14,14}, {18,18,10} } }
  for n = 1, 3 do
    best = {}
    for _, ks in ipairs(KS[n]) do
      for _, mode in ipairs({ "neu", "rev" }) do
        for _, r in ipairs(RS) do
          lab.reset(); wallp(); C.park(lab)
          lab.place(0, { x = 785, facing = 1, sword = false })
          lab.run(8, nil, nil, { log = false })
          local y0 = lab.p(0).y
          local cnt, last, tlast = 0, 1, nil
          local xs, ys = {}, {}
          lab.run(200, function(t, lab)
            local wj = lab.peek(0, 0x90, "u8")
            if wj > cnt then cnt = wj; last = t - 1; if cnt == n then tlast = t - 1 end end
            local b = {}
            if t == 1 then b[#b + 1] = "jump" end
            if cnt < n and ks[cnt + 1] and t == last + ks[cnt + 1] then b[#b + 1] = "jump" end
            if not tlast then b[#b + 1] = "left" else local d = tail(t - tlast, r, mode); if d ~= "" then b[#b + 1] = d end end
            return table.concat(b, "+")
          end, nil, { log = false, each = function(t) local p = lab.p(0); xs[t] = p.x; ys[t] = p.y end })
          -- only descending crossings after the last wall jump count
          if tlast then
            local xs2, ys2 = {}, {}
            for t = 1, #ys do xs2[t] = (t >= tlast) and xs[t] or 0; ys2[t] = (t >= tlast) and ys[t] or -1e9 end
            acc(best, xs2, ys2, 784, y0, 0, ("%s%d"):format(mode == "rev" and "R" or "h", r > 99 and 99 or r))
          end
        end
      end
    end
    show(("G+%d jump + %d wall jumps on one wall, last one away (dy from the floor, dx from the face; tick from the ground jump)"):format(n, n), best, 0, DYUP)
    showlab("G+" .. n, best, 0, DYUP)
  end
end
