-- What the mod puts into a room: eggs to pop and the cup that ends a run.
-- They exist only in the mod (the game knows nothing of them); a room's text
-- file says where they are with marker letters (tools/arcade/rooms/*.txt):
--
--   o   an egg: pops when the player's body touches it
--   g   the cup: touching it ends the run, once every egg is popped
--
-- Every popped egg sends a few drops flying to the cup, which fills up as they
-- land. That is only the picture: the cup counts as full from the tick the
-- last egg pops, so the clock never waits for a drop.

return function(draw, fx, art)
  local T = { eggs = {}, left = 0, total = 0, goal = nil }

  local EGG_HALF_W, EGG_HALF_H = 4, 5
  local DROPS_PER_EGG = 3

  function T.reset(room)
    T.eggs, T.goal = {}, nil
    local marks = room.marks
    for i, m in ipairs(marks.o or {}) do
      T.eggs[i] = { x = m[1] + 8, y = m[2] + 8, alive = true, phase = (i * 37) % 60 }
    end
    T.total = #T.eggs
    T.left = T.total
    local g = marks.g and marks.g[1]
    if g then
      -- the cup stands in its cell, its foot sunk into the floor like a player's
      T.goal = { x = g[1] + 8, y = g[2] + 12, open = T.total == 0, landed = 0, wanted = T.total * DROPS_PER_EGG, bump = 0, full_at = nil }
    end
  end

  -- The player's body as a box (measured: research/tech/verified_iframes.md).
  local function body(p)
    local half = p.sword and 6 or 4
    local top = p.y - 9
    if p.state == 3 then top = (p.sprite == 11) and p.y + 1 or p.y - 3 end      -- sliding / ducking
    return p.x - half, top, p.x + half, p.y + 7
  end

  local function pop(e, p, quiet)
    e.alive = false
    T.left = T.left - 1
    if quiet then return end
    local away = (p.vx or 0) * 0.35
    fx.ring(e.x, e.y, 3, 13, 10)
    fx.burst(e.x, e.y, 8, { speed_lo = 0.7, speed_hi = 2.2, up = 0.9, life_lo = 12, life_hi = 24 })
    fx.chunk("arcade", art.shell_top, e.x, e.y - 2, { vx = away - 0.7, vy = -2.2, spin = -9, life = 34 })
    fx.chunk("arcade", art.shell_bottom, e.x, e.y + 2, { vx = away + 0.8, vy = -1.4, spin = 7, life = 34 })
    fx.shake(1)
    local g = T.goal
    if g then
      for i = 1, DROPS_PER_EGG do
        fx.drop(e.x, e.y, g.x, g.y - 3, 18 + i * 5, function()
          g.landed = g.landed + 1
          g.bump = 6
          fx.burst(g.x, g.y - 4, 2, { speed_lo = 0.4, speed_hi = 1.0, up = 0.9, life_lo = 8, life_hi = 14, size = 1 })
          if g.landed >= g.wanted then
            g.full_at = T.clock
            fx.ring(g.x, g.y, 4, 18, 14)
            fx.burst(g.x, g.y - 5, 10, { speed_lo = 0.5, speed_hi = 1.6, up = 1.2, life_lo = 14, life_hi = 26, arc_from = math.pi, arc_to = math.pi * 2 })
            if T.on_full then T.on_full(g) end
          end
        end)
      end
    end
    if T.on_pop then T.on_pop(T.total - T.left, T.total, e) end
  end

  -- One tick. Returns true on the tick the run is complete. `quiet`: count
  -- only, show nothing (a tape is being played under the cover).
  function T.update(p, quiet)
    local l, t, r, b = body(p)
    for i = 1, #T.eggs do
      local e = T.eggs[i]
      if e.alive and e.x + EGG_HALF_W >= l and e.x - EGG_HALF_W <= r and e.y + EGG_HALF_H >= t and e.y - EGG_HALF_H <= b then
        pop(e, p, quiet)
      end
    end
    local g = T.goal
    if g then
      if T.left == 0 then g.open = true end
      return g.open and g.x + 6 >= l and g.x - 6 <= r and g.y + 4 >= t and g.y - 8 <= b
    end
    return T.total > 0 and T.left == 0
  end

  -- What decides play, to keep and to put back (the search for developer runs
  -- goes back to moments in the middle of a run).
  function T.save()
    local s = { left = T.left, open = T.goal and T.goal.open }
    for i, e in ipairs(T.eggs) do s[i] = e.alive end
    return s
  end

  function T.load(s)
    for i, e in ipairs(T.eggs) do e.alive = s[i] end
    T.left = s.left
    if T.goal then T.goal.open = s.open end
  end

  -- The run was won: the cup is emptied in one go.
  function T.splash()
    local g = T.goal
    if not g then return end
    g.drunk = true
    fx.burst(g.x, g.y - 5, 22, { speed_lo = 0.8, speed_hi = 3.0, up = 1.6, life_lo = 18, life_hi = 36, arc_from = math.pi * 1.1, arc_to = math.pi * 1.9 })
    fx.ring(g.x, g.y - 2, 4, 24, 16)
  end

  -- Once per tick, also while the game is held still.
  function T.tick(clock)
    T.clock = clock
    local g = T.goal
    if not g then return end
    if g.bump > 0 then g.bump = g.bump - 1 end
    local full = not g.drunk and (g.wanted == 0 or g.landed >= g.wanted)
    if full and clock % 9 == 0 then
      -- bubbles rise from a full cup
      fx.spark(g.x + fx.range(-4, 4), g.y - 5, { vx = fx.range(-0.1, 0.1), vy = fx.range(-0.5, -0.25), life = math.floor(fx.range(16, 30)), size = 1, gravity = -0.004, drag = 1 })
    end
  end

  function T.draw(clock)
    for i = 1, #T.eggs do
      local e = T.eggs[i]
      if e.alive then
        local bob = math.floor(math.sin((clock + e.phase) / 64 * math.pi * 2) * 1.6 + 0.5)
        draw.sprite("arcade", art.egg, e.x, e.y + bob)
        local twinkle = (clock + e.phase * 3) % 140
        if twinkle < 8 then draw.pixel(e.x - 2 + (twinkle < 4 and 0 or 1), e.y + bob - 3, 1, 1, 1, 1, 1) end
      end
    end
    local g = T.goal
    if g then
      local share = g.wanted == 0 and 1 or g.landed / g.wanted
      local cell = art.cup_empty
      if g.drunk then cell = art.cup_empty
      elseif share >= 1 then cell = art.cup_full
      elseif share >= 0.5 then cell = art.cup_high
      elseif share > 0 then cell = art.cup_low end
      draw.sprite("arcade", cell, g.x, g.y - (g.bump > 3 and 1 or 0))       -- a drop landing makes it hop a pixel
      if cell == art.cup_full then
        local t = (clock % 96)
        if t < 10 then draw.sprite("misc", 36, g.x - 5 + (clock % 192 < 96 and 0 or 9), g.y - 6, { a = math.sin(t / 10 * math.pi) }) end
      end
    end
  end

  return T
end
