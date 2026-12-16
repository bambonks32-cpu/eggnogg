-- b12 (ENV=flat): same-tick exchanges. Both armed, facing, gap g; P0 attacks at t10, P1 at t10+off. Mid/low/high.
return function(lab)
  local C = lab.include("common")
  local n = lab.note
  local function trial(g, off, a0, a1, kind)
    lab.reset()
    lab.place(0, { x = 900 - g / 2, y = 143.85, facing = 1, sword = true })
    lab.place(1, { x = 900 + g / 2, y = 143.85, facing = -1, sword = true })
    lab.run(2, nil, nil, { log = false })
    local function mk(t0, aim, dir)
      return function(t)
        local pre = aim ~= "" and aim or nil
        if kind == "throw" then if t >= t0 and t < t0 + 16 then return dir .. "+attack" end return nil end
        if t == t0 then return (pre and (pre .. "+") or "") .. "attack" end
        return pre
      end
    end
    local ev = C.watch(lab, 60, mk(10, a0, "right"), mk(10 + off, a1, "left"))
    local d = {}
    for _, e in ipairs(ev) do if e.dead then d[#d + 1] = ("p%d@%d"):format(e.i, e.t) end end
    return #d == 0 and "." or table.concat(d, "+")
  end
  for _, kind in ipairs({ "stab" }) do
    for _, pr in ipairs({ { "", "" }, { "up", "up" }, { "down", "down" }, { "", "up" }, { "", "down" }, { "up", "down" } }) do
      for _, g in ipairs({ 30, 38, 46 }) do
        local cells = {}
        for off = -3, 3 do cells[#cells + 1] = ("%+d:%s"):format(off, trial(g, off, pr[1], pr[2], kind)) end
        n(("%s aims p0=%-4s p1=%-4s gap %d: %s"):format(kind, pr[1] == "" and "mid" or pr[1], pr[2] == "" and "mid" or pr[2], g, table.concat(cells, " ")))
      end
    end
  end
  lab.section("throws at each other, offsets")
  for _, g in ipairs({ 120, 200 }) do
    local cells = {}
    for off = -3, 3 do cells[#cells + 1] = ("%+d:%s"):format(off, trial(g, off, "", "", "throw")) end
    n(("throw vs throw gap %d: %s"):format(g, table.concat(cells, " ")))
  end
end
