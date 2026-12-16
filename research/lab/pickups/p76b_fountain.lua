-- session 2: THE FOUNTAIN with ceilings drawn at runtime (MAP=maps/fuse3: mine centre x 904, water 848..896)
return function(lab)
  local C = lab.include("common")
  local F = C.F
  local ffi = require("ffi")
  local mct = ffi.cast("uint8_t*(__cdecl*)(float,float)", 0x434b30)
  local function tile(x, y, id) local p = mct(x, y); if p ~= nil then p[0] = id end end
  C.reset(lab)
  local S0 = lab.save()
  local MX = 904
  local function ceiling(r) if r then for c = 1, 31 do tile(528 + 16 * c + 8, 16 * r + 8, 1) end end end
  local function fuse_present() for _, th in ipairs(lab.things()) do if th.type == 4 then return true end end return false end
  local CEIL = { { "open", nil }, { "128", 0 }, { "112", 1 }, { "96", 2 }, { "80", 3 }, { "64", 4 }, { "48", 5 } }
  lab.section("fountain cycles")
  local states = {}
  for _, ce in ipairs(CEIL) do
    lab.load(S0); ceiling(ce[2])
    lab.place(0, { x = 600, sword = true, facing = 1 }); lab.place(1, { x = 640, sword = true, facing = -1 }); C.q(lab, 12)
    local a = C.spawn(lab, MX, 140, 0, 0, 0)
    local had, blasts, lv = false, {}, {}
    local prevvy = 0
    lab.run(3000, nil, nil, { log = false, each = function(t, lab)
      local f = fuse_present()
      if had and not f then blasts[#blasts + 1] = t end
      had = f
      if lab.peek(a, 0, "u8") ~= 0 then
        local s = C.sread(lab, a)
        if prevvy >= -0.5 and s.vy < -1 and #blasts > 0 and blasts[#blasts] >= t - 1 then lv[#lv + 1] = F("%.2f", s.vy) end
        prevvy = s.vy
      end
    end })
    local cyc = {}
    for k = 2, #blasts do cyc[#cyc + 1] = tostring(blasts[k] - blasts[k - 1]) end
    lab.note(F("ceiling %s px: first blast %s, %d blasts in 3000 ticks, cycles %s | launch vy %s | sword present %s", ce[1], tostring(blasts[1]), #blasts, table.concat(cyc, ","), table.concat(lv, ","), tostring(lab.peek(a, 0, "u8") ~= 0)))
  end
  -- catching the fountain sword: unarmed P0 starts at mine+dx on the right bank, jumps toward the column at blast+k
  lab.section("fountain catch")
  for _, ce in ipairs({ { "open", nil }, { "112", 1 }, { "80", 3 } }) do
    lab.load(S0); ceiling(ce[2])
    lab.place(0, { x = MX + 80, sword = false, facing = -1 }); lab.place(1, { x = 560, sword = true, facing = 1 }); C.q(lab, 12)
    local b = C.spawn(lab, MX, 140, 0, 0, 0)
    local had = false
    lab.run(400, nil, nil, { log = false, stop = function(t, lab) local f = fuse_present(); if had and not f then return true end; had = f end })
    local SB = lab.save()
    for _, hold in ipairs({ "toward", "toward_after8", "none" }) do
      local summary = {}
      local best
      for dx = 16, 64, 8 do
        local cs = {}
        for k = 1, 240 do
          lab.load(SB); ceiling(ce[2])
          lab.place(0, { x = MX + dx, y = 143.85, sword = false, facing = -1 })
          local caught, dead, rel, wind, info
          lab.run(320, function(t)
            local bb = {}
            if t == k then bb[#bb + 1] = "jump" end
            if hold == "toward" and t >= k and t < k + 40 then bb[#bb + 1] = "left" end
            if hold == "toward_after8" and t >= k + 8 and t < k + 40 then bb[#bb + 1] = "left" end
            if caught and t >= caught + 1 and t <= caught + 20 then bb[#bb + 1] = "attack" end
            return table.concat(bb, "+")
          end, nil, { log = false, each = function(t, lab)
            local p = lab.p(0)
            if p.sword and not caught then caught = t; local s = C.sread(lab, b); info = F("k%d dx%d: caught t%d h%.0f", k, dx, t, 143.85 - p.y) end
            if caught and not wind and C.sname(lab, 0) == "throw" then wind = p.grounded and "G" or "A" end
            if caught and not p.sword and not rel then rel = t end
            if p.dead and not dead then dead = t end
          end, stop = function(t, lab) return dead or rel or (t > k + 60 and not caught) end })
          if caught and not dead then cs[#cs + 1] = k .. (wind or "?"); if not best then best = info .. " rethrow " .. tostring(wind) .. " release t" .. tostring(rel) end end
        end
        summary[#summary + 1] = F("dx%d:[%s]", dx, table.concat(cs, " "))
      end
      lab.note(F("ceiling %s, hold %s, jump at blast+k (1..240), A/G = re-throw wind-up began in the air / on the ground: %s", ce[1], hold, table.concat(summary, " ")))
      if best then lab.note("   first: " .. best) end
    end
  end
end
