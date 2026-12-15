-- s03: the spawn rule. timing by kill method, which moment counts, leader situation, seeds, kill tick, victim input
return function(lab)
  local C = lab.include("common")(lab)
  local FLOOR = C.FLOOR
  local function fmt(i)
    if not i then return "NONE" end
    return ("t=%d x=%.2f y=%.2f vy=%.2f f=%d sw=%s inv=%d frz=%d land=%s vul=%s lx=%.2f ly=%.2f rel=%.2f"):format(
      i.t, i.x, i.y, i.vy, i.facing, tostring(i.sword), i.inv, i.frz, tostring(i.land), tostring(i.vul), i.lx, i.ly, i.x - i.lx)
  end

  -------------------------------------------------------------------------
  lab.section("A timing by kill method")
  -- A1 lab.kill
  lab.reset(); lab.kill(1)
  lab.note("A lab.kill: " .. fmt(C.wait_respawn(1)))
  -- A2 stab vs unarmed and armed victim at several gaps; death tick, respawn tick
  local function stab_trial(gap, vsword, vin)
    lab.reset()
    lab.place(0, { x = 760, facing = 1, sword = true })
    lab.place(1, { x = 760 + gap, facing = -1, sword = vsword })
    lab.run(10, nil, nil, { log = false })
    local dt, fz
    lab.run(60, { {1, 1, "attack"} }, vin, { log = false, each = function(t)
      if not dt and lab.p(1).dead then dt = t; fz = C.wfreeze() end
    end, stop = function() return dt ~= nil end })
    if not dt then return nil end
    local i = C.wait_respawn(1)
    return dt, fz, i
  end
  for _, vs in ipairs({ false, true }) do
    for gap = 12, 44, 4 do
      local dt, fz, i = stab_trial(gap, vs)
      if dt then lab.note(("A stab vsword=%s gap=%d death=%d freeze_at_death=%s respawn+%d %s"):format(tostring(vs), gap, dt, tostring(fz), i and i.t or -1, fmt(i)))
      else lab.note(("A stab vsword=%s gap=%d no kill"):format(tostring(vs), gap)) end
    end
  end
  -- A3 punches: unarmed P0 vs unarmed P1, P0 presses attack every 8 ticks until P1 dies
  for gap = 14, 22, 4 do
    lab.reset()
    lab.place(0, { x = 760, facing = 1, sword = false })
    lab.place(1, { x = 760 + gap, facing = -1, sword = false })
    lab.run(10, nil, nil, { log = false })
    local dt, hits
    lab.run(400, function(t) if t % 10 == 1 then return "attack" end return nil end, nil, { log = false, each = function(t)
      if not dt and lab.p(1).dead then dt = t end
    end, stop = function() return dt ~= nil end })
    if dt then local i = C.wait_respawn(1); lab.note(("A punch gap=%d death=%d respawn+%d %s"):format(gap, dt, i and i.t or -1, fmt(i)))
    else lab.note(("A punch gap=%d no kill in 400 hp=%d x1=%.1f"):format(gap, C.hp(1), lab.p(1).x)) end
  end
  -- A4 kick from behind etc: unarmed P0 attack from 40 px (kick)
  for gap = 24, 40, 8 do
    lab.reset()
    lab.place(0, { x = 760, facing = 1, sword = false })
    lab.place(1, { x = 760 + gap, facing = -1, sword = false })
    lab.run(10, nil, nil, { log = false })
    local dt
    lab.run(600, function(t) local p0, p1 = lab.p(0), lab.p(1)
      if p1.x - p0.x > 30 and t % 2 == 0 then return "right" end
      if t % 12 == 1 then return "attack" end return nil end, nil, { log = false, each = function(t)
      if not dt and lab.p(1).dead then dt = t end
    end, stop = function() return dt ~= nil end })
    if dt then local i = C.wait_respawn(1); lab.note(("A unarmed-mix gap=%d death=%d respawn+%d %s"):format(gap, dt, i and i.t or -1, fmt(i)))
    else lab.note(("A unarmed-mix gap=%d no kill hp=%d"):format(gap, C.hp(1))) end
  end
  -- A5 throw: P0 runs right holding attack (throw) at P1 120 px away
  for gap = 80, 160, 40 do
    lab.reset()
    lab.place(0, { x = 700, facing = 1, sword = true })
    lab.place(1, { x = 700 + gap, facing = -1, sword = false })
    lab.run(10, nil, nil, { log = false })
    local dt
    lab.run(200, { {1, 12, "right"}, {10, 30, "right+attack"} }, nil, { log = false, each = function(t)
      if not dt and lab.p(1).dead then dt = t end
    end, stop = function() return dt ~= nil end })
    if dt then local i = C.wait_respawn(1); lab.note(("A throw gap=%d death=%d respawn+%d %s"):format(gap, dt, i and i.t or -1, fmt(i)))
    else lab.note(("A throw gap=%d no kill"):format(gap)) end
  end
  -- A6 airborne corpse: kill P1 at height h, see delay
  for _, h in ipairs({ 0, 16, 40, 80 }) do
    lab.reset()
    lab.place(1, { x = 824, y = FLOOR - h, vx = 0, vy = 0 })
    lab.kill(1)
    local landt
    local i = C.wait_respawn(1)
    lab.note(("A air-corpse h=%d %s"):format(h, fmt(i)))
  end

  -------------------------------------------------------------------------
  lab.section("B which moment counts")
  -- leader at 700 at death, moved to 800 at tick m (m=1..120); spawn rel to which?
  for _, m in ipairs({ 1, 60, 110, 118, 119, 120 }) do
    lab.reset(); C.setseed(777)
    lab.place(0, { x = 700, facing = 1 })
    lab.run(5, nil, nil, { log = false })
    lab.kill(1)
    lab.run(m - 1, nil, nil, { log = false })
    lab.place(0, { x = 800, facing = 1 })
    local i = C.wait_respawn(1)
    lab.note(("B moved at tick %d (respawn at %d after move): %s"):format(m, i and (i.t + m - 1) or -1, fmt(i)))
  end

  -------------------------------------------------------------------------
  lab.section("C leader situation at the respawn tick, 200 seeds each")
  local sits = {
    { "stand f+1 x760", { x = 760, facing = 1 } },
    { "stand f-1 x760", { x = 760, facing = -1 } },
    { "air y100 x760", { x = 760, y = 100, vx = 0, vy = 0 } },
    { "air y60 x760", { x = 760, y = 60, vx = 0, vy = 0 } },
    { "run vx+2.5 x760", { x = 760, vx = 2.5, facing = 1 } },
    { "run vx-2.5 x760", { x = 760, vx = -2.5, facing = -1 } },
    { "stand x752", { x = 752, facing = 1 } },
    { "stand x756", { x = 756, facing = 1 } },
    { "stand x764", { x = 764, facing = 1 } },
  }
  for _, s in ipairs(sits) do
    local hx, hy, hrel, hf, hsw = {}, {}, {}, {}, {}
    local lxs = {}
    for k = 1, 200 do
      lab.reset()
      lab.kill(1)
      lab.run(119, nil, nil, { log = false })
      lab.place(0, s[2])
      C.setseed(C.mix(k))
      local i = C.wait_respawn(1)
      if i then
        C.add(hx, i.x); C.add(hy, ("%.2f"):format(i.y)); C.add(hrel, ("%.1f"):format(i.x - i.lx)); C.add(hf, i.facing); C.add(hsw, tostring(i.sword))
        lxs[("%.2f"):format(i.lx)] = true
      else C.add(hx, "none") end
    end
    local l = {}
    for k in pairs(lxs) do l[#l + 1] = k end
    lab.note(("C %s: lx=%s x={%s} y={%s} f={%s} sw={%s}"):format(s[1], table.concat(l, ","), C.hist_str(hx), C.hist_str(hy), C.hist_str(hf), C.hist_str(hsw)))
  end

  -------------------------------------------------------------------------
  lab.section("D 1000 seeds at 760 and 752; first landing and vulnerability ticks")
  for _, lx in ipairs({ 760, 752 }) do
    local hx, hland, hvul, hy = {}, {}, {}, {}
    for k = 1, 1000 do
      lab.reset()
      lab.place(0, { x = lx, facing = 1 })
      lab.run(3, nil, nil, { log = false })
      lab.kill(1)
      C.setseed(C.mix(k * 7 + 3))
      local i = C.wait_respawn(1)
      C.add(hx, i.x); C.add(hland, i.land - i.t); C.add(hvul, i.vul - i.t); C.add(hy, ("%.0f"):format(i.y))
    end
    lab.note(("D lx=%d x={%s} y={%s} land-after={%s} vul-after={%s}"):format(lx, C.hist_str(hx), C.hist_str(hy), C.hist_str(hland), C.hist_str(hvul)))
  end

  -------------------------------------------------------------------------
  lab.section("E kill tick vs outcome, fixed base seed")
  local row = {}
  for k = 0, 119 do
    lab.reset()
    lab.run(k, nil, nil, { log = false })
    lab.kill(1)
    local i = C.wait_respawn(1)
    row[#row + 1] = ("%d"):format(i.x - 760)
  end
  lab.note("E rel by kill tick 0..119: " .. table.concat(row, " "))

  -------------------------------------------------------------------------
  lab.section("F victim input at the respawn tick")
  local ins = { "none", "up", "down", "left", "right", "up+left", "up+right", "down+left", "down+right", "attack", "jump", "up+attack", "up+jump", "left+right", "up+down" }
  for _, inp in ipairs(ins) do
    for _, mode in ipairs({ "held-from-death", "press-at-respawn", "press-1-before" }) do
      lab.reset(); C.setseed(4242)
      lab.kill(1)
      local in1
      if inp == "none" then in1 = nil
      elseif mode == "held-from-death" then in1 = inp
      elseif mode == "press-at-respawn" then in1 = { { 120, 140, inp } }
      else in1 = { { 119, 140, inp } } end
      local trace = {}
      local rt
      lab.run(200, nil, in1, { log = false, each = function(t)
        local p = lab.p(1)
        if not rt and not p.dead then rt = t end
        if rt and t <= rt + 20 then
          trace[#trace + 1] = ("%d:%s/%.1f,%.1f/%.2f,%.2f/f%d"):format(t - rt, p.state, p.x, p.y, p.vx, p.vy, p.facing)
        end
      end })
      lab.note(("F %s %s rt=%s | %s"):format(inp, mode, tostring(rt), table.concat(trace, " ", 1, math.min(#trace, 21))))
      if inp == "none" then break end
    end
  end

  -------------------------------------------------------------------------
  lab.section("G behind threshold near the exit edge (P0 leader, right edge 1056)")
  for lx = 940, 1000, 2 do
    local nb, na, hx = 0, 0, {}
    for k = 1, 200 do
      lab.reset()
      lab.kill(1)
      lab.run(119, nil, nil, { log = false })
      lab.place(0, { x = lx, facing = 1 })
      C.setseed(C.mix(k + 99))
      local i = C.wait_respawn(1)
      if i then
        if i.x < i.lx then nb = nb + 1 else na = na + 1 end
        C.add(hx, i.x)
      end
    end
    lab.note(("G lx=%d behind=%d ahead=%d x={%s}"):format(lx, nb, na, C.hist_str(hx)))
  end
  lab.section("G2 mirror: P1 leader (kill P0), left edge 528")
  for lx = 584, 644, 4 do
    local nb, na, hx = 0, 0, {}
    for k = 1, 200 do
      lab.reset()
      lab.kill(0)
      lab.run(119, nil, nil, { log = false })
      lab.place(1, { x = lx, facing = -1 })
      C.setseed(C.mix(k + 99))
      local i = C.wait_respawn(0)
      if i then
        if i.x > i.lx then nb = nb + 1 else na = na + 1 end
        C.add(hx, i.x)
      end
    end
    lab.note(("G2 lx=%d behind=%d ahead=%d x={%s}"):format(lx, nb, na, C.hist_str(hx)))
  end
end
