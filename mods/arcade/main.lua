-- The Arcade: a single-player mode of short challenge rooms.
--
--   main.lua         wiring: the menu entry and the per-tick / per-frame hooks
--   lib/game.lua     the only file that talks to the game (official API only)
--   lib/arcade.lua   the flow: hall, rooms, runs, results
--   lib/rooms.lua    generated: where every room and marker is (tools/arcade/build_map.py)
--   lib/ghost.lua    recordings of runs, packed into text
--   lib/draw.lua     drawing helpers
--   lib/dev.lua      scripted test runs (inert without dev_script.lua)

local game = mod.dofile("lib/game.lua")
local draw = mod.dofile("lib/draw.lua")
local rooms = mod.dofile("lib/rooms.lua")
local arcade = mod.dofile("lib/arcade.lua")(game, draw, rooms)

local make_dev = mod.dofile("lib/dev.lua")
local dev = make_dev and make_dev(game, arcade)
if dev then arcade.log, arcade.debug = dev.log, true end

mod.game.register_menu_mode({
  id = "arcade", label = "ARCADE", color = { 1.0, 0.82, 0.25 },
  on_activate = function() arcade.launch() return false end,
})

local frozen = false          -- this tick's game update is held (a screenshot of the test driver)

mod.on_tick(function()
  frozen = false
  if dev and game.playing() and arcade.state ~= "off" then
    frozen = dev.tick()
    if frozen then game.freeze() return end
  end
  arcade.before()
end)

mod.on_tick_post(function()
  if not frozen then arcade.after() end
end)

mod.on_frame(function()
  if dev then dev.frame() end
  arcade.frame()
end)

mod.on_unload(function() arcade.leave() end)
