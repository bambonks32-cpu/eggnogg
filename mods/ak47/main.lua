-- Weapons for local matches: AK-47, double-barrel shotgun, G-17, anti-materiel
-- rifle, RPG-7 and a grenade. They fall in one at a time and are fought over.
--
-- This mod changes gameplay (it kills players and reads/overrides input), so
-- Yule suspends it automatically during online matches. It needs LuaJIT's FFI
-- for the things Yule's API cannot do; see lib/native.lua.

local bit = require("bit")

local ok_native, native = pcall(mod.dofile, "lib/native.lua")
if not ok_native then
  mod.error("guns disabled: native access failed: " .. tostring(native))
  return
end

local fx = mod.dofile("lib/fx.lua")
local sound = mod.dofile("lib/sound.lua")
local function is_solid(x, y) return mod.game.is_solid(x, y) end
local portals = mod.dofile("lib/portal.lua")(native, fx, sound, is_solid)
local weapons_lib = mod.dofile("lib/weapon.lua")(native, fx, sound, is_solid, portals)
local tank_lib = mod.dofile("lib/tank.lua")(native, fx, sound, is_solid, weapons_lib)
local bike_lib = mod.dofile("lib/bike.lua")(native, fx, sound, is_solid, weapons_lib)
local basketball = mod.dofile("lib/basketball.lua")(native, fx, sound, is_solid, weapons_lib)
local draw = mod.dofile("lib/draw.lua")(fx)
draw.portals = portals
draw.court_state, draw.court_K = basketball.state, basketball.constants

-- At load time these usually return nil with "waiting for graphics atlas rebuild":
-- the sheet is registered and becomes drawable once the game rebuilds its atlas.
local SHEETS = {
  ak = { "assets/ak47.png", 16, 16 }, akbody = { "assets/body.png", 16, 16 }, tank = { "assets/tank.png", 80, 48 },
  bike = { "assets/bike.png", 48, 32 }, ball = { "assets/ball.png", 16, 16 },
}
for id, sheet_info in pairs(SHEETS) do
  local path = sheet_info[1]
  local sheet, err = mod.assets.load_spritesheet(id, path, { cell_w = sheet_info[2], cell_h = sheet_info[3] })
  if not sheet and not tostring(err):find("waiting", 1, true) then
    mod.warn("could not load " .. path .. ": " .. tostring(err))
  end
end

local CONFIG_KEYS = {
  enabled = true, ak47 = true, shotgun = true, g17 = true, sniper = true, rpg = true, grenade = true, tank = true, bike = true,
  portal = true, portal_color_a = "#3fe0ff", portal_color_b = "#ff4fd2",
  max_weapons = 3, grenade_fuse_seconds = 5,
  magazine = 8, fire_ticks = 15, reload_ticks = 60, bullet_speed = 7.0,
  drop_min_seconds = 5, drop_max_seconds = 15, drop_anywhere = false,
  screen_shake = 1.0, sound_volume = 0.8,
}

local function read_config()
  local cfg = {}
  for key, default in pairs(CONFIG_KEYS) do cfg[key] = config.get(key, default) end
  return cfg
end

-- Optional development script (not shipped): starts a match by itself, feeds
-- scripted inputs and logs the weapon state. See tools/cloud/test_mod.sh.
local dev = nil
do
  local file = io.open(mod.get_path("dev_scenario.lua"), "r")
  if file then
    file:close()
    local ok, result = pcall(mod.dofile, "dev_scenario.lua")
    if ok and type(result) == "table" then
      dev = result
      mod.log("development scenario loaded")
    else
      mod.warn("dev_scenario.lua ignored: " .. tostring(result))
    end
  end
end

-- down = 0x10 and up = 0x20, as measured with real key presses (see lib/weapon.lua).
local CMD = { attack = 0x01, jump = 0x02, right = 0x04, left = 0x08, down = 0x10, up = 0x20, reload = 0x100, dribble = 0x200 }

-- Reload is its own key per player (rebindable in Options -> Mods).
local RELOAD_KEYS = { [0] = "reload_p1", [1] = "reload_p2" }
local function bind_first(key, label, candidates)
  for _, name in ipairs(candidates) do
    if mod.input.bind(key, name, label) then return end
  end
  mod.input.bind(key, nil, label)
  mod.warn("no default key for " .. label .. "; set one in Options -> Mods")
end
bind_first("reload_p1", "Player 1 reload", { "r" })
bind_first("reload_p2", "Player 2 reload", { "/", "slash" })
-- Basketball: player 1 dribbles with its own key (tap per bounce); player 2 with
-- the reload key.
bind_first("dribble_p1", "Player 1 dribble", { "l" })

local in_match, match_tick, frames = false, 0, 0
local freeze = 0                             -- freeze-frame ticks left (big hits)
local last_cmd = { [0] = 0, [1] = 0 }
local players = {}
local weapons = {}
local body_hidden = { [0] = false, [1] = false }

-- While a player holds a gun the mod draws their body itself, so the game's
-- own body (and its separate fist arms) must be hidden. Always undo it.
local function set_body_hidden(index, hidden)
  if body_hidden[index] ~= hidden then
    body_hidden[index] = hidden
    mod.game.set_player_body_hidden(index, hidden)
  end
end

local function is_armed(index)
  for i = 1, #weapons do
    if weapons[i].holds(index) then return true end
  end
  return false
end

local function scenario_cmd(index, t)
  local mask = 0
  for _, row in ipairs(dev.inputs or {}) do
    if row[3] == index and t >= row[1] and t <= row[2] then
      for _, name in ipairs(row[4]) do mask = bit.bor(mask, CMD[name] or 0) end
    end
  end
  return mask
end

-- Config switch -> weapon kind, in drop-table order.
local KINDS = {
  { "ak47", "ak" }, { "shotgun", "shotgun" }, { "g17", "g17" },
  { "sniper", "sniper" }, { "rpg", "rpg" }, { "grenade", "grenade" }, { "portal", "portal" }, { "tank", "tank" }, { "bike", "bike" },
}
local drop_timer, drop_cfg = 0, nil

local function next_drop_delay()
  local low = drop_cfg.drop_min_seconds * 60
  return math.random(low, math.max(low, drop_cfg.drop_max_seconds * 60))
end

local function start_match_state()
  local cfg = read_config()
  sound.volume = cfg.sound_volume
  fx.shake_scale = cfg.screen_shake
  fx.clear()
  weapons_lib.reset_world()
  portals.reset()
  basketball.start_match()
  portals.colors[1] = portals.parse_color(cfg.portal_color_a) or { 0.25, 0.88, 1.0 }
  portals.colors[2] = portals.parse_color(cfg.portal_color_b) or { 1.0, 0.31, 0.82 }
  weapons = {}
  local obstacles = weapons_lib.obstacles
  for i = #obstacles, 1, -1 do obstacles[i] = nil end
  for i = #weapons_lib.vehicles, 1, -1 do weapons_lib.vehicles[i] = nil end
  weapons_lib.crew[0], weapons_lib.crew[1] = false, false
  weapons_lib.take_freeze()
  for _, entry in ipairs(KINDS) do
    if cfg[entry[1]] and entry[2] == "tank" then
      local tank = tank_lib.new({ drop_anywhere = cfg.drop_anywhere }, is_armed)
      weapons[#weapons + 1] = tank
      obstacles[#obstacles + 1] = tank             -- bullets, blasts and thrown weapons hit it
    elseif cfg[entry[1]] and entry[2] == "bike" then
      -- The G-17 its rider is holding, if any: it can be fired while riding.
      local function find_g17(index)
        for i = 1, #weapons do
          if weapons[i].kind == "g17" and weapons[i].holds(index) then return weapons[i] end
        end
        return nil
      end
      local bike = bike_lib.new({ drop_anywhere = cfg.drop_anywhere }, is_armed, find_g17)
      weapons[#weapons + 1] = bike
      obstacles[#obstacles + 1] = bike             -- (only so blasts can toss it)
    elseif cfg[entry[1]] then
      local settings = { bullet_speed = cfg.bullet_speed, drop_anywhere = cfg.drop_anywhere }
      if entry[2] == "ak" then                -- the AK's numbers are the ones exposed in the options
        settings.magazine, settings.fire_ticks, settings.reload_ticks = cfg.magazine, cfg.fire_ticks, cfg.reload_ticks
      elseif entry[2] == "grenade" then
        settings.fuse_ticks = cfg.grenade_fuse_seconds * 60
      end
      weapons[#weapons + 1] = weapons_lib.new(entry[2], settings, is_armed)
    end
  end
  drop_cfg = cfg
  drop_timer = next_drop_delay()
  match_tick, last_cmd, freeze = 0, { [0] = 0, [1] = 0 }, 0
end

-- One drop timer for all weapons: each time it runs out, a random weapon that
-- is not in play falls in, unless enough are out already.
local function tick_drops(view)
  if dev and dev.drop then return end                    -- scripted tests place their own
  drop_timer = drop_timer - 1
  if drop_timer > 0 then return end
  drop_timer = next_drop_delay()
  local waiting, out = {}, 0
  for i = 1, #weapons do
    if weapons[i].state.mode == "hidden" then waiting[#waiting + 1] = weapons[i] else out = out + 1 end
  end
  if #waiting > 0 and out < drop_cfg.max_weapons then
    waiting[math.random(#waiting)].drop(view)
  end
end

mod.on_tick(function()
  local playing = mod.ui.state_name() == "game" and config.get("enabled", true)
  if not playing then
    in_match = false
    set_body_hidden(0, false)
    set_body_hidden(1, false)
    return
  end
  if not in_match then
    in_match = true
    start_match_state()
  end
  sound.tick()
  -- Freeze-frame: the game is held still for a few ticks after a big hit, and
  -- so is everything the mod moves (particles, bullets, weapons).
  if freeze > 0 then
    freeze = freeze - 1
    mod.game.block_next_tick(true)
    return
  end
  match_tick = match_tick + 1

  players[0], players[1] = native.player(0), native.player(1)
  if not players[0] or not players[1] then return end

  local cmds, pressed = {}, {}
  for index = 0, 1 do
    local cmd
    if dev and not dev.real_input then
      cmd = scenario_cmd(index, match_tick)
    else
      -- Mode 2 = controls currently held. (Mode 1 only reports the instant of a
      -- press, which made a real keyboard unable to move, aim or hold the trigger.)
      cmd = mod.game.poll_cmds_raw(index, 2) or 0
      if mod.input.down(RELOAD_KEYS[index]) then cmd = bit.bor(cmd, CMD.reload) end
      if (index == 0 and mod.input.down("dribble_p1")) or (index == 1 and mod.input.down(RELOAD_KEYS[1])) then
        cmd = bit.bor(cmd, CMD.dribble)
      end
    end
    cmds[index] = cmd
    pressed[index] = bit.band(cmd, bit.bnot(last_cmd[index]))
    last_cmd[index] = cmd
  end

  local cam, size = mod.game.camera(), mod.game.map_size()
  local view = {
    cam_x = cam.x, cam_y = cam.y, cam_w = cam.w, cam_h = cam.h,
    map_w = size and size.w or 528, map_h = size and size.h or 192, room_w = 528,
    focus_y = (players[0].y + players[1].y) / 2,          -- drops land on the floor nearest the players
  }

  if dev and dev.drop and match_tick == dev.drop.tick then
    local n = 0
    for i = 1, #weapons do
      local wanted = dev.drop.kind
      local match = not wanted or wanted == weapons[i].kind or wanted == "all"
      if type(wanted) == "table" then
        for _, k in ipairs(wanted) do if k == weapons[i].kind then match = true end end
      end
      if match then
        weapons[i].force_drop(players[0].x + (dev.drop.offset or 0) + n * (dev.drop.spacing or 0))
        n = n + 1
      end
    end
  end

  if not basketball.state.active then tick_drops(view) end   -- no guns on the court
  weapons_lib.update_locks(cmds)
  if dev and dev.sword and dev.sword.tick == match_tick then   -- a rapier on the floor, for pickup tests
    native.spawn_sword(players[0], players[0].x + (dev.sword.offset or 0), players[0].y - 1, 0, 0)
  end
  if dev and dev.teleport then                           -- put a player just above the tank's hatch, or on its deck
    for _, tp in ipairs(dev.teleport) do
      if tp.tick == match_tick then
        for i = 1, #weapons do
          local s = weapons[i].state
          if weapons[i].kind == "bike" and tp.seat and s.mode == "active" and players[tp.player] then
            local x, y = weapons[i].to_world(-3, -10)          -- just above the seat
            native.set_position(players[tp.player].ptr, x, y)
            native.set_velocity(players[tp.player].ptr, 0, 0.5)
          elseif weapons[i].kind == "tank" and not tp.seat and s.mode == "active" and players[tp.player] then
            local x, y = weapons[i].to_world(tp.deck and (tp.dx or 0) * s.face or -4, tp.deck and -28 or -42)
            native.set_position(players[tp.player].ptr, x, y)
            native.set_velocity(players[tp.player].ptr, 0, 0.5)
          end
        end
      end
    end
  end
  if dev and dev.portals then                           -- portals opened by script: {tick, colour, hit x, hit y, from x, from y}
    for _, pp in ipairs(dev.portals) do
      if pp[1] == match_tick then
        mod.log(("dev: portal %d at (%d,%d) -> %s"):format(pp[2], pp[3], pp[4], tostring(portals.place(pp[2], pp[3], pp[4], pp[5], pp[6]))))
      end
    end
  end
  if dev and dev.craters then                           -- scripted holes, for testing map damage
    for _, c in ipairs(dev.craters) do
      if c.tick == match_tick then weapons_lib.crater(players[0].x + (c.offset or 0), c.y or players[0].y, c.radius or 36) end
    end
  end
  local forced = {}
  -- On the AK Court it is basketball instead: no weapons, no vehicles, no punches.
  if dev and dev.court and basketball.court() then         -- staged scenes: {tick, place = {p0x, p1x} (from mid), give = player}
    for _, scene in ipairs(dev.court) do
      if scene[1] == match_tick then
        local c = basketball.court()
        if scene.place then
          for i = 0, 1 do
            if scene.place[i + 1] and players[i] then
              native.teleport(players[i].ptr, c.mid + scene.place[i + 1], c.floor)
              players[i].x, players[i].y = c.mid + scene.place[i + 1], c.floor
              native.set_velocity(players[i].ptr, 0, 0)
            end
          end
        end
        if scene.give then basketball.dev_give(scene.give) end
      end
    end
  end
  local on_court = basketball.tick(players, cmds, pressed, view, forced)
  for i = 1, on_court and 0 or #weapons do
    weapons[i].tick(players, cmds, pressed, view, forced)
    local s = weapons[i].state
    if s.hitstop > 0 then
      freeze = math.max(freeze, s.hitstop)
      s.hitstop = 0
    end
  end
  -- Portals: players and loose swords that walk, fall or fly into one come out of
  -- the other (bullets and dropped weapons are carried in lib/weapon.lua).
  portals.tick(players, cmds, function(index)
    if weapons_lib.crew[index] then return true end
    for i = 1, #weapons do
      if weapons[i].kind == "bike" and weapons[i].state.rider == index then return true end
    end
    return false
  end)
  freeze = math.max(freeze, weapons_lib.take_freeze())
  weapons_lib.tick_world()
  fx.update(weapons_lib.solid_any)
  if freeze > 0 then mod.game.block_next_tick(true) end   -- the freeze starts with the next tick

  for index = 0, 1 do
    local replace = false
    for i = 1, #weapons do
      if weapons[i].replaces_body(index, players[index]) then replace = true end
    end
    set_body_hidden(index, replace)
    local mask = forced[index]
    if mask == nil and dev and not dev.real_input then mask = cmds[index] end
    if mask ~= nil then mod.game.set_input(index, bit.band(mask, 0xFF), 1, true) end
  end

  if dev and dev.mute_mod then sound.volume = 0 end
  if dev then portals.log = function(text) mod.log(("t=%d %s"):format(match_tick, text)) end end
  if dev and dev.probe then                              -- known sounds at known times, for audio captures
    for _, pr in ipairs(dev.probe) do
      if pr[1] == match_tick then
        if pr.master then mod.log("set_sfx_volume -> " .. tostring(mod.audio.set_sfx_volume(pr.master))) end
        local ok, err = mod.audio.play_sfx("assets/sfx/" .. pr[2] .. "_" .. (pr.step or 1) .. ".wav", { volume = pr[3] })
        mod.log(("probe t=%d %s vol=%.2f -> %s %s"):format(match_tick, pr[2], pr[3], tostring(ok), tostring(err)))
      end
    end
  end
  if dev and dev.sound_trace and not sound.trace then
    sound.trace = function(name, ok, err)
      mod.log(("sfx t=%d %s %s %s"):format(match_tick, name, tostring(ok), tostring(err)))
    end
    local st = mod.audio.status and mod.audio.status()
    if type(st) == "table" then
      local parts = {}
      for k, v in pairs(st) do parts[#parts + 1] = k .. "=" .. tostring(v) end
      mod.log("audio status: " .. table.concat(parts, " "))
    end
  end
  if dev and dev.log_frames and match_tick % 120 == 0 then mod.log(("dev: frames %d at tick %d"):format(frames, match_tick)) end
  if dev and match_tick == 1 then
    mod.log(("dev: camera (%.0f,%.0f %dx%d) map %dx%d"):format(view.cam_x, view.cam_y, view.cam_w, view.cam_h, view.map_w, view.map_h))
  end
  if dev and match_tick % (dev.log_every or 30) == 0 then
    local parts = {}
    for i = 1, #weapons do
      local s = weapons[i].state
      if s.mode ~= "hidden" then parts[#parts + 1] = ("%s:%s h=%s ammo=%d rl=%d shots=%d aim=%.0f at(%.0f,%.0f)%s"):format(
        weapons[i].kind, s.mode, tostring(s.holder), s.ammo, s.reload, #s.bullets, s.aim, s.x, s.y,
        (s.tilt and (" tilt=%.1f hp=%d top=%d%d"):format(s.tilt, s.hp, s.on_top[0] and 1 or 0, s.on_top[1] and 1 or 0) or "") ..
        (s.sf and (" ang=%.0f vx=%.1f gr=%s j=%d sf=%.1f sr=%.1f"):format(s.angle, s.vx, tostring(s.grounded), s.jumps, s.sf, s.sr) or "")) end
    end
    for i = 1, #weapons do
      local b = weapons[i].state.bullets and weapons[i].state.bullets[1]
      if b then parts[#parts + 1] = ("bullet(%.0f,%.0f v%.1f,%.1f)"):format(b.x, b.y, b.vx, b.vy) end
    end
    local bs = basketball.state
    if bs.active and bs.ball then
      local s0, s1 = native.scores()
      parts[#parts + 1] = ("court holder=%s ball(%.0f,%.0f v%.1f,%.1f) mode=%s meter=%.2f dist=%.0f ft=%s score=%d-%d"):format(
        tostring(bs.holder), bs.ball.x, bs.ball.y, bs.ball.vx, bs.ball.vy, bs.hs and bs.hs.mode or "-",
        bs.hs and bs.hs.meter or 0, bs.hs and bs.hs.dist or 0, bs.ft and (bs.ft.phase .. bs.ft.left) or "-", s0, s1)
    end
    for k = 1, 2 do
      local pp = portals.portals[k]
      if pp then parts[#parts + 1] = ("portal%d(%.0f,%.0f n%d,%d)"):format(k, pp.x, pp.y, pp.nx, pp.ny) end
    end
    mod.log(("t=%d %s | p0=(%.0f,%.0f v%.1f,%.1f s%d f%d c%x) p1=(%.0f,%.0f v%.1f,%.1f s%d f%d)"):format(match_tick, table.concat(parts, " ; "),
      players[0].x, players[0].y, players[0].vx, players[0].vy, players[0].state, players[0].sprite, cmds[0],
      players[1].x, players[1].y, players[1].vx, players[1].vy, players[1].state, players[1].sprite))
  end
end)

-- After the game's own update: vehicles put back players standing on them, and
-- on the court the camera frames the play.
mod.on_tick_post(function()
  if not in_match or freeze > 0 then return end
  if basketball.state.active then
    local cam = mod.game.camera()
    if cam and cam.w and cam.w > 0 then
      local x, y = basketball.camera(cam)
      if x then native.set_camera(x, y) end
    end
  end
  for i = 1, #weapons do
    if weapons[i].post_tick then weapons[i].post_tick() end
  end
end)

mod.on_frame(function()
  frames = frames + 1
  if dev and frames == (dev.start_frame or 150) then
    local selector = dev.map or 0
    mod.game.set_map_selector(selector)
    mod.log(("dev: start_match(%d) -> %s"):format(selector, tostring(mod.game.start_match(selector))))
  end
  if not in_match or mod.ui.state_name() ~= "game" then return end
  players[0], players[1] = native.player(0), native.player(1)
  draw.court_state, draw.court_target = basketball.state, native.score_target()
  if players[0] and players[1] then draw.frame(players, weapons) end
end)

mod.on_unload(function()
  for index = 0, 1 do
    mod.game.input_clear(index)
    set_body_hidden(index, false)
  end
end)

mod.on_load(function()
  mod.log(("guns v%s loaded (%s)"):format(mod.version, dev and "development scenario" or "normal"))
end)
