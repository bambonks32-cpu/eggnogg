-- m05: round start positions, respawn positions over 200 seeds, opponent_spawn never.
return { settle_ticks = 0, run = function(lab)
  local main = lab.env.name == "trainer_test"
  lab.NSEEDS = main and 40 or 20
  local BIG = main and 200 or 40
  lab.note("env " .. tostring(lab.env.name))
  local clock0 = os.clock()
  local C = lab.include("common")
  local ffi = lab.ffi
  local p0, p1 = lab.p(0), lab.p(1)
  lab.note(("start (after countdown): p0 %.2f,%.2f f%d room%d | p1 %.2f,%.2f f%d room%d"):format(p0.x, p0.y, p0.facing, p0.room, p1.x, p1.y, p1.facing, p1.room))
  local function seed(s)
    mod.game.set_rng_seed(s)
    ffi.cast("uint32_t*", 0x496DA0)[0] = s
  end
  -- wait for player i to come back alive; returns x, y, room, ticks
  local function await(i, max)
    local t = 0
    while t < (max or 900) do
      lab.run(1, nil, nil, { log = false })
      t = t + 1
      local p = lab.p(i)
      if p and not p.dead and p.state ~= 8 and p.state ~= 9 then return p.x, p.y, p.room, t end
    end
    return nil
  end
  local function hist(label, victim, setup, nseeds)
    local counts, order, ticks = {}, {}, {}
    for s = 1, (nseeds or lab.NSEEDS) do
      lab.reset()
      seed(s * 7919)
      setup()
      local x, y, room, t = await(victim)
      local key = x and ("%.0f,%.0f r%d"):format(x, y, room) or "none"
      if not counts[key] then counts[key] = 0 order[#order + 1] = key end
      counts[key] = counts[key] + 1
      ticks[#ticks + 1] = t or -1
    end
    local l = {}
    for _, k in ipairs(order) do l[#l + 1] = k .. " x" .. counts[k] end
    table.sort(ticks)
    lab.note(("[%.1fs] "):format(os.clock() - clock0) .. ("%s: %s | ticks min %d median %d max %d"):format(label, table.concat(l, "; "), ticks[1], ticks[math.ceil(#ticks/2)], ticks[#ticks]))
  end
  -- P2 dies, P1 is leader standing at various places in the big room
  for _, lx in ipairs({ 120, 400, 760, 1200, 1480 }) do
    hist(("p2 respawn, leader p1 at x=%d"):format(lx), 1, function()
      lab.place(0, { x = lx }) lab.run(2, nil, nil, { log = false }) lab.kill(1)
    end, lx == 400 and BIG or nil)
  end
  hist("p2 respawn, leader p1 in chamber D x=240", 1, function()
    lab.place(0, { x = 240, y = 591.85 }) lab.run(2, nil, nil, { log = false }) lab.kill(1)
  end)
  -- P1 dies, P2 is leader at various places
  for _, lx in ipairs({ 300, 760, 1200 }) do
    hist(("p1 respawn, leader p2 at x=%d"):format(lx), 0, function()
      lab.place(1, { x = lx }) lab.run(2, nil, nil, { log = false }) lab.kill(0)
    end, lx == 300 and BIG or nil)
  end
  -- both die with no leader
  hist("p1 respawn, no leader, both killed", 0, function() lab.kill(0) lab.kill(1) end)
  hist("p2 respawn, no leader, both killed", 1, function() lab.kill(0) lab.kill(1) end)

  -- opponent_spawn never in "small": leader enters small; p2 killed before / inside
  lab.reset()
  C.cmd(lab, 19, 1) lab.place(1, { x = 700 }) lab.run(2, nil, nil, { log = false })
  lab.kill(1) lab.run(2, nil, nil, { log = false })
  lab.place(0, { x = 1480 })
  lab.run(60, "right", nil, { log = false })
  local p = lab.p(0)
  lab.note(("leader entered small: room=%d p2=%s"):format(p.room, lab.brief(1)))
  local insmall = lab.save()
  local x, y, room, t = await(1, 1200)
  lab.note(("p2 after 1200 ticks in never-room: %s"):format(x and ("%.1f,%.1f r%d t%d"):format(x, y, room, t) or ("not back; " .. lab.brief(1))))
  -- leader goes down to the shaft (default)
  lab.load(insmall)
  lab.run(200, function(t, l) local q = l.p(0) if q.x < 1680 then return "right" elseif q.x > 1700 then return "left" end return nil end, nil, { log = false })
  x, y, room, t = await(1, 1200)
  lab.note(("leader in shaft: p2 back %s"):format(x and ("%.1f,%.1f r%d after %d"):format(x, y, room, t) or "no"))
  -- p2 alive follows the leader into small? place p2 in small with leader, then kill p2
  lab.load(insmall)
  for i = 1, 40 do lab.run(1, nil, nil, { log = false }) end
  lab.note("p2 state while leader idles in small: " .. lab.brief(1) .. " room " .. tostring(lab.p(1).room))
  -- alive opponent when the leader enters the never-room
  lab.reset()
  C.cmd(lab, 19, 1) lab.place(1, { x = 700 }) lab.run(2, nil, nil, { log = false })
  lab.kill(1) await(1)
  lab.run(5, nil, nil, { log = false })
  lab.note(("p2 back in big before leader leaves: %s x=%.1f leader=%s"):format(lab.brief(1), lab.p(1).x, tostring(lab.leader())))
  lab.place(1, { x = 1400 }) lab.place(0, { x = 1480 })
  lab.run(60, "right", nil, { log = false, events = true })
  lab.note(("leader entered small with p2 alive: p0 room=%d p2=%s x=%.1f y=%.1f room=%d"):format(lab.p(0).room, lab.brief(1), lab.p(1).x, lab.p(1).y, lab.p(1).room))
  lab.run(300, nil, nil, { log = false })
  lab.note(("300 ticks later: p2=%s x=%.1f y=%.1f room=%d"):format(lab.brief(1), lab.p(1).x, lab.p(1).y, lab.p(1).room))
  lab.place(1, { x = 1760, y = 271.85 })
  lab.run(30, nil, nil, { log = false })
  lab.note(("p2 placed alive in small: %s room=%d"):format(lab.brief(1), lab.p(1).room))
  lab.kill(1)
  local x2, y2, room2, t2 = await(1, 1200)
  lab.note(("p2 killed inside small: %s"):format(x2 and ("back at %.1f,%.1f r%d after %d"):format(x2, y2, room2, t2) or ("not back; " .. lab.brief(1))))
  -- old test
  lab.load(insmall)
  lab.place(1, { x = 1760, y = 271.85 })
  lab.run(30, nil, nil, { log = false })
  lab.note(("p2 placed alive in small: %s room=%d"):format(lab.brief(1), lab.p(1).room))
  lab.kill(1)
  x, y, room, t = await(1, 1200)
  lab.note(("p2 killed inside small: %s"):format(x and ("back at %.1f,%.1f r%d after %d"):format(x, y, room, t) or ("not back; " .. lab.brief(1))))
  -- leader returns from small to big after p2 absent
  lab.load(insmall)
  lab.run(120, "left", nil, { log = false })
  p = lab.p(0)
  x, y, room, t = await(1, 1200)
  lab.note(("leader walked back left: p0 x=%.1f room=%d; p2 %s"):format(p.x, p.room, x and ("back %.1f,%.1f r%d after %d"):format(x, y, room, t) or "not back"))
end }
