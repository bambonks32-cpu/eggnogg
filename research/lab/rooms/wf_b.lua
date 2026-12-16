-- WATER FOUR, the errand: touch the mine at a run, jump back for the egg over the tile left
-- of it while the fuse burns, come down on the mine and jump again at once.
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
  local room = rooms[ID]
  local floor_y = room.y + 9 * 16 - 0.15
  local MINE = 15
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
  local function eggs() local s = "" for i, e in ipairs(things.eggs) do s = s .. (e.alive and "o" or ".") end return s end

  local function errand(j, a, second)
    start()
    for _ = 1, 60 do
      local q, e = step(R)
      if e then return "ended early " .. e end
      if lit_tick then break end
    end
    for _ = 1, j do local _, e = step(L) if e then return "dead braking" end end
    local from = col(game.player(0).x)
    local far, top, land
    far, top = 99, 0
    for k = 1, 60 do
      local mask = (k <= a) and L or R
      if k <= 2 then mask = mask + J end
      local q, e = step(mask)
      if col(q.x) < far then far = col(q.x) end
      local h = floor_y - q.y
      if h > top then top = h end
      if e then return ("j %d a %2d: from %.2f, %s in the air at col %.2f h %.1f (tick %d, blast-%d) eggs %s"):format(j, a, from, e, col(q.x), h, tick, lit_tick + 44 - tick, eggs()) end
      if q.grounded and k > 3 then land = k break end
    end
    local q = game.player(0)
    local head = ("j %d a %2d: from %.2f far %.2f top %.1f, lands col %.2f vx %+.2f on tick %d (blast-%d) eggs %s"):format(j, a, from, far, top, col(q.x), q.vx, tick, lit_tick + 44 - tick, eggs())
    if not second then return head end
    -- the second jump, on the tick after the landing, right held
    local top2 = 0
    for k = 1, 130 do
      local mask = R + (k <= 2 and J or 0)
      local q2, e = step(mask)
      local h = floor_y - q2.y
      if h > top2 then top2 = h end
      if e then return head .. (" | then %s at col %.2f h %.1f (air %d) top %.1f eggs %s"):format(e, col(q2.x), h, k, top2, eggs()) end
      if q2.grounded and k > 3 then return head .. (" | then lands col %.2f on tick %d top %.1f eggs %s"):format(col(q2.x), tick, top2, eggs()) end
    end
    return head .. " | then still in the air"
  end
  dev.log("## touch (tick 26), brake j ticks with left, jump with left for a air ticks, then right")
  for j = 0, 4 do
    for a = 2, 30, 2 do
      dev.log(errand(j, a, true))
    end
  end
  dev.log("## DONE")
end
