-- session 2, part A: races for one sword and P1-as-picker mirror tests
return function(lab)
  local C = lab.include("common")
  local F = C.F
  C.reset(lab)
  local S0 = lab.save()
  local function setup(x0, x1, a0, a1, f0, f1)
    lab.load(S0)
    lab.place(0, { x = x0, sword = a0 or false, facing = f0 or (x0 < x1 and 1 or -1) })
    lab.place(1, { x = x1, sword = a1 or false, facing = f1 or (x1 < x0 and 1 or -1) })
    C.q(lab, 12)
  end
  local function winner()
    local a, b = lab.p(0).sword, lab.p(1).sword
    if a and b then return "B" elseif a then return "0" elseif b then return "1" end
    return "."
  end

  -- A1. duck race: P0 left of the sword at distance a, P1 right at distance b; P1 offset o ticks
  lab.section("duck race grid")
  for _, o in ipairs({ -2, -1, 0, 1, 2 }) do
    lab.table(F("duck race, sword at 790; P0 at 790-a ducks t3, P1 at 790+b ducks t3%+d; 0/1 = winner", o),
      { 2, 4, 6, 8, 10, 11, 12, 13 }, { 2, 4, 6, 8, 10, 11, 12, 13 }, function(a, b)
        setup(790 - a, 790 + b)
        C.lying(lab, 790)
        local x0, x1 = lab.p(0).x, lab.p(1).x
        lab.run(8, { { 3, 8, "down" }, { 3, 3, "jump" } }, { { 3 + o, 8, "down" }, { 3 + o, 3 + o, "jump" } }, { log = false })
        return winner() .. ((math.abs(x0 - (790 - a)) > 0.5 or math.abs(x1 - (790 + b)) > 0.5) and "*" or "")
      end, { corner = "a\\b" })
  end
  -- A1b. same with sides swapped (P0 right, P1 left): is it the slot or the side?
  lab.table("duck race swapped sides: P0 at 790+a, P1 at 790-b, same tick", { 2, 6, 10, 12 }, { 2, 6, 10, 12 }, function(a, b)
    setup(790 + a, 790 - b)
    C.lying(lab, 790)
    lab.run(8, { { 3, 8, "down" }, { 3, 3, "jump" } }, { { 3, 8, "down" }, { 3, 3, "jump" } }, { log = false })
    return winner()
  end, { corner = "a\\b" })

  -- A2. air race: both jump on the same tick (or P1 offset), a falling harmless sword dropped between them
  lab.section("air race")
  for _, o in ipairs({ -1, 0, 1 }) do
    local row = {}
    for _, sx in ipairs({ 786, 788, 790, 792, 794 }) do
      setup(782, 798)
      local spawned
      lab.run(40, { { 1, 1, "jump" } }, { { 1 + o, 1 + o, "jump" } }, { log = false, each = function(t, lab)
        if t == 12 and not spawned then spawned = C.spawn(lab, sx, lab.p(0).y - 6, 0, 1.2, 120) end
      end, stop = function() return lab.p(0).sword or lab.p(1).sword end })
      row[#row + 1] = F("sx%d:%s", sx, winner())
    end
    lab.note(F("air race P0 782 / P1 798, P1 jump offset %+d, sword falls from above: %s", o, table.concat(row, " ")))
  end

  -- A3. slide race: equal distance, P1 starts its slide o ticks later/earlier
  lab.section("slide race")
  for _, dist in ipairs({ 60, 100 }) do
    local row = {}
    for o = -3, 3 do
      setup(790 - dist, 790 + dist)
      C.lying(lab, 790)
      local t0, t1
      lab.run(150, { { 1, 150, "right" }, { 10, 150, "down" }, { 10, 10, "jump" } },
        { { 1 + o, 150, "left" }, { 10 + o, 150, "down" }, { 10 + o, 10 + o, "jump" } }, { log = false, each = function(t, lab)
          if lab.p(0).sword and not t0 then t0 = t end
          if lab.p(1).sword and not t1 then t1 = t end
        end })
      row[#row + 1] = F("o%+d:%s(%s/%s)", o, t0 and "0" or (t1 and "1" or "."), tostring(t0), tostring(t1))
    end
    lab.note(F("slide race from +-%d px (P1 starts o ticks later): %s", dist, table.concat(row, " ")))
  end
  -- A4. duck vs slide, duck vs air: P0 ducks over the sword, P1 slides in; and the reverse
  lab.section("mixed races")
  for _, rev in ipairs({ false, true }) do
    local row = {}
    for o = -6, 6, 1 do
      -- slider starts at 790+-100 and reaches the sword around tick ~T; ducker ducks at tick T+o
      if not rev then setup(782, 890) else setup(690, 798) end
      C.lying(lab, 790)
      local dx = rev and "right" or "left"
      local slider = rev and 0 or 1
      -- find slide arrival first in a dry run
      local spec_s = { { 1, 150, dx }, { 10, 150, "down" }, { 10, 10, "jump" } }
      local tarr
      local SS = lab.save()
      lab.run(150, rev and spec_s or nil, rev and nil or spec_s, { log = false, stop = function(t, lab)
        if lab.p(slider).sword then tarr = t; return true end
      end })
      lab.load(SS)
      if lab.p(slider).sword then end
      C.clear_swords(lab); C.lying(lab, 790)
      local td = (tarr or 50) + o
      local spec_d = { { td, 150, "down" }, { td, td, "jump" } }
      local t0, t1
      lab.run(150, rev and spec_s or spec_d, rev and spec_d or spec_s, { log = false, each = function(t, lab)
        if lab.p(0).sword and not t0 then t0 = t end
        if lab.p(1).sword and not t1 then t1 = t end
      end })
      row[#row + 1] = F("%+d:%s", o, t0 and (t1 and "B" or "0") or (t1 and "1" or "."))
    end
    lab.note(F("%s (slide alone arrives tick T; ducker ducks at T+o): %s", rev and "P0 slides, P1 ducks" or "P0 ducks, P1 slides", table.concat(row, " ")))
  end

  -- A5. mirror: P1 as the picker. Duck radius map, slide reach, air radius, post-pickup stab tick
  lab.section("mirror")
  local function duckmap(i)
    local cells, n = {}, 0
    for dy = 1, 14 do for dx = -14, 14 do
      lab.load(S0)
      local j = 1 - i
      lab.place(i, { x = 780, sword = false, facing = (i == 0) and 1 or -1 })
      lab.place(j, { x = (i == 0) and 1030 or 550, sword = true })
      C.q(lab, 12)
      local p = lab.p(i)
      C.float(lab, p.x + dx, p.y + dy)
      local spec = { { 1, 6, "down" }, { 1, 1, "jump" } }
      lab.run(2, i == 0 and spec or nil, i == 1 and spec or nil, { log = false })
      if lab.p(i).sword then n = n + 1; cells[#cells + 1] = dx .. "," .. dy end
    end end
    return n, table.concat(cells, ";")
  end
  local n0, c0 = duckmap(0)
  local n1, c1 = duckmap(1)
  lab.note(F("duck radius map: P0 %d cells, P1 %d cells, identical sets %s", n0, n1, tostring(c0 == c1)))
  -- slide reach and stab timing, both players, both directions
  for _, i in ipairs({ 0, 1 }) do
    for _, dir in ipairs({ 1, -1 }) do
      lab.load(S0)
      local j = 1 - i
      local sx = 790
      lab.place(i, { x = sx - dir * 120, sword = false, facing = dir })
      lab.place(j, { x = (dir == 1) and 1030 or 550, sword = true })
      C.q(lab, 12)
      C.lying(lab, sx)
      local d = dir == 1 and "right" or "left"
      local spec = { { 1, 200, d }, { 20, 200, "down" }, { 20, 20, "jump" }, { 27, 40, "attack" } }
      local tp, xp, tstab
      lab.run(120, i == 0 and spec or nil, i == 1 and spec or nil, { log = false, each = function(t, lab)
        local p = lab.p(i)
        if p.sword and not tp then tp = t; xp = p.x end
        if tp and not tstab and C.sname(lab, i) == "stab" then tstab = t end
      end })
      lab.note(F("slide P%d dir %+d: armed tick %s at feet %.2f (sword %d, ahead %.2f), stab state tick %s", i, dir, tostring(tp), xp or -1, sx, (sx - (xp or 0)) * dir, tostring(tstab)))
    end
  end
  -- air radius at the apex, both players
  local function airmap(i)
    local n, cells = 0, {}
    for dy = 1, 10 do for dx = -10, 10 do
      lab.load(S0)
      local j = 1 - i
      lab.place(i, { x = 780, sword = false, facing = (i == 0) and 1 or -1 })
      lab.place(j, { x = (i == 0) and 1030 or 550, sword = true })
      C.q(lab, 12)
      local spec = { { 1, 1, "jump" } }
      lab.run(16, i == 0 and spec or nil, i == 1 and spec or nil, { log = false })
      local p = lab.p(i)
      C.float(lab, p.x + dx, p.y + p.vy + dy)
      lab.run(1, nil, nil, { log = false })
      if lab.p(i).sword then n = n + 1; cells[#cells + 1] = dx .. "," .. dy end
    end end
    return n, table.concat(cells, ";")
  end
  local a0, ac0 = airmap(0)
  local a1, ac1 = airmap(1)
  lab.note(F("air radius map at apex: P0 %d cells, P1 %d cells, identical %s", a0, a1, tostring(ac0 == ac1)))
  -- duck pickup then stab timing for each player
  for _, i in ipairs({ 0, 1 }) do
    local row = {}
    for at = 1, 18 do
      lab.load(S0)
      local j = 1 - i
      lab.place(i, { x = 780, sword = false, facing = (i == 0) and 1 or -1 })
      lab.place(j, { x = (i == 0) and 1030 or 550, sword = true })
      C.q(lab, 12)
      C.lying(lab, 785)
      local spec = { { 1, 30, "down" }, { 1, 1, "jump" }, { at, at, "attack" } }
      local ts
      lab.run(40, i == 0 and spec or nil, i == 1 and spec or nil, { log = false, each = function(t, lab)
        if not ts and C.sname(lab, i) == "stab" then ts = t end
      end })
      row[#row + 1] = F("%d:%s", at, tostring(ts))
    end
    lab.note(F("P%d duck pickup t1, attack tap at t: stab starts %s", i, table.concat(row, " ")))
  end
end
