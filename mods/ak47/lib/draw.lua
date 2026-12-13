-- Everything the AK-47 mod puts on screen. Drawn every frame on top of the game,
-- in world space, at the game's own pixel scale.

return function(fx, world)
  local rotate = world.rotate
  local weapon                           -- the gun currently being drawn (set per gun in D.frame)
  local D = {}
  local cam, sw, sh, scale = nil, 960, 640, 4
  local half_w, half_h = 120, 80             -- half the view in world pixels, plus a margin
  local frame = 0

  local function round(v) return math.floor(v + 0.5) end

  -- Built-in white primitives from the game's misc sheet.
  local MISC_ARROW = 15

  -- Sprites are drawn by global id. Yule hands each sheet a base id when it packs
  -- its atlas (and again on every rebuild), so the bases are looked up once a
  -- frame here: drawing by sheet name instead makes Yule search for the sheet by
  -- name on every single draw.
  local SHEET_NAMES = { "misc", "ak", "akbody", "tank", "bike", "ball" }
  local base = {}
  local by_name = mod.ui.sheet_base == nil         -- an older Yule: fall back to names
  local DESC = { sheet = "", index = 0 }
  local function refresh_bases()
    if by_name then return end
    for i = 1, #SHEET_NAMES do
      local name = SHEET_NAMES[i]
      local id = mod.ui.sheet_base(name)
      base[name] = (id and id >= 0) and id or false
    end
  end
  -- One options table for every draw: Yule reads it before draw_sprite returns.
  -- Every field is set each time so nothing carries over from the last draw.
  local OPTS = { scale_x = 1, scale_y = 1, angle = 0, flip = false, r = 1, g = 1, b = 1, a = 1 }
  local function sprite(sheet, index, sx, sy, kx, ky, angle, flip, r, g, b, a)
    local o = OPTS
    o.scale_x, o.scale_y, o.angle, o.flip = kx, ky, angle or 0, flip or false
    o.r, o.g, o.b, o.a = r or 1, g or 1, b or 1, a or 1
    if by_name then
      DESC.sheet, DESC.index = sheet, index
      mod.ui.draw_sprite(DESC, sx, sy, o)
      return
    end
    local first = base[sheet]
    if first then mod.ui.draw_sprite(first + index, sx, sy, o) end   -- (false: not packed yet)
  end

  function D.begin()
    cam = mod.game.camera()
    sw, sh = mod.ui.screen_size()
    if not cam or not cam.w or cam.w <= 0 then return false end
    refresh_bases()
    scale = sw / cam.w
    half_w, half_h = sw / scale / 2 + 24, sh / scale / 2 + 24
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
    local k = scale * (size or 1)
    -- Mirror with flip (a negative scale turns it upside down); screen angles
    -- turn clockwise.
    sprite("ak", index, sx, sy, k, k, (degrees or 0) * (face < 0 and -1 or 1), face < 0)
  end

  local function misc(index, x, y, size, r, g, b, a, degrees)
    local sx, sy = w2s(x, y)
    sprite("misc", index, sx, sy, scale * size, scale * size, degrees, false, r, g, b, a)
  end

  local function draw_particles()
    local list, cx, cy = fx.list, cam.x, cam.y
    for i = 1, #list do
      local p = list[i]
      local t = p.life / p.max
      if math.abs(p.x - cx) > half_w or math.abs(p.y - cy) > half_h then
        -- off screen
      elseif p.kind == "pixel" then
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
    if spec.cell_unpinned and not s.pinned then return spec.cell_unpinned end
    if open then return spec.cell_open end
    return spec.cell
  end

  local function draw_weapon(s, x, y, face, degrees, open)
    local spec = weapon.spec
    if spec.rocket and s.ammo > 0 then                  -- loaded: the rocket sticks out of the muzzle
      local ox, oy = rotate(spec.rocket_x, spec.rocket_y, face, degrees)
      cell(spec.cell_item, x + ox, y + oy, face, degrees)
    end
    cell(body_cell(s, open), x, y, face, degrees)      -- (drawn over the rocket's tail)
    if spec.cell_ext then                               -- the barrel half, one cell further along
      local ox, oy = rotate(16, 0, face, degrees)
      cell(spec.cell_ext, x + ox, y + oy, face, degrees)
    end
    if spec.grenade and s.fuse then                     -- live: a light on the fuse head, flaring on each tick
      local ox, oy = rotate(-0.5, -1.5, face, degrees)
      local hot = s.blink > 0
      mod.ui.flush()
      pixel(x + ox, y + oy, 1, 1, hot and 1 or 0.55, hot and 0.45 or 0.05, 1)
    end
  end

  -- Every world pixel from one corner to the other, in one call.
  local function block(x0, y0, x1, y1, r, g, b, a)
    x0, y0, x1, y1 = math.floor(x0), math.floor(y0), math.floor(x1), math.floor(y1)
    local sx, sy = w2s(math.min(x0, x1), math.min(y0, y1))
    mod.ui.rect(sx, sy, (math.abs(x1 - x0) + 1) * scale, (math.abs(y1 - y0) + 1) * scale, r, g, b, a or 1)
  end

  -- A one-pixel line on the world's pixel grid, ends included. Pixels sharing
  -- a row (a shallow line) or a column (a steep one) go in one call.
  local function line(x0, y0, x1, y1, r, g, b, a)
    local dx, dy = x1 - x0, y1 - y0
    local steps = math.floor(math.max(math.abs(dx), math.abs(dy)) + 0.5)
    if steps < 1 then block(x0, y0, x0, y0, r, g, b, a) return end
    local flat = math.abs(dx) >= math.abs(dy)
    local ax, ay = math.floor(x0), math.floor(y0)       -- the run so far: first and last pixel
    local px, py = ax, ay
    for i = 1, steps do
      local x, y = math.floor(x0 + dx * i / steps), math.floor(y0 + dy * i / steps)
      if (flat and y ~= ay) or (not flat and x ~= ax) then
        block(ax, ay, px, py, r, g, b, a)
        ax, ay = x, y
      end
      px, py = x, y
    end
    block(ax, ay, px, py, r, g, b, a)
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

  local colour, sign = world.player_colour, world.sign

  local function between(ax, ay, bx, by, t)
    t = math.max(0, math.min(1, t))
    return round(ax + (bx - ax) * t), round(ay + (by - ay) * t)
  end

  -- The mod's own body for a player: three tinted masks from assets/body.png.
  local function draw_body(p, q)
    local bx, by = q.left + 8, q.top + 8
    local sx, sy = w2s(bx, by)
    local sr, sg, sb = colour(p.index, false)
    local cr, cg, cb = colour(p.index, true)
    local flip = q.face < 0
    sprite("akbody", 16 + q.column, sx, sy, scale, scale, 0, flip, cr, cg, cb)              -- clothes
    sprite("akbody", q.column, sx, sy, scale, scale, 0, flip, sr, sg, sb)                   -- skin
    sprite("akbody", 32 + q.column, sx, sy, scale, scale, 0, flip, 0.125, 0.125, 0.125)     -- outline
  end

  -- Arm drawing for one posed player. Everything is in whole pixels of the 16x16
  -- body cell (facing-right coordinates, mirrored for facing left).
  local function painter(p, q)
    local P = {}
    local sr, sg, sb = colour(p.index, false)
    local spec = weapon.spec

    function P.world(px, py)
      local x = q.face > 0 and (q.left + px + 0.5) or (q.left + 16 - px - 0.5)
      return x, q.top + py + 0.5
    end
    local function dot(px, py)
      local x, y = P.world(px, py)
      pixel(x, y, 1, sr, sg, sb)
    end
    local function fist(px, py)                          -- 2x2, like the game's fists
      dot(px, py); dot(px + 1, py); dot(px, py + 1); dot(px + 1, py + 1)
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
      for _ = 0, 24 do
        dot(x0, y0)
        if thick then dot(x0 + wide_x, y0 + wide_y) end
        if x0 == x1 and y0 == y1 then break end
        local e2 = 2 * err
        if e2 > -dy then err, x0 = err - dy, x0 + stepx end
        if e2 < dx then err, y0 = err + dx, y0 + stepy end
      end
    end

    -- An arm with a fixed upper-arm and forearm length: the hand, then the
    -- pixels from shoulder to elbow to hand. A hand target out of
    -- reach is pulled in to full extension, so an arm never stretches.
    -- elbow_down picks which way the elbow bends.
    function P.arm(shoulder_x, shoulder_y, hand_x, hand_y, elbow_down, upper, forearm)
      upper, forearm = upper or spec.arm_upper or 2, forearm or spec.arm_fore or 2.5
      local dx, dy = hand_x - shoulder_x, hand_y - shoulder_y
      local dist = math.sqrt(dx * dx + dy * dy)
      local reach = upper + forearm
      if dist > reach then
        hand_x, hand_y = round(shoulder_x + dx * reach / dist), round(shoulder_y + dy * reach / dist)
        dx, dy = hand_x - shoulder_x, hand_y - shoulder_y
        dist = math.sqrt(dx * dx + dy * dy)
      end
      local elbow_x, elbow_y = shoulder_x, shoulder_y
      if dist > 0.01 then
        local along = (upper * upper - forearm * forearm + dist * dist) / (2 * dist)
        local off = math.sqrt(math.max(0, upper * upper - along * along))
        local mx, my = shoulder_x + dx * along / dist, shoulder_y + dy * along / dist
        local nx, ny = -dy / dist * off, dx / dist * off
        local ax, ay, bx2, by2 = mx + nx, my + ny, mx - nx, my - ny
        local use_a = ay > by2 or (ay == by2 and ax < bx2)        -- lower one, then the one further back
        if not elbow_down then use_a = not use_a end
        if use_a then elbow_x, elbow_y = round(ax), round(ay) else elbow_x, elbow_y = round(bx2), round(by2) end
      end
      fist(hand_x, hand_y)
      segment(shoulder_x, shoulder_y, elbow_x, elbow_y, true)
      segment(elbow_x, elbow_y, hand_x, hand_y, false)
      return hand_x, hand_y
    end

    -- A point on the gun, given relative to the grip in gun space -> cell pixel.
    function P.on_gun(lx, ly)
      local a = math.rad(q.angle)
      return q.gx + round(lx * math.cos(a) - ly * math.sin(a)), q.gy + round(lx * math.sin(a) + ly * math.cos(a))
    end
    return P
  end

  -- The armed player. While the game's own body is hidden (see main.lua) the mod
  -- draws the body from assets/body.png, then the weapon, then both arms as
  -- skin-coloured pixels running from the shoulders to the hands. Everything is
  -- placed in whole pixels of the body cell, so nothing sits between pixels; only
  -- the weapon itself rotates (aim, recoil, rattle), like the game's rapiers.
  local function draw_held(s, p)
    local spec = weapon.spec
    local q = weapon.pose(p)
    local P = painter(p, q)
    local progress = weapon.reload_progress()
    local style = spec.reload_style
    if q.replace and q.column then draw_body(p, q) end

    local far_x, far_y = q.sx + 1, q.sy + 1             -- the far shoulder (support hand)
    local near_x, near_y = q.sx - 2, q.sy + 1           -- the near shoulder (trigger hand)

    if spec.grenade then
      if q.replace then P.arm(far_x, far_y, q.sx, q.sy + 4, true) end     -- the free arm hangs
      draw_weapon(s, q.cx, q.cy, q.face, 0, false)
      mod.ui.flush()
      if q.replace then P.arm(near_x, near_y, q.gx, q.gy, s.windup <= 0, 2.5, 3) end
      return
    end

    -- The weapon.
    local mag_out = progress ~= nil and (
      (style == "mag" and progress < 0.55) or
      (style == "heavy" and progress >= 0.14 and progress < 0.56) or
      (style == "pistol" and progress >= 0.18 and progress < 0.70))
    local hinge = weapon.hinge_angle()
    if spec.cell_barrels and hinge > 0 then
      -- Broken open: the stock half stays in the hands and the barrel half is
      -- drawn rotated about the hinge.
      cell(spec.cell_open, q.cx, q.cy, q.face, q.angle)
      local hx0, hy0 = rotate(spec.hinge_x, spec.hinge_y, q.face, q.angle)
      local bx0, by0 = rotate(-spec.hinge_x, -spec.hinge_y, q.face, q.angle + hinge)
      cell(spec.cell_barrels, q.cx + hx0 + bx0, q.cy + hy0 + by0, q.face, q.angle + hinge)
    else
      draw_weapon(s, q.cx, q.cy, q.face, q.angle, mag_out)
    end
    if s.flash > 0 and s.flash_x then
      local aim = s.flash_angle or 0
      local big = spec.flash_size
      local ox, oy = rotate(4 * big, 0, q.face, aim)
      cell(s.flash >= 2 and 4 or 5, s.flash_x + ox, s.flash_y + oy, q.face, aim, big)
    end

    -- Where each hand goes. By default the support hand holds the fore-end (or,
    -- for a handgun, cups the grip) and the trigger hand holds the grip.
    local far_hx, far_hy
    if spec.extended then far_hx, far_hy = q.gx, q.gy + 1 else far_hx, far_hy = P.on_gun(spec.fore_x, spec.fore_y) end
    local far_from_x, far_from_y, far_up, far_fo = far_x, far_y, nil, nil
    local far_front = false                              -- drawn in front of the weapon
    local hx, hy = q.gx, q.gy
    local carry                                          -- { cell, x, y, angle }: something in the trigger hand

    local function carry_item(item, angle, dy)
      carry = { item = item, angle = angle or q.angle, dy = dy or -1.5 }
    end

    local step, step_t = weapon.shell_step()
    local bolt = weapon.bolt_progress()
    if step then
      -- Shotgun: one hand keeps the gun; for every shell the other goes to the
      -- hip, brings a shell to the open breech and pushes it home.
      far_hx, far_hy, far_front = q.gx, q.gy, true
      local hip_x, hip_y = q.sx - 3, q.hip - 1
      local breech_x, breech_y = P.on_gun(spec.load_x, spec.load_y)
      if step == "shell" then
        if step_t < 0.3 then hx, hy = between(breech_x, breech_y, hip_x, hip_y, step_t / 0.3)
        elseif step_t < 0.7 then hx, hy = between(hip_x, hip_y, breech_x, breech_y, (step_t - 0.3) / 0.4); carry_item(spec.cell_item)
        elseif step_t < 0.8 then hx, hy = breech_x + 1, breech_y
        else hx, hy = breech_x, breech_y end
      elseif step == "open" then hx, hy = between(q.gx, q.gy, breech_x, breech_y, step_t)
      else hx, hy = between(breech_x, breech_y, q.gx, q.gy, step_t) end
    elseif progress and style == "mag" then
      local hip_x, hip_y = q.sx - 3, q.hip - 1
      local well_x, well_y = P.on_gun(spec.well_x, spec.well_y)
      local bolt_x, bolt_y = P.on_gun(spec.bolt_x, spec.bolt_y)
      local t = progress
      if t < 0.10 then                                   -- gun tips up first
      elseif t < 0.30 then hx, hy = between(q.gx, q.gy, hip_x, hip_y, (t - 0.10) / 0.20)
      elseif t < 0.52 then hx, hy = between(hip_x, hip_y, well_x, well_y, (t - 0.30) / 0.22); carry_item(spec.cell_item)
      elseif t < 0.58 then hx, hy = well_x, well_y - 1    -- slap it in
      elseif t < 0.78 then hx, hy = between(well_x, well_y - 1, bolt_x, bolt_y, (t - 0.58) / 0.20)
      elseif t < 0.88 then hx, hy = bolt_x - 2, bolt_y    -- rack the bolt back
      else hx, hy = between(bolt_x, bolt_y, q.gx, q.gy, (t - 0.88) / 0.12) end
    elseif progress and style == "heavy" then
      -- Anti-materiel rifle: slow and heavy. Thumb the release, the magazine
      -- drops; fetch a new one from the hip and shove it up; then work the bolt.
      local hip_x, hip_y = q.sx - 3, q.hip - 1
      local well_x, well_y = P.on_gun(spec.well_x, spec.well_y)
      local bolt_x, bolt_y = P.on_gun(spec.bolt_x, spec.bolt_y)
      local t = progress
      if t < 0.08 then
      elseif t < 0.14 then hx, hy = between(q.gx, q.gy, well_x, well_y, (t - 0.08) / 0.06)
      elseif t < 0.30 then hx, hy = between(well_x, well_y, hip_x, hip_y, (t - 0.14) / 0.16)
      elseif t < 0.50 then hx, hy = between(hip_x, hip_y, well_x, well_y + 1, (t - 0.30) / 0.20); carry_item(spec.cell_item, nil, -2)
      elseif t < 0.56 then hx, hy = between(well_x, well_y + 1, well_x, well_y - 1, (t - 0.50) / 0.06); carry_item(spec.cell_item, nil, -2)
      elseif t < 0.74 then hx, hy = between(well_x, well_y - 1, bolt_x, bolt_y, (t - 0.56) / 0.18)
      elseif t < 0.80 then hx, hy = bolt_x, bolt_y - 1     -- lift the bolt
      elseif t < 0.84 then hx, hy = between(bolt_x, bolt_y - 1, bolt_x - 3, bolt_y - 1, (t - 0.80) / 0.04)
      elseif t < 0.88 then hx, hy = bolt_x - 3, bolt_y - 1
      elseif t < 0.91 then hx, hy = between(bolt_x - 3, bolt_y - 1, bolt_x, bolt_y - 1, (t - 0.88) / 0.03)
      elseif t < 0.94 then hx, hy = bolt_x, bolt_y
      else hx, hy = between(bolt_x, bolt_y, q.gx, q.gy, (t - 0.94) / 0.06) end
    elseif progress and style == "pistol" then
      -- G-17: one hand keeps the pistol and thumbs the magazine out; the other
      -- fetches a new one, pushes it up into the grip and drops the slide.
      far_hx, far_hy, far_front = q.gx, q.gy, true
      local hip_x, hip_y = q.sx - 3, q.hip - 1
      local well_x, well_y = P.on_gun(spec.well_x, spec.well_y)
      local slide_x, slide_y = P.on_gun(spec.bolt_x, spec.bolt_y)
      local rest_x, rest_y = q.gx, q.gy + 1
      local t = progress
      if t < 0.20 then hx, hy = rest_x, rest_y
      elseif t < 0.40 then hx, hy = between(rest_x, rest_y, hip_x, hip_y, (t - 0.20) / 0.20)
      elseif t < 0.62 then hx, hy = between(hip_x, hip_y, well_x, well_y + 2, (t - 0.40) / 0.22); carry_item(spec.cell_item, nil, -2)
      elseif t < 0.70 then hx, hy = between(well_x, well_y + 2, well_x, well_y, (t - 0.62) / 0.08); carry_item(spec.cell_item, nil, -2)
      elseif t < 0.78 then hx, hy = between(well_x, well_y, slide_x, slide_y, (t - 0.70) / 0.08)
      elseif t < 0.84 then hx, hy = between(slide_x, slide_y, slide_x - 2, slide_y, (t - 0.78) / 0.04)
      else hx, hy = between(slide_x - 2, slide_y, rest_x, rest_y, (t - 0.84) / 0.10) end
    elseif progress and style == "stand" and progress >= 0.15 and progress < 0.70 then
      -- RPG stood on the floor: one hand steadies the tube, the other reaches
      -- up and pushes a new rocket into the muzzle.
      local mz_x, mz_y = P.on_gun(spec.muzzle_x - spec.grip_x, spec.muzzle_y - spec.grip_y)
      local tube_x, tube_y = P.on_gun(-2.5, -1.5)
      local fore_x, fore_y = P.on_gun(spec.fore_x, spec.fore_y)
      hx, hy = tube_x, tube_y                            -- the trigger hand steadies the tube
      far_from_x, far_from_y, far_up, far_fo, far_front = q.sx + 1, q.sy, spec.reach_upper, spec.reach_fore, true
      local hip_x, hip_y = q.sx - 2, q.hip
      local above_x, above_y = mz_x, mz_y - 4
      local t = progress
      if t < 0.30 then far_hx, far_hy = between(fore_x, fore_y, hip_x, hip_y, (t - 0.15) / 0.15)
      elseif t < 0.52 then far_hx, far_hy = between(hip_x, hip_y, above_x, above_y, (t - 0.30) / 0.22)
      elseif t < 0.56 then far_hx, far_hy = above_x, above_y
      elseif t < 0.62 then far_hx, far_hy = between(above_x, above_y, mz_x, mz_y, (t - 0.56) / 0.06)
      else far_hx, far_hy = between(mz_x, mz_y, fore_x, fore_y, (t - 0.62) / 0.08) end
      if t >= 0.30 and t < 0.62 then
        local rx, ry = P.world(far_hx, far_hy)
        carry = { item = spec.cell_item, x = rx + q.face * 0.5, y = ry - 2, angle = -90 }
      end
    elseif bolt then
      -- Working the bolt: up, back (out flies the case), forward, down, and back
      -- to the grip.
      local bolt_x, bolt_y = P.on_gun(spec.bolt_x, spec.bolt_y)
      local t = bolt
      if t < 0.20 then hx, hy = between(q.gx, q.gy, bolt_x, bolt_y, t / 0.20)
      elseif t < 0.30 then hx, hy = bolt_x, bolt_y - 1
      elseif t < 0.45 then hx, hy = between(bolt_x, bolt_y - 1, bolt_x - 3, bolt_y - 1, (t - 0.30) / 0.15)
      elseif t < 0.55 then hx, hy = bolt_x - 3, bolt_y - 1
      elseif t < 0.65 then hx, hy = between(bolt_x - 3, bolt_y - 1, bolt_x, bolt_y - 1, (t - 0.55) / 0.10)
      elseif t < 0.75 then hx, hy = bolt_x, bolt_y
      else hx, hy = between(bolt_x, bolt_y, q.gx, q.gy, (t - 0.75) / 0.25) end
    end

    -- Far arm first: sprites are drawn over plain pixels, so unless it is doing
    -- something in front it ends up behind the body and weapon.
    if not far_front then P.arm(far_from_x, far_from_y, far_hx, far_hy, true, far_up, far_fo) end
    mod.ui.flush()
    if far_front then P.arm(far_from_x, far_from_y, far_hx, far_hy, true, far_up, far_fo) end
    hx, hy = P.arm(near_x, near_y, hx, hy, true)
    if carry then
      local x, y = carry.x, carry.y
      if not x then
        x, y = P.world(hx, hy)
        y = y + carry.dy
      end
      cell(carry.item, x, y, q.face, carry.angle)
    end
  end

  -- A grenade thrower's follow-through: the throwing arm out in front.
  local function draw_follow(s, p)
    local q = weapon.follow_pose(p)
    if not q.column then return end
    local P = painter(p, q)
    draw_body(p, q)
    P.arm(q.sx + 1, q.sy + 1, q.sx, q.sy + 4, true)
    mod.ui.flush()
    local reach = q.t > 0.5 and 5 or 3
    P.arm(q.sx - 2, q.sy + 1, q.sx + reach, q.sy + 2, true, 2.5, 3)
  end

  -- "AK" indicator built the way the game builds its GO arrow: the white arrow
  -- sprite tinted a flat colour, a longer shaft, and black text in the game font.
  -- It sits on the screen edge nearest the gun at the gun's own height, pointing
  -- outward at it. When the gun is on screen a smaller one hovers above it.
  -- "AK" in chunky 5x7 letters, drawn as blocks so the size is exact.
  local LETTERS = {
    A = { ".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#" },
    K = { "#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#" },
    S = { ".####", "#....", "#....", ".###.", "....#", "....#", "####." },
    G = { ".####", "#....", "#....", "#.###", "#...#", "#...#", ".###." },
    R = { "####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#" },
    P = { "####.", "#...#", "#...#", "####.", "#....", "#....", "#...." },
    M = { "#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#" },
    N = { "#...#", "##..#", "#.#.#", "#.#.#", "#..##", "#...#", "#...#" },
    D = { "####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####." },
    E = { "#####", "#....", "#....", "####.", "#....", "#....", "#####" },
    T = { "#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.." },
    B = { "####.", "#...#", "#...#", "####.", "#...#", "#...#", "####." },
    I = { ".###.", "..#..", "..#..", "..#..", "..#..", "..#..", ".###." },
    L = { "#....", "#....", "#....", "#....", "#....", "#....", "#####" },
    ["1"] = { "..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###." },
    ["7"] = { "#####", "....#", "...#.", "..#..", "..#..", ".#...", ".#..." },
  }
  -- Each letter as runs of blocks along its rows: row, first column, length, ...
  for ch, rows in pairs(LETTERS) do
    local runs = {}
    for row = 1, 7 do
      for first, marks in rows[row]:gmatch("()(#+)") do
        runs[#runs + 1], runs[#runs + 2], runs[#runs + 3] = row - 1, first - 1, #marks
      end
    end
    LETTERS[ch] = runs
  end

  local function letter(runs, x, y, unit)
    for i = 1, #runs, 3 do
      mod.ui.rect(x + runs[i + 1] * unit, y + runs[i] * unit, runs[i + 2] * unit, unit, 0, 0, 0, 1)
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
    sprite("misc", MISC_ARROW, x + dir * 7 * k, y, k * dir, k, 0, false, r, g, b)
    arrow_text(left + dir * shaft_w / 2, y + k * 0.5, 7 * k)
  end

  local function down_arrow(x, y, k, r, g, b)          -- vertical, tip at x, y
    local shaft_w, shaft_h = (text_units() + 3) * k, 9 * k
    if text_units() % 2 == 1 then shaft_w = shaft_w + k end        -- keep the text on whole pixels
    mod.ui.rect(x - shaft_w / 2, y - 14 * k - shaft_h, shaft_w, shaft_h, r, g, b, 1)
    sprite("misc", MISC_ARROW, x, y - 8 * k, k, k, 90, false, r, g, b)
    arrow_text(x, y - 14 * k - shaft_h / 2, 7 * k)
  end

  -- Drawn at the game's own pixel size (one art pixel = one game pixel) and
  -- stepped in whole game pixels, so it matches the background's resolution.
  local function grid(v) return round(v / scale) * scale end
  local function draw_indicator(s)
    local wx, wy = s.x, s.y
    if s.mode == "warning" then wx, wy = s.tx, s.ty or cam.y end
    local sx, sy = w2s(math.floor(wx), math.floor(wy))
    local r, g, b = 1, 0.55, 0
    if s.mode == "warning" and frame % 12 < 6 then r, g, b = 1, 1, 1 end
    local k = scale
    local bob = round(math.sin(frame * 0.15) * 1.4) * k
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
      if b.portal then                                -- a portal bolt: a hot core in its colour
        local col = D.portals.colors[b.color]
        pixel(b.x - b.vx * 0.25 - 1, b.y - b.vy * 0.25 - 1, 2, col[1], col[2], col[3], 0.6)
        pixel(b.x - 1, b.y - 1, 2, col[1], col[2], col[3], 1)
        pixel(b.x, b.y, 1, 1, 1, 1, 1)
      elseif b.pellet then
        pixel(b.x - b.vx * 0.3, b.y - b.vy * 0.3, 1, 1, 0.55, 0)
        pixel(b.x, b.y, 1, 1, 1, 0.7)
      elseif b.rocket then
        cell(22, b.x, b.y, b.face, b.angle)
      else
        cell(3, b.x, b.y, b.face, b.angle)
      end
    end
  end

  -- ---------------------------------------------------------------- the tank
  -- One cell of assets/tank.png (80x48), drawn at the game's own pixel size. Most
  -- parts share the tank's origin, the bottom centre where the tracks meet the
  -- ground; pass that point. Centred parts (barrel, flash, flying turret) pass
  -- their centre.
  local SCORCHED = { 0.82, 0.8, 0.78 }                -- tint of a badly hurt tank
  local function tcell(index, x, y, face, degrees, tint, centred)
    if not centred then y = y - 24 end
    if (degrees or 0) % 90 == 0 then x, y = math.floor(x + 0.5), math.floor(y + 0.5) end
    local sx, sy = w2s(x, y)
    local r, g, b = 1, 1, 1
    if tint then r, g, b = tint[1], tint[2], tint[3] end
    sprite("tank", index, sx, sy, scale, scale, (degrees or 0) * (face < 0 and -1 or 1), face < 0, r, g, b)
  end

  local function draw_tank(T)
    local s = T.state
    if s.mode == "active" or s.mode == "wreck" then
      local face, tilt = s.face, s.tilt or 0
      local x0, y0 = math.floor(s.x + 0.5), math.floor(s.y + 0.5)
      -- Shakes and jolts are whole pixels.
      local jx = 0
      if s.jolt > 0 then jx = -face * (s.jolt % 2 == 0 and 1 or 0) end
      if s.hit > 0 then jx = jx + (s.hit % 2 == 0 and 1 or -1) end
      x0 = x0 + jx
      -- The tracks lean with the ground; the hull rides on springs above them
      -- with its own (lagging) lean, lowered by T.hull_drop().
      local hull_tilt = s.hull_tilt
      local function part(index, up, tint, lean)
        local wx, wy = rotate(0, -24 + up, face, lean)
        tcell(index, x0 + wx, y0 + wy, face, lean, tint, true)
      end
      if s.mode == "wreck" then
        part(8, 0, nil, tilt)
        part(9, 0, nil, tilt)
      else
        -- Engine vibration: a pixel of bob, faster and rougher when driving.
        local bob = 0
        if s.engine > 0 then
          if math.abs(s.vx) > 0.25 then bob = math.floor(s.track / 3) % 2 else bob = (frame % 8 < 4) and 0 or 1 end
        end
        if not s.grounded then bob = 0 end
        local hull_dy = T.hull_drop() + bob
        local tint = s.hp <= 4 and SCORCHED or nil
        part(math.floor(s.track) % 3, 0, tint, tilt)                                -- tracks
        part(3, hull_dy, tint, hull_tilt)                                            -- hull
        -- barrel: turns about the mantlet, slides back on recoil
        local pvx, pvy = rotate(16, -28 + hull_dy, face, hull_tilt)
        local px, py = x0 + pvx, y0 + pvy
        local rx, ry = rotate(-s.recoil, 0, face, s.aim + hull_tilt)
        tcell(6, px + rx, py + ry, face, s.aim + hull_tilt, tint, true)
        part(s.driver == nil and 5 or 4, hull_dy, tint, hull_tilt)                   -- turret, hatch open when empty
        if s.flash > 0 then                             -- its own flash, at the same pixel size as the tank
          local dx, dy = rotate(1, 0, face, s.aim + hull_tilt)
          local reach = s.flash >= 3 and 54 or 46
          tcell(s.flash >= 3 and 10 or 11, px + dx * reach, py + dy * reach, face, s.aim + hull_tilt, nil, true)
        end
        tilt = hull_tilt
        -- whip antenna, swaying with every start, stop and bump
        mod.ui.flush()
        for k = 0, 14 do
          local bend = math.floor(s.sway * (k / 13) ^ 2 + 0.5)
          local ax, ay = rotate(-14 + bend, -34 + hull_dy - k, face, tilt)
          if k < 14 then pixel(x0 + ax, y0 + ay, 1, 0.44, 0.44, 0.5, 1) else pixel(x0 + ax, y0 + ay, 1, 1, 0.25, 0.1, 1) end
        end
      end
    end
    local d = s.debris
    if d then tcell(7, d.x, d.y, s.face, d.angle, nil, true) end
    for i = 1, #s.bullets do                          -- shells: a hot slug with a glowing tail
      local b = s.bullets[i]
      pixel(b.x - b.vx * 0.4, b.y - b.vy * 0.4, 1, 1, 0.5, 0.1, 1)
      pixel(b.x - 1, b.y - 1, 2, 1, 1, 0.75, 1)
    end
    -- The arrow: while it is on its way and while nobody is driving it.
    if s.mode == "warning" then
      draw_indicator(s)
    elseif s.mode == "active" and s.driver == nil then
      draw_indicator({ mode = "loose", x = s.x, y = s.y - 36 })
    end
  end

  -- ---------------------------------------------------------------- the bike
  local function bcell(index, x, y, face, degrees, r, g, b)
    if (degrees or 0) % 360 == 0 then x, y = math.floor(x + 0.5), math.floor(y + 0.5) end
    local sx, sy = w2s(x, y)
    sprite("bike", index, sx, sy, scale, scale, (degrees or 0) * (face < 0 and -1 or 1), face < 0, r, g, b)
  end

  -- A line of size x size blocks between two world points, the end left for
  -- the next piece. Blocks sharing a row (or a column) go in one call.
  local function streak(x0, y0, x1, y1, size, r, g, b, a)
    local dx, dy = x1 - x0, y1 - y0
    local steps = math.max(1, math.floor(math.max(math.abs(dx), math.abs(dy)) + 0.5))
    local flat = math.abs(dx) >= math.abs(dy)
    local ax, ay = math.floor(x0), math.floor(y0)
    local px, py = ax, ay
    for i = 1, steps do
      local x, y = math.floor(x0 + dx * i / steps), math.floor(y0 + dy * i / steps)
      if i == steps or (flat and y ~= ay) or (not flat and x ~= ax) then
        block(ax, ay, px + size - 1, py + size - 1, r, g, b, a)
        ax, ay = x, y
      end
      px, py = x, y
    end
  end

  local function draw_bike(Bk, players)
    local s = Bk.state
    if s.mode == "warning" then draw_indicator(s) return end
    if s.mode ~= "active" then return end
    local face = s.face
    -- The tail light's streak, oldest first: dark red fading out behind, a hot
    -- two-pixel core close to the bike.
    local n = #s.trail
    for i = n - 1, 1, -1 do
      local a, b = s.trail[i], s.trail[i + 1]
      local t = i / n
      local fade = (1 - t)
      if i <= 8 then
        streak(a[1] - 0.5, a[2] - 0.5, b[1] - 0.5, b[2] - 0.5, 2, 1, 0.12 + 0.25 * fade, 0.1 + 0.2 * fade, 0.9)
      else
        streak(a[1], a[2], b[1], b[2], 1, 0.55 + 0.45 * fade, 0.04, 0.06, 0.25 + 0.6 * fade)
      end
    end
    -- The bike turns about its centre; the body rides on its springs above the
    -- wheels (pitching forward when the fork dives, back when the shock squats).
    local cx, cy = s.x, s.y - 15
    local angle = s.angle
    local spin = math.floor(s.spin) % 3
    bcell(spin, cx, cy, face, angle)
    local sink = (s.sf + s.sr) / 2
    local pitch = math.deg(math.atan2(s.sf - s.sr, 31))
    local ox, oy = rotate(0, sink, face, angle)
    local bx, by = cx + ox, cy + oy
    local body_angle = angle + pitch
    bcell(3, bx, by, face, body_angle)
    local p = s.rider ~= nil and players[s.rider] or nil
    if p and not p.dead then
      local sr, sg, sb = colour(s.rider, false)
      local cr, cg, cb = colour(s.rider, true)
      -- The seated rider (art/ak47/make_bike.py): clothing, skin, dark, and
      -- the arm out to the grip, which stays there even with the G-17 out
      -- (then it is the far arm, and the near one holds the pistol).
      bcell(5, bx, by, face, body_angle, cr, cg, cb)
      bcell(4, bx, by, face, body_angle, sr, sg, sb)
      bcell(6, bx, by, face, body_angle, 0.125, 0.125, 0.125)
      bcell(7, bx, by, face, body_angle, sr, sg, sb)
      mod.ui.flush()
      local function at(lx, ly)
        local wx, wy = rotate(lx, ly, face, body_angle)
        return bx + wx, by + wy
      end
      local function arm(x0, y0, x1, y1)
        local mx, my = (x0 + x1) / 2, (y0 + y1) / 2 + 0.5
        streak(x0, y0, mx, my, 2, sr, sg, sb, 1)
        streak(mx, my, x1, y1, 2, sr, sg, sb, 1)
      end
      local shx, shy = at(-2, -2.5)                 -- the near shoulder
      if s.gun and s.gun.state.ride then
        local gs = s.gun.state
        local saved = weapon
        weapon = s.gun
        local pr = weapon.reload_progress()
        draw_weapon(gs, gs.ride.cx, gs.ride.cy, face, gs.ride.angle, pr ~= nil and pr >= 0.18 and pr < 0.70)
        if gs.flash > 0 and gs.flash_x then
          local fx2, fy2 = rotate(4 * weapon.spec.flash_size, 0, face, gs.flash_angle or 0)
          cell(gs.flash >= 2 and 4 or 5, gs.flash_x + fx2, gs.flash_y + fy2, face, gs.flash_angle or 0, weapon.spec.flash_size)
        end
        weapon = saved
        mod.ui.flush()
        local hx, hy = rotate(-3.5, 0.5, face, gs.ride.angle)
        arm(shx - 0.5, shy - 0.5, gs.ride.cx + hx - 0.5, gs.ride.cy + hy - 0.5)
      end
    elseif s.rider == nil then
      draw_indicator({ mode = "loose", x = s.x, y = s.y - 24 })
    end
  end

  -- Portals, kept as plain as the game's own effects: a flat line of the
  -- portal's colour sunk into the surface, and a glow above it in three flat
  -- steps whose height wavers a pixel or two column by column. While it waits
  -- for its partner the glow is one low step. Opening, it grows from the middle.
  local ease = world.ease

  local GLOW = { 0.55, 0.3, 0.14 }           -- the three steps, nearest the surface first

  local function draw_portals()
    local P = D.portals
    if not P then return end
    for i = 1, 2 do
      local p = P.portals[i]
      if p then
        local col = P.colors[p.color]
        local half = math.floor(16 * ease(p.open / 10) + 0.5)
        local linked = P.paired(i)
        for u = -half, half - 1 do
          local x0, y0 = p.x + p.tx * (u + 0.5), p.y + p.ty * (u + 0.5)
          local end_col = (u == -half or u == half - 1)
          -- glow: step heights 3 pixels each, wavering by whole pixels
          local wave = math.floor(1.5 + 1.5 * math.sin(frame * 0.1 + u * 0.7))
          local steps = linked and #GLOW or 1
          local w = 0
          for k = 1, steps do
            local h = 3 + ((k == steps) and wave or 0)
            if end_col then h = math.max(1, h - 2) end
            block(x0 + p.nx * (w + 0.5), y0 + p.ny * (w + 0.5), x0 + p.nx * (w + h - 0.5), y0 + p.ny * (w + h - 0.5),
              col[1], col[2], col[3], GLOW[k])
            w = w + h
          end
        end
        -- the line, two pixels deep in the surface (one at its ends)
        if half > 0 then
          local a, b = 0.5 - half, half - 0.5           -- first and last column, along the surface
          block(p.x + p.tx * a - p.nx * 0.5, p.y + p.ty * a - p.ny * 0.5, p.x + p.tx * b - p.nx * 0.5, p.y + p.ty * b - p.ny * 0.5,
            col[1], col[2], col[3], 1)
          if half > 1 then
            a, b = a + 1, b - 1
            block(p.x + p.tx * a - p.nx * 1.5, p.y + p.ty * a - p.ny * 1.5, p.x + p.tx * b - p.nx * 1.5, p.y + p.ty * b - p.ny * 1.5,
              col[1], col[2], col[3], 1)
          end
        end
      end
    end
  end

  -- Basketball (lib/draw_court.lua), drawn with the same helpers.
  local court = mod.dofile("lib/draw_court.lua")({
    pixel = pixel, line = line, w2s = w2s, colour = colour,
    rect = function(x, y, w, hgt, r, g, b, a)      -- a whole block of world pixels in one call
      if w <= 0 or hgt <= 0 then return end
      local sx, sy = w2s(math.floor(x), math.floor(y))
      mod.ui.rect(sx, sy, math.floor(w + 0.5) * scale, math.floor(hgt + 0.5) * scale, r, g, b, a or 1)
    end,
    in_view_x = function(x, margin) return math.abs(x - cam.x) < half_w + margin end,
    screen = function() return sw, sh end, scale = function() return scale end, frame = function() return frame end,
    sprite = function(sheet, index, x, y, degrees, sx, sy)
      local px, py = w2s(x, y)
      sprite(sheet, index, px, py, scale * (sx or 1), scale * (sy or 1), degrees)
    end,
  })

  local function draw_all(players, weapons, court_state)
    draw_portals()
    if court_state.active then court.draw(court_state, players, D.court_K) end
    for i = 1, #weapons do                              -- vehicles first: everything else goes over them
      weapon = weapons[i]
      if weapon.kind == "tank" then draw_tank(weapon) end
    end
    for i = 1, #weapons do
      weapon = weapons[i]
      if weapon.kind == "bike" then draw_bike(weapon, players) end
    end
    for i = 1, #weapons do
      weapon = weapons[i]
      local s = weapon.state
      if weapon.kind ~= "tank" and weapon.kind ~= "bike" then
        if s.mode == "loose" then
          draw_weapon(s, s.x, s.y, s.face, s.angle, false)
        end
        draw_shots(s)
      end
    end
    draw_particles()
    for i = 1, #weapons do                              -- holders last: their arms flush the batch
      weapon = weapons[i]
      local s = weapon.state
      if weapon.kind == "tank" or weapon.kind == "bike" then
      elseif s.mode == "held" then
        local p = players[s.holder]
        if p and not p.dead then draw_held(s, p) end
      elseif s.follow > 0 and weapon.replaces_body(s.follow_index, players[s.follow_index]) then
        draw_follow(s, players[s.follow_index])
      end
    end
    for i = 1, #weapons do
      weapon = weapons[i]
      local s = weapon.state
      if weapon.kind ~= "tank" and weapon.kind ~= "bike" then
        draw_laser(s)
        -- No arrow over a live grenade: nobody should be told to go and get that.
        if (s.mode == "loose" and not s.fuse) or s.mode == "warning" then draw_indicator(s) end
      end
    end
    if court_state.active then mod.ui.flush(); court.draw_top(court_state) end
    if fx.flash_level > 0.02 then                       -- big hits whiten the whole screen for a moment
      mod.ui.rect(0, 0, sw, sh, 1, 1, 1, fx.flash_level)
      fx.flash_level = fx.flash_level * 0.62
    else
      fx.flash_level = 0
    end
  end

  -- An error while drawing still closes the overlay, then goes on to Yule's log.
  function D.frame(players, weapons, court_state)
    if not D.begin() then return end
    mod.ui.begin_overlay()
    local ok, err = pcall(draw_all, players, weapons, court_state)
    mod.ui.end_overlay()
    if not ok then error(err, 0) end
  end

  return D
end
