-- Guns for local matches: a contested AK-47 and a double-barrel shotgun.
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
local weapons_lib = mod.dofile("lib/weapon.lua")(native, fx, sound, is_solid)
local draw = mod.dofile("lib/draw.lua")(fx)

-- At load time these usually return nil with "waiting for graphics atlas rebuild":
-- the sheet is registered and becomes drawable once the game rebuilds its atlas.
for id, path in pairs({ ak = "assets/ak47.png", akbody = "assets/body.png" }) do
  local sheet, err = mod.assets.load_spritesheet(id, path, { cell_w = 16, cell_h = 16 })
  if not sheet and not tostring(err):find("waiting", 1, true) then
    mod.warn("could not load " .. path .. ": " .. tostring(err))
  end
end

local CONFIG_KEYS = {
  enabled = true, ak47 = true, shotgun = true,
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
local CMD = { attack = 0x01, jump = 0x02, right = 0x04, left = 0x08, down = 0x10, up = 0x20, reload = 0x100 }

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
bind_first("reload_p2", "Player 2 reload", { "/", "slash", "l" })

local in_match, match_tick, frames = false, 0, 0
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

local function start_match_state()
  local cfg = read_config()
  sound.volume = cfg.sound_volume
  fx.shake_scale = cfg.screen_shake
  fx.clear()
  weapons = {}
  local shared = {
    bullet_speed = cfg.bullet_speed, drop_anywhere = cfg.drop_anywhere,
    drop_min_seconds = cfg.drop_min_seconds, drop_max_seconds = cfg.drop_max_seconds,
  }
  local function with(extra)
    local settings = {}
    for k, v in pairs(shared) do settings[k] = v end
    for k, v in pairs(extra) do settings[k] = v end
    return settings
  end
  if cfg.ak47 then
    weapons[#weapons + 1] = weapons_lib.new("ak",
      with({ magazine = cfg.magazine, fire_ticks = cfg.fire_ticks, reload_ticks = cfg.reload_ticks }), is_armed)
  end
  if cfg.shotgun then
    weapons[#weapons + 1] = weapons_lib.new("shotgun",
      with({ magazine = 2, fire_ticks = 14, reload_ticks = math.floor(cfg.reload_ticks * 1.4) }), is_armed)
  end
  match_tick, last_cmd = 0, { [0] = 0, [1] = 0 }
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
  match_tick = match_tick + 1
  sound.tick()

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
    end
    cmds[index] = cmd
    pressed[index] = bit.band(cmd, bit.bnot(last_cmd[index]))
    last_cmd[index] = cmd
  end

  local cam, size = mod.game.camera(), mod.game.map_size()
  local view = {
    cam_x = cam.x, cam_y = cam.y, cam_w = cam.w, cam_h = cam.h,
    map_w = size and size.w or 528, room_w = 528,
  }

  if dev and dev.drop and match_tick == dev.drop.tick then
    for i = 1, #weapons do
      if not dev.drop.kind or dev.drop.kind == weapons[i].kind then
        weapons[i].force_drop(players[0].x + (dev.drop.offset or 0))
      end
    end
  end

  local forced, hitstop = {}, false
  for i = 1, #weapons do
    weapons[i].tick(players, cmds, pressed, view, forced)
    local s = weapons[i].state
    if s.hitstop > 0 then
      s.hitstop = s.hitstop - 1
      hitstop = true
    end
  end
  fx.update(is_solid)
  if hitstop then mod.game.block_next_tick(true) end    -- brief freeze-frame on a kill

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

  if dev and match_tick % (dev.log_every or 30) == 0 then
    local parts = {}
    for i = 1, #weapons do
      local s = weapons[i].state
      parts[#parts + 1] = ("%s:%s h=%s ammo=%d rl=%d shots=%d aim=%.0f at(%.0f,%.0f)"):format(
        weapons[i].kind, s.mode, tostring(s.holder), s.ammo, s.reload, #s.bullets, s.aim, s.x, s.y)
    end
    mod.log(("t=%d %s | p0=(%.0f,%.0f v%.1f,%.1f s%d) p1=(%.0f,%.0f s%d)"):format(match_tick, table.concat(parts, " ; "),
      players[0].x, players[0].y, players[0].vx, players[0].vy, players[0].state,
      players[1].x, players[1].y, players[1].state))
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
