-- Particles and one-shot effects. Purely visual: nothing here affects the match.
--
-- The look copies the game: single square pixels with gravity, plus the game's
-- own white primitives (ring, sparkle, smoke puff) tinted and scaled.

local fx = { list = {}, shake_scale = 1, flash_level = 0 }

-- A white flash over the whole screen (0..1), fading over a few frames.
function fx.flash(amount)
  fx.flash_level = math.max(fx.flash_level, amount)
end

local MISC_SQUARE, MISC_SPARKLE, MISC_RING, MISC_PUFF, MISC_GLINT = 11, 10, 12, 25, 36

local function rnd(a, b) return a + math.random() * (b - a) end

local function add(p)
  if #fx.list < 1200 then fx.list[#fx.list + 1] = p end
  return p
end

-- A single square pixel that falls and bounces.
function fx.pixel(x, y, vx, vy, life, r, g, b, opts)
  opts = opts or {}
  return add({
    kind = "pixel", x = x, y = y, vx = vx, vy = vy, life = life, max = life,
    r = r, g = g, b = b, size = opts.size or 1, gravity = opts.gravity or 0.12,
    bounce = opts.bounce or 0, drag = opts.drag or 1, on_bounce = opts.on_bounce, shrink = opts.shrink,
  })
end

-- A built-in white sprite that grows or shrinks and fades.
function fx.sprite(misc, x, y, life, scale_from, scale_to, r, g, b, opts)
  opts = opts or {}
  return add({
    kind = "sprite", misc = misc, x = x, y = y, vx = opts.vx or 0, vy = opts.vy or 0,
    life = life, max = life, s0 = scale_from, s1 = scale_to, r = r, g = g, b = b,
    gravity = 0, drag = opts.drag or 1, spin = opts.spin or 0, angle = opts.angle or 0,
  })
end

-- One of the mod's own sheet cells (magazine, casing) tumbling under gravity.
function fx.debris(cell, x, y, vx, vy, life, opts)
  opts = opts or {}
  return add({
    kind = "debris", cell = cell, x = x, y = y, vx = vx, vy = vy, life = life, max = life,
    gravity = 0.15, bounce = opts.bounce or 0.4, drag = 1, spin = opts.spin or 12,
    angle = 0, flip = opts.flip, on_bounce = opts.on_bounce,
  })
end

function fx.burst(x, y, count, speed, life, r, g, b, opts)
  opts = opts or {}
  local from, to = opts.from or 0, opts.to or math.pi * 2
  for _ = 1, count do
    local a, s = rnd(from, to), rnd(speed * 0.3, speed)
    fx.pixel(x, y, math.cos(a) * s, math.sin(a) * s, life + math.random(0, life),
      r, g, b, { gravity = opts.gravity, bounce = opts.bounce, size = opts.size, drag = opts.drag })
  end
end

function fx.ring(x, y, r, g, b, size)
  fx.sprite(MISC_RING, x, y, 12, 0.2, size or 1.6, r, g, b)
end

function fx.sparkle(x, y, r, g, b)
  fx.sprite(MISC_SPARKLE, x, y, 10, 1.4, 0.2, r, g, b, { spin = 9 })
end

function fx.glint(x, y)
  fx.sprite(MISC_GLINT, x, y, 14, 0.3, 1.1, 1, 1, 1)
end

function fx.smoke(x, y, count)
  for _ = 1, count or 1 do
    fx.sprite(MISC_PUFF, x + rnd(-2, 2), y + rnd(-2, 2), 22 + math.random(0, 10), 0.18, 0.5,
      0.8, 0.8, 0.8, { vx = rnd(-0.25, 0.25), vy = rnd(-0.45, -0.1), drag = 0.94, spin = rnd(-3, 3) })
  end
end

function fx.dust(x, y, count)
  for _ = 1, count do
    fx.pixel(x + rnd(-3, 3), y, rnd(-0.9, 0.9), rnd(-0.9, -0.1), 14 + math.random(0, 12),
      0.75, 0.75, 0.75, { gravity = 0.04, drag = 0.93 })
  end
end

-- Advance one gameplay tick. is_solid(x, y) is the game's own collision query.
function fx.update(is_solid)
  local list, keep = fx.list, 0
  for i = 1, #list do
    local p = list[i]
    p.life = p.life - 1
    if p.life > 0 then
      p.vy = p.vy + p.gravity
      p.vx, p.vy = p.vx * p.drag, p.vy * p.drag
      local nx, ny = p.x + p.vx, p.y + p.vy
      if p.bounce and p.bounce > 0 and p.kind ~= "sprite" then
        if is_solid(nx, p.y) then p.vx, nx = -p.vx * p.bounce, p.x end
        if is_solid(nx, ny) then
          if math.abs(p.vy) > 0.6 and p.on_bounce then p.on_bounce(p) end
          p.vy, ny = -p.vy * p.bounce, p.y
          p.vx = p.vx * 0.7
          if p.spin then p.spin = p.spin * 0.5 end
          if math.abs(p.vy) < 0.25 then
            p.vy, p.vx, p.gravity, p.spin = 0, 0, 0, 0
            if p.angle then p.angle = math.floor(p.angle / 90 + 0.5) * 90 end
            nx, ny = math.floor(nx + 0.5), math.floor(ny + 0.5)
          end
        end
      end
      p.x, p.y = nx, ny
      if p.spin then p.angle = (p.angle or 0) + p.spin end
      keep = keep + 1
      list[keep] = p
    end
  end
  for i = keep + 1, #list do list[i] = nil end
end

function fx.clear() fx.list, fx.flash_level = {}, 0 end

return fx
