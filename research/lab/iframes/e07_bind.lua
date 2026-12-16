-- Session 2: what decides whether a high/low stab into an opposite bind offbalances (S) or is only blocked (B)?
-- Axes: attacker slot, side, placement order, base x, preroll length, gap. MAP geo_flat.
return function(lab)
  local C = lab.include("c2"); C.init(lab)
  local function F(spec)
    if spec == nil then return function() return nil end end
    if type(spec) == "string" then return function() return spec end end
    return function(t)
      local s = {}
      for _, seg in ipairs(spec) do if t >= seg[1] and t <= seg[2] then s[#s + 1] = seg[3] end end
      return #s > 0 and table.concat(s, "+") or nil
    end
  end
  local function one(a, side, order, bx, pre, gap, aaim, vaim, extra)
    local v = 1 - a
    lab.reset()
    local af = side == "L" and 1 or -1
    local ax, vx = bx, bx + af * gap
    if order == "a" then C.put(a, ax, af, true); C.put(v, vx, -af, true)
    else C.put(v, vx, -af, true); C.put(a, ax, af, true) end
    if extra then extra() end
    lab.run(pre, a == 0 and aaim or vaim, a == 1 and aaim or vaim, { log = false })
    local ang = ("%.0f/%.0f"):format(lab.peek(a, 0xC0, "f32"), lab.peek(v, 0xC0, "f32"))
    local ch = C.trial(60, a, v, F({ { 1, 1, "attack" }, { 1, 99, aaim } }), F(vaim and { { 1, 99, vaim } } or nil))
    return ch, ang
  end
  lab.section("grid")
  for _, aim in ipairs({ { "up", "down" }, { "down", "up" } }) do
    for _, bx in ipairs({ 1150, 1250, 1320, 1400, 1500 }) do
      local cells = {}
      for _, a in ipairs({ 0, 1 }) do
        for _, side in ipairs({ "L", "R" }) do
          for _, order in ipairs({ "a", "v" }) do
            local ch, ang = one(a, side, order, bx, 22, 16, aim[1], aim[2])
            cells[#cells + 1] = ("p%d%s%s:%s(%s)"):format(a, side, order, ch, ang)
          end
        end
      end
      lab.note(("G stab %s vs %s bx %d | %s"):format(aim[1], aim[2], bx, table.concat(cells, " ")))
    end
  end
  -- preroll length and gap with fixed slot/side
  for _, pre in ipairs({ 6, 10, 14, 22, 40 }) do
    local cells = {}
    for _, a in ipairs({ 0, 1 }) do
      for _, side in ipairs({ "L", "R" }) do
        local ch, ang = one(a, side, "a", 1320, pre, 16, "up", "down")
        cells[#cells + 1] = ("p%d%s:%s(%s)"):format(a, side, ch, ang)
      end
    end
    lab.note(("P pre %d | %s"):format(pre, table.concat(cells, " ")))
  end
  -- facing direction of the world: who is at greater x
  for _, gap in ipairs({ 10, 16, 22, 26 }) do
    local cells = {}
    for _, a in ipairs({ 0, 1 }) do
      for _, side in ipairs({ "L", "R" }) do
        local ch = one(a, side, "a", 1320, 22, gap, "up", "down")
        local ch2 = one(a, side, "a", 1320, 22, gap, "down", "up")
        cells[#cells + 1] = ("p%d%s:%s%s"):format(a, side, ch, ch2)
      end
    end
    lab.note(("Q gap %d (H>L,L>H) | %s"):format(gap, table.concat(cells, " ")))
  end
end
