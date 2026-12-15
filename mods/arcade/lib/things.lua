-- What the mod puts into a room: eggs to pop and the cup that ends a run.
-- They exist only in the mod (the game knows nothing of them); a room's text
-- file says where they are with marker letters (tools/arcade/rooms/*.txt):
--
--   o   an egg: pops when the player's body touches it
--   g   the cup: touching it ends the run, once every egg is popped

return function(draw, fx)
  local T = { eggs = {}, left = 0, total = 0, goal = nil }

  local EGG_HALF_W, EGG_HALF_H = 4, 5

  function T.reset(room)
    T.eggs, T.goal = {}, nil
    local marks = room.marks
    for i, m in ipairs(marks.o or {}) do
      T.eggs[i] = { x = m[1] + 8, y = m[2] + 8, alive = true, phase = (i * 37) % 60, popped_at = nil }
    end
    T.total = #T.eggs
    T.left = T.total
    local g = marks.g and marks.g[1]
    if g then T.goal = { x = g[1] + 8, y = g[2] + 8, open = T.total == 0, opened_at = nil } end
  end

  -- The player's body as a box (measured: research/tech/verified_iframes.md).
  local function body(p)
    local half = p.sword and 6 or 4
    local top = p.y - 9
    if p.state == 3 then top = (p.sprite == 11) and p.y + 1 or p.y - 3 end      -- sliding / ducking
    return p.x - half, top, p.x + half, p.y + 7
  end

  -- One tick. Returns true on the tick the run is complete.
  function T.update(p, tick)
    local l, t, r, b = body(p)
    for i = 1, #T.eggs do
      local e = T.eggs[i]
      if e.alive and e.x + EGG_HALF_W >= l and e.x - EGG_HALF_W <= r and e.y + EGG_HALF_H >= t and e.y - EGG_HALF_H <= b then
        e.alive, e.popped_at = false, tick
        T.left = T.left - 1
        fx.ring(e.x, e.y, 3, 12, 10)
        fx.burst(e.x, e.y, 9, { speed_lo = 0.8, speed_hi = 2.4, up = 0.8, life_lo = 14, life_hi = 26 })
        fx.shake(1)
        if T.on_pop then T.on_pop(T.total - T.left, T.total, e) end
      end
    end
    local g = T.goal
    if g then
      if T.left == 0 and not g.open then
        g.open, g.opened_at = true, tick
        fx.ring(g.x, g.y, 4, 20, 16)
      end
      if g.open and g.x + 6 >= l and g.x - 6 <= r and g.y + 8 >= t and g.y - 6 <= b then return true end
      return false
    end
    return T.total > 0 and T.left == 0
  end

  function T.draw(clock)
    for i = 1, #T.eggs do
      local e = T.eggs[i]
      if e.alive then
        local bob = math.floor(math.sin((clock + e.phase) / 60 * math.pi * 2) * 1.5 + 0.5)
        draw.sprite("misc", 26, e.x, e.y + bob)
      end
    end
    local g = T.goal
    if g then
      local lit = g.open and 1 or 0.35
      draw.sprite("misc", 32, g.x, g.y, { r = lit, g = lit, b = lit })
    end
  end

  return T
end
