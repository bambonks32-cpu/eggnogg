-- Rules for the guns: drop, pickup, aiming, firing, reloading, throwing, bullets.
-- Each gun in a match is its own instance (weapons.new). Runs once per gameplay
-- tick; lib/draw.lua reads the visual state (pose, kick, reload progress).

return function(native, fx, sound, is_solid, portals)
  local bit = native.bit
  -- Measured with real key presses: down is 0x10 and up is 0x20. Yule's documented
  -- CMD_UP / CMD_DOWN constants are the other way round, so they are not used here.
  local CMD_ATTACK, CMD_JUMP, CMD_DOWN, CMD_UP = 0x01, 0x02, 0x10, 0x20
  local CMD_RELOAD = 0x100               -- not a game command: the mod's own reload key
  local GRAVITY = 0.15

  -- Gun parts relative to the gun sprite's centre (x forward, y down, game pixels).
  local EJECT_X, EJECT_Y = 0, -2

  -- A player's position is at the feet: the 16x16 body cell is centred on x and
  -- ends at the feet (bottom edge 0.15 below y, measured in the game).
  local BODY_TOP = -15.85

  -- For each body frame the game shows (sprite number): the pixel of the cell
  -- where the gun's grip goes, the front shoulder pixel, and the column of that
  -- frame in assets/body.png. Whole pixels only, so the gun always sits on the
  -- body's own pixel grid and moves with the run cycle.
  local ANCHORS = {
    [24] = { gx = 8,  gy = 11, sx = 8,  sy = 7, column = 0 },   -- idle
    [25] = { gx = 9,  gy = 11, sx = 9,  sy = 7, column = 1 },   -- idle, breathing
    [26] = { gx = 8,  gy = 11, sx = 8,  sy = 7, column = 2 },   -- skid / turn
    [8]  = { gx = 8,  gy = 10, sx = 8,  sy = 6, column = 3 },   -- run, rising
    [9]  = { gx = 10, gy = 10, sx = 10, sy = 6, column = 4 },   -- run, falling
    [10] = { gx = 10, gy = 11, sx = 10, sy = 7, column = 5 },   -- run
    -- Ducking and sliding: the game's own body stays (native), the weapon and
    -- arms are placed on it. hy is the grip row for shoulder-held weapons.
    [11] = { gx = 9,  gy = 13, sx = 7,  sy = 11, hy = 13, native = true },   -- duck
    [12] = { gx = 10, gy = 14, sx = 8,  sy = 13, hy = 14, native = true },   -- slide
    -- Melee frames (only seen with a grenade in hand). nx, ny: the fist holding it.
    [32] = { gx = 9,  gy = 11, sx = 10, sy = 7,  column = 7, nx = 14, ny = 8 },  -- punch
    [21] = { gx = 7,  gy = 11, sx = 7,  sy = 7,  column = 8, nx = 10, ny = 9 },  -- after the punch
    [36] = { gx = 5,  gy = 10, sx = 4,  sy = 8,  column = 9, nx = 7,  ny = 9 },  -- kick
  }
  -- Throwing pose: leaning back, grenade held up behind the head.
  local WINDUP_ANCHOR = { gx = 8, gy = 11, sx = 7, sy = 7, column = 10 }
  local FALLBACK_ANCHOR = { gx = 8, gy = 11, sx = 8, sy = 7 }    -- unknown frame: native body stays
  -- Standing reload: a hunched body frame replaces the idle ones.
  local RELOAD_ANCHOR = { gx = 8, gy = 11, sx = 8, sy = 8, column = 6 }

  -- Aim: the gun swings toward its target angle a little each tick, the way a
  -- rapier changes height, and can be fired at any point of the swing.
  local AIM_UP, AIM_DOWN, AIM_SPEED = -45, 90, 11

  -- What makes each weapon different. Cells index assets/ak47.png. Anything not
  -- listed falls back to DEFAULTS.
  local DEFAULTS = {
    auto = false, pellets = 1, spread = 0, life = 150, speed = 1, recoil = 0.5, lift = 1.8,
    kick = 1, shake = 2.4, shot = "shot", reload_tilt = -35, flash_size = 1,
    grip_x = -3.5, grip_y = 0.5, muzzle_x = 8, muzzle_y = -1.5,
    magazine = 8, fire_ticks = 15, reload_ticks = 60, bounce = 0.38, friction = 0.6,
    well_x = 3, well_y = 2, bolt_x = 4, bolt_y = -3,     -- magazine well and bolt handle, from the grip
    fore_x = 4, fore_y = 1,                              -- where the second hand holds, from the grip
    reload_style = "mag",
  }
  local KINDS = {
    ak = {
      label = "AK", auto = true, cell = 0, cell_open = 1, cell_item = 2, casing_on_fire = true,
    },
    shotgun = {
      label = "SG", reload_style = "shell", pellets = 8, spread = 16, life = 18, recoil = 2.6, lift = 4.6, kick = 1.6, shake = 5,
      shot = "blast", flash_size = 2.2, magazine = 2, fire_ticks = 14, reload_tilt = 0,
      cell = 8, cell_open = 9, cell_item = 10,
      cell_barrels = 11, hinge_x = -4, hinge_y = 0,   -- hinge, relative to the sprite centre
      -- Shells go in one at a time: open, then this many ticks per shell, then close.
      shell_ticks = 45, open_ticks = 15, close_ticks = 15, load_x = 1, load_y = -1,
    },
    -- G-17: held out in front with both hands, like a handgun. Reload: one hand
    -- keeps the pistol and thumbs the magazine out (a little shake), the other
    -- fetches a new one, pushes it up into the grip and drops the slide.
    g17 = {
      label = "G17", magazine = 12, fire_ticks = 6, reload_ticks = 80, recoil = 0.25, lift = 1.1,
      kick = 0.7, shake = 1.4, shot = "pistol", flash_size = 0.8, muzzle_x = 2, extended = true,
      arm_upper = 2.5, arm_fore = 3, reload_style = "pistol", reload_tilt = -15,
      well_x = 0, well_y = 3, bolt_x = 2, bolt_y = -2,
      cell = 12, cell_open = 14, cell_item = 13, casing_on_fire = true,
    },
    -- The big two (rifle, RPG) cannot be aimed down on the ground: down makes the
    -- holder duck instead. In the air they aim down like everything else. Both
    -- are heavy: slower running (max_run), lower jumps and harder landings (heavy).
    --
    -- Anti-materiel rifle: bolt action. Each pull of the trigger alternates: fire,
    -- then work the bolt (the spent case flies out), then fire again. Huge round
    -- that goes through players, laser sight, a freeze-frame on every shot.
    sniper = {
      label = "AMR", magazine = 5, fire_ticks = 12, reload_ticks = 170, speed = 2.6, life = 60,
      recoil = 3.4, lift = 5, kick = 2.4, shake = 9, shot = "sniper", flash_size = 2.4,
      muzzle_x = 22, pierce = true, laser = true, duck_on_down = true,
      bolt_action = true, bolt_ticks = 28, freeze = 5, flash_screen = 0.2,
      reload_style = "heavy", reload_tilt = -10, max_run = 1.25, heavy = 0.05,
      fore_x = 7, fore_y = 0, arm_upper = 3, arm_fore = 3.5,   -- support hand on the handguard
      well_x = 3, well_y = 2, bolt_x = -1, bolt_y = -3,
      cell = 16, cell_open = 18, cell_item = 19, cell_ext = 17, casing_cell = 7,
    },
    -- RPG-7: on the shoulder. A slow rocket that speeds up, roars and blows a
    -- hole in the map; the blast kills everyone near it, the shooter included.
    -- Reload: stood upright on the floor, a new rocket pushed into the muzzle.
    rpg = {
      label = "RPG", magazine = 1, fire_ticks = 20, reload_ticks = 160, recoil = 1.8, lift = 2.8,
      kick = 2.4, shake = 7, shot = "rocket", flash_size = 2.2, rocket = true, crater = 36,
      muzzle_x = 7.5, muzzle_y = -0.5, rocket_x = 8, rocket_y = -0.5,
      shoulder = true, duck_on_down = true, grip_x = 1.5, grip_y = 1.5, fore_x = -3, fore_y = 0,
      reload_style = "stand", reload_tilt = 0, max_run = 1.05, heavy = 0.06,
      freeze = 3, flash_screen = 0.12, reach_upper = 3.5, reach_fore = 4.5, arm_upper = 2.5, arm_fore = 3,
      cell = 20, cell_item = 22,
    },
    -- Grenade: the reload key pulls the pin. Attack works the way it does with a
    -- rapier: tap for an ordinary melee attack (grenade still in the fist); hold
    -- and the thrower winds up and stays in the pose; let go and it flies, pinned
    -- or not. Heavier than a gun: more friction, less bounce.
    -- Portal gun: each pull shoots a bolt, alternating portal 1 and portal 2
    -- (lib/portal.lua opens them where the bolts land). No ammo and no reload,
    -- just a short wait between shots; it never hurts anyone by itself.
    portal = {
      label = "PRTL", portal = true, aim_up = -90, magazine = 1, fire_ticks = 18, recoil = 0.3, lift = 0.6,
      kick = 0.9, shake = 1.2, muzzle_x = 8, muzzle_y = -1, bolt_speed = 6.5,
      cell = 27, cell_open = 27, cell_item = 28,
    },
    grenade = {
      label = "NADE", grenade = true, magazine = 1, grip_x = 0, grip_y = 2.5,
      cell = 24, cell_unpinned = 25, cell_item = 26, bounce = 0.22, friction = 0.45,
      fuse_ticks = 300, throw_hold = 10,
    },
  }
  for _, kind in pairs(KINDS) do
    for key, value in pairs(DEFAULTS) do
      if kind[key] == nil then kind[key] = value end
    end
  end

  local BLAST_RADIUS = 30

  local function rnd(a, b) return a + math.random() * (b - a) end

  local function ease(t)
    t = math.max(0, math.min(1, t))
    return t * t * (3 - 2 * t)
  end

  -- Shared with vehicles (lib/tank.lua): players riding inside one (no bullet or
  -- blast reaches them), solid things that are not map tiles, and freeze-frame
  -- requests that main.lua collects every tick.
  local crew = { [0] = false, [1] = false }
  local obstacles = {}
  local vehicles = {}                     -- things a player can climb onto with down + jump
  local freeze_request = 0
  local function request_freeze(ticks) freeze_request = math.max(freeze_request, ticks) end
  local function take_freeze()
    local ticks = freeze_request
    freeze_request = 0
    return ticks
  end
  local function obstacle_at(x, y)
    for i = 1, #obstacles do
      if obstacles[i].solid_at(x, y) then return obstacles[i] end
    end
    return nil
  end
  local function solid_any(x, y) return is_solid(x, y) or obstacle_at(x, y) ~= nil end

  -- After putting a weapon down (down + jump) a player cannot pick anything up
  -- until they let go of down or jump, so a weapon is never swapped for another
  -- one lying underneath it in the same move.
  local locks = { [0] = false, [1] = false }
  local function update_locks(cmds)
    for index = 0, 1 do
      local cmd = cmds[index] or 0
      if bit.band(cmd, CMD_DOWN) == 0 or bit.band(cmd, CMD_JUMP) == 0 then locks[index] = false end
    end
  end

  -- Tiles a blast is about to remove, and smoke left hanging over the hole.
  local world = { pending = {}, smokers = {} }

  -- Blow one map tile to pieces: chunks in the tile's own colour thrown away
  -- from the blast, grit, dust and a puff of smoke.
  local function shatter(job)
    local id, _, r, g, b = native.destroy_tile(job.col, job.row)
    if not id then return false end
    local dx, dy = job.x - job.bx, job.y - job.by
    local dist = math.max(1, math.sqrt(dx * dx + dy * dy))
    dx, dy = dx / dist, dy / dist
    for _ = 1, 7 do                                         -- big chunks
      local shade = rnd(0.62, 1)
      fx.pixel(job.x + rnd(-6, 6), job.y + rnd(-6, 6),
        dx * rnd(1.2, 5) + rnd(-1.4, 1.4), dy * rnd(1, 4) - rnd(1.5, 5.5),
        math.random(90, 170), r * shade, g * shade, b * shade,
        { size = math.random(2, 4), gravity = 0.17, bounce = 0.34 })
    end
    for _ = 1, 6 do                                         -- grit
      fx.pixel(job.x + rnd(-7, 7), job.y + rnd(-7, 7), dx * rnd(0.5, 6) + rnd(-2, 2), -rnd(0.5, 6.5),
        math.random(40, 110), r, g, b, { gravity = 0.15, bounce = 0.4 })
    end
    fx.dust(job.x, job.y, 5)
    if math.random() < 0.6 then fx.smoke(job.x, job.y, 1) end
    return true
  end

  -- Carve a ragged hole of about `radius` pixels around a blast. The middle goes
  -- at once and the rest crumbles outward over the next few ticks.
  local function crater(x, y, radius)
    local cols, rows, tw, th = native.map_cells()
    if tw <= 0 or th <= 0 then return end
    for row = math.floor((y - radius) / th) - 1, math.floor((y + radius) / th) + 1 do
      for col = math.floor((x - radius) / tw) - 1, math.floor((x + radius) / tw) + 1 do
        local tx, ty = (col + 0.5) * tw, (row + 0.5) * th
        local dist = math.sqrt((tx - x) ^ 2 + (ty - y) ^ 2)
        if dist < radius + rnd(-5, 5) and col >= 0 and row >= 0 and col < cols and row < rows then
          world.pending[#world.pending + 1] = {
            col = col, row = row, x = tx, y = ty, bx = x, by = y + 6, delay = math.floor(dist / 7),
          }
        end
      end
    end
    for _ = 1, 4 do                                         -- the hole keeps smoking for a while
      world.smokers[#world.smokers + 1] = { x = x + rnd(-radius, radius) * 0.7, y = y + rnd(-6, 10), life = math.random(60, 130) }
    end
  end

  -- Once per tick (main.lua), whatever weapons exist.
  local function tick_world()
    local keep, broke = 0, 0
    for i = 1, #world.pending do
      local job = world.pending[i]
      job.delay = job.delay - 1
      if job.delay <= 0 then
        if shatter(job) then broke = broke + 1 end
      else
        keep = keep + 1
        world.pending[keep] = job
      end
    end
    for i = keep + 1, #world.pending do world.pending[i] = nil end
    if broke > 0 then
      native.shake(1.6 * broke * fx.shake_scale, 0.9, 14)
      sound.play("rubble", 0.9)
    end
    keep = 0
    for i = 1, #world.smokers do
      local m = world.smokers[i]
      m.life = m.life - 1
      if m.life % 7 == 0 then fx.smoke(m.x, m.y, 1) end
      if m.life % 11 == 0 then fx.pixel(m.x, m.y, rnd(-0.3, 0.3), -rnd(0.4, 1.1), 30, 1, 0.6, 0.15, { gravity = -0.01 }) end
      if m.life > 0 then
        keep = keep + 1
        world.smokers[keep] = m
      end
    end
    for i = keep + 1, #world.smokers do world.smokers[i] = nil end
  end

  local function reset_world() world.pending, world.smokers = {}, {} end

  -- Everything near a blast dies or gets thrown; mines go off; the screen jumps.
  -- hole: radius in pixels of map to destroy (rockets), or nil.
  local function explode_at(x, y, hole, players)
    local freeze = 0
    local big = hole and 1.35 or 1
    -- A blocky white flash, then the fireball: fat squares that shrink as they fly.
    fx.pixel(x - 9 * big, y - 9 * big, 0, 0, 3, 1, 1, 1, { size = math.floor(18 * big), gravity = 0 })
    fx.pixel(x - 13 * big, y - 5 * big, 0, 0, 2, 1, 1, 1, { size = math.floor(26 * big), gravity = 0 })
    fx.pixel(x - 5 * big, y - 13 * big, 0, 0, 2, 1, 1, 1, { size = math.floor(10 * big), gravity = 0 })
    fx.pixel(x - 5 * big, y + 3 * big, 0, 0, 2, 1, 1, 1, { size = math.floor(10 * big), gravity = 0 })
    for _ = 1, math.floor(16 * big) do
      local a, v = rnd(0, math.pi * 2), rnd(0.6, 3.4) * big
      local hot = math.random() < 0.5
      fx.pixel(x + math.cos(a) * 4, y + math.sin(a) * 4, math.cos(a) * v, math.sin(a) * v - 0.4,
        math.random(10, 22), 1, hot and 0.84 or 0.5, hot and 0.25 or 0,
        { size = math.random(4, 7), gravity = -0.02, drag = 0.88, shrink = true })
    end
    fx.ring(x, y, 1, 1, 1, 3.6 * big)
    fx.ring(x, y, 1, 0.55, 0, 2.5 * big)
    fx.burst(x, y, math.floor(40 * big), 6.5, 26, 1, 0.75, 0.2, { gravity = 0.1, bounce = 0.3 })   -- embers
    fx.burst(x, y, 20, 4, 30, 1, 1, 1, { gravity = 0.06, drag = 0.95 })
    fx.smoke(x, y, math.floor(10 * big))
    native.shake(12 * big * fx.shake_scale, 0.92, 16)
    sound.play("boom", 1)
    freeze = hole and 10 or 7                             -- freeze-frame: the whole game flinches
    fx.flash(hole and 0.55 or 0.4)
    if hole then crater(x, y, hole) end
    for index = 0, 1 do
      local p = players and players[index]
      if p and not p.dead and not crew[index] then
        local dx, dy = p.x - x, (p.y - 7) - y
        local dist = math.sqrt(dx * dx + dy * dy)
        local away = dx >= 0 and 1 or -1
        if dist < BLAST_RADIUS * big then
          native.kill(p)
          native.add_velocity(p.ptr, away * 3.5, -3.2)
          p.dead = true
          freeze = 12
        elseif dist < BLAST_RADIUS * 2.2 then              -- outside the kill zone: thrown, not killed
          native.set_velocity(p.ptr, away * 3, -2.4)
        end
      end
    end
    for ox = -32, 32, 8 do
      for oy = -32, 32, 8 do
        if native.mine_at(x + ox, y + oy) then native.trigger_mine(x + ox, y + oy) end
      end
    end
    native.each_loose_thing(function(_, ptr, tx, ty)
      if math.abs(tx - x) < 56 and math.abs(ty - y) < 56 then
        native.add_velocity(ptr, (tx >= x and 1 or -1) * 2.8, -2.8)
      end
    end)
    for i = 1, #obstacles do
      if obstacles[i].blast then obstacles[i].blast(x, y, hole) end
    end
    return freeze
  end


  -- Gun-space offset -> world offset for a gun facing `face`, rotated `degrees`
  -- (negative = muzzle up).
  local function rotate(lx, ly, face, degrees)
    local a = math.rad(degrees)
    local c, s = math.cos(a), math.sin(a)
    return face * (lx * c - ly * s), lx * s + ly * c
  end

  -- kind: "ak" or "shotgun". settings: magazine, fire_ticks, reload_ticks,
  -- bullet_speed, drop_min_seconds, drop_max_seconds, drop_anywhere.
  -- is_armed(index): does that player already hold another gun?
  -- Where something dropped in near world x comes down: a floor with open space
  -- `height` pixels high over it, `half` pixels either side, inside the map (so
  -- never up on the map's roof). Of the floors under x, the one nearest the
  -- players (view.focus_y); if x has none, the nearest x in the same room that
  -- has one. Returns x, the floor's y and the top of the open space over it.
  local function floor_under(x, half, height, focus_y, map_h)
    local cols = half > 0 and { x - half, x, x + half } or { x }
    local best_y, best_top, best_d, top
    for y = 0, map_h - 1, 2 do
      local free = true
      for i = 1, #cols do
        if is_solid(cols[i], y) then free = false break end
      end
      if free then
        top = top or y
      elseif top then
        if y - top >= height then
          local d = math.abs(y - focus_y)
          if not best_d or d < best_d then best_y, best_top, best_d = y, top, d end
        end
        top = nil
      end
    end
    return best_y, best_top
  end

  local function find_landing(x, half, height, view)
    local room_w = view.room_w or 528
    local left = math.floor(x / room_w) * room_w
    for k = 0, 12 do
      for sign = 1, -1, -2 do
        local cx = x + sign * k * 40
        if (k > 0 or sign == 1) and cx >= left + half + 6 and cx <= left + room_w - half - 6 then
          local y, top = floor_under(cx, half, height, view.focus_y or 144, view.map_h or 192)
          if y then return cx, y, top end
        end
      end
    end
  end

  local function new(kind, settings, is_armed)
    local spec = KINDS[kind]
    for _, key in ipairs({ "magazine", "fire_ticks", "reload_ticks", "fuse_ticks" }) do
      if settings[key] == nil then settings[key] = spec[key] end
    end
    local W = { kind = kind, spec = spec, cfg = settings, rotate = rotate }
    local GRIP_X, GRIP_Y, MUZZLE_X, MUZZLE_Y = spec.grip_x, spec.grip_y, spec.muzzle_x, spec.muzzle_y

    W.state = {
      mode = "hidden", timer = 0, pinned = true, fuse = nil, hold = 0, melee = 0, windup = 0, blink = 0,
      chambered = true, spent = false, bolt = 0, bolt_total = 1, follow = 0, fall = 0,
      x = 0, y = 0, vx = 0, vy = 0, angle = 0, spin = 0, resting = false,
      holder = nil, thrower = nil, nograb = 0, face = 1, aim = 0,
      ammo = settings.magazine, cool = 0, reload = 0,
      kick = 0, flash = 0, age = 0, jitter = 0, hitstop = 0, dip = 0, reload_total = 1,
      bullets = {}, stun = { [0] = 0, [1] = 0 }, stun_dir = { [0] = 1, [1] = 1 },
    }

    -- Visual tilt of a held gun: the aim angle plus recoil, rattle and reload.
    function W.held_angle()
      local s = W.state
      if spec.grenade then return 0 end
      local angle = s.aim - s.kick * 9
      if s.jitter > 0 then angle = angle + (s.jitter % 2 == 0 and 7 or -7) end   -- dry-fire rattle
      if s.bolt > 0 then                                          -- working the bolt tips the gun up
        angle = angle - 7 * math.sin(math.pi * W.bolt_progress())
      end
      if s.reload > 0 then
        local elapsed = s.reload_total - s.reload
        local tilt = math.min(1, elapsed / 9, s.reload / 9)        -- ease in and out over 9 ticks
        angle = angle * (1 - tilt) + spec.reload_tilt * tilt
      end
      return angle
    end

    function W.bolt_progress()
      local s = W.state
      if s.bolt <= 0 then return nil end
      return 1 - s.bolt / s.bolt_total
    end

    -- RPG reload: 0 = on the shoulder, 1 = standing upright on the floor.
    function W.stand_amount()
      local pr = W.reload_progress()
      if not pr or spec.reload_style ~= "stand" then return 0 end
      if pr < 0.15 then return ease(pr / 0.15) end
      if pr < 0.72 then return 1 end
      if pr < 0.86 then return 1 - ease((pr - 0.72) / 0.14) end
      return 0
    end

    -- G-17 reload: how far the pistol is pulled in from arm's length (0..1).
    function W.pistol_close()
      local pr = W.reload_progress()
      if not pr or not spec.extended then return 0 end
      if pr < 0.1 then return ease(pr / 0.1) end
      if pr > 0.88 then return 1 - ease((pr - 0.88) / 0.12) end
      return 1
    end

    function W.reload_progress()
      local s = W.state
      if s.reload <= 0 then return nil end
      return 1 - s.reload / s.reload_total
    end

    -- How far the barrels are folded down, in degrees (0 = shut, 90 = fully open).
    -- They swing down as the gun is broken open, stay down while shells go in,
    -- and are slammed shut in the last few ticks.
    function W.hinge_angle()
      local s = W.state
      if s.reload <= 0 or not spec.cell_barrels then return 0 end
      local elapsed = s.reload_total - s.reload
      if elapsed < spec.open_ticks then
        local t = elapsed / spec.open_ticks
        return 90 * (1 - (1 - t) * (1 - t))                  -- fast at first, easing in
      end
      if s.reload <= 6 then return 0 end                      -- shut
      if s.reload <= 10 then return 90 * (s.reload - 6) / 4 end   -- the slam: 90 degrees in 4 ticks
      return 90
    end

    -- Shell-by-shell reload (shotgun): which step is playing and how far along.
    -- Returns "open" | "shell" | "close", 0..1 within the step.
    function W.shell_step()
      local s = W.state
      if s.reload <= 0 or not spec.shell_ticks then return nil end
      local elapsed = s.reload_total - s.reload
      if elapsed < spec.open_ticks then return "open", elapsed / spec.open_ticks end
      if s.reload <= spec.close_ticks then return "close", 1 - s.reload / spec.close_ticks end
      return "shell", ((elapsed - spec.open_ticks) % spec.shell_ticks) / spec.shell_ticks
    end

    -- Everything needed to place and draw a held gun for player p.
    -- Cell coordinates are for a body facing right; mirror x for facing left.
    function W.pose(p)
      local s = W.state
      local anchor = ANCHORS[p.sprite]
      if anchor then s.last_anchor = anchor end
      local replace = anchor ~= nil and not anchor.native
      anchor = anchor or s.last_anchor or FALLBACK_ANCHOR
      local reloading = W.reload_progress()
      local hunch = spec.reload_style == "mag" or spec.reload_style == "heavy" or spec.reload_style == "shell"
      if replace and hunch and reloading and reloading > 0.08 and reloading < 0.9 and anchor.column <= 2 then
        anchor = RELOAD_ANCHOR
      end
      if replace and spec.grenade and s.windup > 0 and anchor.column <= 2 then anchor = WINDUP_ANCHOR end
      local angle = W.held_angle()
      local kick = math.floor(s.kick * 2 + 0.5)                -- recoil in whole pixels
      local jolt = s.jitter > 0 and (s.jitter % 2 == 0 and -1 or 0) or 0
      local gx, gy = anchor.gx - kick, anchor.gy + jolt
      if spec.shoulder then gy = (anchor.hy or anchor.sy + 2) + jolt end   -- tube along the shoulder line
      if spec.extended then                                    -- held out at chest height
        local close = W.pistol_close()
        gx = math.floor(anchor.sx + 3 - 2 * close + 0.5) - kick
        gy = math.floor(anchor.sy + 2 + 2 * close + 0.5) + jolt
      end
      if spec.grenade then
        if s.windup > 0 then                                   -- up behind the head
          gx, gy = anchor.sx - 3, anchor.sy - 4 + (s.windup_aim or 0) * 2
        else
          gx, gy = anchor.nx or (anchor.gx + 1), anchor.ny or (anchor.gy - 1)
        end
      end
      -- The whole body dips a pixel on each slap, shell and rack.
      local dip = s.dip > 0 and 1 or 0
      -- Whole game pixels: the armed player is drawn on the world's pixel grid.
      local left = math.floor(p.x + 0.5) - 8
      local top = math.floor(p.y + BODY_TOP + 0.5) + dip
      local grip_x = s.face > 0 and (left + gx + 0.5) or (left + 16 - gx - 0.5)
      local grip_y = top + gy + 0.5
      local ox, oy = rotate(-GRIP_X, -GRIP_Y, s.face, angle)    -- grip -> gun sprite centre
      local cx, cy = grip_x + ox, grip_y + oy
      local stand = W.stand_amount()
      if stand > 0 then
        -- Swing the tube down to stand on its rear end, upright, just in front.
        local floor_y = math.floor(p.y + BODY_TOP + 0.5) + 16
        local base_x = s.face > 0 and (left + 13.5) or (left + 16 - 13.5)
        local rx, ry = rotate(-7.5, -0.5, s.face, -90)          -- rear end, from the sprite centre
        local tx, ty = base_x - rx, floor_y - ry
        cx, cy = cx + (tx - cx) * stand, cy + (ty - cy) * stand
        angle = angle + (-90 - angle) * stand
        local wx, wy = rotate(GRIP_X, GRIP_Y, s.face, angle)    -- the grip moves with it
        wx, wy = cx + wx, cy + wy
        gx = math.floor((s.face > 0 and (wx - left - 0.5) or (left + 16 - wx - 0.5)) + 0.5)
        gy = math.floor(wy - top)
      end
      return {
        replace = replace, column = anchor.column, face = s.face, angle = angle,
        gx = gx, gy = gy, sx = anchor.sx, sy = anchor.sy, hip = anchor.gy, left = left, top = top,
        cx = cx, cy = cy, stand = stand,
      }
    end

    -- The thrower's follow-through after a grenade leaves the hand: the arm
    -- swings out in front for a few ticks.
    function W.follow_pose(p)
      local s = W.state
      local anchor = ANCHORS[p.sprite] or FALLBACK_ANCHOR
      if anchor.column and anchor.column <= 2 then anchor = ANCHORS[32] end
      return {
        replace = true, column = anchor.column, face = s.follow_face or 1,
        sx = anchor.sx, sy = anchor.sy, hip = anchor.gy,
        left = math.floor(p.x + 0.5) - 8, top = math.floor(p.y + BODY_TOP + 0.5), t = s.follow / 10,
      }
    end

    function W.held_centre(p)
      local s = W.state
      if s.mode == "riding" and s.ride then return s.ride.cx, s.ride.cy, s.ride.angle end
      local pose = W.pose(p)
      return pose.cx, pose.cy, pose.angle
    end

    -- Should the mod draw this player's body itself (and the game hide its own)?
    function W.replaces_body(index, p)
      local s = W.state
      if p == nil or p.dead or ANCHORS[p.sprite] == nil or ANCHORS[p.sprite].native then return false end
      if s.mode == "held" and s.holder == index then return true end
      return s.follow > 0 and s.follow_index == index
    end

    function W.holds(index)
      local s = W.state
      return (s.mode == "held" or s.mode == "riding") and s.holder == index
    end

    local function release(x, y, vx, vy, spin)
      local s = W.state
      s.mode, s.holder = "loose", nil
      s.x, s.y, s.vx, s.vy = x, y, vx, vy
      s.spin, s.resting, s.reload, s.kick, s.jitter, s.aim = spin or 0, false, 0, 0, 0, 0
      s.laser, s.bolt, s.hold, s.windup = nil, 0, 0, 0
    end

    local function pick_drop_x(view)
      local room_w = view.room_w
      local rooms = math.max(1, math.floor(view.map_w / room_w + 0.5))
      local room = math.floor(view.cam_x / room_w)
      if settings.drop_anywhere then
        room = math.random(0, rooms - 1)
      else
        room = room + math.random(-1, 1)
      end
      room = math.max(0, math.min(rooms - 1, room))
      return room * room_w + math.random(40, room_w - 40)
    end

    -- Dev hook: announce a drop at world x right now.
    function W.force_drop(x)
      local s = W.state
      s.mode, s.timer, s.tx = "warning", 90, x
    end

    -- Called by the drop timer in main.lua: announce this weapon, then it falls in.
    function W.drop(view)
      local s = W.state
      s.mode, s.timer, s.tx = "warning", 120, pick_drop_x(view)
      s.ammo, s.pinned, s.fuse = settings.magazine, true, nil
      s.chambered, s.spent = true, false
    end

    local function explode(x, y, hole)
      W.state.hitstop = math.max(W.state.hitstop, explode_at(x, y, hole, W.players))
    end

    -- A grenade's fuse runs wherever it is: in a hand, in the air, on the floor.
    local function tick_fuse()
      local s = W.state
      if s.blink > 0 then s.blink = s.blink - 1 end
      if not s.fuse then return end
      s.fuse = s.fuse - 1
      local every = s.fuse < 60 and 6 or (s.fuse < 120 and 12 or 24)
      if s.fuse % every == 0 then
        sound.play("fuse", 0.7)
        s.blink = 3
        fx.burst(s.x, s.y - 2, 2, 1.5, 6, 1, 0.9, 0.3, { gravity = 0.05 })
      end
      if s.fuse <= 0 then
        explode(s.x, s.y)
        s.mode, s.holder, s.fuse, s.pinned, s.thrower = "hidden", nil, nil, true, nil
      end
    end

    local function tick_warning(view)
      local s = W.state
      if s.timer == 120 or s.timer == 60 then sound.play("warn", 0.35) end   -- two soft blips, no more
      s.timer = s.timer - 1
      local view_top = view.cam_y - view.cam_h / 2
      if s.timer > 0 and s.ty then return end
      -- Fall in over a real floor (found again on the last tick: the map may
      -- have been blown apart meanwhile), from the top of the view or from
      -- under the ceiling, whichever is lower.
      local x, floor, top = find_landing(s.tx, 0, 12, view)
      if not x then x, floor, top = s.tx, view.cam_y, view_top end
      s.tx, s.ty = x, math.min(floor - 6, math.max(top + 6, view_top + 10))
      if s.timer > 0 then return end
      release(s.tx, s.ty, 0, 0.5, 13)
      s.ty = nil
    end

    local function knock_back(victim, dir)
      local s = W.state
      native.set_velocity(victim.ptr, dir * 3.5, -2.6)
      s.stun[victim.index], s.stun_dir[victim.index] = 26, dir
      fx.ring(victim.x, victim.y - 7, 1, 1, 1, 1.4)
      fx.burst(victim.x, victim.y - 8, 10, 2.2, 10, 1, 1, 1, { gravity = 0.1 })
      native.shake(3 * fx.shake_scale, 0.85)
      sound.play("thud", 1)
    end

    -- Picked up exactly the way rapiers are: duck or slide on it, which in both
    -- cases means holding down and jump together. Running over it does nothing.
    local function wants_pickup(cmd)
      return bit.band(cmd, CMD_DOWN) ~= 0 and bit.band(cmd, CMD_JUMP) ~= 0
    end

    local function tick_loose(players, cmds)
      local s = W.state
      if s.nograb > 0 then s.nograb = s.nograb - 1 end
      s.age = s.age + 1

      if portals.carry_item(s, 7, 3) then   -- 7: loose items meet walls that far out
        s.resting = false
      end
      if not s.resting then
        s.vy = math.min(s.vy + GRAVITY, 5)
        local nx = s.x + s.vx
        if s.vx ~= 0 and solid_any(nx + (s.vx > 0 and 7 or -7), s.y) then
          s.vx, nx = -s.vx * 0.4, s.x
          fx.dust(s.x, s.y, 3)
        end
        local ny = s.y + s.vy
        if s.vy > 0 and solid_any(nx, ny + 3) then
          while solid_any(nx, ny + 2.5) and ny > s.y - 8 do ny = ny - 0.5 end
          if s.vy > 1.1 then                 -- bounce (a grenade is dead and grippy: low bounce, high friction)
            sound.play("thud", math.min(1, s.vy / 4))
            fx.dust(nx, ny + 3, 4 + math.floor(s.vy * 2))
            if s.vy > 2.5 then native.shake(1.2 * fx.shake_scale, 0.8) end
            s.vy, s.vx, s.spin = -s.vy * spec.bounce, s.vx * spec.friction, s.spin * 0.5
          else                               -- settle
            s.vy, s.vx, s.spin, s.angle, s.resting, s.thrower = 0, 0, 0, 0, true, nil
            nx, ny = math.floor(nx + 0.5), math.floor(ny + 0.5)     -- rest on the pixel grid
          end
        elseif s.vy < 0 and solid_any(nx, ny - 3) then
          s.vy = 0
        end
        s.x, s.y = nx, ny
        s.angle = s.angle + s.spin
      elseif not solid_any(s.x, s.y + 4) then
        s.resting = false                    -- the floor went away
      end

      for index = 0, 1 do
        local p = players[index]
        if p and not p.dead and math.abs(p.x - s.x) < 9 and s.y > p.y - 16 and s.y < p.y + 4 then
          if s.thrower ~= nil and s.thrower ~= index and not s.resting then
            knock_back(p, s.vx >= 0 and 1 or -1)
            s.thrower, s.nograb = nil, 30
            s.vx, s.vy, s.spin = -s.vx * 0.3, -2, -s.spin
          elseif s.nograb <= 0 and not p.has_sword and not is_armed(index) and not locks[index]
                 and wants_pickup(cmds[index] or 0) then
            s.mode, s.holder, s.thrower = "held", index, nil
            s.hold, s.melee, s.windup = -1, 0, 0
            s.face = p.facing ~= 0 and p.facing or 1
            s.kick, s.cool, s.angle, s.spin, s.aim = 0.6, 10, 0, 0, 0
            -- No sparkle: just the game's own pickup ring, pitched down, and the
            -- gun being racked.
            sound.pickup()
            return
          end
        end
      end
    end

    local function eject_casing(p, big)
      local s = W.state
      local cx, cy, angle = W.held_centre(p)
      local ex, ey = rotate(EJECT_X, EJECT_Y, s.face, angle)
      fx.debris(big and spec.casing_cell or 6, cx + ex, cy + ey, -s.face * rnd(0.8, 1.6) + p.vx * 0.5,
        big and rnd(-3.2, -2.4) or rnd(-2.6, -1.6), 90, {
        bounce = 0.45, spin = 25 * s.face,
        on_bounce = function(c) if not c.tinked then c.tinked = true; sound.play("casing", big and 0.9 or 0.5) end end,
      })
      if big then fx.smoke(cx + ex, cy + ey, 1) end
    end

    local function drop_mag(p, heavy)
      local s = W.state
      local cx, cy = W.held_centre(p)
      fx.debris(spec.cell_item, cx, cy + 2, -s.face * 0.3 + p.vx * 0.5, 0.4, 110, {
        bounce = heavy and 0.15 or 0.35, spin = (heavy and 4 or 9) * s.face,
        on_bounce = function(c)
          if not c.tinked then
            c.tinked = true
            sound.play(heavy and "mag_heavy_out" or "mag_out", 0.6)
            if heavy then fx.dust(c.x, c.y + 2, 5) end
          end
        end })
    end

    local function fire(p)
      local s = W.state
      local cx, cy, angle = W.held_centre(p)
      local mx, my = rotate(MUZZLE_X, MUZZLE_Y, s.face, s.aim)
      mx, my = cx + mx, cy + my
      local ax, ay = rotate(1, 0, s.face, s.aim)             -- where the barrel points right now
      for _ = 1, spec.pellets do
        local a = s.aim + (spec.spread > 0 and rnd(-spec.spread, spec.spread) or 0)
        local dx, dy = rotate(1, 0, s.face, a)
        local speed = settings.bullet_speed * spec.speed * (spec.pellets > 1 and rnd(0.8, 1.15) or 1)
        if spec.rocket then speed = 1.3 end                -- leaves the tube slowly, then picks up speed
        s.bullets[#s.bullets + 1] = {
          x = mx, y = my, vx = dx * speed, vy = dy * speed, age = 0,
          owner = s.holder, life = spec.rocket and 260 or (spec.life + (spec.pellets > 1 and math.random(-4, 4) or 0)),
          angle = a, face = s.face, pellet = spec.pellets > 1, pierce = spec.pierce, rocket = spec.rocket,
          heavy = spec.freeze ~= nil,
        }
      end
      s.ammo, s.cool, s.kick, s.flash = s.ammo - 1, settings.fire_ticks, spec.kick, 3
      s.flash_x, s.flash_y, s.flash_angle = mx, my, s.aim
      if spec.bolt_action then s.chambered, s.spent = false, true end
      if spec.freeze then                                 -- a short freeze-frame and a flash: it hits hard
        s.hitstop = math.max(s.hitstop, spec.freeze)
        fx.flash(spec.flash_screen or 0.1)
      end

      if spec.casing_on_fire then
        local ex, ey = rotate(EJECT_X, EJECT_Y, s.face, angle)
        fx.debris(6, cx + ex, cy + ey, -s.face * rnd(0.6, 1.4) + p.vx * 0.5, rnd(-2.6, -1.6), 70, {
          bounce = 0.45, spin = 25 * s.face,
          on_bounce = function(c) if not c.tinked then c.tinked = true; sound.play("casing", 0.5) end end,
        })
      end
      fx.burst(mx, my, 5 + spec.pellets, 2.4 + spec.kick, 5, 1, 0.84, 0.25, { gravity = 0.02, drag = 0.9 })
      fx.burst(mx, my, 6, 3.2, 4, 1, 1, 1, { gravity = 0, drag = 0.85 })
      fx.ring(mx + ax * 3, my + ay * 3, 1, 0.9, 0.5, 0.5 + spec.kick * 0.3)
      fx.smoke(mx + ax * 2, my + ay * 2, spec.pellets > 1 and 3 or 1)
      if spec.freeze and not spec.rocket then             -- the rifle: a blast of smoke and a shock ring
        fx.ring(mx + ax * 6, my + ay * 6, 1, 1, 1, 1.6)
        fx.smoke(mx + ax * 4, my + ay * 4, 4)
        fx.burst(mx, my, 14, 4.5, 8, 1, 0.9, 0.5, { gravity = 0.03, drag = 0.88 })
      end
      if spec.rocket then                                  -- backblast out of the rear of the tube
        fx.smoke(cx - ax * 11, cy - ay * 11, 8)
        fx.burst(cx - ax * 10, cy - ay * 10, 18, 3.5, 10, 1, 0.8, 0.3, { gravity = 0.02 })
        fx.ring(cx - ax * 12, cy - ay * 12, 1, 0.8, 0.4, 1.4)
        fx.dust(p.x, p.y, 6)
      end
      native.shake(spec.shake * fx.shake_scale, 0.84, spec.freeze and 12 or nil)

      -- Recoil pushes the shooter away from where the barrel points. Fired
      -- downward it lifts them: hold the trigger and you briefly fly.
      if ay > 0.3 then
        native.set_velocity(p.ptr, p.vx - ax * spec.recoil, math.min(p.vy, 0) - spec.lift * ay)
      else
        native.add_velocity(p.ptr, -ax * spec.recoil, -ay * spec.recoil)
      end
      sound.play(spec.shot, 1)
    end

    -- Pulling the trigger on an empty gun: it rattles, clicks and coughs smoke.
    -- That is the only "out of ammo" signal; reloading is the player's job.
    local function dry_fire(p)
      local s = W.state
      local cx, cy, angle = W.held_centre(p)
      local mx, my = rotate(MUZZLE_X, MUZZLE_Y, s.face, s.aim)
      local ex, ey = rotate(EJECT_X, EJECT_Y, s.face, angle)
      s.jitter, s.kick, s.cool = 10, 0.4, math.max(12, settings.fire_ticks)
      fx.smoke(cx + mx, cy + my, 2)
      fx.smoke(cx + ex, cy + ey, 1)
      sound.play("dry", 1)
    end

    local function start_reload(p)
      local s = W.state
      local style = spec.reload_style
      if style == "shell" then                             -- open + one step per missing shell + close
        s.reload_total = spec.open_ticks + spec.shell_ticks * (settings.magazine - s.ammo) + spec.close_ticks
      else
        s.reload_total = settings.reload_ticks
      end
      s.reload = s.reload_total
      local cx, cy = W.held_centre(p)
      if style == "mag" then                               -- the AK drops its magazine straight away
        drop_mag(p, false)
        sound.play("mag_out", 0.8)
      elseif style == "shell" then                         -- the shotgun kicks out its spent shells
        for i = 1, settings.magazine - s.ammo do
          fx.debris(spec.cell_item, cx, cy - 1, -s.face * (0.8 + i * 0.4) + p.vx * 0.5, -1.8, 80, { bounce = 0.4, spin = 20 * s.face,
            on_bounce = function(c) if not c.tinked then c.tinked = true; sound.play("casing", 0.6) end end })
        end
        fx.smoke(cx, cy - 2, 2)
        sound.play("mag_out", 0.8)
      elseif style == "stand" then
        sound.play("throw", 0.5)
      end
    end

    local function crossed(before, after, at) return before < at and after >= at end

    -- Reload milestones for the styles that are not shell by shell.
    local function reload_events(p, before, after)
      local s = W.state
      local style = spec.reload_style
      if style == "mag" then
        if crossed(before, after, 0.55) then sound.play("mag_in", 0.9); s.kick, s.dip = 0.5, 5 end
        if crossed(before, after, 0.85) then sound.play("bolt", 0.9); s.kick, s.dip = 1, 5 end
      elseif style == "pistol" then
        if crossed(before, after, 0.12) then s.jitter = 8; sound.play("dry", 0.4) end   -- thumb on the release
        if crossed(before, after, 0.18) then drop_mag(p, false); sound.play("mag_out", 0.8) end
        if crossed(before, after, 0.70) then
          s.ammo = settings.magazine; s.kick, s.dip = 0.6, 5; sound.play("mag_in", 1)
        end
        if crossed(before, after, 0.82) then s.kick = 1.3; sound.play("pistol_slide", 1) end
      elseif style == "heavy" then
        if crossed(before, after, 0.14) then
          s.jitter = 6; drop_mag(p, true); sound.play("mag_heavy_out", 1)
        end
        if crossed(before, after, 0.56) then
          s.ammo = settings.magazine; s.kick, s.dip = 1, 7
          native.shake(1.6 * fx.shake_scale, 0.85)
          sound.play("mag_heavy_in", 1)
        end
        if crossed(before, after, 0.74) then sound.play("amr_bolt_up", 0.9) end
        if crossed(before, after, 0.80) then
          if s.spent then eject_casing(p, true); s.spent = false end
          s.kick = 0.8; sound.play("amr_bolt_back", 1)
        end
        if crossed(before, after, 0.88) then
          s.chambered = s.ammo > 0; s.kick, s.dip = 1, 6; sound.play("amr_bolt_fwd", 1)
        end
      elseif style == "stand" then
        local base_x = p.x + s.face * 5.5
        if crossed(before, after, 0.15) then                -- the tube hits the floor
          s.dip = 6; fx.dust(base_x, p.y, 8); native.shake(2.2 * fx.shake_scale, 0.85)
          sound.play("rpg_set", 1)
        end
        if crossed(before, after, 0.30) then sound.play("mag_out", 0.5) end        -- grabs a rocket
        if crossed(before, after, 0.62) then                -- pushed home
          s.ammo, s.dip = 1, 6; native.shake(1.2 * fx.shake_scale, 0.85)
          fx.dust(base_x, p.y, 3)
          sound.play("rpg_load", 1)
        end
        if crossed(before, after, 0.72) then s.dip = 8; sound.play("throw", 0.8) end  -- heaved back up
        if crossed(before, after, 0.86) then
          s.kick, s.dip = 1.2, 6; native.shake(1.6 * fx.shake_scale, 0.85)
          sound.play("rpg_set", 0.7)
        end
      end
    end

    local function tick_held(players, cmds, pressed, out)
      local s = W.state
      local p = players[s.holder]
      s.kick = s.kick * 0.72
      if s.kick < 0.06 then s.kick = 0 end                -- settle exactly, not almost
      if s.flash > 0 then s.flash = s.flash - 1 end
      if s.cool > 0 then s.cool = s.cool - 1 end
      if s.jitter > 0 then s.jitter = s.jitter - 1 end
      if s.dip > 0 then s.dip = s.dip - 1 end

      if not p or p.dead then                -- holder died: the gun pops out of their hands
        release(s.x, s.y - 2, rnd(-0.8, 0.8), -2.6, 17)
        s.nograb = 15
        return
      end
      if p.facing ~= 0 then s.face = p.facing end
      if p.has_sword then
        -- The game let them duck onto a rapier. Not while holding this: the
        -- rapier goes back on the floor and they stay empty-handed.
        native.return_sword(p, s.face)
        p.has_sword = false
      end

      local cmd, press = cmds[s.holder] or 0, pressed[s.holder] or 0
      local target = 0
      local down = bit.band(cmd, CMD_DOWN) ~= 0
      local grounded = is_solid(p.x, p.y + 2)
      local duck = spec.duck_on_down and down and grounded    -- on the ground with a big gun
      if bit.band(cmd, CMD_UP) ~= 0 then target = spec.aim_up or AIM_UP elseif down and not duck then target = AIM_DOWN end
      if s.aim < target then s.aim = math.min(target, s.aim + AIM_SPEED)
      elseif s.aim > target then s.aim = math.max(target, s.aim - AIM_SPEED) end

      -- Everything except attack goes to the game untouched, so movement, jumps
      -- and wall jumps work exactly as they do with a rapier.
      out[s.holder] = bit.band(cmd, 0xFF - CMD_ATTACK)
      if duck then out[s.holder] = bit.bor(out[s.holder], CMD_JUMP) end   -- down + jump is the game's duck

      -- Weight: a heavy weapon caps running speed, pulls the holder down in the
      -- air (lower jumps) and lands with a thump.
      if spec.max_run then
        local dir = (bit.band(cmd, 0x04) ~= 0 and 1 or 0) - (bit.band(cmd, 0x08) ~= 0 and 1 or 0)
        local vx, vy = p.vx, p.vy
        if dir ~= 0 and vx * dir > spec.max_run then vx = dir * spec.max_run end
        if not grounded then vy = vy + spec.heavy end
        if vx ~= p.vx or vy ~= p.vy then
          native.set_velocity(p.ptr, vx, vy)
          p.vx, p.vy = vx, vy
        end
        if grounded and s.fall > 2.2 then
          fx.dust(p.x, p.y, 8)
          native.shake(1.4 * fx.shake_scale, 0.8)
          sound.play("thud", 0.8)
          s.dip = 5
        end
        s.fall = grounded and 0 or vy
      end

      local cx, cy = W.held_centre(p)
      s.x, s.y = cx, cy

      -- Down + jump while standing still: put the gun down. Nothing can be picked
      -- up again until down or jump is let go.
      local mounting = false                 -- (unless that gesture is getting on a bike)
      for i = 1, #vehicles do
        if vehicles[i].can_mount and vehicles[i].can_mount(s.holder, p) then mounting = true end
      end
      if not mounting and bit.band(cmd, CMD_DOWN) ~= 0 and bit.band(press, CMD_JUMP) ~= 0
         and math.abs(p.vx) < 0.3 and math.abs(p.vy) < 0.3 then
        out[s.holder] = bit.band(out[s.holder], 0xFF - CMD_JUMP)   -- and do not hop
        s.nograb, locks[s.holder] = 45, true
        release(math.floor(p.x + 0.5) + s.face * 6, p.y - 6, s.face * 0.6, -1.2, 0)
        sound.play("mag_out", 0.6)
        return
      end

      if spec.laser then                                    -- where the beam ends this tick
        local mx, my = rotate(MUZZLE_X, MUZZLE_Y, s.face, s.aim)
        local dx, dy = rotate(1, 0, s.face, s.aim)
        local lx, ly = cx + mx, cy + my
        local ex, ey = lx, ly
        for _ = 1, 170 do
          local nx, ny = ex + dx * 2, ey + dy * 2
          if solid_any(nx, ny) then break end
          local other = players[1 - s.holder]
          if other and not other.dead and math.abs(other.x - nx) < 5 and ny > other.y - 15 and ny < other.y + 1 then
            ex, ey = nx, ny
            break
          end
          ex, ey = nx, ny
        end
        s.laser = { lx, ly, ex, ey }
      end

      if spec.grenade then
        if bit.band(press, CMD_RELOAD) ~= 0 and s.pinned then      -- pull the pin
          s.pinned, s.fuse = false, settings.fuse_ticks
          s.dip = 4
          fx.debris(spec.cell_item, cx, cy - 3, -s.face * 1.2, -2, 70, { bounce = 0.3, spin = 20,
            on_bounce = function(c) if not c.tinked then c.tinked = true; sound.play("casing", 0.5) end end })
          sound.play("pin", 1)
        end
        if s.melee > 0 then                                        -- a tap: punch or kick
          s.melee = s.melee - 1
          out[s.holder] = bit.bor(out[s.holder], CMD_ATTACK)
        end
        local up = bit.band(cmd, CMD_UP) ~= 0
        if bit.band(cmd, CMD_ATTACK) ~= 0 then
          if s.hold >= 0 then s.hold = s.hold + 1 end      -- (-1: still held from before the pickup)
          if s.hold >= spec.throw_hold then                -- held: wind up and stay in the pose
            if s.windup == 0 then sound.play("throw", 0.3) end
            s.windup = math.min(1, s.windup + 0.34)
            s.windup_aim = up and -1 or (down and 1 or 0)
          end
        else
          if s.hold >= spec.throw_hold then                -- let go: throw it, pinned or not
            -- Aimed with up / down like a thrown rapier; running adds distance.
            local vx = s.face * (up and 2.5 or (down and 2.8 or 3.5)) + p.vx * 0.8
            local vy = up and -3.5 or (down and 0.3 or -1.6)
            local fuse, pinned, face, holder = s.fuse, s.pinned, s.face, s.holder
            release(p.x + face * 3, p.y - 13, vx, vy, 14 * face)
            s.fuse, s.pinned, s.thrower, s.nograb = fuse, pinned, holder, 20
            s.follow, s.follow_index, s.follow_face = 10, holder, face
            fx.dust(p.x, p.y, 3)
            sound.play("throw", 1)
            return
          elseif s.hold > 0 then
            s.melee = 2                                    -- let go early: an ordinary attack
          end
          s.hold, s.windup = 0, 0
        end
        return
      end

      if spec.portal then
        if bit.band(press, CMD_ATTACK) ~= 0 and s.cool <= 0 then
          local mx, my = rotate(MUZZLE_X, MUZZLE_Y, s.face, s.aim)
          mx, my = cx + mx, cy + my
          local dx, dy = rotate(1, 0, s.face, s.aim)
          local color = s.next_color or 1
          s.next_color = 3 - color
          s.bullets[#s.bullets + 1] = {          -- from the gun's middle: the muzzle may be in the floor
            x = cx, y = cy, vx = dx * spec.bolt_speed, vy = dy * spec.bolt_speed, age = 0, owner = s.holder,
            life = 120, angle = s.aim, face = s.face, portal = true, color = color,
          }
          s.cool, s.kick, s.flash = spec.fire_ticks, spec.kick, 3
          s.flash_x, s.flash_y, s.flash_angle = mx, my, s.aim
          local col = portals.colors[color]
          fx.burst(mx, my, 10, 2.2, 10, col[1], col[2], col[3], { gravity = 0, drag = 0.85 })
          fx.ring(mx, my, col[1], col[2], col[3], 0.9)
          native.add_velocity(p.ptr, -dx * spec.recoil, -dy * spec.recoil)
          native.shake(spec.shake * fx.shake_scale, 0.8)
          sound.play("portal_shoot", 0.9)
        end
        return
      end

      if s.reload > 0 then
        local before = 1 - s.reload / s.reload_total
        if bit.band(press, CMD_ATTACK) ~= 0 then            -- attack mid-reload: throw it
          s.thrower, s.nograb, s.mute = s.holder, 18, s.holder
          release(cx + s.face * 4, cy - 2, s.face * 2.3 + p.vx * 0.5, -0.9, 16 * s.face)
          sound.play("throw", 0.9)
          return
        end
        local other = players[1 - s.holder]
        if other and not other.dead and math.abs(other.x - p.x) < 12 and math.abs(other.y - p.y) < 12 then
          s.nograb = 30                      -- touched while reloading: fumble
          release(cx, cy - 2, -s.face * 1.6, -2.6, -16 * s.face)
          sound.play("mag_out", 0.8)
          return
        end
        s.reload = s.reload - 1
        if spec.reload_style == "shell" then
          -- Each shell is pushed home three quarters of the way through its step,
          -- and counts from that moment: an interrupted reload keeps what went in.
          local elapsed = s.reload_total - s.reload
          local into = elapsed - spec.open_ticks
          if into > 0 and s.reload > spec.close_ticks and into % spec.shell_ticks == math.floor(spec.shell_ticks * 0.75) then
            s.ammo = math.min(settings.magazine, s.ammo + 1)
            s.kick, s.dip = 0.4, 5
            sound.play("mag_in", 0.9)
          end
          if s.reload == 6 then                             -- slammed shut, with force
            s.kick, s.dip = 1.6, 6
            native.shake(1.6 * fx.shake_scale, 0.8)
            fx.dust(s.x, s.y, 4)
            sound.play("bolt", 1)
            sound.play("thud", 0.6)
          end
          if s.reload <= 0 then s.cool = 4 end
          return
        end
        reload_events(p, before, 1 - s.reload / s.reload_total)
        if s.reload <= 0 then
          s.ammo, s.cool = settings.magazine, 4
          if spec.bolt_action then s.chambered = true end
        end
        return
      end

      if s.bolt > 0 then                                    -- working the bolt
        local before = W.bolt_progress()
        s.bolt = s.bolt - 1
        local after = 1 - s.bolt / s.bolt_total
        if crossed(before, after, 0.25) then s.kick = 0.3; sound.play("amr_bolt_up", 0.9) end
        if crossed(before, after, 0.42) then                -- pulled back: out flies the case
          if s.spent then eject_casing(p, true); s.spent = false end
          s.kick = 0.7; sound.play("amr_bolt_back", 1)
        end
        if crossed(before, after, 0.62) then                -- pushed home on a new round
          s.chambered = s.ammo > 0
          s.kick, s.dip = 0.8, 5; sound.play("amr_bolt_fwd", 1)
        end
        if s.bolt <= 0 then s.cool = 3 end
        return
      end

      local trigger
      if spec.auto then trigger = bit.band(cmd, CMD_ATTACK) ~= 0 else trigger = bit.band(press, CMD_ATTACK) ~= 0 end
      if bit.band(press, CMD_RELOAD) ~= 0 and s.ammo < settings.magazine then
        start_reload(p)                                   -- reloading is a deliberate action
      elseif spec.bolt_action and not s.chambered and (s.spent or s.ammo > 0) then
        if trigger and s.cool <= 0 then                   -- this pull works the bolt
          s.bolt, s.bolt_total = spec.bolt_ticks, spec.bolt_ticks
        end
      elseif s.ammo <= 0 or (spec.bolt_action and not s.chambered) then
        if trigger and s.cool <= 0 then
          dry_fire(p)
        else
          s.age = s.age + 1
          if s.age % 20 == 0 then                         -- an empty barrel keeps smoking
            local mx, my = rotate(MUZZLE_X, MUZZLE_Y, s.face, s.aim)
            fx.smoke(cx + mx, cy + my, 1)
          end
        end
      elseif trigger and s.cool <= 0 then
        fire(p)
      end
    end

    -- ---------------------------------------------------------------- riding
    -- While its holder rides the bike, the bike says where the hand is and the
    -- pistol does the rest here: one shot per pull, dry fire, and its reload.
    function W.start_riding()
      local s = W.state
      s.mode, s.reload, s.jitter, s.kick = "riding", 0, 0, 0
    end

    function W.stop_riding()
      local s = W.state
      s.mode, s.ride = "held", nil
    end

    function W.drop_from_ride(x, y, vx, vy)
      local s = W.state
      s.ride = nil
      release(x, y, vx, vy, 15)
      s.nograb = 30
    end

    -- hand_x, hand_y: the gun's centre; aim: degrees for a gun facing `face`.
    function W.ride_tick(p, cmd, press, hand_x, hand_y, aim, face)
      local s = W.state
      s.face, s.aim = face, aim
      s.ride = { cx = hand_x, cy = hand_y, angle = aim - s.kick * 9 }
      s.x, s.y = hand_x, hand_y
      s.kick = s.kick * 0.72
      if s.kick < 0.06 then s.kick = 0 end
      if s.flash > 0 then s.flash = s.flash - 1 end
      if s.cool > 0 then s.cool = s.cool - 1 end
      if s.jitter > 0 then s.jitter = s.jitter - 1 end
      if s.reload > 0 then
        local before = 1 - s.reload / s.reload_total
        s.reload = s.reload - 1
        reload_events(p, before, 1 - s.reload / s.reload_total)
        if s.reload <= 0 then s.ammo, s.cool = settings.magazine, 4 end
        return
      end
      if bit.band(press, CMD_RELOAD) ~= 0 and s.ammo < settings.magazine then
        start_reload(p)
      elseif bit.band(press, CMD_ATTACK) ~= 0 and s.cool <= 0 then
        if s.ammo > 0 then fire(p) else dry_fire(p) end
      end
    end

    local function bullet_impact(b, nx, ny)
      local back = math.atan2(-b.vy, -b.vx)
      fx.burst(nx, ny, b.pellet and 4 or 12, 3.2, 8, 1, 0.9, 0.5, { from = back - 1.2, to = back + 1.2, gravity = 0.08, bounce = 0.3 })
      if not b.pellet then fx.ring(nx, ny, 1, 1, 1, 0.6); fx.smoke(nx, ny, 1) end
      native.shake(0.8 * fx.shake_scale, 0.8)
      sound.play("impact", 0.5)
    end

    local function tick_bullets(players)
      local s = W.state
      local keep = 0
      for i = 1, #s.bullets do
        local b = s.bullets[i]
        b.life = b.life - 1
        local alive = b.life > 0
        if b.rocket then                     -- a rocket keeps accelerating, roars and leaves smoke
          b.age = b.age + 1
          local v = math.sqrt(b.vx * b.vx + b.vy * b.vy)
          local faster = math.min(4.6, v * 1.035 + 0.02) / math.max(0.01, v)
          b.vx, b.vy = b.vx * faster, b.vy * faster
          local tx, ty = b.x - b.vx * 2, b.y - b.vy * 2
          if b.age % 2 == 0 then fx.smoke(tx, ty, 1) end
          for _ = 1, 2 do
            fx.pixel(tx, ty, -b.vx * 0.3 + rnd(-0.4, 0.4), -b.vy * 0.3 + rnd(-0.4, 0.4), math.random(6, 12),
              1, rnd(0.5, 0.9), 0.1, { gravity = 0, size = math.random(1, 2), shrink = true })
          end
          if b.age % 16 == 1 then sound.play("rocket_fly", 0.9) end
          if not alive then explode(b.x, b.y, spec.crater) end
        end
        if b.portal then                     -- a portal bolt: a glowing trail, opens a portal where it lands
          b.age = b.age + 1
          local col = portals.colors[b.color]
          fx.pixel(b.x, b.y, rnd(-0.3, 0.3), rnd(-0.3, 0.3), math.random(6, 12), col[1], col[2], col[3],
            { gravity = 0, size = math.random(1, 2), shrink = true })
          if not alive then portals.fizzle(b.x, b.y, b.color) end
        end
        local steps = math.max(2, math.ceil(math.sqrt(b.vx * b.vx + b.vy * b.vy) / 3.5))
        for _ = 1, steps do                  -- sub-steps so fast rounds do not tunnel
          if not alive then break end
          local nx, ny = b.x + b.vx / steps, b.y + b.vy / steps
          local wall = obstacle_at(nx, ny)
          local px, py, pvx, pvy
          if not b.portal then px, py, pvx, pvy = portals.carry_point(b.x, b.y, nx, ny, b.vx, b.vy) end
          if px then                         -- through a portal: out of the other one
            b.x, b.y, b.vx, b.vy = px, py, pvx, pvy
            b.angle = math.deg(math.atan2(pvy, pvx))
            if pvx < 0 then b.angle, b.face = 180 - b.angle, -1 else b.face = 1 end
            b.owner = nil                    -- it can hit whoever fired it now
          elseif b.portal and (wall or native.mine_at(nx, ny) or is_solid(nx, ny)) then
            if wall or not portals.place(b.color, nx, ny, b.x, b.y) then portals.fizzle(b.x, b.y, b.color) end
            alive = false
          elseif b.portal then
            b.x, b.y = nx, ny                -- (passes through players: it hurts no one)
          elseif wall then                       -- the tank: ricochet, damage or blow up on it
            local result = wall.bullet_hit(b, nx, ny)
            if result == "explode" then
              explode(b.x, b.y, spec.crater)
              alive = false
            elseif result ~= "ricochet" then
              alive = false
            end
          elseif native.mine_at(nx, ny) then
            native.trigger_mine(nx, ny)
            if b.rocket then explode(b.x, b.y, spec.crater) end
            alive = false
          elseif is_solid(nx, ny) then
            if b.rocket then explode(b.x, b.y, spec.crater) else bullet_impact(b, b.x, b.y) end
            alive = false
          else
            b.x, b.y = nx, ny
            for index = 0, 1 do
              local p = players[index]
              if crew[index] then p = nil end           -- riding inside a vehicle
              if alive and b.rocket and p and not p.dead and index ~= b.owner
                 and math.abs(p.x - b.x) < 5 and b.y > p.y - 15 and b.y < p.y + 1 then
                explode(b.x, b.y, spec.crater)
                alive = false
              elseif alive and p and not p.dead and index ~= b.owner
                 and math.abs(p.x - b.x) < 5 and b.y > p.y - 15 and b.y < p.y + 1 then
                local toward = math.atan2(b.vy, b.vx)
                fx.burst(b.x, b.y, 16, 4.2, 18, 1, 0.1, 0.1, { from = toward - 0.7, to = toward + 0.7, gravity = 0.14, bounce = 0.2 })
                native.shake(6 * fx.shake_scale, 0.88)
                native.kill(p)
                native.add_velocity(p.ptr, b.vx * 0.45, -1.4)     -- the body is thrown by the hit
                p.dead = true
                s.hitstop = math.max(s.hitstop, b.heavy and 10 or 4)   -- freeze-frame on a kill
                if not b.pierce then alive = false end             -- heavy rounds carry on through
              end
            end
            if alive then
              native.each_loose_thing(function(what, ptr, x, y)
                if alive and math.abs(x - b.x) < 6 and math.abs(y - b.y) < 6 then
                  if what == "sword" then    -- swords get knocked out of the air
                    native.add_velocity(ptr, b.vx * 0.35, 1.2)
                    sound.play("casing", 0.9)
                    alive = false
                  else                       -- corpses get shoved; the bullet carries on
                    native.add_velocity(ptr, b.vx * 0.06, -0.15)
                  end
                end
              end)
            end
          end
        end
        if alive then
          keep = keep + 1
          s.bullets[keep] = b
        end
      end
      for i = keep + 1, #s.bullets do s.bullets[i] = nil end
    end

    -- cmds/pressed: command masks per player (0 and 1) for this tick.
    -- Fills `out` with command masks to force for this tick.
    function W.tick(players, cmds, pressed, view, out)
      local s = W.state
      W.players = players
      if s.mode == "warning" then tick_warning(view)
      elseif s.mode == "loose" then tick_loose(players, cmds)
      elseif s.mode == "held" then tick_held(players, cmds, pressed, out)
      end
      if s.mute ~= nil then                  -- just threw it: ignore attack until the button comes up
        local held = cmds[s.mute] or 0
        if bit.band(held, CMD_ATTACK) ~= 0 then
          out[s.mute] = bit.band(out[s.mute] or held, 0xFF - CMD_ATTACK)
        else
          s.mute = nil
        end
      end
      if s.follow > 0 then s.follow = s.follow - 1 end
      tick_bullets(players)
      tick_fuse()
      for index = 0, 1 do                    -- a thrown gun stuns: no input, keep sliding
        if s.stun[index] > 0 then
          s.stun[index] = s.stun[index] - 1
          out[index] = 0
          local p = players[index]
          if p and not p.dead and s.stun[index] > 14 then
            native.set_velocity(p.ptr, s.stun_dir[index] * 2.4, p.vy)
          end
        end
      end
    end

    return W
  end

  return {
    new = new, rotate = rotate, tick_world = tick_world, reset_world = reset_world, crater = crater,
    update_locks = update_locks, explode_at = explode_at, crew = crew, obstacles = obstacles, vehicles = vehicles,
    request_freeze = request_freeze, take_freeze = take_freeze, solid_any = solid_any,
    find_landing = find_landing,
    portals = portals,
  }
end
