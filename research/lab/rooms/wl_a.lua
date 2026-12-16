-- WALL OF FIRE: run to the wall over the mine, jump k before the blast, three wall jumps at
-- ticks t1 < t2 < t3 after the blast: which mount the 5-tile wall, and how soon.
return function(dev)
  local A, game, things, rooms = dev.arcade, dev.game, dev.things, dev.rooms
  local CMD = game.CMD
  local R, L, J = CMD.right, CMD.left, CMD.jump
  local ID = "d2_wall"
  dev.wait_until(function() return A.state == "hub" end)
  dev.wait(20)
  A.go(ID)
  dev.wait_until(function() return A.room_id == ID and A.state == "card" end, 2000)
  dev.wait(20)
  dev.hold("jump", 2)
  dev.wait_until(function() return A.state == "ready" end, 60)
  local room = rooms[ID]
  local floor_y = room.y + 9 * 16 - 0.15
  local function col(x) return (x - room.x) / 16 end
  local tick, lit_tick, blast_tick, was_lit = 0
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
  -- when is it lit, when does it blow
  start()
  for _ = 1, 90 do
    local q, e = step(R)
    if e or blast_tick then dev.log(("running into the wall: lit on tick %s, gone on %s, %s on tick %d at col %.2f"):format(tostring(lit_tick), tostring(blast_tick), tostring(e), tick, col(q.x))) break end
  end
  local LIT = lit_tick
  local BLAST = LIT + 44
  -- the blast jump alone, per k: the height over time
  for k = 6, 13 do
    start()
    while tick < BLAST - k - 1 do step(R) end
    local top, at, line = 0, 0, {}
    for n = 1, 70 do
      local q, e = step(R + (n <= 2 and J or 0))
      local h = floor_y - q.y
      if h > top then top, at = h, tick end
      if e then line[#line + 1] = e break end
      if tick >= BLAST and tick <= BLAST + 24 and (tick - BLAST) % 3 == 0 then line[#line + 1] = ("+%d:%.0f/%.2f"):format(tick - BLAST, h, q.vy) end
      if q.grounded and n > 3 then break end
    end
    dev.log(("k %2d: top %.1f on blast+%d | %s"):format(k, top, at - BLAST, table.concat(line, " ")))
  end
  -- three wall jumps
  local function climb(k, t1, t2, t3)
    start()
    while tick < BLAST - k - 1 do step(R) end
    local press = { [BLAST - k] = true, [BLAST - k + 1] = true, [BLAST + t1] = true, [BLAST + t1 + 1] = true,
      [BLAST + t2] = true, [BLAST + t2 + 1] = true, [BLAST + t3] = true, [BLAST + t3 + 1] = true }
    local top = 0
    for _ = 1, 110 do
      local q, e = step(R + (press[tick + 1] and J or 0))
      local h = floor_y - q.y
      if h > top then top = h end
      if e then return nil, top, e end
      if q.grounded and h > 70 then return tick - BLAST, top end
      if q.grounded and tick > BLAST + 30 and h < 5 then return nil, top, "back down" end
    end
    return nil, top, "time"
  end
  dev.log("## three wall jumps at blast+t1, +t2, +t3 (right held throughout)")
  local best = {}
  for _, k in ipairs({ 7, 8, 9, 10, 11 }) do
    local found, tried, bestk = 0, 0, nil
    local hist = {}
    for t1 = 2, 20, 2 do
      for d2 = 8, 26, 2 do
        for d3 = 8, 26, 2 do
          tried = tried + 1
          local m, top = climb(k, t1, t1 + d2, t1 + d2 + d3)
          if m then
            found = found + 1
            hist[m] = (hist[m] or 0) + 1
            if not bestk or m < bestk.m then bestk = { m = m, t1 = t1, t2 = t1 + d2, t3 = t1 + d2 + d3, top = top } end
          end
        end
      end
    end
    local keys = {}
    for m in pairs(hist) do keys[#keys + 1] = m end
    table.sort(keys)
    local parts = {}
    for _, m in ipairs(keys) do parts[#parts + 1] = ("%d:%d"):format(m, hist[m]) end
    dev.log(("k %2d: %d of %d mount; fastest on blast+%s (t %s %s %s, top %s) | mount tick:count %s"):format(k, found, tried,
      bestk and bestk.m or "-", bestk and bestk.t1 or "-", bestk and bestk.t2 or "-", bestk and bestk.t3 or "-", bestk and ("%.1f"):format(bestk.top) or "-", table.concat(parts, " ")))
    best[k] = bestk
  end
  -- a comfortable one to teach: which (t1, t2, t3) have every neighbour (+-2 in each) mounting too, k 9
  dev.log("## k 9: timings whose neighbours (2 ticks either way in each press) all mount")
  local ok = {}
  local function key(a, b, c) return a * 10000 + b * 100 + c end
  for t1 = 2, 20, 2 do for d2 = 8, 26, 2 do for d3 = 8, 26, 2 do
    local m = climb(9, t1, t1 + d2, t1 + d2 + d3)
    if m then ok[key(t1, d2, d3)] = m end
  end end end
  local shown = 0
  for t1 = 4, 18, 2 do for d2 = 10, 24, 2 do for d3 = 10, 24, 2 do
    local all = true
    for a = -2, 2, 2 do for b = -2, 2, 2 do for c = -2, 2, 2 do
      if not ok[key(t1 + a, d2 + b, d3 + c)] then all = false end
    end end end
    if all and shown < 30 then shown = shown + 1 dev.log(("   t1 %d, then %d, then %d later: mounts on blast+%d"):format(t1, d2, d3, ok[key(t1, d2, d3)])) end
  end end end
  dev.log("## DONE")
end
