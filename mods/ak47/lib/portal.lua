-- The portal pair. The portal gun (a weapon kind in lib/weapon.lua) shoots
-- bolts that alternate between portal 1 and portal 2; a bolt that hits a solid
-- surface with two tiles of room opens its portal there (replacing that
-- colour's old one), otherwise it fizzles. Portals stay until replaced, even
-- when the gun changes hands, and both always sit in the same room (opening one
-- in another room closes the other).
--
-- With both open, whatever goes into one comes out of the other: players,
-- bullets, rockets, loose swords, dropped and thrown weapons and grenades. Speed
-- is kept and turned to point out of the exit (fall into a floor portal, shoot
-- out of a wall one). Nothing is hurt by the gun itself.
--
-- A portal lies flat on a tile face: a centre on the face, an outward normal
-- (one of the four directions) and a tangent along the face. lib/draw.lua draws
-- them from M.portals.

return function(native, fx, sound, is_solid, world)
  local bit = native.bit
  local DEFAULT_COLORS = { { 0.25, 0.88, 1.0 }, { 1.0, 0.31, 0.82 } }
  local M = { portals = { nil, nil }, colors = { DEFAULT_COLORS[1], DEFAULT_COLORS[2] } }
  local TILE = 16
  local HALF = 16                         -- half the portal's length (two tiles)
  local ROOM_W = 528
  local COOLDOWN = 6                      -- ticks before the same thing can go through again
  local clock = 0
  local recent = {}                       -- thing (player index, sword address, item) -> tick it came out
  local quiet_until = 0                   -- the enter sound plays at most every few ticks

  local rnd = world.rnd

  -- "#rrggbb" (or "rrggbb") -> r, g, b in 0..1; nil if it does not parse.
  local function parse_color(text)
    local hex = type(text) == "string" and text:match("^%s*#?(%x%x%x%x%x%x)%s*$")
    if not hex then return nil end
    return { tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255 }
  end

  -- Start of a match: no portals, and the colours from the settings.
  function M.reset(color_a, color_b)
    M.portals[1], M.portals[2] = nil, nil
    for k in pairs(recent) do recent[k] = nil end
    M.colors[1] = parse_color(color_a) or DEFAULT_COLORS[1]
    M.colors[2] = parse_color(color_b) or DEFAULT_COLORS[2]
  end

  -- A quarter turn, and how many of them carry direction a onto direction b.
  local function quarter(x, y) return -y, x end
  local function turns(ax, ay, bx, by)
    for k = 0, 3 do
      if math.abs(ax - bx) < 0.01 and math.abs(ay - by) < 0.01 then return k end
      ax, ay = quarter(ax, ay)
    end
    return 0
  end
  local function turn(x, y, k)
    for _ = 1, k do x, y = quarter(x, y) end
    return x, y
  end

  local function cell_solid(c, r) return is_solid(c * TILE + TILE / 2, r * TILE + TILE / 2) end

  local function room_of(x) return math.floor(x / ROOM_W) end

  local function paired(i)
    local p, q = M.portals[i], M.portals[3 - i]
    return p and q and p.open >= 6 and q.open >= 6
  end
  M.paired = paired

  local function enter_sound(volume)
    if clock < quiet_until then return end
    quiet_until = clock + 8
    sound.play("portal_enter", volume)
  end

  -- Is the surface under portal p still there (a blast can take it away)? Both
  -- tiles behind it solid, both in front of it open.
  local function still_fits(p)
    for side = -1, 1, 2 do
      local ax, ay = p.x + p.tx * side * 8, p.y + p.ty * side * 8
      if not is_solid(ax - p.nx * 8, ay - p.ny * 8) or is_solid(ax + p.nx * 8, ay + p.ny * 8) then return false end
    end
    return true
  end

  -- Effects for a portal: a ring of sparks in its colour off its face.
  local function sparks(p, count, speed)
    local col = M.colors[p.color]
    for _ = 1, count do
      local u = rnd(-HALF, HALF)
      local x, y = p.x + p.tx * u, p.y + p.ty * u
      local out = rnd(0.3, 1) * speed
      fx.pixel(x, y, p.nx * out + p.tx * rnd(-0.6, 0.6), p.ny * out + p.ty * rnd(-0.6, 0.6), math.random(10, 26),
        col[1], col[2], col[3], { gravity = 0, drag = 0.9, size = math.random(1, 2), shrink = true })
    end
  end

  function M.fizzle(x, y, color)
    local col = M.colors[color]
    fx.burst(x, y, 10, 2.2, 14, col[1], col[2], col[3], { gravity = 0.05, drag = 0.88 })
    fx.smoke(x, y, 1)
    sound.play("portal_fizzle", 0.7)
  end

  -- A bolt of `color` hit solid ground at (hx, hy) coming from (px, py). Opens
  -- the portal there if the surface has room for it; returns true if it did.
  function M.place(color, hx, hy, px, py)
    local tc, tr = math.floor(hx / TILE), math.floor(hy / TILE)
    local pc, pr = math.floor(px / TILE), math.floor(py / TILE)
    if not cell_solid(tc, tr) or (pc == tc and pr == tr) then return false end
    -- Which face was hit. A diagonal step crosses a row line and a column line:
    -- if the tile past the first one it crossed is solid, that tile's face was
    -- hit; otherwise the face of the line crossed last.
    local nx, ny = 0, 0
    if pc ~= tc and pr ~= tr then
      local dx, dy = hx - px, hy - py
      local bx = (dx > 0) and tc * TILE or (tc + 1) * TILE
      local by = (dy > 0) and tr * TILE or (tr + 1) * TILE
      local tx = math.abs(dx) > 1e-6 and (bx - px) / dx or math.huge
      local ty = math.abs(dy) > 1e-6 and (by - py) / dy or math.huge
      if tx > ty then                                 -- the row line first, into (pc, tr)
        if cell_solid(pc, tr) then tc, ny = pc, pr < tr and -1 or 1 else nx = pc < tc and -1 or 1 end
      else                                            -- the column line first, into (tc, pr)
        if cell_solid(tc, pr) then tr, nx = pr, pc < tc and -1 or 1 else ny = pr < tr and -1 or 1 end
      end
    elseif pc ~= tc then
      nx = pc < tc and -1 or 1
    else
      ny = pr < tr and -1 or 1
    end
    if cell_solid(tc + nx, tr + ny) then return false end     -- the face is buried
    local tx, ty = quarter(nx, ny)
    tx, ty = math.abs(tx), math.abs(ty)                        -- tangent: rightward or downward
    -- The face's plane, and the two-tile stretch of it nearest the hit.
    local fx_, fy_
    if nx ~= 0 then fx_ = (nx > 0) and (tc + 1) * TILE or tc * TILE else fy_ = (ny > 0) and (tr + 1) * TILE or tr * TILE end
    local along = (tx ~= 0) and hx or hy
    local k = (tx ~= 0) and tc or tr
    local first = (along - k * TILE < TILE / 2) and { k - 1, k } or { k, k + 1 }
    local second = (first[1] == k - 1) and { k, k + 1 } or { k - 1, k }
    for _, pair in ipairs({ first, second }) do
      local ok = true
      for _, j in ipairs(pair) do
        local c, r = (tx ~= 0) and j or tc, (ty ~= 0) and j or tr
        if not cell_solid(c, r) or cell_solid(c + nx, r + ny) then ok = false end
      end
      if ok then
        local centre = (pair[1] + 1) * TILE                      -- the boundary between the two tiles
        local x = fx_ or centre
        local y = fy_ or centre
        local other = M.portals[3 - color]
        if other and other.nx == nx and other.ny == ny and math.abs(other.x - x) + math.abs(other.y - y) < 2 * HALF then
          return false                                          -- would overlap the other portal
        end
        if other and room_of(other.x + other.nx) ~= room_of(x + nx) then M.portals[3 - color] = nil end
        local p = { color = color, x = x, y = y, nx = nx, ny = ny, tx = tx, ty = ty, open = 0, age = 0 }
        M.portals[color] = p
        sparks(p, 24, 2.2)
        sound.play("portal_open", 0.8)
        return true
      end
    end
    return false
  end

  -- Through portal i: a box centred (cx, cy) with half sizes (ex, ey) moving at
  -- (vx, vy). Returns the new centre and velocity out of the other portal.
  -- min_out: the least speed it leaves with, along the exit's normal.
  local function through(i, cx, cy, ex, ey, vx, vy, min_out)
    local p, q = M.portals[i], M.portals[3 - i]
    local k = turns(-p.nx, -p.ny, q.nx, q.ny)
    local u = (cx - p.x) * p.tx + (cy - p.y) * p.ty                -- along the entry portal
    local ox, oy = turn(p.tx * u, p.ty * u, k)
    local reach = math.abs(q.nx) * ex + math.abs(q.ny) * ey + 1     -- clear of the exit's face
    local side = math.abs(q.tx) * ex + math.abs(q.ty) * ey
    local along = math.max(-(HALF - side), math.min(HALF - side, ox * q.tx + oy * q.ty))
    local nxp, nyp = q.x + q.nx * reach + q.tx * along, q.y + q.ny * reach + q.ty * along
    local wx, wy = turn(vx, vy, k)
    -- Too slow to clear the exit: speed up, keeping the angle when it has one
    -- worth keeping, else push straight out.
    local out = wx * q.nx + wy * q.ny
    if out < min_out then
      local speed = math.sqrt(wx * wx + wy * wy)
      if out > 0.2 and speed * min_out / out <= 2.5 * math.max(speed, min_out) then
        wx, wy = wx * min_out / out, wy * min_out / out
      else
        wx, wy = wx + q.nx * (min_out - out), wy + q.ny * (min_out - out)
      end
    end
    return nxp, nyp, wx, wy
  end

  -- Development: report what went through, and the angle (degrees) between
  -- its velocity and each portal's normal: going in (measured against the
  -- entry portal's inward normal) and coming out (against the exit's outward
  -- normal). Equal angles mean it kept its relative angle.
  local function report(what, i, vx, vy, wx, wy)
    if not M.log then return end
    local p, q = M.portals[i], M.portals[3 - i]
    local function rel(ax, ay, nx, ny, tx, ty)
      return math.deg(math.atan2(ax * tx + ay * ty, ax * nx + ay * ny))
    end
    local k = turns(-p.nx, -p.ny, q.nx, q.ny)
    local qtx, qty = turn(p.tx, p.ty, k)                 -- the entry tangent, carried over
    M.log(("portal pass: %s in(%.2f,%.2f) n(%d,%d) -> out(%.2f,%.2f) n(%d,%d)  angle in %.1f out %.1f  speed in %.2f out %.2f"):format(
      what, vx, vy, p.nx, p.ny, wx, wy, q.nx, q.ny,
      rel(vx, vy, -p.nx, -p.ny, p.tx, p.ty), rel(wx, wy, q.nx, q.ny, qtx, qty),
      math.sqrt(vx * vx + vy * vy), math.sqrt(wx * wx + wy * wy)))
  end

  local function flash(i, x, y)
    local q = M.portals[3 - i]
    sparks(M.portals[i], 10, 1.6)
    sparks(q, 14, 2.4)
    local col = M.colors[q.color]
    fx.ring(x, y, col[1], col[2], col[3], 1.2)
  end

  -- Does the box touch portal i from its open side, moving (or pushing) into it?
  local function entering(i, cx, cy, ex, ey, vx, vy, push)
    local p = M.portals[i]
    local reach = math.abs(p.nx) * ex + math.abs(p.ny) * ey
    local side = math.abs(p.tx) * ex + math.abs(p.ty) * ey
    local d = (cx - p.x) * p.nx + (cy - p.y) * p.ny - reach        -- gap between the box and the face
    local u = (cx - p.x) * p.tx + (cy - p.y) * p.ty
    if d > 1.5 or d < -10 or math.abs(u) > HALF - side + 2 then return false end
    local into = -(vx * p.nx + vy * p.ny)
    return into > 0.05 or (push and d <= 0.5)
  end

  -- A point moving from (x0, y0) to (x1, y1) (bullets, rockets): if it crosses
  -- an open portal, returns where it comes out and its new velocity.
  function M.carry_point(x0, y0, x1, y1, vx, vy)
    for i = 1, 2 do
      if paired(i) then
        local p = M.portals[i]
        local d0 = (x0 - p.x) * p.nx + (y0 - p.y) * p.ny
        local d1 = (x1 - p.x) * p.nx + (y1 - p.y) * p.ny
        if d0 >= 0 and d1 < 0 then                        -- crosses the face this step
          local t = d0 / math.max(1e-6, d0 - d1)
          local cx, cy = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
          local u = (cx - p.x) * p.tx + (cy - p.y) * p.ty
          if math.abs(u) <= HALF then
            local nx, ny, wx, wy = through(i, cx, cy, 0, 0, vx, vy, 0.5)
            report("shot", i, vx, vy, wx, wy)
            flash(i, nx, ny)
            enter_sound(0.4)
            return nx, ny, wx, wy
          end
        end
      end
    end
    return nil
  end

  -- A loose item (dropped or thrown gun, grenade): its centre, half size and
  -- velocity in the table `o` (x, y, vx, vy). Moves it through if it goes in.
  function M.carry_item(o, ex, ey)
    if (recent[o] or -100) > clock - COOLDOWN then return false end
    -- Checked where it will be after this tick's move, since loose items test
    -- walls one step ahead (else they bounce off the wall around the portal).
    local cx, cy = o.x + o.vx, o.y + o.vy
    for i = 1, 2 do
      if paired(i) and entering(i, cx, cy, ex, ey, o.vx, o.vy, M.portals[i].ny < 0) then
        local vx, vy = o.vx, o.vy
        o.x, o.y, o.vx, o.vy = through(i, cx, cy, ex, ey, o.vx, o.vy, 1.2)
        report("item", i, vx, vy, o.vx, o.vy)
        recent[o] = clock
        flash(i, o.x, o.y)
        enter_sound(0.5)
        return true
      end
    end
    return false
  end

  -- A loose sword going into a portal (native.each_loose_thing callback).
  local function carry_sword(what, ptr, x, y)
    if what ~= "sword" or (recent[ptr] or -100) > clock - COOLDOWN then return end
    local vx, vy = native.thing_velocity(ptr)
    for i = 1, 2 do
      if entering(i, x, y, 4, 2, vx, vy, false) then
        local nx, ny, wx, wy = through(i, x, y, 4, 2, vx, vy, 1.2)
        report("sword", i, vx, vy, wx, wy)
        native.teleport(ptr, nx, ny)
        native.set_velocity(ptr, wx, wy)
        recent[ptr] = clock
        flash(i, nx, ny)
        enter_sound(0.6)
        return
      end
    end
  end

  -- Once per tick, before the game's own update: players and loose swords.
  -- busy(index): a player who must not be moved (inside the tank, on the bike).
  function M.tick(players, cmds, busy)
    clock = clock + 1
    for i = 1, 2 do
      local p = M.portals[i]
      if p then
        p.age = p.age + 1
        if p.open < 10 then p.open = p.open + 1 end
        if p.age % 6 == 0 then sparks(p, 1, paired(i) and 0.7 or 0.35) end
        if p.age % 10 == 0 and not still_fits(p) then   -- blown off its wall
          M.fizzle(p.x, p.y, p.color)
          M.portals[i] = nil
        end
      end
    end
    if not paired(1) then return end                  -- (paired(1) and paired(2) always agree)

    for index = 0, 1 do
      local pl = players[index]
      if pl and not pl.dead and not busy(index) and (recent[index] or -100) <= clock - COOLDOWN then
        local cmd = cmds[index] or 0
        local cx, cy, ex, ey = pl.x, pl.y - 7.5, 4, 7.5
        for i = 1, 2 do
          local p = M.portals[i]
          do
            -- Pushing into a wall portal, or standing on a floor portal, counts.
            local push = (p.nx > 0 and bit.band(cmd, 0x08) ~= 0) or (p.nx < 0 and bit.band(cmd, 0x04) ~= 0)
              or p.ny < 0
            if entering(i, cx, cy, ex, ey, pl.vx, pl.vy, push) then
              local q = M.portals[3 - i]
              local min_out = q.ny < 0 and 2.6 or (q.ny > 0 and 0.4 or 1.6)
              local nx, ny, vx, vy = through(i, cx, cy, ex, ey, pl.vx, pl.vy, min_out)
              report("player" .. index, i, pl.vx, pl.vy, vx, vy)
              native.teleport(pl.ptr, nx, ny + 7.5)          -- (not swept from where they were)
              native.set_velocity(pl.ptr, vx, vy)
              pl.x, pl.y, pl.vx, pl.vy = nx, ny + 7.5, vx, vy
              recent[index] = clock
              flash(i, nx, ny)
              native.shake(1.5 * fx.shake_scale, 0.8)
              enter_sound(0.9)
              break
            end
          end
        end
      end
    end

    native.each_loose_thing(carry_sword)
  end

  return M
end
