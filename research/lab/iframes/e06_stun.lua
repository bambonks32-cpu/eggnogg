-- Session 2, Q6 + Q3 + Q9. Run on geo_flat and geo_wall (run_geo.sh).
-- A: follow-ups on a stunned victim at every tick (punch/kick hit first, then a second strike pressed at hit+k).
-- B: wake-up (okizeme) matrix: victim exit option x attacker follow-up x timing.
-- D (flat only): thrown swords vs victim postures, 3 aims, release distance swept.
local GEO = GEO or "flat"
return function(lab)
  local C = lab.include("c2"); C.init(lab)
  local function F(spec)
    if spec == nil then return function() return nil end end
    if type(spec) == "string" then return function() return spec end end
    if type(spec) == "function" then return spec end
    return function(t)
      local s = {}
      for _, seg in ipairs(spec) do if t >= seg[1] and t <= seg[2] then s[#s + 1] = seg[3] end end
      return #s > 0 and table.concat(s, "+") or nil
    end
  end
  -- victim p1 placement: flat: at 1400; wall: back to the wall face 1472 (x 1472-5)
  local VX = (GEO == "wall") and 1467 or 1400

  -- opener: p0 unarmed hits p1 (unarmed, mid guard) with an up-aimed punch (gap 14) or kick (gap 28)
  local OPEN = {
    { "punch", 14, 1 }, { "kick", 28, 1 },
  }
  local function setup(op, victim_pre)
    lab.reset()
    C.put(1, VX, -1, false); C.put(0, VX - op[2], 1, false)
    lab.run(22, "up", F(victim_pre), { log = false })
  end
  -- find the hit tick h of the opener (victim hp drop), victim passive
  local H = {}
  for _, op in ipairs(OPEN) do
    setup(op)
    local ch, r = C.trial(60, 0, 1, { { 1, 60, "up" }, { 1, 1, "attack" } }, nil)
    H[op[1]] = r.vh
    local exit
    lab.note(("A opener %s: %s hit tick %s dmg %s stun from %s"):format(op[1], ch, tostring(r.vh), tostring(r.vdmg), tostring(r.vst)))
  end

  if ONLY_D then goto D end
  do
  -- A: second strike at tick k (pressed at k, aim held from k-6), victim holds mid / up / down after the hit
  lab.section("A follow-up strike at hit+k")
  local AIMS = { "up", "mid", "down" }
  for _, op in ipairs(OPEN) do
    local h = H[op[1]]
    for _, vhold in ipairs({ "mid", "up", "down" }) do
      for _, aim in ipairs(AIMS) do
        for _, kind in ipairs({ "stand", "hop" }) do
          local chars = {}
          for k = 1, 36 do
            setup(op)
            local ia = function(t)
              local s = {}
              local a = (t < h + k - 6) and "up" or aim
              if a ~= "mid" then s[#s + 1] = a end
              if t == 1 then s[#s + 1] = "attack" end
              if kind == "hop" and t >= h + k - 8 and t <= h + k then s[#s + 1] = "right" end
              if t == h + k then s[#s + 1] = "attack" end
              return #s > 0 and table.concat(s, "+") or nil
            end
            local iv = function(t) if t > h and vhold ~= "mid" then return vhold end end
            local hp1 = nil
            local second, aggr = nil, nil
            local base = C.hp(1)
            local hits = 0
            local prev = base
            lab.run(h + k + 40, ia, iv, { log = false, each = function(t)
              local hp = C.hp(1)
              if hp < prev then hits = hits + 1; if hits == 2 and not second then second = t end end
              prev = hp
              if C.hp(0) < 100 and not aggr then aggr = t end
            end })
            local c
            if second and aggr then c = "T" elseif second then c = "H" elseif aggr then c = "x" else c = "." end
            chars[#chars + 1] = c
          end
          lab.note(("A %-5s h%d victim holds %-4s | 2nd %-5s %-4s | k1..36 | %s"):format(op[1], h, vhold, kind, aim, table.concat(chars)))
        end
      end
    end
  end

  -- B: wake-up matrix after a kick (and punch) hit
  lab.section("B wake-up matrix")
  local function exitopts(h, stun)
    local e = h + stun + 1     -- exit tick (first tick out of the stun)
    return {
      { "mid", function(t) return nil end },
      { "hold up", function(t) if t > h then return "up" end end },
      { "hold down", function(t) if t > h then return "down" end end },
      { "jump buf", function(t) if t == e - 3 then return "jump" end end },
      { "jump away", function(t) if t == e - 3 then return "jump+right" end if t > h then return "right" end end },
      { "jump toward", function(t) if t == e - 3 then return "jump+left" end if t >= e then return "left" end end },
      { "walk away", function(t) if t > h then return "right" end end },
      { "atk up e+1", function(t) if t > h then if t == e + 1 then return "up+attack" end return "up" end end },
      { "atk mid e+1", function(t) if t == e + 1 then return "attack" end end },
      { "duck", function(t) if t >= e - 3 then if t == e - 3 then return "down+jump" end return "down" end end },
    }
  end
  local FOLLOW = {
    { "punch U", function(k) return function(t) if t == k then return "up+attack" end return "up" end end },
    { "punch D", function(k) return function(t) if t == k then return "down+attack" end if t >= k - 6 then return "down" end return "up" end end },
    { "kick-dist U", function(k) return function(t) if t >= k - 6 and t < k then return "up+right" end if t == k then return "up+attack" end return "up" end end },
    { "hop", function(k) return function(t) if t >= k - 8 and t < k then return "right" end if t == k then return "right+attack" end return "up" end end },
    { "akick", function(k) return function(t) if t == k then return "jump+right" end if t > k and t < k + 30 then return (t == k + 9) and "right+attack" or "right" end return "up" end end },
  }
  for _, op in ipairs(OPEN) do
    local h = H[op[1]]
    local stun = (op[1] == "punch") and 12 or 27
    for _, fo in ipairs(FOLLOW) do
      for _, wo in ipairs(exitopts(h, stun)) do
        local chars = {}
        for k = h + 4, h + stun + 12, 2 do
          setup(op)
          local fa = fo[2](k)
          local ia = function(t) if t == 1 then return "up+attack" end if t < h + 2 then return "up" end return fa(t) end
          local hits0, hits1, first = 0, 0, nil
          local p0, p1 = C.hp(0), C.hp(1)
          lab.run(k + 50, ia, wo[2], { log = false, each = function(t)
            if t <= h then p1 = C.hp(1) return end
            if C.hp(1) < p1 and not first then first = "A" end
            if C.hp(0) < p0 and not first then first = "V" end
            if C.hp(1) < p1 and C.hp(0) < p0 and first and hits0 == 0 then first = "T" end
            p0 = C.hp(0); p1 = C.hp(1)
          end })
          -- A = attacker's follow-up hit first, V = victim hit the attacker first, T trade, . nothing
          chars[#chars + 1] = first or "."
        end
        lab.note(("B %-5s h%d | follow %-11s | wake %-11s | k=h+4..h+%d:2 | %s"):format(op[1], h, fo[1], wo[1], stun + 12, table.concat(chars)))
      end
    end
  end

  end
  ::D::
  if GEO ~= "flat" then return end
  -- D: thrown swords
  lab.section("D thrown swords")
  local VIC = {
    { "sA mid", true, nil }, { "sA high", true, "up" }, { "sA low", true, "down" }, { "sU", false, nil },
    { "dA", true, { { 10, 10, "down+jump" }, { 10, 999, "down" } } }, { "dU", false, { { 10, 10, "down+jump" }, { 10, 999, "down" } } },
    { "jumpU t", false, "J" }, { "jumpA t", true, "J" },
  }
  for _, aim in ipairs({ "flat", "up", "down" }) do
    for _, vic in ipairs(VIC) do
      local chars, rel = {}, {}
      for trig = 40, 280, 12 do
        lab.reset()
        C.put(1, 1500, -1, vic[2]); C.put(0, 1500 - trig - 60, 1, true)
        local jumped = false
        local relgap
        local ia = function(t, l)
          local g = math.abs(l.p(0).x - l.p(1).x)
          local s = (t <= 46) and "right" or ""
          if aim ~= "flat" and t >= 10 and t <= 46 then s = s .. "+" .. aim end
          if t >= 30 and t <= 50 then s = s .. "+attack" end
          if s == "" then return nil end
          return s
        end
        local iv
        if vic[3] == "J" then iv = function(t) if t == 38 then return "jump" end end
        else iv = F(vic[3]) end
        lab.run(22, nil, F(type(vic[3]) == "table" and vic[3] or nil), { log = false })
        if type(vic[3]) == "table" then iv = F("down") end
        local ch, r = C.trial(150, 0, 1, ia, iv, { throw = true, each = function(t, l)
          if not relgap and not l.p(0).sword then relgap = math.floor(math.abs(l.p(0).x - l.p(1).x)) end
        end })
        if ch == "D" then ch = "." end
        if lab.p(1).sword and not vic[2] then ch = "c" end
        chars[#chars + 1] = ch; rel[#rel + 1] = tostring(relgap)
      end
      lab.note(("D aim %-4s | %-8s | trig 40..280:12 | %s | release gaps %s"):format(aim, vic[1], table.concat(chars), table.concat(rel, ",")))
    end
  end
end
