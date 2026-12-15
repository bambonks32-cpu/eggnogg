-- s10: round start. countdown (0x542048), first actionable tick, buffered inputs, symmetric openings.
return function(lab)
  local CD = 0x542048
  local function cd() return lab.peek(CD, 0, "i32") end
  local function start()
    lab.reset()
    lab.poke(CD, 0, "i32", 89)
  end
  lab.section("A countdown poke: first tick of movement with right held from tick 1")
  start()
  do
    local x0 = lab.p(0).x
    local first, tr = nil, {}
    lab.run(110, "right", "left", { log = false, each = function(t)
      if not first and math.abs(lab.p(0).x - x0) > 0.001 then first = t end
      if t <= 3 or (t >= 86 and t <= 93) then tr[#tr + 1] = ("t%d cd=%d x0=%.2f cm0=%d"):format(t, cd(), lab.p(0).x, lab.p(0).cmd) end
    end })
    lab.note(("A first move tick %s ; %s"):format(tostring(first), table.concat(tr, " | ")))
  end
  lab.section("B buffered presses during the countdown: tap at tick k (1-tick press)")
  for _, btn in ipairs({ "attack", "jump" }) do
    local row = {}
    for k = 75, 95 do
      start()
      local first
      local s0 = lab.p(0).state
      local y0 = lab.p(0).y
      lab.run(110, { { k, k, btn } }, nil, { log = false, each = function(t)
        local p = lab.p(0)
        if not first and (p.state ~= s0 or math.abs(p.y - y0) > 0.5) then first = t end
      end, stop = function(t) return first ~= nil end })
      row[#row + 1] = ("%d->%s"):format(k, tostring(first))
    end
    lab.note(("B %s tap tick -> first action tick: %s"):format(btn, table.concat(row, " ")))
  end
  -- held through the countdown
  for _, btn in ipairs({ "attack", "jump", "right", "right+attack", "down", "up" }) do
    start()
    local first; local s0 = lab.p(0).state; local x0, y0 = lab.p(0).x, lab.p(0).y
    lab.run(110, btn, nil, { log = false, each = function(t)
      local p = lab.p(0)
      if not first and (p.state ~= s0 or math.abs(p.y - y0) > 0.5 or math.abs(p.x - x0) > 0.01) then first = ("t%d st%d x%.1f y%.1f"):format(t, p.state, p.x, p.y) end
    end })
    lab.note(("B2 %s held from tick 1: first change %s ; at 110 st=%d"):format(btn, tostring(first), lab.p(0).state))
  end

  lab.section("C symmetric openings: both do the mirror of the same plan; who dies")
  local plans = {
    stab = function(k, dir) return { { k, k, "attack" } } end,
    stabup = function(k, dir) return { { 1, 200, "up" }, { k, k, "up+attack" } } end,
    walkstab = function(k, dir) return { { 1, k, dir }, { k, k, "attack" } } end,
    fleche = function(k, dir) return { { 1, 200, dir }, { k, k, "attack" } } end,
    flecheup = function(k, dir) return { { 1, 200, dir .. "+up" }, { k, k, "attack" } } end,
    throw = function(k, dir) return { { 1, 200, dir }, { k, k + 20, "attack" } } end,
  }
  local order = { "stab", "stabup", "walkstab", "fleche", "flecheup", "throw" }
  for _, pn in ipairs(order) do
    local row = {}
    for _, k in ipairs({ 90, 91, 92, 95, 100, 105, 110, 115, 120 }) do
      for _, off in ipairs({ 0 }) do
        start()
        local d0, d1
        lab.run(260, plans[pn](k, "right"), plans[pn](k + off, "left"), { log = false, each = function(t)
          if not d0 and lab.p(0).dead then d0 = t end
          if not d1 and lab.p(1).dead then d1 = t end
        end, stop = function() return d0 or d1 end })
        local o = (d0 and d1) and ("both" .. d0) or (d0 and ("P0dies" .. d0) or (d1 and ("P1dies" .. d1) or "none"))
        row[#row + 1] = ("k%d:%s"):format(k, o)
      end
    end
    lab.note(("C %s: %s"):format(pn, table.concat(row, " ")))
  end
  lab.section("D one-tick offsets: P1 acts off ticks after P0 (plan at k=90)")
  for _, pn in ipairs(order) do
    local row = {}
    for off = -4, 4 do
      start()
      local d0, d1
      lab.run(260, plans[pn](95, "right"), plans[pn](95 + off, "left"), { log = false, each = function(t)
        if not d0 and lab.p(0).dead then d0 = t end
        if not d1 and lab.p(1).dead then d1 = t end
      end, stop = function() return d0 or d1 end })
      local o = (d0 and d1) and ("both" .. d0) or (d0 and ("P0dies" .. d0) or (d1 and ("P1dies" .. d1) or "none"))
      row[#row + 1] = ("off%+d:%s"):format(off, o)
    end
    lab.note(("D %s: %s"):format(pn, table.concat(row, " ")))
  end
end
