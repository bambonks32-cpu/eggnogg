-- Drawing for lib/basketball.lua: court lines, hoops (pole, backboard, rim,
-- a net on springs), the ball (spin, squash, shadow, speed trail), the
-- players' arms on the ball, the shot meter, step pips, words in the world and
-- banners on the screen, and the controls card at tip-off.
-- Everything at the game's own pixel size, flat colours, no outlines but the
-- dark edge the game's own text has.

return function(h)       -- h: helpers from lib/draw.lua (pixel, w2s, colour, screen, frame, sprite)
  local C = {}
  local pixel, colour = h.pixel, h.colour
  local native_target = 11

  -- A 3x5 pixel font for every word the court says.
  local GLYPHS = {
    A = "010101111101101", B = "110101110101110", C = "011100100100011", D = "110101101101110",
    E = "111100110100111", F = "111100110100100", G = "011100101101011", H = "101101111101101",
    I = "111010010010111", J = "001001001101010", K = "101101110101101", L = "100100100100111",
    M = "101111111101101", N = "110101101101101", O = "010101101101010", P = "110101110100100",
    Q = "010101101110011", R = "110101110101101", S = "011100010001110", T = "111010010010010",
    U = "101101101101111", V = "101101101101010", W = "101101111111101", X = "101101010101101",
    Y = "101101010010010", Z = "111001010100111",
    ["0"] = "111101101101111", ["1"] = "010110010010111", ["2"] = "110001010100111", ["3"] = "110001010001110",
    ["4"] = "101101111001001", ["5"] = "111100110001110", ["6"] = "011100111101111", ["7"] = "111001010010010",
    ["8"] = "111101111101111", ["9"] = "111101111001110",
    ["!"] = "010010010000010", ["+"] = "000010111010000", ["-"] = "000000111000000", [":"] = "000010000010000",
    ["."] = "000000000000010", ["/"] = "001001010100100", ["?"] = "110001010000010", ["'"] = "010010000000000",
  }
  local function text_width(text) return #text * 4 - 1 end

  -- Screen-space text: `unit` screen pixels per font pixel, centred on x.
  local function screen_text(text, x, y, unit, r, g, b, a)
    local left = math.floor(x - text_width(text) * unit / 2 + 0.5)
    for pass = 1, 2 do
      for i = 1, #text do
        local glyph = GLYPHS[text:sub(i, i)]
        if glyph then
          for row = 0, 4 do
            for col = 0, 2 do
              if glyph:sub(row * 3 + col + 1, row * 3 + col + 1) == "1" then
                local px, py = left + ((i - 1) * 4 + col) * unit, y + row * unit
                if pass == 1 then                          -- a dark edge under every letter
                  mod.ui.rect(px - unit / 2, py - unit / 2, unit * 2, unit * 2, 0.05, 0.03, 0.08, (a or 1) * 0.85)
                else
                  mod.ui.rect(px, py, unit, unit, r, g, b, a or 1)
                end
              end
            end
          end
        end
      end
    end
  end

  -- World-space text, one font pixel per game pixel, centred on x.
  local function world_text(text, x, y, r, g, b, a)
    local sx, sy = h.w2s(x, y)
    screen_text(text, sx, sy, h.scale(), r, g, b, a)
  end

  local function ease_back(t)
    t = math.max(0, math.min(1, t))
    local c = 1.9
    return 1 + (c + 1) * (t - 1) ^ 3 + c * (t - 1) ^ 2
  end

  local function line(x0, y0, x1, y1, size, r, g, b, a)
    local steps = math.max(1, math.floor(math.max(math.abs(x1 - x0), math.abs(y1 - y0)) + 0.5))
    for i = 0, steps do
      local t = i / steps
      pixel(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, size, r, g, b, a)
    end
  end

  -- ------------------------------------------------------------ the court
  local function draw_lines(s, K)
    local c = s.court
    local y = c.floor
    for k = 1, 2 do
      local hp = s.hoops[k]
      local r, g, b = colour(hp.attacker, true)
      -- the painted key: baseline to free-throw line, in the colour of whoever shoots here
      local base = hp.side < 0 and c.inner_l or c.inner_r
      local ft = hp.cx - hp.side * K.FREE_THROW
      local x0, x1 = math.min(base, ft), math.max(base, ft)
      for x = x0, x1 - 1 do pixel(x, y, 1, r, g, b, 0.38) end
      for x = x0, x1 - 1, 2 do pixel(x, y + 1, 1, r, g, b, 0.18) end
      -- the free-throw line and the three-point line: bright ticks
      for dy = 0, 2 do pixel(ft, y + dy, 1, 1, 1, 1, dy == 0 and 0.9 or 0.45) end
      local three = hp.cx - hp.side * K.THREE
      for dy = 0, 2 do
        pixel(three, y + dy, 1, 1, 1, 1, dy == 0 and 0.9 or 0.45)
        pixel(three - hp.side, y + dy, 1, 1, 1, 1, dy == 0 and 0.5 or 0.2)
      end
    end
    for dy = 0, 2 do pixel(c.mid, y + dy, 1, 1, 1, 1, dy == 0 and 0.9 or 0.45) end
    for _, dx in ipairs({ -22, 22 }) do pixel(c.mid + dx, y, 1, 1, 1, 1, 0.6) end
  end

  local function draw_hoop(s, hp, K)
    local frame = h.frame()
    local face = hp.cx + hp.side * K.BOARD_GAP
    local shake = math.floor(math.sin(frame * 1.7) * hp.shake * 0.25 + 0.5)
    local top, bottom = hp.y - K.BOARD_UP, hp.y + K.BOARD_DOWN
    local floor = s.court.floor
    local r, g, b = colour(hp.attacker, true)
    -- pole and arm (behind)
    local pole = face + hp.side * 13
    for y = top + 6, floor - 1 do
      pixel(pole - 1, y, 1, 0.42, 0.42, 0.5)
      pixel(pole, y, 1, 0.6, 0.6, 0.68)
      pixel(pole + 1, y, 1, 0.3, 0.3, 0.38)
    end
    for y = floor - 6, floor - 1 do                     -- padding in the shooter's colour
      for x = pole - 2, pole + 2 do pixel(x, y, 1, r * (x == pole - 2 and 0.7 or 1), g * (x == pole - 2 and 0.7 or 1), b * (x == pole - 2 and 0.7 or 1)) end
    end
    for x = math.min(pole, face), math.max(pole, face) do
      pixel(x, top + 8, 1, 0.6, 0.6, 0.68)
      pixel(x, top + 9, 1, 0.35, 0.35, 0.42)
    end
    -- backboard, seen edge on: a white slab with a dark back edge
    for y = top, bottom do
      local bx = face + shake
      pixel(bx, y, 1, 0.95, 0.95, 1)
      pixel(bx + hp.side, y, 1, 0.75, 0.76, 0.84)
      pixel(bx + hp.side * 2, y, 1, 0.38, 0.38, 0.46)
      if y >= hp.y - 14 and y <= hp.y - 2 then pixel(bx - hp.side, y, 1, r, g, b, 0.9) end   -- the target square
    end
    -- rim: from the board out to the front, bending on a dunk, wobbling on a hit
    local glow = hp.glow / 40
    local front_x = hp.cx - hp.side * K.RIM_HALF
    for i = 0, K.RIM_HALF * 2 + 1 do
      local x = face - hp.side * i
      local t = i / (K.RIM_HALF * 2 + 1)
      local y = hp.y + (hp.wob + hp.bend) * t
      pixel(x, y - 1, 1, 1, 0.55 + 0.4 * glow, 0.2 + 0.7 * glow)
      pixel(x, y, 1, 0.78, 0.28, 0.06)
    end
    pixel(front_x - hp.side, hp.y - 1 + hp.wob + hp.bend, 1, 1, 0.7, 0.4)
    -- net: strings and the diamond mesh between them
    local knots = {}
    for _, n in ipairs(hp.net) do knots[n.k * 10 + n.j] = n end
    for k = 0, 4 do
      local tx = face - hp.side * (1 + k / 4 * (K.RIM_HALF * 2))
      local prev_x, prev_y = tx, hp.y + (hp.wob + hp.bend) * (1 - k / 4)
      for j = 1, 4 do
        local n = knots[k * 10 + j]
        if n then
          line(prev_x, prev_y, n.x, n.y, 1, 1, 1, 1, 0.8 - j * 0.1)
          prev_x, prev_y = n.x, n.y
          local m = knots[(k + 1) * 10 + j + 1]
          if m and k < 4 then line(n.x, n.y, m.x, m.y, 1, 0.85, 0.85, 0.9, 0.35) end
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
    -- shadow on the floor
    local w = math.max(1, math.floor(5 - height / 14))
    local a = math.max(0.08, 0.42 - height / 220)
    for x = -w, w do pixel(b.x + x, floor, 1, 0, 0, 0, a * (1 - math.abs(x) / (w + 1))) end
    -- speed trail
    for i = #b.trail, 2, -1 do
      local t = b.trail[i]
      pixel(t[1], t[2], 2, 1, 0.5, 0.15, 0.22 * (1 - i / 7))
    end
    local sq = b.squash
    h.sprite("ball", 0, b.x, b.y + sq * 1.2, b.spin % 360, 1 + sq * 0.35, 1 - sq * 0.3)
  end

  -- Arms on the ball, a swiping arm, the meter, the step pips, hints.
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
          local tx = b.x - (b.x - sx) * 0.2
          local ty = b.y + (s.hs.mode == "windup" and 3 or 0)
          line(sx, sy, tx, ty, 1, sr, sg, sb, 1)
          if s.hs.mode == "windup" then line(sx - face * 2, sy, tx - face * 2, ty, 1, sr * 0.8, sg * 0.8, sb * 0.8, 1) end
        end
        if s.swipe[i] > 0 then
          local out = s.swipe[i] > 6 and (12 - s.swipe[i]) / 6 or s.swipe[i] / 6
          local hx, hy = p.x + face * (2 + 7 * out), p.y - 9 - (1 - out) * 3
          line(sx, sy, hx, hy, 1, sr, sg, sb, 1)
          pixel(hx - 0.5, hy - 0.5, 2, sr, sg, sb, 1)
          if s.swipe[i] > 4 and s.swipe[i] < 10 then       -- a whoosh behind the hand
            for k = 1, 3 do pixel(hx - face * k * 2, hy + k, 1, 1, 1, 1, 0.5 - k * 0.12) end
          end
        end
        if s.holder == i and s.hs and s.hs.mode == "windup" then
          -- the meter: fill from the bottom; green band = perfect
          local x = p.x - face * 9
          local y0, height = p.y - 3, 18
          local m = s.hs.meter
          local in_band = math.abs(m - K.SWEET) <= K.SWEET_HALF
          for y = 0, height + 1 do pixel(x, y0 - y, 3, 0.06, 0.05, 0.1, 0.75) end
          local fill = math.floor(m * height + 0.5)
          for y = 1, fill do
            local t = y / height
            local r, g, b = 1, 1 - t * 0.55, 1 - t * 0.9
            if in_band then r, g, b = 0.45, 1, 0.45 end
            pixel(x + 1, y0 - y, 1, r, g, b, 1)
          end
          local lo, hi = math.floor((K.SWEET - K.SWEET_HALF) * height + 0.5), math.floor((K.SWEET + K.SWEET_HALF) * height + 0.5)
          for y = lo, hi do pixel(x + 2, y0 - y, 1, 0.3, 1, 0.4, 0.9) end
          pixel(x, y0 - lo, 1, 0.3, 1, 0.4, 0.9)
          pixel(x, y0 - hi, 1, 0.3, 1, 0.4, 0.9)
        end
        if s.holder == i and s.hs and s.hs.mode ~= "dribble" and not s.ft and s.hs.dist > 2 then
          -- steps taken without a dribble: two pips, red on the last one
          local steps = s.hs.dist / 13
          for k = 1, 2 do
            local on = steps >= k - 0.5
            local warn = steps >= 1.5 and frame % 10 < 5
            local r, g, b = 0.35, 0.35, 0.4
            if on then r, g, b = 1, 1, 1 end
            if on and warn then r, g, b = 1, 0.25, 0.2 end
            pixel(p.x - 3 + (k - 1) * 4, p.y - 24, 2, r, g, b, 1)
          end
          if s.possessions <= 6 then world_text("HOLD " .. (s.keys[i] or "R") .. " TO DRIBBLE", p.x, p.y - 32, 1, 1, 1, 0.9) end
        end
      end
    end
    -- At the line: which free throw this is.
    if s.ft and s.ft.phase == "shoot" and players[s.ft.shooter] then
      local p = players[s.ft.shooter]
      local n = s.ft.total - s.ft.left + 1
      world_text("FREE THROW " .. n .. "/" .. s.ft.total, p.x, p.y - 34, 1, 0.85, 0.3, 1)
    end
    -- An arrow over the hoop the ball carrier shoots at.
    if s.holder ~= nil and s.target[s.holder] and not s.ft then
      local hp = s.target[s.holder]
      local r, g, b = colour(s.holder, true)
      local bob = math.floor(math.sin(frame * 0.15) * 1.5 + 0.5)
      local ax, ay = hp.cx, hp.y - K.BOARD_UP - 8 + bob
      for k = 0, 3 do
        for x = -k, k do pixel(ax + x, ay - 3 + (3 - k), 1, r, g, b, 0.9) end
      end
    end
  end

  -- ------------------------------------------------------------ words
  local function draw_words(s)
    local sw, sh = h.screen()
    local unit = math.max(2, math.floor(h.scale() + 0.5))
    for _, pu in ipairs(s.popups) do
      local a = pu.t < 40 and 1 or math.max(0, 1 - (pu.t - 40) / 20)
      world_text(pu.text, pu.x, pu.y - pu.t * 0.25, pu.r, pu.g, pu.b, a)
    end
    for k, bn in ipairs(s.banners) do
      local grow = ease_back(bn.t / 10)
      local a = bn.t < 85 and 1 or math.max(0, 1 - (bn.t - 85) / 25)
      local u = math.max(1, math.floor(unit * (bn.big and 2 or 1.4) * grow + 0.5))
      local jitter = bn.t < 12 and math.floor(math.sin(bn.t * 3) * 3) or 0
      local y = math.floor(sh * 0.3) + (k - 1) * u * 8
      screen_text(bn.text, sw / 2 + jitter, y, u, bn.r, bn.g, bn.b, a)
      if bn.sub then screen_text(bn.sub, sw / 2, y + u * 6 + unit, unit, 1, 1, 1, a * 0.9) end
    end
    if s.hint_ticks > 0 then                              -- the controls card at tip-off
      local a = math.min(1, s.hint_ticks / 60)
      local y = unit * 4                                  -- at the top: the game's score is at the bottom
      mod.ui.rect(0, y - unit * 3, sw, unit * 30, 0.04, 0.03, 0.08, 0.72 * a)
      local lines = {
        "TOUCH THE BALL TO GRAB IT",
        "HOLD ATTACK: SHOOT   LET GO IN THE GREEN",
        "HOLD " .. (s.keys[0] or "R") .. " / " .. (s.keys[1] or "/") .. ": DRIBBLE   ATTACK: STEAL",
        "JUMP + ATTACK AT THE RIM: DUNK",
        "FIRST TO " .. tostring(native_target or 11),
      }
      for i, text in ipairs(lines) do screen_text(text, sw / 2, y + (i - 1) * unit * 6, unit, 1, 1, 1, a) end
    end
  end

  function C.draw(s, players, K, target)
    if not s or not s.active then return end
    native_target = target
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
