-- Everything the AK-47 mod puts on screen. Drawn every frame on top of the game,
-- in world space, at the game's own pixel scale.

return function(weapon, fx)
  local D = {}
  local cam, sw, sh, scale = nil, 960, 640, 4
  local frame = 0

  -- Built-in white primitives from the game's misc sheet.
  local MISC_ARROW = 15

  function D.begin()
    cam = mod.game.camera()
    sw, sh = mod.ui.screen_size()
    if not cam or not cam.w or cam.w <= 0 then return false end
    scale = sw / cam.w
    frame = frame + 1
    return true
  end

  -- World -> screen. The game draws the world 5.5 pixels below where the raw
  -- camera position suggests (measured against a standing player's sprite).
  local VIEW_SHIFT_Y = 5.5
  local function w2s(x, y)
    return (x - cam.x) * scale + sw / 2, (y - cam.y + VIEW_SHIFT_Y) * scale + sh / 2
  end

  -- One game pixel (or a size x size block) centred on a world position.
  local function pixel(x, y, size, r, g, b, a)
    local sx, sy = w2s(x, y)
    local side = size * scale
    mod.ui.rect(math.floor(sx - side / 2), math.floor(sy - side / 2), side, side, r, g, b, a or 1)
  end

  -- A cell of the mod's sheet, centred on a world position. `degrees` follows the
  -- weapon convention (negative = muzzle up, for a gun facing `face`).
  local function cell(index, x, y, face, degrees, size)
    local sx, sy = w2s(x, y)
    mod.ui.draw_sprite({ sheet = "ak", index = index }, sx, sy, {
      scale = scale * (size or 1), flip = face < 0,      -- mirror with flip; a negative scale turns it upside down
      angle = (degrees or 0) * (face < 0 and -1 or 1),   -- screen angles turn clockwise
    })
  end

  local function misc(index, x, y, size, r, g, b, a, degrees)
    local sx, sy = w2s(x, y)
    mod.ui.draw_sprite({ sheet = "misc", index = index }, sx, sy, {
      scale = scale * size, angle = degrees or 0, tint = { r, g, b, a or 1 },
    })
  end

  local function draw_particles()
    for i = 1, #fx.list do
      local p = fx.list[i]
      local t = p.life / p.max
      if p.kind == "pixel" then
        pixel(p.x, p.y, p.size, p.r, p.g, p.b, t < 0.3 and t / 0.3 or 1)
      elseif p.kind == "sprite" then
        misc(p.misc, p.x, p.y, p.s0 + (p.s1 - p.s0) * (1 - t), p.r, p.g, p.b, math.min(1, t * 1.6), p.angle)
      else
        cell(p.cell, p.x, p.y, 1, p.angle or 0)
      end
    end
  end

  local function draw_bullets(s)
    for i = 1, #s.bullets do
      local b = s.bullets[i]
      cell(3, b.x, b.y, b.face, b.angle)
    end
  end

  local function skin_colour(index)
    local c = mod.game.player_colour(index, 0)   -- 0 = skin, 1 = clothing
    if type(c) == "table" then return c[1] or 1, c[2] or 1, c[3] or 1 end
    return 1, 1, 1
  end

  -- The gun in a player's hands: both hands are drawn in the player's skin
  -- colour, and the front hand acts out the reload.
  local function draw_held(s, p)
    local cx, cy, angle = weapon.held_centre(p)
    local progress = weapon.reload_progress()
    local size = 1 + s.pop * 0.5
    local mag_out = progress ~= nil and progress < 0.55
    cell(mag_out and 1 or 0, cx, cy, s.face, angle, size)

    if s.flash > 0 and s.flash_x then
      local aim = s.aim * 45
      local ox, oy = weapon.rotate(4, 0, s.face, aim)
      cell(s.flash >= 2 and 4 or 5, s.flash_x + ox, s.flash_y + oy, s.face, aim)
    end

    local r, g, b = skin_colour(p.index)
    local function hand(lx, ly)
      local ox, oy = weapon.rotate(lx, ly, s.face, angle)
      pixel(cx + ox, cy + oy, 1, r, g, b)
      return cx + ox, cy + oy
    end
    hand(-3.5, 0.5)                                    -- rear hand on the grip
    if progress == nil then
      hand(1.5, 0.5)                                   -- front hand under the handguard
    elseif progress < 0.3 then                         -- reach down for a fresh magazine
      local t = progress / 0.3
      hand(1.5 - 3 * t, 0.5 + 6 * t)
    elseif progress < 0.55 then                        -- bring it up into the gun
      local t = (progress - 0.3) / 0.25
      local hx, hy = hand(-1.5 + 1 * t, 6.5 - 4 * t)
      cell(2, hx + s.face * 0.5, hy - 1, s.face, angle)
    elseif progress < 0.85 then                        -- reach for the bolt
      local t = (progress - 0.55) / 0.3
      hand(-0.5 + 1 * t, 2.5 - 4 * t)
    else                                               -- rack it and return
      local t = (progress - 0.85) / 0.15
      hand(0.5 - 2 * (1 - t), -1.5 + 2 * t)
    end
  end

  -- "AK" indicator built the way the game builds its GO arrow: the white arrow
  -- sprite tinted a flat colour, a longer shaft, and black text in the game font.
  -- It sits on the screen edge nearest the gun at the gun's own height, pointing
  -- outward at it. When the gun is on screen a smaller one hovers above it.
  -- "AK" in chunky 5x7 letters, drawn as blocks so the size is exact.
  local LETTER_A = { ".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#" }
  local LETTER_K = { "#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#" }

  local function letter(rows, x, y, unit)
    for row = 1, 7 do
      local line = rows[row]
      for col = 1, 5 do
        if line:sub(col, col) == "#" then
          mod.ui.rect(x + (col - 1) * unit, y + (row - 1) * unit, unit, unit, 0, 0, 0, 1)
        end
      end
    end
  end

  local function arrow_text(x, y, height)                -- centred on x, y
    local unit = height / 7
    letter(LETTER_A, x - 5.5 * unit, y - 3.5 * unit, unit)
    letter(LETTER_K, x + 0.5 * unit, y - 3.5 * unit, unit)
  end

  local function go_arrow(x, y, dir, k, r, g, b)       -- horizontal, centred on x, y
    local left = x - dir * 15 * k
    local shaft_w, shaft_h = 17 * k, 9 * k
    mod.ui.rect(math.min(left, left + dir * shaft_w), y - shaft_h / 2, shaft_w, shaft_h, r, g, b, 1)
    mod.ui.draw_sprite({ sheet = "misc", index = MISC_ARROW }, x + dir * 7 * k, y, {
      scale_x = k * dir, scale_y = k, tint = { r, g, b, 1 },
    })
    arrow_text(left + dir * 8 * k, y, 6.5 * k)
  end

  local function down_arrow(x, y, k, r, g, b)          -- vertical, tip at x, y
    local shaft_w, shaft_h = 15 * k, 9 * k
    mod.ui.rect(x - shaft_w / 2, y - 14 * k - shaft_h, shaft_w, shaft_h + 2, r, g, b, 1)
    mod.ui.draw_sprite({ sheet = "misc", index = MISC_ARROW }, x, y - 8 * k, {
      scale = k, angle = 90, tint = { r, g, b, 1 },
    })
    arrow_text(x, y - 14 * k - shaft_h / 2, 6.5 * k)
  end

  local function draw_indicator(s)
    local wx, wy = s.x, s.y
    if s.mode == "warning" then wx, wy = s.tx, s.ty or cam.y end
    local sx, sy = w2s(wx, wy)
    local r, g, b = 1, 0.55, 0
    if s.mode == "warning" and frame % 12 < 6 then r, g, b = 1, 1, 1 end
    local bob = math.sin(frame * 0.2) * 4
    if sx < 0 or sx > sw then                          -- off screen: edge arrow at the gun's height
      local dir = sx > sw / 2 and 1 or -1
      local y = math.max(50, math.min(sh - 50, sy))
      go_arrow(dir > 0 and (sw - 62 + bob) or (62 - bob), y, dir, 2.8, r, g, b)
    else                                               -- on screen: hover above it
      down_arrow(sx, math.max(70, sy - 22 + bob), 2, r, g, b)
    end
  end

  function D.frame(players)
    local s = weapon.state
    if not s or not D.begin() then return end
    mod.ui.begin_overlay()
    if s.mode == "loose" then
      cell(0, s.x, s.y, s.face, s.angle)
    elseif s.mode == "held" then
      local p = players[s.holder]
      if p and not p.dead then
        draw_held(s, p)
      end
    end
    draw_bullets(s)
    draw_particles()
    if s.mode == "loose" or s.mode == "warning" then draw_indicator(s) end
    mod.ui.end_overlay()
  end

  return D
end
