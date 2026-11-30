-- Everything the AK-47 mod puts on screen. Drawn every frame on top of the game,
-- in world space, at the game's own pixel scale.

return function(fx)
  local weapon                           -- the gun currently being drawn (set per gun in D.frame)
  local D = {}
  local cam, sw, sh, scale = nil, 960, 640, 4
  local frame = 0

  local function round(v) return math.floor(v + 0.5) end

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
  -- The result is rounded to whole screen pixels. Sprites and plain pixels both
  -- go through this, so a sprite cell and a pixel placed at whole game-pixel
  -- positions always land on exactly the same grid (flooring one and letting the
  -- renderer round the other left them a quarter of a game pixel apart).
  local function w2s(x, y)
    return math.floor((x - cam.x) * scale + sw / 2 + 0.5),
           math.floor((y - cam.y + VIEW_SHIFT_Y) * scale + sh / 2 + 0.5)
  end

  -- One game pixel (or a size x size block) centred on a world position.
  -- The pixel is snapped to the world's pixel grid, never drawn between pixels.
  local function pixel(x, y, size, r, g, b, a)
    local sx, sy = w2s(math.floor(x), math.floor(y))
    local side = size * scale
    mod.ui.rect(sx, sy, side, side, r, g, b, a or 1)
  end

  -- A cell of the mod's sheet, centred on a world position. `degrees` follows the
  -- weapon convention (negative = muzzle up, for a gun facing `face`).
  -- An unrotated cell is snapped to the pixel grid; a rotating one keeps its exact
  -- pivot so it does not wobble.
  local function cell(index, x, y, face, degrees, size)
    if (degrees or 0) % 90 == 0 then x, y = math.floor(x + 0.5), math.floor(y + 0.5) end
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
        local size = p.shrink and math.max(1, math.floor(p.size * t + 0.5)) or p.size
        pixel(p.x, p.y, size, p.r, p.g, p.b, (t < 0.3 and not p.shrink) and t / 0.3 or 1)
      elseif p.kind == "sprite" then
        misc(p.misc, p.x, p.y, p.s0 + (p.s1 - p.s0) * (1 - t), p.r, p.g, p.b, math.min(1, t * 1.6), p.angle)
      else
        cell(p.cell, p.x, p.y, 1, p.angle or 0)
      end
    end
  end

  -- Which cell shows the weapon as it is right now.
  local function body_cell(s, open)
    local spec = weapon.spec
    if spec.cell_empty and s.ammo <= 0 then return spec.cell_empty end
    if spec.cell_unpinned and not s.pinned then return spec.cell_unpinned end
    if open then return spec.cell_open end
    return spec.cell
  end

  local function draw_weapon(s, x, y, face, degrees, open)
    local spec = weapon.spec
    local size = (spec.grenade and s.blink > 0) and 1.3 or 1
    cell(body_cell(s, open), x, y, face, degrees, size)
    if spec.cell_ext then                               -- the barrel half, one cell further along
      local ox, oy = weapon.rotate(16, 0, face, degrees)
      cell(spec.cell_ext, x + ox, y + oy, face, degrees)
    end
  end

  -- A one-pixel line on the world's pixel grid.
  local function line(x0, y0, x1, y1, r, g, b, a)
    local dx, dy = x1 - x0, y1 - y0
    local steps = math.max(math.abs(dx), math.abs(dy))
    if steps < 1 then return end
    if math.abs(dy) < 0.5 then                          -- flat: one long rectangle
      local sx0, sy = w2s(math.floor(math.min(x0, x1)), math.floor(y0))
      mod.ui.rect(sx0, sy, math.floor(math.abs(dx)) * scale, scale, r, g, b, a)
      return
    end
    if math.abs(dx) < 0.5 then
      local sx, sy0 = w2s(math.floor(x0), math.floor(math.min(y0, y1)))
      mod.ui.rect(sx, sy0, scale, math.floor(math.abs(dy)) * scale, r, g, b, a)
      return
    end
    steps = math.floor(steps)
    for i = 0, steps do
      pixel(x0 + dx * i / steps, y0 + dy * i / steps, 1, r, g, b, a)
    end
  end

  -- Laser sight: an always-on thin red beam from the muzzle to the first thing
  -- in the way, with a bright dot where it lands.
  local function draw_laser(s)
    local l = s.laser
    if not l or s.mode ~= "held" or s.reload > 0 then return end
    line(l[1], l[2], l[3], l[4], 1, 0.08, 0.08, 0.75)
    local pulse = frame % 6 < 3
    pixel(l[3] - 1, l[4] - 1, 2, 1, pulse and 0.6 or 0.15, pulse and 0.5 or 0.1, 1)
  end

  local function draw_bullets(s)
    for i = 1, #s.bullets do
      local b = s.bullets[i]
      cell(3, b.x, b.y, b.face, b.angle)
    end
  end

  local function colour(index, clothing)
    local c = mod.game.player_colour(index, clothing and 1 or 0)   -- 0 = skin, 1 = clothing
    if type(c) == "table" then return c[1] or 1, c[2] or 1, c[3] or 1 end
    return 1, 1, 1
  end

  local function sign(v) return v > 0 and 1 or (v < 0 and -1 or 0) end

  -- The armed player. While the game's own body is hidden (see main.lua) the mod
  -- draws the body from assets/body.png, then the gun, then both arms as single
  -- skin-coloured pixels running from the shoulders to the hands. Everything is
  -- placed in whole pixels of the body cell, so nothing sits between pixels; only
  -- the gun itself rotates (aim, recoil, dry-fire rattle), like the game's rapiers.
  local function draw_held(s, p)
    local q = weapon.pose(p)
    local progress = weapon.reload_progress()
    local sr, sg, sb = colour(p.index, false)

    -- A pixel of the body cell (facing-right coordinates) -> world position.
    local function world(px, py)
      local x = q.face > 0 and (q.left + px + 0.5) or (q.left + 16 - px - 0.5)
      return x, q.top + py + 0.5
    end
    local function dot(px, py, r, g, b)
      local x, y = world(px, py)
      pixel(x, y, 1, r, g, b)
    end
    local function fist(px, py)                          -- 2x2, like the game's fists
      dot(px, py, sr, sg, sb); dot(px + 1, py, sr, sg, sb)
      dot(px, py + 1, sr, sg, sb); dot(px + 1, py + 1, sr, sg, sb)
    end

    -- One arm segment between two joints, one pixel step at a time. A thick
    -- segment is two pixels wide: widened sideways when it runs mostly up and
    -- down, downward when it runs mostly along.
    local function segment(x0, y0, x1, y1, thick)
      local dx, dy = math.abs(x1 - x0), math.abs(y1 - y0)
      local wide_x, wide_y = 0, 0
      if thick then if dy >= dx then wide_x = 1 else wide_y = 1 end end
      local stepx, stepy = sign(x1 - x0), sign(y1 - y0)
      local err = dx - dy
      for _ = 0, 16 do
        dot(x0, y0, sr, sg, sb)
        if thick then dot(x0 + wide_x, y0 + wide_y, sr, sg, sb) end
        if x0 == x1 and y0 == y1 then break end
        local e2 = 2 * err
        if e2 > -dy then err, x0 = err - dy, x0 + stepx end
        if e2 < dx then err, y0 = err + dx, y0 + stepy end
      end
    end

    -- An arm with a fixed upper-arm and forearm length. Built in this order:
    -- hand, shoulder, elbow, then the pixels between them. A hand target out of
    -- reach is pulled in to full extension, so an arm never stretches.
    -- elbow_down picks which way the elbow bends.
    local UPPER, FOREARM = 2, 2.5
    local function arm(shoulder_x, shoulder_y, hand_x, hand_y, elbow_down, thick)
      local dx, dy = hand_x - shoulder_x, hand_y - shoulder_y
      local dist = math.sqrt(dx * dx + dy * dy)
      local reach = UPPER + FOREARM
      if dist > reach then
        hand_x, hand_y = round(shoulder_x + dx * reach / dist), round(shoulder_y + dy * reach / dist)
        dx, dy = hand_x - shoulder_x, hand_y - shoulder_y
        dist = math.sqrt(dx * dx + dy * dy)
      end
      local elbow_x, elbow_y = shoulder_x, shoulder_y
      if dist > 0.01 then
        local along = (UPPER * UPPER - FOREARM * FOREARM + dist * dist) / (2 * dist)
        local off = math.sqrt(math.max(0, UPPER * UPPER - along * along))
        local mx, my = shoulder_x + dx * along / dist, shoulder_y + dy * along / dist
        local nx, ny = -dy / dist * off, dx / dist * off
        local ax, ay, bx2, by2 = mx + nx, my + ny, mx - nx, my - ny
        local use_a = ay > by2 or (ay == by2 and ax < bx2)        -- lower one, then the one further back
        if not elbow_down then use_a = not use_a end
        if use_a then elbow_x, elbow_y = round(ax), round(ay) else elbow_x, elbow_y = round(bx2), round(by2) end
      end
      fist(hand_x, hand_y)                               -- 1. hand
      dot(shoulder_x, shoulder_y, sr, sg, sb)            -- 2. shoulder
      dot(elbow_x, elbow_y, sr, sg, sb)                  -- 3. elbow
      segment(shoulder_x, shoulder_y, elbow_x, elbow_y, thick)   -- 4. fill between them
      segment(elbow_x, elbow_y, hand_x, hand_y, false)
      return hand_x, hand_y
    end

    -- A point on the gun, given relative to the grip in gun space -> cell pixel.
    local function on_gun(lx, ly)
      local a = math.rad(q.angle)
      return q.gx + round(lx * math.cos(a) - ly * math.sin(a)), q.gy + round(lx * math.sin(a) + ly * math.cos(a))
    end

    if q.replace and q.column then
      local bx, by = q.left + 8, q.top + 8
      local sx, sy = w2s(bx, by)
      local cr, cg, cb = colour(p.index, true)
      local opts = { scale = scale, flip = q.face < 0 }
      opts.tint = { cr, cg, cb, 1 }
      mod.ui.draw_sprite({ sheet = "akbody", index = 8 + q.column }, sx, sy, opts)
      opts.tint = { sr, sg, sb, 1 }
      mod.ui.draw_sprite({ sheet = "akbody", index = q.column }, sx, sy, opts)
      opts.tint = { 0.125, 0.125, 0.125, 1 }
      mod.ui.draw_sprite({ sheet = "akbody", index = 16 + q.column }, sx, sy, opts)
    end

    local mag_out = progress ~= nil and progress < 0.55
    local step, step_t = weapon.shell_step()
    local hinge = weapon.hinge_angle and weapon.hinge_angle() or 0
    if weapon.spec.grenade and not q.replace then
      -- Mid punch or kick the game draws the body; the grenade stays in the fist.
      draw_weapon(s, q.cx, q.cy, q.face, 0, false)
      return
    end
    if weapon.spec.cell_barrels and hinge > 0 then
      -- Broken open: the stock half stays in the hands and the barrel half is
      -- drawn rotated about the hinge.
      local spec = weapon.spec
      cell(spec.cell_open, q.cx, q.cy, q.face, q.angle)
      local hx0, hy0 = weapon.rotate(spec.hinge_x, spec.hinge_y, q.face, q.angle)
      local bx0, by0 = weapon.rotate(-spec.hinge_x, -spec.hinge_y, q.face, q.angle + hinge)
      cell(spec.cell_barrels, q.cx + hx0 + bx0, q.cy + hy0 + by0, q.face, q.angle + hinge)
    else
      draw_weapon(s, q.cx, q.cy, q.face, q.angle, mag_out and not weapon.spec.cell_barrels)
    end

    if s.flash > 0 and s.flash_x then
      local aim = s.flash_angle or 0
      local ox, oy = weapon.rotate(4, 0, q.face, aim)
      local big = weapon.spec.flash_size
      ox, oy = ox * big, oy * big
      cell(s.flash >= 2 and 4 or 5, s.flash_x + ox, s.flash_y + oy, q.face, aim, big)
    end

    -- Far arm first: sprites are drawn over plain pixels, so it ends up behind
    -- the body and gun, with its hand under the fore-end. Same build as the near arm.
    -- While the shotgun is open that hand moves to the grip instead and keeps
    -- hold of the gun (drawn later, in front) so the other hand is free to load.
    local one_hand = weapon.spec.one_hand
    local holding = step ~= nil or (one_hand and progress ~= nil)
    if one_hand and not holding then                     -- the free arm just hangs
      arm(q.sx + 1, q.sy + 1, q.sx, q.sy + 4, true, true)
    elseif not holding then
      local fx2, fy2 = on_gun(weapon.spec.fore_x, weapon.spec.fore_y)
      arm(q.sx + 1, q.sy + 1, fx2, fy2, true, true)
    end

    -- Near arm, on top of everything: normally shoulder -> grip. During a
    -- reload it acts the whole thing out: down to the hip for a magazine, up
    -- into the magazine well, across to the bolt, rack, back to the grip.
    local hx, hy = q.gx, q.gy
    local carrying = false
    if step then
      -- Shotgun: for every shell the hand goes to the hip, brings a shell up to
      -- the open breech, and pushes it home; then the gun is snapped shut.
      local hip_x, hip_y = q.sx - 3, q.hip - 1
      local breech_x, breech_y = on_gun(weapon.spec.load_x, weapon.spec.load_y)   -- where the round goes in
      local function between(ax, ay, bx2, by2, t)
        t = math.max(0, math.min(1, t))
        return round(ax + (bx2 - ax) * t), round(ay + (by2 - ay) * t)
      end
      if step == "shell" then
        if step_t < 0.3 then
          hx, hy = between(breech_x, breech_y, hip_x, hip_y, step_t / 0.3)
        elseif step_t < 0.7 then
          hx, hy = between(hip_x, hip_y, breech_x, breech_y, (step_t - 0.3) / 0.4)
          carrying = true
        elseif step_t < 0.8 then
          hx, hy = breech_x + 1, breech_y                -- push it in
        else
          hx, hy = breech_x, breech_y
        end
      elseif step == "open" then
        hx, hy = between(q.gx, q.gy, breech_x, breech_y, step_t)
      else
        hx, hy = between(breech_x, breech_y, q.gx, q.gy, step_t)
      end
    elseif progress then
      local hip_x, hip_y = q.sx - 3, q.hip - 1
      local well_x, well_y = on_gun(weapon.spec.well_x, weapon.spec.well_y)
      local bolt_x, bolt_y = on_gun(weapon.spec.bolt_x, weapon.spec.bolt_y)
      local function between(ax, ay, bx2, by2, t)
        t = math.max(0, math.min(1, t))
        return round(ax + (bx2 - ax) * t), round(ay + (by2 - ay) * t)
      end
      if progress < 0.10 then                            -- gun tips up first
      elseif progress < 0.30 then
        hx, hy = between(q.gx, q.gy, hip_x, hip_y, (progress - 0.10) / 0.20)
      elseif progress < 0.52 then                        -- bring the magazine up
        hx, hy = between(hip_x, hip_y, well_x, well_y, (progress - 0.30) / 0.22)
        carrying = true
      elseif progress < 0.58 then                        -- slap it in
        hx, hy = well_x, well_y - 1
      elseif progress < 0.78 then
        hx, hy = between(well_x, well_y - 1, bolt_x, bolt_y, (progress - 0.58) / 0.20)
      elseif progress < 0.88 then                        -- rack the bolt back
        hx, hy = bolt_x - 2, bolt_y
      else
        hx, hy = between(bolt_x, bolt_y, q.gx, q.gy, (progress - 0.88) / 0.12)
      end
    end
    -- The shoulder sits one row below the top of the shirt and two pixels in
    -- from the chest, so shirt shows between the head and the arm.
    mod.ui.flush()
    if holding then arm(q.sx + 1, q.sy + 1, q.gx, q.gy, true, true) end   -- the hand that holds the gun
    hx, hy = arm(q.sx - 2, q.sy + 1, hx, hy, true, true)
    if carrying then
      local mx, my = world(hx, hy)
      cell(weapon.spec.cell_item, mx, my - 1.5, q.face, q.angle)
    end
  end

  -- "AK" indicator built the way the game builds its GO arrow: the white arrow
  -- sprite tinted a flat colour, a longer shaft, and black text in the game font.
  -- It sits on the screen edge nearest the gun at the gun's own height, pointing
  -- outward at it. When the gun is on screen a smaller one hovers above it.
  -- "AK" in chunky 5x7 letters, drawn as blocks so the size is exact.
  local LETTER_A = { ".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#" }
  local LETTER_K = { "#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#" }
  local LETTER_S = { ".####", "#....", "#....", ".###.", "....#", "....#", "####." }
  local LETTER_G = { ".####", "#....", "#....", "#.###", "#...#", "#...#", ".###." }
  local LETTERS = {
    A = LETTER_A, K = LETTER_K, S = LETTER_S, G = LETTER_G,
    R = { "####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#" },
    P = { "####.", "#...#", "#...#", "####.", "#....", "#....", "#...." },
    M = { "#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#" },
    N = { "#...#", "##..#", "#.#.#", "#.#.#", "#..##", "#...#", "#...#" },
    D = { "####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####." },
    E = { "#####", "#....", "#....", "####.", "#....", "#....", "#####" },
    ["1"] = { "..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###." },
    ["7"] = { "#####", "....#", "...#.", "..#..", "..#..", ".#...", ".#..." },
  }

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

  local function text_units() return #weapon.spec.label * 6 - 1 end

  local function arrow_text(x, y, height)                -- centred on x, y
    local unit = height / 7
    local label = weapon.spec.label
    local left = x - text_units() * unit / 2
    for i = 1, #label do
      local rows = LETTERS[label:sub(i, i)]
      if rows then letter(rows, left + (i - 1) * 6 * unit, y - 3.5 * unit, unit) end
    end
  end

  local function go_arrow(x, y, dir, k, r, g, b)       -- horizontal; the arrow head stays at x + 7k
    local shaft_w, shaft_h = (text_units() + 6) * k, 9 * k
    local left = x + dir * (2 * k - shaft_w)
    mod.ui.rect(math.min(left, left + dir * shaft_w), y - 4 * k, shaft_w, shaft_h, r, g, b, 1)
    mod.ui.draw_sprite({ sheet = "misc", index = MISC_ARROW }, x + dir * 7 * k, y, {
      scale_x = k * dir, scale_y = k, tint = { r, g, b, 1 },
    })
    arrow_text(left + dir * shaft_w / 2, y + k * 0.5, 7 * k)
  end

  local function down_arrow(x, y, k, r, g, b)          -- vertical, tip at x, y
    local shaft_w, shaft_h = (text_units() + 3) * k, 9 * k
    if text_units() % 2 == 1 then shaft_w = shaft_w + k end        -- keep the text on whole pixels
    mod.ui.rect(x - shaft_w / 2, y - 14 * k - shaft_h, shaft_w, shaft_h, r, g, b, 1)
    mod.ui.draw_sprite({ sheet = "misc", index = MISC_ARROW }, x, y - 8 * k, {
      scale = k, angle = 90, tint = { r, g, b, 1 },
    })
    arrow_text(x, y - 14 * k - shaft_h / 2, 7 * k)
  end

  -- Drawn at the game's own pixel size (one art pixel = one game pixel) and
  -- stepped in whole game pixels, so it matches the background's resolution.
  local function draw_indicator(s)
    local wx, wy = s.x, s.y
    if s.mode == "warning" then wx, wy = s.tx, s.ty or cam.y end
    local sx, sy = w2s(math.floor(wx), math.floor(wy))
    local r, g, b = 1, 0.55, 0
    if s.mode == "warning" and frame % 12 < 6 then r, g, b = 1, 1, 1 end
    local k = scale
    local bob = round(math.sin(frame * 0.15) * 1.4) * k
    local function grid(v) return round(v / k) * k end
    if sx < 0 or sx > sw then                          -- off screen: edge arrow at the gun's height
      local dir = sx > sw / 2 and 1 or -1
      local y = math.max(12 * k, math.min(sh - 12 * k, sy))
      go_arrow(grid(dir > 0 and (sw - 20 * k + bob) or (20 * k - bob)), grid(y), dir, k, r, g, b)
    else                                               -- on screen: hover above it
      down_arrow(grid(sx), grid(math.max(30 * k, sy - 6 * k + bob)), k, r, g, b)
    end
  end

  -- Pellets are single hot pixels with a one-pixel tail; bullets are tracers.
  local function draw_shots(s)
    for i = 1, #s.bullets do
      local b = s.bullets[i]
      if b.pellet then
        pixel(b.x - b.vx * 0.3, b.y - b.vy * 0.3, 1, 1, 0.55, 0)
        pixel(b.x, b.y, 1, 1, 1, 0.7)
      elseif b.rocket then
        cell(22, b.x, b.y, b.face, b.angle)
      else
        cell(3, b.x, b.y, b.face, b.angle)
      end
    end
  end

  function D.frame(players, weapons)
    if not D.begin() then return end
    mod.ui.begin_overlay()
    for i = 1, #weapons do
      weapon = weapons[i]
      local s = weapon.state
      if s.mode == "loose" then
        draw_weapon(s, s.x, s.y, s.face, s.angle, false)
      end
      draw_shots(s)
    end
    draw_particles()
    for i = 1, #weapons do                              -- holders last: their arms flush the batch
      weapon = weapons[i]
      local s = weapon.state
      if s.mode == "held" then
        local p = players[s.holder]
        if p and not p.dead then draw_held(s, p) end
      end
    end
    for i = 1, #weapons do
      weapon = weapons[i]
      local s = weapon.state
      draw_laser(s)
      -- No arrow over a live grenade: nobody should be told to go and get that.
      if (s.mode == "loose" and not s.fuse) or s.mode == "warning" then draw_indicator(s) end
    end
    mod.ui.end_overlay()
  end

  return D
end
