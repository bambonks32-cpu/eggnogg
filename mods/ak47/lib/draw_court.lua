-- Drawing for lib/basketball.lua: court lines, hoops (pole, backboard, rim,
-- a net on springs), the ball (spin, squash, shadow, speed trail), the
-- players' arms on the ball, the shot meter, step pips, a few words.
-- Everything at the game's own pixel size, in flat colours. Kept cheap: shapes
-- are whole rectangles and words use the game's own font (a draw call each),
-- since every call costs frame time.

return function(h)       -- h: helpers from lib/draw.lua (pixel, rect, w2s, colour, screen, scale, frame, sprite)
  local C = {}
  local pixel, rect, colour = h.pixel, h.rect, h.colour

  -- Words in the game's own 8x8 font, centred on x, with a dark drop shadow.
  local function words(text, x, y, size, r, g, b, a)
    local w = #text * 8 * size
    local left = math.floor(x - w / 2 + 0.5)
    mod.ui.text_at(text, left + size, y + size, size, 0.05, 0.03, 0.08, (a or 1) * 0.85)
    mod.ui.text_at(text, left, y, size, r, g, b, a or 1)
  end

  local function ease_back(t)
    t = math.max(0, math.min(1, t))
    local c = 1.9
    return 1 + (c + 1) * (t - 1) ^ 3 + c * (t - 1) ^ 2
  end

  local function line(x0, y0, x1, y1, r, g, b, a)
    local steps = math.max(1, math.floor(math.max(math.abs(x1 - x0), math.abs(y1 - y0)) + 0.5))
    for i = 0, steps do
      local t = i / steps
      pixel(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, 1, r, g, b, a)
    end
  end

  -- ------------------------------------------------------------ the court
  local function draw_lines(s, K)
    local c = s.court
    local y = c.floor
    for k = 1, 2 do
      local hp = s.hoops[k]
      local r, g, b = colour(hp.attacker, true)
      local base = hp.side < 0 and c.inner_l or c.inner_r
      local ft = hp.cx - hp.side * K.FREE_THROW
      local x0, x1 = math.min(base, ft), math.max(base, ft)
      rect(x0, y, x1 - x0, 1, r, g, b, 0.38)                    -- the painted key
      rect(ft, y, 1, 3, 1, 1, 1, 0.75)                            -- free-throw line
      rect(hp.cx - hp.side * K.THREE, y, 1, 3, 1, 1, 1, 0.75)     -- three-point line
    end
    rect(c.mid, y, 1, 3, 1, 1, 1, 0.75)
  end

  local function draw_hoop(s, hp, K)
    local frame = h.frame()
    local face = hp.cx + hp.side * K.BOARD_GAP
    local shake = math.floor(math.sin(frame * 1.7) * hp.shake * 0.25 + 0.5)
    local top, bottom = hp.y - K.BOARD_UP, hp.y + K.BOARD_DOWN
    local floor = s.court.floor
    local r, g, b = colour(hp.attacker, true)
    -- pole, padding in the shooter's colour, arm
    local pole = face + hp.side * 13
    rect(pole - 1, top + 6, 1, floor - top - 6, 0.42, 0.42, 0.5)
    rect(pole, top + 6, 1, floor - top - 6, 0.6, 0.6, 0.68)
    rect(pole + 1, top + 6, 1, floor - top - 6, 0.3, 0.3, 0.38)
    rect(pole - 2, floor - 6, 5, 6, r, g, b)
    rect(pole - 2, floor - 6, 1, 6, r * 0.7, g * 0.7, b * 0.7)
    local ax = math.min(pole, face)
    rect(ax, top + 8, math.abs(pole - face) + 1, 1, 0.6, 0.6, 0.68)
    rect(ax, top + 9, math.abs(pole - face) + 1, 1, 0.35, 0.35, 0.42)
    -- backboard, seen edge on, with the target square in the shooter's colour
    local bx = face + shake
    rect(bx, top, 1, bottom - top + 1, 0.95, 0.95, 1)
    rect(bx + hp.side, top, 1, bottom - top + 1, 0.75, 0.76, 0.84)
    rect(bx + hp.side * 2, top, 1, bottom - top + 1, 0.38, 0.38, 0.46)
    rect(bx - hp.side, hp.y - 14, 1, 13, r, g, b, 0.9)
    -- rim: bends on a dunk, wobbles on a hit, glows on a make
    local glow = hp.glow / 40
    for i = 0, K.RIM_HALF * 2 + 1 do
      local x = face - hp.side * i
      local yy = hp.y + (hp.wob + hp.bend) * (i / (K.RIM_HALF * 2 + 1))
      pixel(x, yy - 1, 1, 1, 0.55 + 0.4 * glow, 0.2 + 0.7 * glow)
      pixel(x, yy, 1, 0.78, 0.28, 0.06)
    end
    -- net: strings, and a mesh between every other row of knots
    local knots = {}
    for _, n in ipairs(hp.net) do knots[n.k * 10 + n.j] = n end
    for k = 0, 4 do
      local px = face - hp.side * (1 + k / 4 * (K.RIM_HALF * 2))
      local py = hp.y + (hp.wob + hp.bend) * (1 - k / 4)
      for j = 1, 4 do
        local n = knots[k * 10 + j]
        if n then
          line(px, py, n.x, n.y, 1, 1, 1, 0.8 - j * 0.1)
          px, py = n.x, n.y
          local m = knots[(k + 1) * 10 + j + 1]
          if m and k < 4 and j % 2 == 1 then line(n.x, n.y, m.x, m.y, 0.85, 0.85, 0.9, 0.35) end
        end
      end
    end
  end

  -- ------------------------------------------------------------ the ball
  local function draw_ball(s, K)
    local b = s.ball
    if b.hidden then return end
    local floor = s.court.floor
    local height = math.max(0, floor - (b.y + K.R))
    local w = math.max(1, math.floor(5 - height / 14))
    local a = math.max(0.08, 0.42 - height / 220)
    rect(b.x - w, floor, w * 2 + 1, 1, 0, 0, 0, a * 0.7)          -- shadow
    rect(b.x - w + 2, floor, math.max(1, w * 2 - 3), 1, 0, 0, 0, a * 0.5)
    for i = #b.trail, 2, -1 do                                     -- speed trail
      local t = b.trail[i]
      pixel(t[1], t[2], 2, 1, 0.5, 0.15, 0.22 * (1 - i / 7))
    end
    local sq = b.squash
    h.sprite("ball", 0, b.x, b.y + sq * 1.2, b.spin % 360, 1 + sq * 0.35, 1 - sq * 0.3)
  end

  -- Arms on the ball, a swiping arm, the meter, the step pips, free-throw dots.
  local function draw_players(s, players, K)
    local frame = h.frame()
    for i = 0, 1 do
      local p = players[i]
      if p and not p.dead then
        local face = p.facing ~= 0 and p.facing or 1
        local sr, sg, sb = colour(i, false)
        local sx, sy = p.x + face, p.y - 10
        if s.holder == i and s.hs then
          local b = s.ball
          local ty = b.y + (s.hs.mode == "windup" and 3 or 0)
          line(sx, sy, b.x - (b.x - sx) * 0.2, ty, sr, sg, sb, 1)
        end
        if s.swipe[i] > 0 then
          local out = s.swipe[i] > 6 and (12 - s.swipe[i]) / 6 or s.swipe[i] / 6
          local hx, hy = p.x + face * (2 + 7 * out), p.y - 9 - (1 - out) * 3
          line(sx, sy, hx, hy, sr, sg, sb, 1)
          pixel(hx - 0.5, hy - 0.5, 2, sr, sg, sb, 1)
        end
        if s.holder == i and s.hs and s.hs.mode == "windup" then
          -- the meter: fills from the bottom; let go in the green band
          local x = p.x - face * 9
          local y0, height = p.y - 3, 18
          local m = s.hs.meter
          local in_band = math.abs(m - K.SWEET) <= K.SWEET_HALF
          rect(x - 1, y0 - height - 1, 3, height + 2, 0.06, 0.05, 0.1, 0.75)
          local fill = math.floor(m * height + 0.5)
          if fill > 0 then
            if in_band then rect(x, y0 - fill, 1, fill, 0.45, 1, 0.45)
            else rect(x, y0 - fill, 1, fill, 1, 0.9 - m * 0.4, 0.5 - m * 0.4) end
          end
          local lo, hi = math.floor((K.SWEET - K.SWEET_HALF) * height + 0.5), math.floor((K.SWEET + K.SWEET_HALF) * height + 0.5)
          rect(x + 1, y0 - hi, 1, hi - lo + 1, 0.3, 1, 0.4, 0.9)
        end
        if s.holder == i and s.hs and s.hs.mode ~= "dribble" and not s.ft and s.hs.dist > 2 then
          -- steps without a dribble: two pips, red on the last one
          local steps = s.hs.dist / 13
          for k = 1, 2 do
            local on = steps >= k - 0.5
            local r, g, b = 0.35, 0.35, 0.4
            if on then r, g, b = 1, 1, 1 end
            if on and steps >= 1.5 and frame % 10 < 5 then r, g, b = 1, 0.25, 0.2 end
            rect(p.x - 3 + (k - 1) * 4, p.y - 24, 2, 2, r, g, b)
          end
        end
      end
    end
    -- At the line: one dot per free throw, lit once taken.
    if s.ft and s.ft.phase ~= "setup" and players[s.ft.shooter] then
      local p = players[s.ft.shooter]
      local taken = s.ft.total - s.ft.left
      for k = 1, s.ft.total do
        local x = p.x - (s.ft.total - 1) * 2 + (k - 1) * 4
        if k <= taken then rect(x - 1, p.y - 26, 2, 2, 1, 0.85, 0.3) else rect(x - 1, p.y - 26, 2, 2, 0.4, 0.38, 0.3) end
      end
    end
    -- An arrow over the hoop the ball carrier shoots at.
    if s.holder ~= nil and s.target[s.holder] and not s.ft then
      local hp = s.target[s.holder]
      local r, g, b = colour(s.holder, true)
      local bob = math.floor(math.sin(frame * 0.15) * 1.5 + 0.5)
      local ax, ay = hp.cx, hp.y - K.BOARD_UP - 8 + bob
      for k = 0, 3 do rect(ax - k, ay - k, k * 2 + 1, 1, r, g, b, 0.9) end
    end
  end

  -- ------------------------------------------------------------ words
  local function draw_words(s)
    local sw, sh = h.screen()
    local unit = math.max(1, math.floor(h.scale() / 2 + 0.5))
    for _, pu in ipairs(s.popups) do
      local a = pu.t < 40 and 1 or math.max(0, 1 - (pu.t - 40) / 20)
      local x, y = h.w2s(pu.x, pu.y - pu.t * 0.25)
      words(pu.text, x, y, unit, pu.r, pu.g, pu.b, a)
    end
    local bn = s.banners[#s.banners]                     -- only the newest one
    if bn then
      local grow = ease_back(bn.t / 10)
      local a = bn.t < 70 and 1 or math.max(0, 1 - (bn.t - 70) / 25)
      local size = math.max(1, math.floor(unit * (bn.big and 2 or 1.5) * grow + 0.5))
      local jitter = bn.t < 12 and math.floor(math.sin(bn.t * 3) * 3) or 0
      words(bn.text, sw / 2 + jitter, math.floor(sh * 0.22), size, bn.r, bn.g, bn.b, a)
    end
    if s.hint_ticks > 0 then                              -- one line at tip-off
      local a = math.min(1, s.hint_ticks / 60)
      local text = "TAP " .. (s.keys[0] or "L") .. "/" .. (s.keys[1] or "/") .. " DRIBBLE  HOLD ATTACK SHOOT"
      local size = math.max(1, math.min(unit, math.floor(sw * 0.8 / (#text * 8))))
      words(text, sw / 2, size * 10, size, 1, 1, 1, a)
    end
  end

  function C.draw(s, players, K)
    if not s or not s.active then return end
    draw_lines(s, K)
    draw_ball(s, K)                                       -- behind the net
    for k = 1, 2 do draw_hoop(s, s.hoops[k], K) end
    draw_players(s, players, K)
  end

  function C.draw_top(s)
    if not s or not s.active then return end
    draw_words(s)
  end

  return C
end
