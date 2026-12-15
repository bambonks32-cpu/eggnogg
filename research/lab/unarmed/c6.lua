-- c6: duck attack, slide attack, slide cross-up, jump-over cross-up, air kick vs unarmed, head bounce + kick (karate arena)
local function seqstr(r) return table.concat(r.hits, ",") end
return function(L) lab = L
  lab.section("A duck attack")
  for _, v in ipairs({ { "mid", nil }, { "up", "up" }, { "down", "down" }, { "behind", nil, true } }) do
    for _, inp in ipairs({ { "down+attack", { { 1, 1, "down+jump" }, { 1, 60, "down" }, { 20, 20, "down+attack" } } },
                           { "attack(release down)", { { 1, 1, "down+jump" }, { 1, 19, "down" }, { 20, 20, "attack" } } },
                           { "down+attack@8 buffered", { { 1, 1, "down+jump" }, { 1, 60, "down" }, { 8, 8, "down+attack" } } } }) do
      local s, st = "", nil
      for gap = 8, 40, 2 do
        setup2(0, 760, 1, 1, 760 + gap, v[3] and 1 or -1)
        local states = {}
        local r = trial(0, 1, inp[2], v[2], 70, { each = function(t) local x = S(0); if states[#states] ~= x then states[#states + 1] = x end end })
        if gap == 20 then st = table.concat(states, ">") .. " sp" end
        s = s .. tcode(r)
      end
      N("DUCKATK victim=%-6s %-24s gap 8..40/2: %s   (p0 states at gap20: %s)", v[1], inp[1], s, st)
    end
  end
  lab.section("B slide attack (run 25 ticks from 120 px back, slide on t26, attack at t26+j)")
  for _, v in ipairs({ { "mid", nil }, { "up", "up" }, { "down", "down" }, { "behind", nil, true } }) do
    for _, j in ipairs({ 6, 10, 15, 16, 20, 25, 30 }) do
      local s = ""
      for st0 = 20, 100, 4 do  -- distance from the slide start point to the victim
        setup2(0, 600, 1, 1, 600 + 50 + st0, v[3] and 1 or -1)
        -- p0 runs 25 ticks: from 600 reaches about 600+40; victim placed so that the slide starts st0 px before it
        local r = trial(0, 1, { { 1, 25, "T" }, { 26, 26, "down+jump" }, { 26, 200, "down" }, { 26 + j, 26 + j, "down+attack" } }, v[2], 120)
        s = s .. tcode(r)
      end
      N("SLIDEATK victim=%-6s attack at slide+%2d, victim at +20..100/4 from ~slide start: %s", v[1], j, s)
    end
  end
  -- C slide cross-up then attack back (victim passive mid guard / or perfect copy guard)
  lab.section("C cross-ups")
  for _, gv in ipairs({ "passive", "copyguard" }) do
    local function vin(t, L) if gv == "passive" then return nil end
      local c = lab.p(0).cmd; local o = {}
      if bit.band(c, 0x20) ~= 0 then o[#o + 1] = "up" end
      if bit.band(c, 0x10) ~= 0 then o[#o + 1] = "down" end
      return #o > 0 and table.concat(o, "+") or nil end
    -- slide-through then back+attack every 4 ticks once past
    for _, act in ipairs({ "A+attack", "A+up+attack", "down+A+jump+attack" }) do
      setup2(0, 640, 1, 1, 760, -1)
      local passed = false
      local r = trial(0, 1, function(t) local x0, x1 = lab.p(0).x, lab.p(1).x
          if t <= 25 then return "T" end
          if t == 26 then return "down+jump" end
          if x0 > x1 then passed = true end
          if passed and t > 41 then return (t % 4 == 0) and act or (act:find("down") and "down+A" or "A") end
          return "down" end, vin, 400, { vdirf = 1 })
      N("XUP slide %-10s then %-20s vs %-9s: kill t%s hits[%s]", "", act, gv, tostring(r.vdead), seqstr(r))
    end
    -- jump over then attack back on/after landing
    for _, gap in ipairs({ 20, 30, 40 }) do
      for _, act in ipairs({ "A+attack", "down+A+jump+attack" }) do
        setup2(0, 760, 1, 1, 760 + gap, -1)
        local r = trial(0, 1, function(t) if t == 1 then return "T+jump" end
            if t < 37 then return "T" end
            return (t % 3 == 0) and act or nil end, vin, 400, { vdirf = 1 })
        N("XUP jumpover gap%d then %-20s vs %-9s: kill t%s hits[%s]", gap, act, gv, tostring(r.vdead), seqstr(r))
      end
    end
  end
  lab.section("D air kick vs unarmed")
  for _, v in ipairs({ { "mid", nil }, { "up", "up" }, { "down", "down" }, { "behind", nil, true }, { "duck", "DUCK" } }) do
    for _, k in ipairs({ 5, 10, 15, 20, 25, 30 }) do
      local s = ""
      for gap = 10, 70, 4 do
        setup2(0, 760, 1, 1, 760 + gap, v[3] and 1 or -1)
        local iv = v[2]
        if iv == "DUCK" then iv = { { 1, 1, "down+jump" }, { 1, 100, "down" } } end
        local r = trial(0, 1, { { 1, 1, "T+jump" }, { 1, 40, "T" }, { k, k, "attack" } }, iv, 80)
        local c = tcode(r)
        if c == "h" or c == "H" then c = tostring(math.floor(r.vlost / 12.5 + 0.5)) end
        s = s .. c
      end
      N("AIRK victim=%-6s kick at jump+%2d gap 10..70/4: %s", v[1], k, s)
    end
  end
  lab.section("E head bounce then kick")
  for _, gap in ipairs({ 16, 20, 24 }) do
    for _, k in ipairs({ 20, 24, 28, 30, 32, 34, 36 }) do
      setup2(0, 760, 1, 1, 760 + gap, -1)
      local sq
      local r = trial(0, 1, { { 1, 1, "T+jump" }, { 1, 14, "T" }, { k, k, "attack" } }, nil, 90, { each = function(t) if not sq and S(1) == "duck" then sq = t end end })
      N("BOUNCE gap%d kick@%d: squash t%s %s", gap, k, tostring(sq), rsum and "" or "", "")
      N("   -> victim hits[%s] code %s", seqstr(r), tcode(r))
    end
  end
end
