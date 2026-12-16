-- WATER FOUR: the mine at col 15, water cols 16-19, the start at col 12.
-- 1 the standing mine jump with the direction held from the press (dx, k)
-- 2 light the mine, run left for a while, come back at a run and jump (the fuse is burning)
return function(dev)
  local A, game, things, rooms = dev.arcade, dev.game, dev.things, dev.rooms
  local CMD = game.CMD
  local R, L, J, D = CMD.right, CMD.left, CMD.jump, CMD.down
  local ID = "zz_probe"
  dev.wait_until(function() return A.state == "hub" end)
  dev.wait(20)
  A.go(ID)
  dev.wait_until(function() return A.room_id == ID and A.state == "card" end, 2000)
  dev.wait(20)
  dev.hold("jump", 2)
  dev.wait_until(function() return A.state == "ready" end, 60)
  dev.wait(30)
  dev.shot("wf_look")
  local room = rooms[ID]
  local floor_y = room.y + 9 * 16 - 0.15
  local MINE = 15
  local centre = room.x + MINE * 16 + 8
  local function col(x) return (x - room.x) / 16 end
  local tick = 0
  local lit_tick, blast_tick, was_lit
  local function step(mask)
    tick = tick + 1
    local ended = A.sim_tick(tick, mask)
    local lit = game.fuses() ~= nil
    if lit and not was_lit then lit_tick = tick end
    if was_lit and not lit then blast_tick = tick end
    was_lit = lit
    return game.player(0), ended
  end
  local function start() A.sim_begin() tick, lit_tick, blast_tick, was_lit = 0, nil, nil, false end

  start()
  local p = game.player(0)
  dev.log(("start: col %.2f (x %.1f y %.2f), the mine's centre col %.2f"):format(col(p.x), p.x, p.y, col(centre)))
  for _ = 1, 60 do
    local q, e = step(R)
    if e then dev.log(("running on: %s on tick %d at col %.2f; the fuse was seen on tick %s"):format(e, tick, col(q.x), tostring(lit_tick))) break end
  end

  -- 1 placed standing at dx; when does it blow
  local function place(dx)
    start()
    step(0)
    local q = game.player(0)
    game.set_pose(0, { x = centre + dx, prev_x = centre + dx, y = q.y, prev_y = q.y, vx = 0, vy = 0 })
    game.read()
  end
  place(0)
  for _ = 1, 70 do
    local q, e = step(0)
    if e or blast_tick then dev.log(("standing on it: fuse seen on tick %s, gone on tick %s, %s on tick %d"):format(tostring(lit_tick), tostring(blast_tick), tostring(e), tick)) break end
  end
  local LIT, BLAST = lit_tick, blast_tick or tick
  local function fly(policy, trace)
    local top, path = 0, {}
    for k = 1, 130 do
      local q, e = step(policy(k))
      local h = floor_y - q.y
      if h > top then top = h end
      if trace then path[#path + 1] = ("%d:%.2f/%.0f"):format(k, col(q.x), h) end
      if e then return ("%s at col %.2f h %.1f (air %d, tick %d) top %.1f"):format(e, col(q.x), h, k, tick, top), path end
      if q.grounded and k > 3 then return ("lands col %.2f on tick %d (air %d) top %.1f vx %.2f"):format(col(q.x), tick, k, top, q.vx), path end
    end
    return "still in the air", path
  end
  local hold_r = function(n) return n <= 2 and (R + J) or R end
  dev.log("## standing on the mine at dx (px right of its centre), right held from the press; jump k ticks before the blast")
  for _, dx in ipairs({ -7, -4, 0, 2, 4, 6, 7 }) do
    dev.log(("dx %+d:"):format(dx))
    for k = 5, 14 do
      place(dx)
      while tick < BLAST - k - 1 do step(0) end
      dev.log(("   k %2d: %s"):format(k, (fly(hold_r))))
    end
  end
  dev.log("## the same, the direction held only from the blast on")
  for _, dx in ipairs({ 0, 4, 7 }) do
    dev.log(("dx %+d:"):format(dx))
    for k = 6, 13 do
      place(dx)
      while tick < BLAST - k - 1 do step(0) end
      local t0 = tick
      dev.log(("   k %2d: %s"):format(k, (fly(function(n) if n <= 2 then return J end return (t0 + n >= BLAST) and R or 0 end))))
    end
  end
  for _, combo in ipairs({ { 4, 9 }, { 0, 10 }, { 7, 7 } }) do
    place(combo[1])
    while tick < BLAST - combo[2] - 1 do step(0) end
    local res, path = fly(hold_r, true)
    dev.log(("trace dx %d k %d: %s"):format(combo[1], combo[2], res))
    dev.log("   " .. table.concat(path, " "))
  end

  -- 2 light the mine at a run, turn back left for `a` ticks, then right again, jump when past col c
  dev.log("## the fuse burns: touch the mine, run left for a ticks, run back, jump when past col c")
  local function touch_and_back(a, c, trace)
    start()
    for _ = 1, 60 do
      local q, e = step(R)
      if e then return "ended early " .. e end
      if lit_tick then break end
    end
    local far = 99
    for _ = 1, a do
      local q, e = step(L)
      if e then return "ended on the way left " .. e end
      if col(q.x) < far then far = col(q.x) end
    end
    for _ = 1, 90 do
      local q, e = step(R)
      if e then return ("lit %d, far %.2f: %s on the way back at col %.2f tick %d"):format(lit_tick, far, e, col(q.x), tick) end
      if col(q.x) < far then far = col(q.x) end
      if col(q.x) >= c then break end
    end
    local q = game.player(0)
    local jump_tick, from, vx = tick + 1, col(q.x), q.vx
    local res, path = fly(hold_r, trace)
    return ("lit %d, far %.2f, jump on %d (blast-%d) from col %.2f vx %.2f: %s"):format(lit_tick, far, jump_tick, lit_tick + (BLAST - LIT) - jump_tick, from, vx, res), path
  end
  for _, a in ipairs({ 8, 10, 12, 14, 16, 18, 20 }) do
    for _, c in ipairs({ 14.4, 14.7, 15.0, 15.3, 15.6, 15.9 }) do
      dev.log(("a %2d c %.1f: %s"):format(a, c, (touch_and_back(a, c))))
    end
  end
  dev.log("## DONE")
end
