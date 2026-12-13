-- Weapons and toys for local matches. Guns (AK-47, double-barrel shotgun, G-17,
-- anti-materiel rifle, RPG-7, grenade, portal gun) and vehicles (a tank and a
-- sportbike) drop in one at a time and are fought over; on the AK Court map the
-- match is one-on-one basketball instead.
--
-- This mod changes gameplay (it kills players and reads/overrides input), so
-- Yule suspends it during online matches. It uses LuaJIT's FFI for what Yule's
-- API cannot do; see lib/native.lua.
--
-- Layout:
--   main.lua            config, match lifecycle, the per-tick loop, input
--   lib/native.lua      FFI access to the game (players, map tiles, swords, score)
--   lib/world.lua       shared between weapons and vehicles: explosions, craters,
--                       obstacles, freeze-frames, drop landing spots
--   lib/weapon.lua      the guns: drop, pickup, aim, fire, reload, throw, bullets
--   lib/portal.lua      the portal pair and what goes through it
--   lib/tank.lua        the tank         lib/bike.lua      the sportbike
--   lib/basketball.lua  the AK Court's rules
--   lib/draw.lua        everything drawn (lib/draw_court.lua for the court)
--   lib/fx.lua          particles        lib/sound.lua     sounds
--   lib/dev.lua         scripted test matches (inert without dev_scenario.lua)

local bit = require("bit")

local ok_native, native = pcall(mod.dofile, "lib/native.lua")
if not ok_native then
  mod.error("disabled: native access failed: " .. tostring(native))
  return
end

local fx = mod.dofile("lib/fx.lua")
local sound = mod.dofile("lib/sound.lua")
local function is_solid(x, y) return mod.game.is_solid(x, y) end
local world = mod.dofile("lib/world.lua")(native, fx, sound, is_solid)
local portals = mod.dofile("lib/portal.lua")(native, fx, sound, is_solid, world)
local weapons_lib = mod.dofile("lib/weapon.lua")(native, fx, sound, is_solid, world, portals)
local tank_lib = mod.dofile("lib/tank.lua")(native, fx, sound, is_solid, world, portals)
local bike_lib = mod.dofile("lib/bike.lua")(native, fx, sound, is_solid, world)
local basketball = mod.dofile("lib/basketball.lua")(native, fx, sound, is_solid, world)
local draw = mod.dofile("lib/draw.lua")(fx, world)
draw.portals = portals
draw.court_K = basketball.constants

-- Sprite sheets. At load time these usually report "waiting for graphics atlas
-- rebuild": the sheet is registered and becomes drawable once the game rebuilds.
local SHEETS = {
  ak = { "assets/ak47.png", 16, 16 }, akbody = { "assets/body.png", 16, 16 }, tank = { "assets/tank.png", 80, 48 },
  bike = { "assets/bike.png", 48, 32 }, ball = { "assets/ball.png", 16, 16 },
}
for id, info in pairs(SHEETS) do
  local sheet, err = mod.assets.load_spritesheet(id, info[1], { cell_w = info[2], cell_h = info[3] })
  if not sheet and not tostring(err):find("waiting", 1, true) then
    mod.warn("could not load " .. info[1] .. ": " .. tostring(err))
  end
end

-- Settings (config.cfg) and their defaults.
local CONFIG_KEYS = {
  enabled = true, ak47 = true, shotgun = true, g17 = true, sniper = true, rpg = true, grenade = true,
  portal = true, tank = true, bike = true,
  portal_color_a = "#3fe0ff", portal_color_b = "#ff4fd2",
  max_weapons = 3, grenade_fuse_seconds = 5,
  magazine = 8, fire_ticks = 15, reload_ticks = 60, bullet_speed = 7.0,
  drop_min_seconds = 5, drop_max_seconds = 15, drop_anywhere = false,
  screen_shake = 1.0, sound_volume = 0.8,
}

-- Config switch -> kind, in drop-table order.
local KINDS = {
  { "ak47", "ak" }, { "shotgun", "shotgun" }, { "g17", "g17" }, { "sniper", "sniper" }, { "rpg", "rpg" },
  { "grenade", "grenade" }, { "portal", "portal" }, { "tank", "tank" }, { "bike", "bike" },
}

-- Commands as the game reports them (down = 0x10 and up = 0x20, measured with
-- real key presses), plus the mod's own keys above the game's byte.
local CMD = { attack = 0x01, jump = 0x02, right = 0x04, left = 0x08, down = 0x10, up = 0x20, reload = 0x100, dribble = 0x200 }

-- The mod's own keys, rebindable in Options -> Mods: reload per player, and a
-- dribble key for player 1 on the court (player 2 dribbles with reload).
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
bind_first("dribble_p1", "Player 1 dribble", { "l" })

local dev = mod.dofile("lib/dev.lua")({
  native = native, sound = sound, portals = portals, basketball = basketball, world = world, CMD = CMD,
})

-- ------------------------------------------------------------ match state
local in_match, match_tick, frames = false, 0, 0
local freeze = 0                             -- freeze-frame ticks left (big hits)
local blocked = false                        -- this tick's native update was blocked
local last_cmd = { [0] = 0, [1] = 0 }
local cmds, pressed, forced = {}, {}, {}     -- reused every tick
local players = {}
local weapons = {}
local drop_timer, drop_cfg = 0, nil
local body_hidden = { [0] = false, [1] = false }

-- While a player holds a gun the mod draws their body itself, so the game's
-- own body (and its separate fist arms) must be hidden. Always undone after.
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

-- The G-17 a player holds, if any (fired from the bike).
local function find_g17(index)
  for i = 1, #weapons do
    if weapons[i].kind == "g17" and weapons[i].holds(index) then return weapons[i] end
  end
  return nil
end

-- A player the portals must leave alone: inside the tank or on the bike.
local function seated(index)
  if world.crew[index] then return true end
  for i = 1, #weapons do
    if weapons[i].kind == "bike" and weapons[i].state.rider == index then return true end
  end
  return false
end

local function next_drop_delay()
  local low = drop_cfg.drop_min_seconds * 60
  return math.random(low, math.max(low, drop_cfg.drop_max_seconds * 60))
end

local function start_match_state()
  local cfg = {}
  for key, default in pairs(CONFIG_KEYS) do cfg[key] = config.get(key, default) end
  sound.volume = cfg.sound_volume
  sound.reset()
  fx.shake_scale = cfg.screen_shake
  fx.clear()
  world.reset()
  portals.reset(cfg.portal_color_a, cfg.portal_color_b)
  basketball.start_match()
  weapons = {}
  for _, entry in ipairs(KINDS) do
    local key, kind = entry[1], entry[2]
    if cfg[key] then
      if kind == "tank" then
        local tank = tank_lib.new({ drop_anywhere = cfg.drop_anywhere }, is_armed)
        weapons[#weapons + 1] = tank
        world.obstacles[#world.obstacles + 1] = tank    -- bullets, blasts and thrown weapons hit it
      elseif kind == "bike" then
        local bike = bike_lib.new({ drop_anywhere = cfg.drop_anywhere }, is_armed, find_g17)
        weapons[#weapons + 1] = bike
        world.obstacles[#world.obstacles + 1] = bike    -- (so blasts can toss it)
      else
        local settings = { bullet_speed = cfg.bullet_speed, drop_anywhere = cfg.drop_anywhere }
        if kind == "ak" then                -- the AK's numbers are the ones exposed in the options
          settings.magazine, settings.fire_ticks, settings.reload_ticks = cfg.magazine, cfg.fire_ticks, cfg.reload_ticks
        elseif kind == "grenade" then
          settings.fuse_ticks = cfg.grenade_fuse_seconds * 60
        end
        weapons[#weapons + 1] = weapons_lib.new(kind, settings, is_armed)
      end
    end
  end
  drop_cfg = cfg
  drop_timer = next_drop_delay()
  match_tick, freeze = 0, 0
  last_cmd[0], last_cmd[1] = 0, 0
end

-- One drop timer for everything: each time it runs out, something that is not
-- in play falls in, unless enough are out already.
local function tick_drops(view)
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

local function read_input(index)
  if dev and dev.scripted then return dev.input(index, match_tick) end
  -- Mode 2 = controls currently held. (Mode 1 only reports the instant of a
  -- press, which made a real keyboard unable to move, aim or hold the trigger.)
  local cmd = mod.game.poll_cmds_raw(index, 2) or 0
  if mod.input.down(RELOAD_KEYS[index]) then cmd = bit.bor(cmd, CMD.reload) end
  if (index == 0 and mod.input.down("dribble_p1")) or (index == 1 and mod.input.down(RELOAD_KEYS[1])) then
    cmd = bit.bor(cmd, CMD.dribble)
  end
  return cmd
end

-- ------------------------------------------------------------ per tick
local view = {}

-- Out of a match (menus, or the mod switched off): give the players their
-- own bodies back. The next match starts from scratch.
local function leave_match()
  in_match = false
  set_body_hidden(0, false)
  set_body_hidden(1, false)
end

-- block_next_tick called from on_tick blocks this very tick's native update
-- (Yule consumes it right after on_tick).
local function block_tick()
  mod.game.block_next_tick(true)
  blocked = true
end

mod.on_tick(function()
  blocked = false
  if not (mod.ui.state_name() == "game" and config.get("enabled", true)) then
    if in_match then leave_match() end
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
    block_tick()
    return
  end
  match_tick = match_tick + 1

  players[0], players[1] = native.player(0), native.player(1)
  if not players[0] or not players[1] then return end

  for index = 0, 1 do
    local cmd = read_input(index)
    cmds[index] = cmd
    pressed[index] = bit.band(cmd, bit.bnot(last_cmd[index]))
    last_cmd[index] = cmd
    forced[index] = nil
  end

  local cam, size = mod.game.camera(), mod.game.map_size()
  view.cam_x, view.cam_y, view.cam_w, view.cam_h = cam.x, cam.y, cam.w, cam.h
  view.map_w, view.map_h, view.room_w = size and size.w or 528, size and size.h or 192, 528
  view.focus_y = (players[0].y + players[1].y) / 2         -- drops land on the floor nearest the players

  if dev then dev.before(match_tick, players, weapons) end
  -- On the AK Court it is basketball instead: no weapons, no vehicles, no punches.
  local on_court = basketball.tick(players, cmds, pressed, view, forced)
  if not on_court then
    if not (dev and dev.places_drops) then tick_drops(view) end
    world.update_locks(cmds)
    for i = 1, #weapons do
      weapons[i].tick(players, cmds, pressed, view, forced)
    end
    world.tick_stun(players, forced)      -- after every weapon, so nothing undoes it
    -- Players and loose swords that walk, fall or fly into a portal come out of
    -- the other one (bullets and dropped weapons are carried in lib/weapon.lua).
    portals.tick(players, cmds, seated)
  end
  freeze = math.max(freeze, world.take_freeze())
  world.tick()
  fx.update(world.solid_any)
  if freeze > 0 then block_tick() end   -- the game stops here: this tick's update is the first one held

  for index = 0, 1 do
    local replace = false
    for i = 1, #weapons do
      if weapons[i].replaces_body(index, players[index]) then replace = true end
    end
    set_body_hidden(index, replace)
    local mask = forced[index]
    if mask == nil and dev and dev.scripted then mask = cmds[index] end
    if mask ~= nil then mod.game.set_input(index, bit.band(mask, 0xFF), 1, true) end
  end

  if dev then dev.after(match_tick, players, weapons, cmds, view, frames) end
end)

-- After the game's own update: vehicles put back players standing on them, and
-- on the court the camera frames the play.
mod.on_tick_post(function()
  if not in_match or blocked then return end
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
  if dev then dev.frame(frames) end
  if not in_match then return end
  if mod.ui.state_name() ~= "game" then leave_match() return end   -- (menus may not tick)
  players[0], players[1] = native.player(0), native.player(1)
  if players[0] and players[1] then
    draw.frame(players, weapons, basketball.state)          -- (a new state table each match)
  end
end)

mod.on_unload(function()
  for index = 0, 1 do
    mod.game.input_clear(index)
    set_body_hidden(index, false)
  end
end)

mod.on_load(function()
  mod.log(("v%s loaded (%s)"):format(mod.version, dev and "development scenario" or "normal"))
end)
