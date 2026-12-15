-- The Arcade: a single-player mode of short challenge rooms.
--
--   main.lua         wiring: the menu entry, keys, and the per-tick / per-frame hooks
--   lib/game.lua     the only file that talks to the game (official API only)
--   lib/arcade.lua   the flow: hall, rooms, runs, results
--   lib/things.lua   what the mod puts into a room (eggs, the cup)
--   lib/rooms.lua    generated: where every room and marker is (tools/arcade/build_map.py)
--   lib/ghost.lua    recordings of runs, packed into text
--   lib/fx.lua       particles, shake, flashes
--   lib/hud.lua      the clock, medals, prompts, results
--   lib/draw.lua     drawing helpers
--   lib/dev.lua      scripted test runs (inert without dev_script.lua)

local game = mod.dofile("lib/game.lua")
local draw = mod.dofile("lib/draw.lua")
local rooms = mod.dofile("lib/rooms.lua")
local ghost = mod.dofile("lib/ghost.lua")
local fx = mod.dofile("lib/fx.lua")(draw)
local things = mod.dofile("lib/things.lua")(draw, fx)
local hud = mod.dofile("lib/hud.lua")(draw)
local arcade = mod.dofile("lib/arcade.lua")(game, draw, rooms, things, fx, hud, ghost)

local make_dev = mod.dofile("lib/dev.lua")
local dev = make_dev and make_dev(game, arcade, { things = things, fx = fx, ghost = ghost })
if dev then arcade.log = dev.log end

mod.game.register_menu_mode({
  id = "arcade", label = "ARCADE", color = { 1.0, 0.82, 0.25 },
  on_activate = function() arcade.launch() return false end,
})

mod.input.bind("retry", "r", "Arcade: start the room over")
mod.input.bind("back", "backspace", "Arcade: back to the hall")

local shot = false            -- the test driver is taking a screenshot: nothing may move

mod.on_tick(function()
  shot = false
  if dev and game.playing() and arcade.state ~= "off" then
    shot = dev.tick()
    if shot then game.freeze() return end
  end
  arcade.before()
end)

mod.on_tick_post(function()
  if not shot then arcade.after() end
end)

mod.on_frame(function()
  if dev then dev.frame() end
  if mod.input.pressed("retry") then arcade.ask_retry() end
  if mod.input.pressed("back") then arcade.ask_back() end
  arcade.frame()
end)

mod.on_unload(function() arcade.leave() end)
