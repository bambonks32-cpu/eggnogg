-- Juice: particles, rings, screen shake, flashes. Everything here is drawn by
-- the mod on top of the game and never touches the game's own state, so it
-- cannot change how a run plays out.
--
-- Time is counted in game ticks (60 per second). fx.tick() runs once per tick
-- even while the game itself is held still, so effects keep moving through a
-- freeze frame.

return function(draw)
  local F = { shake_x = 0, shake_y = 0 }

  local parts, rings, texts = {}, {}, {}
  local shake, flash, flash_len = 0, 0, 1
  local seed = 1

  -- The mod's own random numbers: effects must not draw from the game's stream.
  local function rnd()
    seed = (seed * 1103515245 + 12345) % 2147483648
    return seed / 2147483648
  end
  local function range(a, b) return a + (b - a) * rnd() end
  F.rnd, F.range = rnd, range

  function F.clear()
    parts, rings, texts = {}, {}, {}
    shake, flash, F.shake_x, F.shake_y = 0, 0, 0, 0
  end

  -- One particle: a small square that flies, falls and shrinks away.
  -- o: vx, vy, life (ticks), size (world pixels), gravity, drag, grey (0..1), fade
  function F.spark(x, y, o)
    parts[#parts + 1] = {
      x = x, y = y, vx = o.vx or 0, vy = o.vy or 0, age = 0, life = o.life or 20,
      size = o.size or 1, gravity = o.gravity or 0.12, drag = o.drag or 0.96, grey = o.grey or 1,
    }
  end

  -- `count` particles thrown outward from a point.
  -- o: speed (lo, hi), life (lo, hi), size, gravity, up (extra upward speed), arc (from, to in radians)
  function F.burst(x, y, count, o)
    o = o or {}
    local s0, s1 = o.speed_lo or 0.6, o.speed_hi or 2.2
    local l0, l1 = o.life_lo or 14, o.life_hi or 28
    local a0, a1 = o.arc_from or 0, o.arc_to or math.pi * 2
    for i = 1, count do
      local angle, speed = range(a0, a1), range(s0, s1)
      F.spark(x + range(-1, 1), y + range(-1, 1), {
        vx = math.cos(angle) * speed, vy = math.sin(angle) * speed - (o.up or 0),
        life = math.floor(range(l0, l1)), size = o.size or (rnd() < 0.3 and 2 or 1),
        gravity = o.gravity, drag = o.drag, grey = o.grey or (rnd() < 0.25 and 0.7 or 1),
      })
    end
  end

  -- A ring that grows from r0 to r1 world pixels and thins out.
  function F.ring(x, y, r0, r1, life, grey)
    rings[#rings + 1] = { x = x, y = y, r0 = r0, r1 = r1, age = 0, life = life or 12, grey = grey or 1 }
  end

  -- A short text that rises from a world position and fades.
  function F.text(x, y, text, o)
    o = o or {}
    texts[#texts + 1] = { x = x, y = y, text = text, age = 0, life = o.life or 40, size = o.size or 2, rise = o.rise or 0.35 }
  end

  function F.shake(amount) if amount > shake then shake = amount end end
  function F.flash(strength, ticks) flash, flash_len = strength, ticks or 8 end

  function F.tick()
    local k = 1
    for i = 1, #parts do
      local p = parts[i]
      p.age = p.age + 1
      if p.age < p.life then
        p.vy = p.vy + p.gravity
        p.vx, p.vy = p.vx * p.drag, p.vy * p.drag
        p.x, p.y = p.x + p.vx, p.y + p.vy
        parts[k] = p
        k = k + 1
      end
    end
    for i = k, #parts do parts[i] = nil end
    k = 1
    for i = 1, #rings do
      local r = rings[i]
      r.age = r.age + 1
      if r.age < r.life then rings[k] = r k = k + 1 end
    end
    for i = k, #rings do rings[i] = nil end
    k = 1
    for i = 1, #texts do
      local t = texts[i]
      t.age = t.age + 1
      t.y = t.y - t.rise
      if t.age < t.life then texts[k] = t k = k + 1 end
    end
    for i = k, #texts do texts[i] = nil end
    if shake > 0.05 then
      F.shake_x, F.shake_y = math.floor(range(-shake, shake) + 0.5), math.floor(range(-shake, shake) + 0.5)
      shake = shake * 0.82
    else
      shake, F.shake_x, F.shake_y = 0, 0, 0
    end
    if flash > 0 then flash = flash - 1 / flash_len end
  end

  -- A ring drawn as world pixels (no scaled sprite: every pixel stays on the grid).
  local function draw_ring(x, y, radius, thick, grey, alpha)
    local steps = math.max(8, math.floor(radius * 5))
    local seen = {}
    for i = 0, steps - 1 do
      local a = i / steps * math.pi * 2
      local px, py = math.floor(x + math.cos(a) * radius), math.floor(y + math.sin(a) * radius)
      local key = px * 4096 + py
      if not seen[key] then
        seen[key] = true
        draw.pixel(px, py, thick, grey, grey, grey, alpha)
      end
    end
  end

  -- World-space effects (call between draw.begin and the HUD).
  function F.draw()
    for i = 1, #rings do
      local r = rings[i]
      local t = r.age / r.life
      local ease = 1 - (1 - t) * (1 - t)
      draw_ring(r.x, r.y, r.r0 + (r.r1 - r.r0) * ease, t < 0.5 and 2 or 1, r.grey, t < 0.7 and 1 or (1 - t) / 0.3)
    end
    for i = 1, #parts do
      local p = parts[i]
      local left = 1 - p.age / p.life
      local size = (p.size > 1 and left < 0.35) and 1 or p.size
      draw.pixel(p.x, p.y, size, p.grey, p.grey, p.grey, left < 0.25 and left * 4 or 1)
    end
    for i = 1, #texts do
      local t = texts[i]
      local sx, sy = draw.w2s(t.x, t.y)
      local left = 1 - t.age / t.life
      draw.label(t.text, sx, sy, t.size, 1, 1, 1, left < 0.3 and left / 0.3 or 1, 0.5)
    end
  end

  -- Screen-space effects (after everything else).
  function F.draw_screen()
    if flash > 0 then
      local w, h = draw.screen()
      draw.box(0, 0, w, h, 1, 1, 1, math.min(1, flash))
    end
  end

  return F
end
