-- session 2, part D/G: THE FUSE (throw across water onto a mine) and THE FOUNTAIN (sword on a mine), MAP=maps/fuse3|4|5
return function(lab)
  local C = lab.include("common")
  local F = C.F
  C.reset(lab)
  local S0 = lab.save()
  -- find water and the mine on row 9 of the centre room (x 528..1056)
  local wx0, wx1
  local ids = {}
  for col = 0, 32 do
    local ok, t = pcall(mod.game.room_tile, col, 9)
    local id = ok and t and t.id or -1
    ids[#ids + 1] = tostring(id)
  end
  lab.note("row 9 tile ids (room-local cols, active room): " .. table.concat(ids, ","))
  -- fallback geometry: water cols 20.. ; count water width from ids == the id at col 20
  local w = 0
  for col = 20, 28 do if not lab.solid(528 + 16 * col + 8, 150) then w = w + 1 else break end end
  local MX = 528 + 16 * (20 + w) + 8 -- mine centre
  local WX0 = 528 + 16 * 20
  lab.note(F("water width %d tiles (x %d..%d), mine centre x %d", w, WX0, WX0 + 16 * w, MX))

  local AIMS = { N = 0, U1 = 1, U2 = 2, U3 = 3, U = 5, D1 = -1, D2 = -2, D3 = -3, D = -5 }
  local function throwspec(kind, aim)
    local s, press
    if kind == "stand" then s = { { 1, 1, "right" } }; press = 2; s[#s + 1] = { press, press + 14, "right" }
    elseif kind == "run" then s = { { 1, 20, "right" } }; press = 12
    else local jt = tonumber(kind:sub(5)); s = { { 1, 1, "jump" } }; press = 1 + jt end
    s[#s + 1] = { press, press + 16, "attack" }
    local n = AIMS[aim]
    if n > 0 then s[#s + 1] = { press + 15 - n, press + 14, "up" } elseif n < 0 then s[#s + 1] = { press + 15 + n, press + 14, "down" } end
    return s, press
  end
  local function fuse_present()
    for _, th in ipairs(lab.things()) do if th.type == 4 then return true end end
    return false
  end
  -- A. THE FUSE: thrower at feet x (press position), every 2 px; does the sword light the mine?
  lab.section("fuse bands")
  for _, kd in ipairs({ { "stand", { "N", "U1", "U2", "U3", "U", "D1", "D2", "D3", "D" } }, { "run", { "N", "U1", "D" } }, { "jump2", { "N", "U1", "D2" } }, { "jump10", { "N", "D2" } } }) do
    for _, aim in ipairs(kd[2]) do
      local lit, firstlit = {}, {}
      local xs = {}
      for x = 548, WX0 - 8, 2 do
        lab.load(S0)
        local px = kd[1] == "run" and x - 20 or x
        lab.place(0, { x = px, sword = true, facing = 1 }); lab.place(1, { x = 1040, sword = true, facing = -1 })
        C.q(lab, 12)
        local s, press = throwspec(kd[1], aim)
        local rel, litt, gone, xrel
        local swp
        lab.run(400, s, nil, { log = false, each = function(t, lab)
          local p = lab.p(0)
          if not p.sword and not rel then rel = t; xrel = p.x; for _, sw in ipairs(C.swords(lab)) do swp = sw.ptr end end
          if rel and not litt and fuse_present() then litt = t end
          if swp and not gone and lab.peek(swp, 0, "u8") == 0 then gone = t end
        end, stop = function(t, lab) return litt ~= nil or (gone ~= nil) or lab.p(0).dead end })
        if litt then lit[#lit + 1] = x; firstlit[#firstlit + 1] = F("%d:+%d", x, litt - press) end
      end
      -- compress into bands
      local bands, a, b = {}, nil, nil
      for _, x in ipairs(lit) do if a and x == b + 2 then b = x else if a then bands[#bands + 1] = F("%d..%d(%dpx)", MX - b, MX - a, b - a + 2) end; a, b = x, x end end
      if a then bands[#bands + 1] = F("%d..%d(%dpx)", MX - b, MX - a, b - a + 2) end
      lab.note(F("w%d %s %s: lights the mine from distance (mine centre - feet at the press) %s", w, kd[1], aim, #bands > 0 and table.concat(bands, " ") or "never"))
      if #firstlit > 0 then lab.note("   lit tick (from press) per position: " .. table.concat(firstlit, " ")) end
    end
  end

  -- B. THE FOUNTAIN: a sword dropped on the mine; blast times and launch, for 6 cycles
  lab.section("fountain")
  lab.load(S0)
  lab.place(0, { x = 600, sword = true, facing = 1 }); lab.place(1, { x = 640, sword = true, facing = -1 })
  C.q(lab, 12)
  local a = C.spawn(lab, MX, 120, 0, 0, 0)
  local blasts, lits, apex, prevvy, ylow = {}, {}, {}, 0, nil
  local hadfuse = false
  local minY = 999
  local launches = {}
  lab.run(1000, nil, nil, { log = false, each = function(t, lab)
    local f = fuse_present()
    if f and not hadfuse then lits[#lits + 1] = t end
    if not f and hadfuse then blasts[#blasts + 1] = t end
    hadfuse = f
    if lab.peek(a, 0, "u8") ~= 0 then
      local s = C.sread(lab, a)
      if prevvy >= 0 and s.vy < -1 then launches[#launches + 1] = F("t%d v(%.2f,%.2f) x%.1f", t, s.vx, s.vy, s.x) end
      if s.vy >= 0 and prevvy < 0 then apex[#apex + 1] = F("t%d y%.1f", t, s.y) end
      prevvy = s.vy
    end
  end })
  local cyc = {}
  for k = 2, #blasts do cyc[#cyc + 1] = tostring(blasts[k] - blasts[k - 1]) end
  lab.note("sword dropped on the mine at t0 from y120: lit at " .. table.concat(lits, ",") .. " | blasts at " .. table.concat(blasts, ",") .. " | cycles " .. table.concat(cyc, ","))
  lab.note("launches: " .. table.concat(launches, " ; "))
  lab.note("apexes: " .. table.concat(apex, " ; "))
  lab.note("sword still present: " .. tostring(lab.peek(a, 0, "u8") ~= 0) .. " " .. C.dump(lab, a))

  -- C. catch the fountain sword: P0 unarmed on the right bank at mine + dx, jumps toward the mine at blast + k
  lab.section("fountain catch")
  -- prepare a state just after the first blast
  lab.load(S0)
  lab.place(0, { x = MX + 60, sword = false, facing = -1 }); lab.place(1, { x = 560, sword = true, facing = 1 })
  C.q(lab, 12)
  local b = C.spawn(lab, MX, 120, 0, 0, 0)
  local hb, tb = false, nil
  lab.run(300, nil, nil, { log = false, stop = function(t, lab)
    local f = fuse_present()
    if hb and not f then tb = t; return true end
    hb = f
  end })
  local SB = lab.save() -- the tick of the first blast
  lab.note("first blast reached; sword " .. C.dump(lab, b))
  for _, hold in ipairs({ "toward", "none", "toward_late" }) do
    for dx = 24, 72, 8 do
      local cs = {}
      local ex
      for k = 1, 60 do
        lab.load(SB)
        local p0x = MX + dx
        -- move P0 to the start x (it stood at +60 during the drop): place now (on the ground)
        lab.place(0, { x = p0x, y = 143.85, sword = false, facing = -1 })
        local caught, dead, rel, land, wind
        local t0 = 0
        lab.run(200, function(t)
          local tt = t + (k < 0 and 0 or 0)
          local bb = {}
          if t == math.max(1, k) then bb[#bb + 1] = "jump" end
          if hold == "toward" and t >= math.max(1, k) then bb[#bb + 1] = "left" end
          if hold == "toward_late" and t >= math.max(1, k) + 6 then bb[#bb + 1] = "left" end
          if caught and t >= caught + 1 and t <= caught + 20 then bb[#bb + 1] = "attack" end
          return table.concat(bb, "+")
        end, nil, { log = false, each = function(t, lab)
          local p = lab.p(0)
          if p.sword and not caught then caught = t; ex = ex or F("dx%d k%d: caught t%d at x%.0f h%.0f", dx, k, t, p.x - MX, 143.85 - p.y) end
          if caught and C.sname(lab, 0) == "throw" and not wind then wind = t; wind = wind .. (p.grounded and "G" or "A") end
          if caught and not p.sword and not rel then rel = t end
          if p.dead and not dead then dead = t end
        end, stop = function(t, lab) return dead or rel end })
        if k >= 1 then
          if caught and not dead then cs[#cs + 1] = F("%d%s", k, wind and wind:sub(-1) or "?") end
        end
      end
      lab.note(F("fountain catch, hold %s, start mine+%d px, jump at blast+k (k 1..60): caught at k %s%s", hold, dx, #cs > 0 and table.concat(cs, " ") or "none", ex and (" | e.g. " .. ex) or ""))
    end
  end
end
