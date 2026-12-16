-- session 2, part D: disarms (where the sword goes, who gets it), catching enemy throws by phase (ENV=flat)
return function(lab)
  local C = lab.include("common")
  local F = C.F
  C.reset(lab)
  local S0 = lab.save()
  local function ranges(list)
    local out, a, b = {}, nil, nil
    for _, k in ipairs(list) do
      if a and k == b + 1 then b = k else if a then out[#out + 1] = (a == b) and tostring(a) or (a .. "-" .. b) end; a, b = k, k end
    end
    if a then out[#out + 1] = (a == b) and tostring(a) or (a .. "-" .. b) end
    return #out > 0 and table.concat(out, ",") or "none"
  end
  -- attacker A (index ai) vs victim V; situations; returns setup fn and attacker input spec
  local SIT = {
    { name = "press disarm (armed A, bind gap 16, up held t1, attack t4)", aarm = true, gap = 16, spec = { { 1, 12, "up" }, { 4, 4, "attack" } } },
    { name = "punch (unarmed A, gap 22)", aarm = false, gap = 22, spec = { { 1, 1, "attack" } } },
    { name = "stand kick? (unarmed A, gap 30, toward+attack)", aarm = false, gap = 30, spec = { { 1, 2, "TOWARD" }, { 2, 2, "attack" } } },
    { name = "run kick (unarmed A runs 6 ticks from gap 40, attack t6)", aarm = false, gap = 40, spec = { { 1, 6, "TOWARD" }, { 6, 6, "attack" } } },
    { name = "air kick (unarmed A, gap 44, jump toward t1, attack t15)", aarm = false, gap = 44, spec = { { 1, 1, "jump" }, { 1, 20, "TOWARD" }, { 15, 15, "attack" } } },
  }
  local function setup(sit, ai)
    lab.load(S0)
    local vi = 1 - ai
    local ax = 760
    local dir = (ai == 0) and 1 or -1
    if ai == 1 then ax = 824 end
    lab.place(ai, { x = ax, sword = sit.aarm, facing = dir })
    lab.place(vi, { x = ax + dir * sit.gap, sword = true, facing = -dir })
    C.q(lab, 12)
    return vi, dir
  end
  local function spec_for(sit, dir, extra)
    local s = {}
    for _, seg in ipairs(sit.spec) do
      local b = seg[3]:gsub("TOWARD", dir == 1 and "right" or "left")
      s[#s + 1] = { seg[1], seg[2], b }
    end
    if extra then for _, e in ipairs(extra) do s[#s + 1] = e end end
    return s
  end
  lab.section("disarm outcomes")
  for _, sit in ipairs(SIT) do
    for _, ai in ipairs({ 0, 1 }) do
      local vi, dir = setup(sit, ai)
      local s = spec_for(sit, dir)
      local tdis, sw0, swp, land, rest, adead, vdead
      local vx0 = lab.p(vi).x
      lab.run(200, ai == 0 and s or nil, ai == 1 and s or nil, { log = false, each = function(t, lab)
        if not tdis and not lab.p(vi).sword then
          tdis = t
          for _, sw in ipairs(C.swords(lab)) do swp = sw.ptr end
          if swp then local r = C.sread(lab, swp); sw0 = F("(%.1f,%.1f) v(%.2f,%.2f) cd%d", (r.x - vx0) * dir, r.y - 143.85, r.vx * dir, r.vy, r.cd) end
        end
        if swp and not land and lab.peek(swp, 0, "u8") ~= 0 and C.sread(lab, swp).lie ~= 0 then land = t end
        if lab.p(ai).dead and not adead then adead = t end
        if lab.p(vi).dead and not vdead then vdead = t end
      end })
      if swp and lab.peek(swp, 0, "u8") ~= 0 then rest = (C.sread(lab, swp).x - vx0) * dir end
      lab.note(F("%s, attacker P%d: disarm t%s sword %s lies t%s at victim%+.0f px (attacker side = negative) | A dead %s V dead %s", sit.name, ai, tostring(tdis), tostring(sw0), tostring(land), rest or 999, tostring(adead), tostring(vdead)))
    end
  end

  -- responses: victim / attacker try to get the loose sword
  lab.section("disarm races")
  for _, sit in ipairs(SIT) do
    local ai = 0
    local res = {}
    for _, who in ipairs({ "victim", "attacker" }) do
      for _, how in ipairs({ "jump", "jump_toward_sword", "jump_away", "duck" }) do
        if not (who == "attacker" and sit.aarm) or how == "duck" then
          local wins, kills = {}, {}
          for k = 1, 90 do
            local vi, dir = setup(sit, ai)
            local idx = (who == "victim") and vi or ai
            -- sword side: it goes toward the attacker for most disarms; hold toward the attacker for the victim, away for the attacker
            local tow
            if who == "victim" then tow = (dir == 1) and "left" or "right" else tow = (dir == 1) and "right" or "left" end
            local resp
            if how == "jump" then resp = { { k, k, "jump" } }
            elseif how == "jump_toward_sword" then resp = { { k, k, "jump" }, { k, k + 40, tow } }
            elseif how == "jump_away" then resp = { { k, k, "jump" }, { k, k + 40, tow == "left" and "right" or "left" } }
            else resp = { { k, k + 20, "down" }, { k, k, "jump" } } end
            local s = spec_for(sit, dir, idx == ai and resp or nil)
            local s2 = idx == vi and resp or nil
            local got, dead
            local disarmed
            lab.run(160, s, s2, { log = false, each = function(t, lab)
              if not disarmed and not lab.p(vi).sword then disarmed = t end
              if disarmed and lab.p(idx).sword and t > disarmed and not got then got = t end
              if lab.p(idx).dead and not dead then dead = t end
            end, stop = function() return got or dead end })
            if got and not dead then wins[#wins + 1] = k end
          end
          res[#res + 1] = F("%s %s k:%s", who, how, ranges(wins))
        end
      end
    end
    lab.note(sit.name .. " -> re-arm by response press tick k (1..90): " .. table.concat(res, " | "))
  end

  -- catching enemy throws by phase: P1 throws at unarmed P0 from D, P0 jumps at k
  lab.section("catch by phase")
  local AIMS = { N = 0, U1 = 1, U2 = 2, D = -5, D2 = -2 }
  for _, aim in ipairs({ "N", "U1", "U2", "D2", "D" }) do
    for _, D in ipairs({ 100, 150, 200, 250, 300 }) do
      local cells = {}
      local any = false
      for _, hold in ipairs({ "none", "toward", "away" }) do
        local kinds = {}
        for k = 1, 110 do
          lab.load(S0)
          lab.place(0, { x = 640, sword = false, facing = 1 }); lab.place(1, { x = 640 + D, sword = true, facing = -1 })
          C.q(lab, 12)
          local s1 = { { 1, 1, "left" }, { 2, 16, "left" }, { 2, 18, "attack" } }
          local n = AIMS[aim]
          if n > 0 then s1[#s1 + 1] = { 17 - n, 16, "up" } elseif n < 0 then s1[#s1 + 1] = { 17 + n, 16, "down" } end
          local s0 = { { k, k, "jump" } }
          if hold == "toward" then s0[#s0 + 1] = { k, 200, "right" } elseif hold == "away" then s0[#s0 + 1] = { k, 200, "left" } end
          local got, dead, swp, bounced, svy, pvy
          lab.run(220, s0, s1, { log = false, each = function(t, lab)
            if not swp and not lab.p(1).sword then for _, sw in ipairs(C.swords(lab)) do swp = sw.ptr end end
            if swp and lab.peek(swp, 0, "u8") ~= 0 then
              local r = C.sread(lab, swp)
              if r.vy < -0.2 and svy and svy > 0.2 then bounced = true end
              svy = r.vy
            end
            if lab.p(0).sword and not got then got = t; pvy = lab.p(0).vy end
            if lab.p(0).dead and not dead then dead = t end
          end, stop = function() return got or dead end })
          if got and not dead then
            local tag = (pvy < 0 and "r" or "f") .. (bounced and "b" or "") .. ((svy and math.abs(svy) < 0.4) and "t" or "")
            kinds[#kinds + 1] = F("%d%s", k, tag)
            any = true
          end
        end
        cells[#cells + 1] = hold .. ": " .. (#kinds > 0 and table.concat(kinds, " ") or "none")
      end
      lab.note(F("P1 %s from %d: %s", aim, D, table.concat(cells, " | ")))
    end
  end
  lab.note("tags: k = P0 jump tick (P1 presses attack on tick 2, release 17); r = P0 rising at the catch, f = falling, b = the sword had bounced on the floor, t = sword near the top of its arc (|vy|<0.4)")
end
