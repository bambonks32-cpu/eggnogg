-- AK-47: one contested AK-47 for local matches.
--
-- This mod changes gameplay (it kills players and reads/overrides input), so
-- Yule suspends it automatically during online matches. It needs LuaJIT's FFI
-- for the things Yule's API cannot do; see lib/native.lua.

local bit = require("bit")

local ok_native, native = pcall(mod.dofile, "lib/native.lua")
if not ok_native then
  mod.error("AK-47 disabled: native access failed: " .. tostring(native))
  return
end

local fx = mod.dofile("lib/fx.lua")
local sound = mod.dofile("lib/sound.lua")
local function is_solid(x, y) return mod.game.is_solid(x, y) end
local weapon = mod.dofile("lib/weapon.lua")(native, fx, sound, is_solid)
local draw = mod.dofile("lib/draw.lua")(weapon, fx)

local sheet, sheet_err = mod.assets.load_spritesheet("ak", "assets/ak47.png", { cell_w = 16, cell_h = 16 })
-- At load time this usually returns nil with "waiting for graphics atlas rebuild":
-- the sheet is registered and becomes drawable once the game rebuilds its atlas.
if not sheet and not tostring(sheet_err):find("waiting", 1, true) then
  mod.warn("could not load assets/ak47.png: " .. tostring(sheet_err))
end

local body_sheet, body_err = mod.assets.load_spritesheet("akbody", "assets/body.png", { cell_w = 16, cell_h = 16 })
if not body_sheet and not tostring(body_err):find("waiting", 1, true) then
  mod.warn("could not load assets/body.png: " .. tostring(body_err))
end

local CONFIG_KEYS = {
  enabled = true, magazine = 8, fire_ticks = 15, reload_ticks = 60, bullet_speed = 7.0,
  drop_min_seconds = 5, drop_max_seconds = 15, drop_anywhere = false,
  screen_shake = 1.0, recoil = 0.5, sound_volume = 0.8,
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

-- Reload is its own key per player (rebindable in Options -> Mods -> AK-47).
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
local body_hidden = { [0] = false, [1] = false }

-- While a player holds the gun the mod draws their body itself, so the game's
-- own body (and its separate fist arms) must be hidden. Always undo it.
local function set_body_hidden(index, hidden)
  if body_hidden[index] ~= hidden then
    body_hidden[index] = hidden
    mod.game.set_player_body_hidden(index, hidden)
  end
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
  weapon.reset(cfg)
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
    weapon.force_drop(players[0].x + (dev.drop.offset or 0))
  end

  local forced = weapon.tick(players, cmds, pressed, view)
  local s = weapon.state
  if s.hitstop and s.hitstop > 0 then                  -- brief freeze-frame on a kill
    s.hitstop = s.hitstop - 1
    mod.game.block_next_tick(true)
  end
  for index = 0, 1 do
    set_body_hidden(index, weapon.replaces_body(index, players[index]))
  end
  for index = 0, 1 do
    local mask = forced[index]
    if mask == nil and dev and not dev.real_input then mask = cmds[index] end
    if mask ~= nil then mod.game.set_input(index, bit.band(mask, 0xFF), 1, true) end
  end

  if dev and dev.real_input and (cmds[0] ~= 0 or cmds[1] ~= 0) and match_tick % 5 == 0 then
    mod.log(("keys t=%d p0=%03x p1=%03x"):format(match_tick, cmds[0], cmds[1]))
  end
  if dev and match_tick % (dev.log_every or 30) == 0 then
    local s = weapon.state
    mod.log(("t=%d mode=%s holder=%s ammo=%d reload=%d bullets=%d gun=(%.0f,%.0f) p0=(%.0f,%.0f s%d %s) p1=(%.0f,%.0f s%d %s)"):format(
      match_tick, s.mode, tostring(s.holder), s.ammo, s.reload, #s.bullets, s.x, s.y,
      players[0].x, players[0].y, players[0].state, players[0].has_sword and "sword" or "bare",
      players[1].x, players[1].y, players[1].state, players[1].has_sword and "sword" or "bare"))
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
  if players[0] and players[1] then draw.frame(players) end
  if dev then                                          -- tick stamp for reading screenshots
    mod.ui.begin_overlay()
    mod.ui.rect(4, 4, 150, 26, 0, 0, 0, 1)
    mod.ui.text_at(("t=%d %s"):format(match_tick, weapon.state and weapon.state.mode or ""), 8, 8, 1, 1, 1, 1, 1)
    mod.ui.end_overlay()
  end
end)

mod.on_unload(function()
  for index = 0, 1 do
    mod.game.input_clear(index)
    set_body_hidden(index, false)
  end
end)

mod.on_load(function()
  mod.log(("AK-47 v%s loaded (%s)"):format(mod.version, dev and "development scenario" or "normal"))
end)
