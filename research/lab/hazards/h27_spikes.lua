-- MAP=maps/hzG. Floor spikes field B cols 21-26 (x 864..960), mine col 27 (cx 968). Every arrival -> safe/dead.
return function(lab)
  local C = lab.include("common")
  local FL = 143.85
  local function frz() lab.poke(1, 0x0D, "i8", 120) end
  local function base(sword, raise, dummy)
    lab.reset()
    if not dummy then C.park(lab, 1) end
    if raise and raise > 0 then C.box(13, 9 - raise, 20, 8, C.SOLID) end
    return sword
  end
  local function go(n, inp, opts)
    local r = { miny = 999 }
    local prevvy = 0
    lab.run(n, inp, opts and opts.in1, { log = false, each = function(t)
      if not (opts and opts.dummy) then frz() end
      local p = lab.p(0)
      if not r.dead and p.dead then r.dead = t r.dx = p.x r.vy = prevvy end
      prevvy = p.vy
      if p.y < r.miny then r.miny = p.y end
    end, stop = function() return r.dead ~= nil end })
    r.x = lab.p(0).x
    return r
  end
  local function res(r) return r.dead and ("DEAD@%.0f(vy%.2f)"):format(r.dx, r.vy) or ("ok x%.0f"):format(r.x) end
  lab.section("A arrivals")
  for _, sword in ipairs({ false, true }) do
    local tag = sword and "armed" or "unarmed"
    -- a) run on from standstill at distance d from the field edge
    local s = {}
    for _, d in ipairs({ 2, 8, 16, 40, 100, 200 }) do
      base(sword) lab.place(0, { x = 864 - d, facing = 1, sword = sword }) lab.run(20, nil, nil, { log = false, each = frz })
      s[#s + 1] = ("d%d:%s"):format(d, res(go(120, "right")))
    end
    lab.note(tag .. " run onto level spikes from standstill d px before the edge: " .. table.concat(s, " "))
    -- b) step down k tiles (raised floor cols 13-20), run off at full speed / creep off (tap right every 6 ticks)
    for k = 1, 3 do
      local s2 = {}
      for _, mode in ipairs({ "run", "creep", "backoff" }) do
        base(sword, k)
        if mode == "backoff" then
          lab.place(0, { x = 850, facing = -1, sword = sword, from_y = 0 }) lab.run(20, nil, nil, { log = false, each = frz })
          s2[#s2 + 1] = mode .. ":" .. res(go(150, function(t) if t % 6 == 1 then return "right" end end))
        else
          lab.place(0, { x = mode == "run" and 620 or 850, facing = 1, sword = sword, from_y = 0 }) lab.run(20, nil, nil, { log = false, each = frz })
          s2[#s2 + 1] = mode .. ":" .. res(go(200, mode == "run" and "right" or function(t) if t % 6 == 1 then return "right" end end))
        end
      end
      lab.note(("%s step down %d px onto spikes: %s"):format(tag, 16 * k, table.concat(s2, " ")))
    end
    -- c) jumps
    local s3 = {}
    base(sword) lab.place(0, { x = 900, facing = 1, sword = sword }) lab.run(20, nil, nil, { log = false, each = frz })
    s3[#s3 + 1] = "jump in place on spikes:" .. res(go(60, { { 1, 1, "jump" } }))
    base(sword) lab.place(0, { x = 900, facing = 1, sword = sword }) lab.run(20, nil, nil, { log = false, each = frz })
    s3[#s3 + 1] = "jump in place, hold down:" .. res(go(60, { { 1, 1, "jump" }, { 2, 60, "down" } }))
    base(sword) lab.place(0, { x = 900, facing = 1, sword = sword }) lab.run(20, nil, nil, { log = false, each = frz })
    s3[#s3 + 1] = "jump in place, attack at air t20:" .. res(go(60, { { 1, 1, "jump" }, { 20, 20, "attack" } }))
    base(sword) lab.place(0, { x = 830, facing = 1, sword = sword }) lab.run(20, nil, nil, { log = false, each = frz })
    s3[#s3 + 1] = "standing jump onto field (hold right):" .. res(go(80, { { 1, 1, "jump" }, { 1, 60, "right" } }))
    base(sword) lab.place(0, { x = 700, facing = 1, sword = sword }) lab.run(20, nil, nil, { log = false, each = frz })
    s3[#s3 + 1] = "running jump landing on field:" .. res(go(150, function(t, L) local p = L.p(0) if p.x > 830 and p.x < 834 and p.grounded then return "right+jump" end return "right" end))
    lab.note(tag .. " jumps: " .. table.concat(s3, " | "))
    -- d) slides
    local s4 = {}
    base(sword) lab.place(0, { x = 700, facing = 1, sword = sword }) lab.run(20, nil, nil, { log = false, each = frz })
    s4[#s4 + 1] = "slide across level:" .. res(go(200, function(t, L) if L.p(0).x > 840 and L.p(0).x < 845 then return "right+down+jump" end if L.p(0).x >= 845 then return "right+down" end return "right" end))
    base(sword, 1) lab.place(0, { x = 640, facing = 1, sword = sword, from_y = 0 }) lab.run(20, nil, nil, { log = false, each = frz })
    s4[#s4 + 1] = "slide off a 16px ledge onto spikes:" .. res(go(200, function(t, L) if L.p(0).x > 820 and L.p(0).x < 825 then return "right+down+jump" end if L.p(0).x >= 825 then return "right+down" end return "right" end))
    lab.note(tag .. " slides: " .. table.concat(s4, " | "))
  end
  lab.section("B knocked onto level spikes (p1 kicks/punches p0 standing just left of the field)")
  for _, atk in ipairs({ "attack", "up+attack", "down+attack" }) do
    local s = {}
    for _, gap in ipairs({ 14, 20, 26, 32 }) do
      for _, e in ipairs({ 2, 10 }) do
        base(false, 0, true)
        lab.place(0, { x = 864 - e, facing = -1, sword = false })
        lab.place(1, { x = 864 - e - gap, facing = 1, sword = false })
        lab.run(15, nil, nil, { log = false })
        local r = go(120, nil, { dummy = true, in1 = { { 1, 1, atk } } })
        s[#s + 1] = ("gap%d/e%d:%s"):format(gap, e, res(r))
      end
    end
    lab.note(("p1 %s: %s"):format(atk, table.concat(s, " ")))
  end
  lab.section("C mine push onto spikes (p0 standing at mine centre - dx, on the field)")
  local s = {}
  for dx = 18, 32, 1 do
    base(false) lab.place(0, { x = 968 - dx, facing = 1, sword = false }) lab.run(20, nil, nil, { log = false, each = frz })
    C.trigger(968, 150)
    s[#s + 1] = ("dx%d:%s"):format(dx, res(go(120, nil)))
  end
  lab.note("blast push on a spike field: " .. table.concat(s, " "))
  -- control on plain floor: same push on hzG left of field? use mine with p0 at mine+dx (right side floor x>976)
  local s5 = {}
  for dx = 22, 32, 1 do
    base(false) lab.place(0, { x = 968 + dx, facing = 1, sword = false }) lab.run(20, nil, nil, { log = false, each = frz })
    C.trigger(968, 150)
    local vmax, land = 0, nil
    local r = go(60, nil)
    s5[#s5 + 1] = ("dx%d:%s apex%.1f"):format(dx, res(r), FL - r.miny)
  end
  lab.note("same push on plain floor (control): " .. table.concat(s5, " "))
  lab.section("D copy dummy on spikes")
  base(false, 0, true)
  lab.place(0, { x = 780, facing = 1, sword = false }) lab.place(1, { x = 900, facing = -1, sword = false })
  lab.run(15, nil, nil, { log = false })
  local died
  lab.run(80, { { 1, 1, "jump" } }, { { 1, 1, "jump" } }, { log = false, each = function(t) if not died and lab.p(1).dead then died = t end end })
  lab.note("dummy standing on spikes copies a jump: dummy died at t=" .. tostring(died) .. ", p0 dead=" .. tostring(lab.p(0).dead))
end
