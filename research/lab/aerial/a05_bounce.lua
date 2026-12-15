-- a05: head bounce. p0 dropped from above p1 at offset dx and height h (feet above p1's feet), vy=0.
return function(lab)
  local C = lab.include("common"); C.setup(lab)
  local A = lab.include("common2"); A.setup(lab, C)
  local FY = 143.85
  local function setup(dx, h, arm0, def, vx)
    lab.reset()
    local pre1 = A.def(def)
    lab.place(1, { x = 800, facing = -1, sword = def ~= "una" })
    lab.place(0, { x = 700, facing = 1, sword = arm0 })
    lab.run(30, nil, pre1, { log = false })
    lab.place(0, { x = 800 + dx, y = FY - h, vx = vx or 0, vy = 0, facing = 1, sword = arm0 })
  end
  -- 1. geometry: which dx/h produce a bounce, a kill, a squash (no input)
  for _, arm0 in ipairs({ false, true }) do
    for _, def in ipairs({ "una", "mid", "hi", "lo" }) do
      lab.table(("drop onto p1 (%s), p0 %s, no input. rows h = feet height above p1 feet, cols dx = p0.x - p1.x"):format(def, arm0 and "armed" or "unarmed"),
        { 8, 12, 16, 20, 24, 30, 40, 60 }, lab.range(-14, 14, 2), function(h, dx)
          local _, pre = A.def(def)
          setup(dx, h, arm0, def)
          local c, info = A.trial(60, nil, pre)
          return c
        end, { corner = "h" })
    end
  end
  -- 2. trace one bounce: velocities, squash duration, can the bounced player act
  lab.section("trace bounce unarmed on unarmed dx=0 h=30")
  setup(0, 30, false, "una")
  lab.run(80, nil, nil, { log = false, each = function(t)
    local p0, p1 = lab.p(0), lab.p(1)
    lab.note(("t%02d p0 %s y=%.2f vx=%.2f vy=%.2f | p1 %s x=%.2f y=%.2f c89=%d b88=%d hp=%d ev=%x"):format(t, C.st(0), p0.y, p0.vx, p0.vy, C.st(1),
      p1.x, p1.y, C.cnt(1), C.b(1, 0x88), C.hp(1), C.ev(1)))
  end })
  -- 3. pogo: p0 keeps falling on p1 with no input from h=30; count bounces and squash duty in 300 ticks
  for _, mode in ipairs({ "none", "hold_toward", "kick_each_apex" }) do
    setup(0, 30, false, "una")
    local bounces, sq, lastvy, maxy = 0, 0, 0, 999
    local i0 = nil
    if mode == "hold_toward" then i0 = "right" end
    lab.run(300, function(t) if mode == "kick_each_apex" and lab.p(0).vy > -0.1 and lab.p(0).vy < 0.1 then return "attack" end return i0 end, nil, { log = false, each = function(t)
      local p0 = lab.p(0)
      if p0.vy <= -1.9 and lastvy >= 0 then bounces = bounces + 1 end
      lastvy = p0.vy
      if C.st(1) == "duck" and C.b(1, 0x88) == 2 then sq = sq + 1 end
      if p0.y < maxy then maxy = p0.y end
    end })
    lab.note(("pogo %s: bounces %d in 300 ticks, p1 squashed %d/300 ticks, p1 hp %d, p0 final %s x=%.1f y=%.1f, p0 min y %.1f"):format(mode, bounces, sq, C.hp(1), C.st(0), lab.p(0).x, lab.p(0).y, maxy))
  end
  -- 4. squashed player inputs: p1 presses attack / jump / direction at tick s after the bounce
  for _, act in ipairs({ "attack", "jump", "left", "up+attack" }) do
    local row = {}
    for s = 1, 20 do
      setup(0, 30, false, "una")
      -- find bounce tick
      local tb
      lab.run(40, nil, nil, { log = false, stop = function(t) if C.st(1) == "duck" then tb = t; return true end end })
      local first
      lab.run(40, nil, function(t) if t == s then return act end if act == "left" and t >= s then return "left" end end, { log = false, each = function(t)
        if not first and C.st(1) ~= "duck" then first = t .. C.sh(1) end end })
      row[#row + 1] = s .. ":" .. tostring(first)
    end
    lab.note("squashed p1 presses " .. act .. " at tick s after squash start -> first non-duck tick+state: " .. table.concat(row, " "))
  end
end
