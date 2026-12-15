-- The only file that talks to the game (mod.game). Everything else in the mod
-- goes through here, so a change in Yule's API is a change in one place.
-- Official API only: no FFI, no memory addresses.

local G = mod.game
local bit = require("bit")

local game = {}

game.CMD = { attack = 0x01, jump = 0x02, right = 0x04, left = 0x08, down = 0x10, up = 0x20 }
game.TICKS_PER_SECOND = 60

-- Player states (snapshot.state_id).
game.STATE = { run = 0, stance = 1, fists = 2, duck = 3, throw = 4, dead = 8, corpse = 9 }

local snap                      -- this tick's snapshot (nil until read)
local views = { [0] = {}, [1] = {} }

local function fill(view, p)
  view.x, view.y, view.vx, view.vy = p.x, p.y, p.vx, p.vy
  view.state, view.timer = p.state_id, p.state_timer
  view.sprite, view.facing = p.sprite_index, p.facing
  view.sword, view.grounded, view.room = p.has_sword, p.grounded, p.room_index
  view.dead = p.state_id == 8 or p.state_id == 9
  return view
end

-- True while a local match is being played (not a menu, not online).
function game.playing()
  return mod.ui.state_name() == "game"
end

-- Read the game once; the views stay valid until the next read. Returns false
-- when the players do not exist yet (the match is still being set up).
function game.read()
  snap = G.snapshot(0, false)
  if not snap or snap.error or not snap.player or not snap.enemy then snap = nil return false end
  fill(views[0], snap.player)
  fill(views[1], snap.enemy)
  return true
end

function game.player(index) return views[index] end
function game.countdown() return snap and snap.start_countdown or 0 end
function game.map_size() return G.map_size() end

-- Loose swords (flying or lying): a list of { x, y, vx, vy }.
function game.loose_swords()
  local s = G.sword_snapshot()
  return s and s.swords or {}
end

-- Buttons a player holds right now (the game's own bindings and controllers).
function game.buttons(index) return G.poll_cmds(index) or 0 end

-- Make a player hold exactly `mask` on the coming tick.
function game.press(index, mask) G.set_input(index, bit.band(mask, 0xFF), 1, true) end
function game.block_controls(index, blocked) G.block_raw_input(index, blocked) end
function game.release(index) G.input_clear(index) end

-- Hold the game still for the coming tick (call every tick while frozen).
function game.freeze() G.block_next_tick(true) end

-- Put players somewhere, standing still. `spots` is { [0] = spot, [1] = spot },
-- a spot being { x, y, facing, sword }; `room` is the big room both end up in.
function game.place(room, spots)
  local s = G.snapshot(0, false)
  if not s or s.error then return false, "no snapshot" end
  s.room_index = room
  s.leader_index = -1
  for index, key in pairs({ [0] = "player", [1] = "enemy" }) do
    local spot, p = spots[index], s[key]
    if spot then
      p.room_index = room
      p.x, p.prev_x, p.y, p.prev_y = spot.x, spot.x, spot.y, spot.y
      p.vx, p.vy, p.dx, p.dy = 0, 0, 0, 0
      if spot.facing then p.facing = spot.facing end
    end
  end
  local ok, err = G.apply_snapshot(s)
  if not ok then return false, err end
  local swords = G.sword_snapshot()
  if swords then
    local change = false
    for index, key in pairs({ [0] = "p0_has_sword", [1] = "p1_has_sword" }) do
      local spot = spots[index]
      if spot and spot.sword ~= nil and swords[key] ~= spot.sword then swords[key], change = spot.sword, true end
    end
    if change then G.apply_sword_snapshot(swords) end
  end
  return true
end

-- Whole-game save states: instant retry is a reload of the room's first tick.
function game.save() return G.full_state_blob() end
function game.load(blob) return G.apply_full_state_blob(blob) end

-- The same random stream and animation clock on every attempt.
function game.pin_clock(seed)
  G.set_rng_seed(seed)
  G.set_native_tick(1000)
end

-- The view: centre in world pixels and zoom (1 = the game's own size).
function game.set_camera(x, y, zoom)
  return G.set_render_camera(x, y, zoom, { hide_head_indicators = true, hide_go_arrow = true, hide_pause_button = true })
end
function game.free_camera() G.clear_render_camera() end
function game.native_camera() return G.camera() end

-- How much of the world one screen shows at zoom 1, in world pixels (240 x 160
-- in the game's default window; other window sizes give other values).
local view_w, view_h = 240, 160
function game.view()
  local c = G.camera()
  if c and c.w and c.w > 0 and c.h and c.h > 0 then view_w, view_h = c.w, c.h end
  return view_w, view_h
end

function game.hide_body(index, hidden) G.set_player_body_hidden(index, hidden) end
function game.start_match(selector) G.set_map_selector(selector) return G.start_match(selector) end
function game.map_count() return G.map_count() end

-- An entry in the game's main menu; `fn` runs when it is chosen.
function game.menu_entry(id, label, colour, fn)
  G.register_menu_mode({ id = id, label = label, color = colour, on_activate = function() fn() return false end })
end
function game.solid(x, y) return G.is_solid(x, y) end

-- Run the game's own update `n` times right now (skips the start countdown;
-- the test driver also plays scripted runs faster than real time with it).
function game.skip(n) return G.simulate_ticks(n, 1) end
function game.step() return G.simulate_ticks(1, 1) end

return game
