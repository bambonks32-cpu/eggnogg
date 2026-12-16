-- The Arcade: a single-player mode of short challenge rooms.
--
--   main.lua         wiring: the menu entry, keys, and the per-tick / per-frame hooks
--   lib/game.lua     the only file that talks to the game (official API only)
--   lib/arcade.lua   the flow: hall, rooms, runs, results
--   lib/hall.lua     the hall: doors, the medals over them, sets that are still shut
--   lib/things.lua   what the mod puts into a room (eggs, the cup)
--   lib/rooms.lua    generated: where every room and marker is (tools/arcade/build_map.py)
--   lib/art.lua      generated: the cells of assets/arcade.png (tools/arcade/build_art.py)
--   lib/tape.lua     a run as the buttons held on each tick, packed into text
--   lib/store.lua    best runs, kept between sessions
--   lib/ghost.lua    what a run looked like, as a file (ghosts/<room>.txt)
--   lib/fx.lua       particles, shake, flashes
--   lib/sound.lua    sounds, played on the game's own synth
--   lib/hud.lua      the clock, medals, prompts, results
--   lib/draw.lua     drawing helpers
--   lib/dev.lua      scripted test runs (inert without dev_script.lua)

local game = mod.dofile("lib/game.lua")
local draw = mod.dofile("lib/draw.lua")
local rooms = mod.dofile("lib/rooms.lua")
local tape = mod.dofile("lib/tape.lua")
local store = mod.dofile("lib/store.lua")(tape)
local ghost = mod.dofile("lib/ghost.lua")
local art = mod.dofile("lib/art.lua")
draw.white(art.white)
local fx = mod.dofile("lib/fx.lua")(draw)
local sound = mod.dofile("lib/sound.lua")(game)
local things = mod.dofile("lib/things.lua")(draw, fx, art, game, sound)
local hud = mod.dofile("lib/hud.lua")(draw, art)
local hall = mod.dofile("lib/hall.lua")(draw, art, hud, rooms, store, fx, sound)
local arcade = mod.dofile("lib/arcade.lua")(game, draw, rooms, things, fx, hud, tape, store, ghost, art, hall, sound)

-- Our own drawings. At load time this usually reports "waiting for graphics
-- atlas rebuild": the sheet is registered and can be drawn once the game rebuilds.
do
  local sheet, err = mod.assets.load_spritesheet("arcade", "assets/arcade.png", { cell_w = 16, cell_h = 16 })
  if not sheet and not tostring(err):find("waiting", 1, true) then mod.warn("could not load assets/arcade.png: " .. tostring(err)) end
end

local make_dev = mod.dofile("lib/dev.lua")
local dev = make_dev and make_dev(game, arcade, { things = things, fx = fx, tape = tape, store = store, ghost = ghost, rooms = rooms, draw = draw, hall = hall, sound = sound })
if dev then arcade.log = dev.log end

game.menu_entry("arcade", "ARCADE", { 1.0, 0.82, 0.25 }, arcade.launch)

mod.input.bind("retry", "r", "Arcade: start the room over")
mod.input.bind("back", "backspace", "Arcade: back to the hall")

-- Yule calls the tick hooks in the menus as well (once per menu update), the
-- pause menu included: there the Arcade stands still like the game behind it.
local idle = true             -- this tick is not the Arcade's: a menu, or a test screenshot being taken

mod.on_tick(function()
  idle = not game.playing()
  if idle then return end
  if dev and arcade.state ~= "off" and dev.tick() then
    idle = true
    game.freeze()
    return
  end
  arcade.before()
end)

mod.on_tick_post(function()
  if not idle then arcade.after() end
end)

mod.on_frame(function()
  if dev then dev.frame() end
  if game.playing() then
    if mod.input.pressed("retry") then arcade.ask_retry() end
    if mod.input.pressed("back") then arcade.ask_back() end
  end
  arcade.frame()
end)

mod.on_unload(function() arcade.leave() end)
