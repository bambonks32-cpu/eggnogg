-- Spikes: exact kill rule. ENV=hazards (ground spikes tiles x 688..736 at floor; hanging 864..896, tile row 6 = y 96..112)
return function(lab)
  local C = lab.include("common")
  local FL = 143.85
  local function setup(who, f)
    lab.reset()
    lab.place(1 - who, { x = 800, facing = -1 })
    lab.run(1, nil, nil, { log = false })
    f()
  end
  local function outcome(who, n, inp)
    local died
    local i0, i1 = nil, nil
    if who == 0 then i0 = inp else i1 = inp end
    lab.run(n, i0, i1, { log = false, each = function(t) if not died and lab.p(who).dead then died = t end end })
    return died
  end
  lab.section("A: drop onto ground spikes from rest at height h (x=712)")
  local rows = {}
  for _, h in ipairs({ 0, 0.2, 0.4, 0.6, 0.8, 0.9, 1.0, 1.2, 1.4, 1.6, 2, 3, 4, 8, 16, 32 }) do
    setup(0, function() lab.place(0, { x = 712, y = FL - h, vx = 0, vy = 0 }) end)
    local d = outcome(0, 60, nil)
    rows[#rows + 1] = ("h=%.1f:%s"):format(h, d and ("K@" .. d) or "ok")
  end
  lab.note(table.concat(rows, " "))
  lab.section("A2: touch spikes with set vy (placed 0.01 px above)")
  rows = {}
  for v = 0, 1.0, 0.05 do
    setup(0, function() lab.place(0, { x = 712, y = FL - 0.01, vx = 0, vy = v }) end)
    -- gravity is added at the end of the tick, so the collision sees v (the value we set)
    local d = outcome(0, 30, nil)
    rows[#rows + 1] = ("vy=%.2f:%s"):format(v, d and "K" or "ok")
  end
  lab.note(table.concat(rows, " "))
  lab.section("B: falling 16 px onto the spike edge, by feet x (left edge 688, right edge 736)")
  rows = {}
  for x = 676, 694, 1 do
    setup(0, function() lab.place(0, { x = x, y = FL - 16, vx = 0, vy = 0 }) end)
    local d = outcome(0, 40, nil)
    rows[#rows + 1] = ("%d:%s"):format(x, d and "K" or "ok")
  end
  lab.note("left edge " .. table.concat(rows, " "))
  rows = {}
  for x = 730, 748, 1 do
    setup(0, function() lab.place(0, { x = x, y = FL - 16, vx = 0, vy = 0 }) end)
    local d = outcome(0, 40, nil)
    rows[#rows + 1] = ("%d:%s"):format(x, d and "K" or "ok")
  end
  lab.note("right edge " .. table.concat(rows, " "))
  lab.section("C: ground arrivals")
  for who = 0, 1 do
    local function t(name, x0, f, n, inp)
      setup(who, function() lab.place(who, { x = x0, facing = f }) end)
      local d = outcome(who, n, inp)
      local p = lab.p(who)
      lab.note(("%-46s p%d: %s end x=%.1f st=%d"):format(name, who, d and ("DIED t=" .. d) or "survived", p.x, p.state))
    end
    t("walk right from 680 across (hold right 40)", 680, 1, 40, { { 1, 40, "right" } })
    t("run from 560 across", 560, 1, 80, { { 1, 80, "right" } })
    t("walk left from 744 across", 744, -1, 40, { { 1, 40, "left" } })
    t("back across (face left, hold right) from 680", 680, -1, 40, { { 1, 40, "right" } })
    t("stand on spikes 120 ticks", 712, 1, 120, nil)
    t("duck on spikes", 712, 1, 60, { { 1, 60, "down" } })
    t("duck-walk across from 680 (down+right)", 680, 1, 80, "down+right")
    t("run from 560, slide at 670 (down+jump)", 560, 1, 80, function(tk) local p = lab.p(who) if p.x < 670 then return "right" end return "down+jump" end)
    t("jump in place on spikes", 712, 1, 60, { { 1, 1, "jump" } })
    t("walk onto spikes then jump at 700", 680, 1, 60, function(tk) local p = lab.p(who) if p.x < 700 then return "right" end if p.x < 703 then return "right+jump" end return "right" end)
    t("run, jump at 650, land beyond? (hold right)", 560, 1, 80, function(tk) local p = lab.p(who) if p.x < 650 then return "right" end if p.x < 653 then return "right+jump" end return "right" end)
    t("run, jump at 670, hold right", 560, 1, 80, function(tk) local p = lab.p(who) if p.x < 670 then return "right" end if p.x < 673 then return "right+jump" end return "right" end)
    t("stab on spikes (attack)", 712, 1, 60, { { 1, 1, "attack" } })
    t("throw on spikes (run+attack held)", 700, 1, 60, { { 1, 40, "right" }, { 3, 25, "attack" } })
  end
  lab.section("D: hanging spikes (bottom y=112, floor 143.85, gap 32)")
  for who = 0, 1 do
    for _, x in ipairs({ 852, 856, 858, 860, 862, 864, 880, 896, 898, 900, 902, 904, 908 }) do
      setup(who, function() lab.place(who, { x = x, from_y = 120, facing = 1 }) end)
      local d = outcome(who, 60, { { 1, 1, "jump" } })
      local r = lab.p(who)
      lab.note(("p%d jump straight up at x=%d: %s"):format(who, x, d and ("DIED t=" .. d) or "survived"))
    end
  end
  -- head height: jump under at 880 and record min y when dying
  setup(0, function() lab.place(0, { x = 880, from_y = 120, facing = 1 }) end)
  local miny = 999
  lab.run(40, { { 1, 1, "jump" } }, nil, { log = false, each = function(t) local p = lab.p(0) if not p.dead and p.y < miny then miny = p.y end end })
  lab.note(("lowest live feet y under hanging spikes = %.2f (so head height >= %.2f)"):format(miny, miny - 112))
  -- duck-jump? jump while ducking does not exist; walk under ducking
  setup(0, function() lab.place(0, { x = 840, from_y = 120, facing = 1 }) end)
  lab.note("walk under hanging spikes: " .. (outcome(0, 60, "right") and "DIED" or "survived"))
  -- sideways into the hanging block in the air
  for _, y in ipairs({ 100, 104, 108, 112, 116, 120, 124, 128, 132 }) do
    setup(0, function() lab.place(0, { x = 850, y = y, vx = 2.5, vy = 0, facing = 1 }) end)
    local died
    lab.run(30, "right", nil, { log = false, each = function(t) if not died and lab.p(0).dead then died = t end end })
    lab.note(("fly right into hanging block side from feet y=%d (vx 2.5, vy 0): %s"):format(y, died and ("DIED t=" .. died) or "survived"))
  end
  -- top of the hanging block: land on it
  for _, h in ipairs({ 0, 0.5, 1, 4, 16 }) do
    setup(0, function() lab.place(0, { x = 880, y = 96 - 0.15 - h, vx = 0, vy = 0 }) end)
    lab.note(("drop onto top of hanging spikes from h=%.1f: %s"):format(h, outcome(0, 40, nil) and "DIED" or "survived"))
  end
  -- invulnerable landing
  setup(0, function() lab.place(0, { x = 712, y = FL - 16, vx = 0, vy = 0 }) lab.poke(0, 0x7C, "i32", 15) end)
  lab.note("drop 16 px onto spikes with invulnerability 15: " .. (outcome(0, 40, nil) and "DIED" or "survived"))
  -- corpse and swords on spikes
  setup(0, function() lab.place(0, { x = 712, y = FL - 30, vx = 0, vy = 0 }) lab.kill(0) end)
  lab.section("corpse on spikes")
  lab.run(40, nil, nil, { log = false, events = true, things = true })
end
