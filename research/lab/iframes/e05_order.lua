-- Session 2, Q8: player slot, side, same-tick trades between unlike attacks, victims facing away.
-- MAP = maps/geo_flat. Chars from the point of view of player A (the first attack named):
-- K = B dies, R = A dies, X both, H = B damaged, h = A damaged, D = B disarmed, d = A disarmed,
-- S = B stunned, s = A stunned, B = B recoiled (block), . nothing.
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
  local function shift(spec, d)   -- delay a segment spec by d ticks (d may be negative: start earlier = trimmed)
    if type(spec) ~= "table" then return spec end
    local o = {}
    for _, s in ipairs(spec) do o[#o + 1] = { s[1] + d, s[2] + d, s[3] } end
    return o
  end
  local function face(spec, f) return C.subst(spec, f) end

  -- ===== A. bind stabs: slot x side x heights =====
  lab.section("A bind stabs")
  local BIND = {
    { "stab H vs low", "up", "down" }, { "stab L vs high", "down", "up" },
    { "stab H vs mid", "up", nil }, { "stab L vs mid", "down", nil },
    { "stab M vs high", nil, "up" }, { "stab M vs low", nil, "down" },
    { "stab H vs high", "up", "up" }, { "stab M vs mid", nil, nil },
  }
  for _, b in ipairs(BIND) do
    for _, a in ipairs({ 0, 1 }) do
      for _, side in ipairs({ "L", "R" }) do
        local v = 1 - a
        local chars = {}
        for gap = 8, 30, 2 do
          lab.reset()
          local af = side == "L" and 1 or -1
          local ax = 1320
          C.put(a, ax, af, true); C.put(v, ax + af * gap, -af, true)
          local ia = b[2] and { { 1, 99, b[2] } } or nil
          local iv = b[3] and { { 1, 99, b[3] } } or nil
          lab.run(22, a == 0 and F(ia) or F(iv), a == 1 and F(ia) or F(iv), { log = false })
          local atk = { { 1, 1, "attack" } }
          if b[2] then atk[2] = { 1, 99, b[2] } end
          local ch = C.trial(60, a, v, F(atk), F(iv))
          chars[#chars + 1] = ch
        end
        lab.note(("A %-15s | att p%d side %s | gaps 8..30:2 | %s"):format(b[1], a, side, table.concat(chars)))
      end
    end
  end

  -- ===== B. trades between unlike attacks =====
  lab.section("B trades")
  -- attack specs: armed?, input (segments relative to press tick 1; @ = toward), preroll aim, runup px
  local AT = {
    stabM = { true, { { 1, 1, "attack" } } },
    stabH = { true, { { 1, 99, "up" }, { 1, 1, "attack" } }, "up" },
    stabL = { true, { { 1, 99, "down" }, { 1, 1, "attack" } }, "down" },
    punchU = { false, { { 1, 99, "up" }, { 1, 1, "attack" } }, "up" },
    punchM = { false, { { 1, 1, "attack" } } },
    kickU = { false, { { 1, 99, "up" }, { 1, 1, "attack" } }, "up" },
    kickM = { false, { { 1, 1, "attack" } } },
    akick = { false, { { 1, 1, "jump" }, { 1, 99, "@" }, { 9, 9, "attack" } } },
    jstab = { true, { { 1, 1, "jump" }, { 1, 99, "@" }, { 9, 9, "attack" } } },
    jump = { true, { { 1, 1, "jump" }, { 1, 99, "@" } } },
    duck = { true, { { 1, 1, "down+jump" }, { 1, 99, "down" } } },
  }
  local PAIRS = {
    { "stabM", "kickU", { 16, 24, 30, 36, 44 } }, { "stabM", "punchU", { 12, 16, 20 } },
    { "stabH", "kickM", { 16, 24, 30, 36, 44 } }, { "stabL", "kickU", { 24, 30, 36 } },
    { "stabM", "akick", { 30, 40, 50, 60 } }, { "stabH", "akick", { 30, 40, 50, 60 } },
    { "stabM", "jstab", { 30, 40, 50, 60 } }, { "stabH", "jstab", { 30, 40, 50, 60 } }, { "stabL", "jstab", { 30, 40, 50, 60 } },
    { "jstab", "jstab", { 40, 60, 80 } }, { "akick", "akick", { 40, 60, 80 } }, { "akick", "jstab", { 40, 60, 80 } },
    { "kickU", "kickM", { 24, 28 } }, { "punchU", "kickM", { 16, 20 } }, { "kickU", "punchM", { 20, 24 } },
    { "stabH", "duck", { 20, 30, 40 } }, { "stabM", "jump", { 20, 30, 40 } }, { "kickU", "duck", { 24, 28 } },
  }
  for _, pr in ipairs(PAIRS) do
    local A, B = AT[pr[1]], AT[pr[2]]
    for _, a in ipairs({ 0, 1 }) do
      local b = 1 - a
      for _, gap in ipairs(pr[3]) do
        local chars = {}
        for off = -6, 6 do      -- B presses `off` ticks after A
          lab.reset()
          C.put(a, 1320, 1, A[1]); C.put(b, 1320 + gap, -1, B[1])
          local pa = A[3] and { { 1, 99, A[3] } } or nil
          local pb = B[3] and { { 1, 99, B[3] } } or nil
          lab.run(22, a == 0 and F(pa) or F(pb), a == 1 and F(pa) or F(pb), { log = false })
          local ia = face(shift(A[2], 6), 1)
          local ib = face(shift(B[2], 6 + off), -1)
          if B[3] then ib[#ib + 1] = { 1, 99, B[3] } end
          if A[3] then ia[#ia + 1] = { 1, 99, A[3] } end
          local ch = C.trial(80, a, b, F(ia), F(ib))
          chars[#chars + 1] = ch
        end
        lab.note(("B %-6s vs %-6s | A=p%d gap %2d | off -6..6 | %s"):format(pr[1], pr[2], a, gap, table.concat(chars)))
      end
    end
  end

  -- ===== C. victim facing away =====
  lab.section("C facing away")
  local VIC = { { "A mid", true, nil }, { "A high", true, "up" }, { "A low", true, "down" }, { "U mid", false, nil }, { "U up", false, "up" } }
  local ATK = {
    { "stab M", true, { { 1, 1, "attack" } }, lab.range(8, 52, 2) },
    { "stab H", true, { { 1, 99, "up" }, { 1, 1, "attack" } }, lab.range(8, 52, 2), "up" },
    { "stab L", true, { { 1, 99, "down" }, { 1, 1, "attack" } }, lab.range(8, 52, 2), "down" },
    { "punch/kick M", false, { { 1, 1, "attack" } }, lab.range(6, 40, 2) },
    { "jstab k9", true, { { 1, 1, "jump" }, { 1, 99, "right" }, { 10, 10, "attack" } }, lab.range(20, 72, 4) },
    { "akick k9", false, { { 1, 1, "jump" }, { 1, 99, "right" }, { 10, 10, "attack" } }, lab.range(20, 72, 4) },
    { "walk in M", true, "right", lab.range(14, 50, 4) },
  }
  for _, vic in ipairs(VIC) do
    for _, at in ipairs(ATK) do
      for _, a in ipairs({ 0, 1 }) do
        local v = 1 - a
        for _, vf in ipairs({ -1, 1 }) do   -- -1 = victim faces the attacker, 1 = faces away
          local chars = {}
          for _, gap in ipairs(at[4]) do
            lab.reset()
            C.put(a, 1320, 1, at[2]); C.put(v, 1320 + gap, vf, vic[2])
            local iv = vic[3] and { { 1, 99, vic[3] } } or nil
            local pa = at[5]
            lab.run(22, a == 0 and pa or F(iv), a == 1 and pa or F(iv), { log = false })
            local ch = C.trial(70, a, v, F(at[3]), F(iv))
            chars[#chars + 1] = ch
          end
          lab.note(("C %-7s %-12s | att p%d | victim %s | %d:%d | %s"):format(vic[1], at[1], a, vf < 0 and "faces " or "away  ",
            at[4][1], at[4][2] - at[4][1], table.concat(chars)))
        end
      end
    end
  end
end
