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

-- True while a match exists at all: being played, or behind something that
-- returns to it (its pause menu, the key settings, the mods menu, the console).
-- These are the screens where it is gone.
local NO_MATCH = { main = true, main_initial = true, pregame = true, options = true, error = true, none = true }
function game.in_match() return not NO_MATCH[mod.ui.state_name()] end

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

-- A player's whole state as the game reports it (a fresh table per read, safe
-- to keep). game.set_pose() can make the other player look exactly like it.
function game.pose(index)
  if not snap then return nil end
  return index == 0 and snap.player or snap.enemy
end

-- Overwrite a player's state with a pose (any subset of a game.pose table).
-- Nothing else in the game changes. The Arcade uses it around the drawing of
-- a frame only: the idle second player is posed as the ghost after a tick and
-- put back, field for field, before the next one (lib/arcade.lua).
function game.set_pose(index, pose)
  local t = { leader_index = snap and snap.leader_index or nil }
  t[index == 0 and "player" or "enemy"] = pose
  return G.apply_snapshot(t)
end
function game.countdown() return snap and snap.start_countdown or 0 end
function game.map_size() return G.map_size() end

-- Loose swords (flying, lying or stuck): a list of { x, y, prev_x, prev_y, vx, vy, ... }.
function game.loose_swords()
  local s = G.sword_snapshot()
  return s and s.swords or {}
end

-- Lit mines: the middle of each one's tile as { x, y }, from the tick it is lit
-- to the tick before it blows (the game keeps a "thing" there for as long).
-- Nil when none is lit.
local FUSE = 4
function game.fuses()
  local list, out = G.entities(false, false), nil
  for i = 1, list and #list or 0 do
    local t = list[i]
    if t.type == FUSE then
      out = out or {}
      out[#out + 1] = { x = t.x, y = t.y }
    end
  end
  return out
end

-- The float whose 8 hex digits start at character `i` of `s` (the game's
-- blobs arrive as hex text).
local HEX = {}
for i = 0, 9 do HEX[48 + i] = i end
for i = 0, 5 do HEX[65 + i], HEX[97 + i] = 10 + i, 10 + i end
local function float_at(s, i)
  local c1, c2, c3, c4, c5, c6, c7, c8 = s:byte(i, i + 7)
  local b1, b2, b3 = HEX[c3] * 16 + HEX[c4], HEX[c5] * 16 + HEX[c6], HEX[c7] * 16 + HEX[c8]
  local exp = (b3 % 128) * 2 + math.floor(b2 / 128)
  local frac = (b2 % 128) * 65536 + b1 * 256 + HEX[c1] * 16 + HEX[c2]
  local v = exp == 0 and math.ldexp(frac, -149) or math.ldexp(frac + 8388608, exp - 150)
  return b3 >= 128 and -v or v
end

-- ... and a number as such a float's 8 hex digits.
local function float_hex(v)
  if v == 0 then return "00000000" end
  local m, e = math.frexp(math.abs(v))
  local exact, exp = (m * 2 - 1) * 8388608, e + 126
  local frac = math.floor(exact + 0.5)
  if frac - exact == 0.5 and frac % 2 == 1 then frac = frac - 1 end      -- (half way: to the even one, as the game's own floats are rounded)
  if frac == 8388608 then frac, exp = 0, exp + 1 end
  return ("%02x%02x%02x%02x"):format(frac % 256, math.floor(frac / 256) % 256, (exp % 2) * 128 + math.floor(frac / 65536), (v < 0 and 128 or 0) + math.floor(exp / 2))
end

-- A player's sword in the hand, as the game computes with it: the hand and
-- the point that kills (world pixels). In a stance the point is 12.9 px in
-- front of the body; the drawn blade reaches about 4.5 px further.
-- Nil without a sword.
function game.blade(index)
  local p = snap and (index == 0 and snap.player or snap.enemy)
  if not p or not p.has_sword then return nil end
  local a = p.action_blob
  return float_at(a, 1), float_at(a, 9), float_at(a, 17), float_at(a, 25)
end

-- Buttons held right now, on any device: both players' keys and controllers
-- count, because the Arcade has one player, who may sit at either half of the
-- keyboard. (2 = "held"; the API's default asks for fresh presses only.)
-- Under the test driver the scripted buttons are returned instead.
local HELD = 2
local scripted = false
function game.buttons()
  if scripted then return G.poll_cmds(0, HELD) or 0 end
  return bit.bor(G.poll_cmds_raw(0, HELD) or 0, G.poll_cmds_raw(1, HELD) or 0)
end

-- Make a player hold exactly `mask` on the coming tick, whatever the devices say.
function game.press(index, mask) G.set_input(index, bit.band(mask, 0xFF), 1, true) end

-- One player only: the second one no longer listens to any device (its keys
-- drive the first, see game.buttons). Off again when the Arcade is left.
function game.solo(on)
  G.block_raw_input(1, on or scripted)
  G.input_clear(0)
  G.input_clear(1)
end

-- The test driver plays instead of the devices (tools/arcade/run.sh), or
-- hands them back.
function game.script_input(on)
  scripted = on
  G.block_raw_input(0, on)
  G.block_raw_input(1, true)
end

-- Hold the game still for the coming tick (call every tick while frozen).
function game.freeze() G.block_next_tick(true) end

-- Put players somewhere, standing still. `spots` is { [0] = spot, [1] = spot },
-- a spot being { x, y, facing, sword }; `room` is the big room both end up in.
-- A match's start countdown ("3, 2, 1") ends here as well.
--
-- `laid`: where swords are to lie, a list of { x, floor } (the top of the floor
-- under each), and `store_floor`, the floor the map's own loose swords lie on
-- now. Those are moved, one for each place, and the rest are put away: a mod
-- can move a sword of the game's, but one made from nothing is never drawn.
-- So `laid` cannot be longer than the map has swords.
function game.place(room, spots, laid, store_floor)
  local s = G.snapshot(0, false)
  if not s or s.error then return false, "no snapshot" end
  s.room_index = room
  s.leader_index = -1
  s.start_countdown = 0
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
    if laid then
      local stored, moved = swords.swords, {}
      if #stored < #laid then return false, ("%d swords to lay, the map has %d"):format(#laid, #stored) end
      for i, at in ipairs(laid) do
        local w = stored[i]
        local dx, dy = at.x - w.x, at.floor - store_floor
        -- (its two ends, which the game keeps as well: the first four floats of this blob)
        local a = w.action_blob
        w.action_blob = float_hex(float_at(a, 1) + dx) .. float_hex(float_at(a, 9) + dy) .. float_hex(float_at(a, 17) + dx) .. float_hex(float_at(a, 25) + dy) .. a:sub(33)
        w.x, w.prev_x, w.y, w.prev_y = at.x, at.x, w.y + dy, w.y + dy
        w.room_index = room
        moved[i] = w
      end
      swords.swords, change = moved, true       -- (a sword that is not listed is gone)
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
function game.seed(seed) G.set_rng_seed(seed) end

-- Did the game's own update run? game.mark() before it, game.ticked() after.
-- (It does not while the game is held still or paused.)
local marked
function game.mark() marked = G.native_tick() end
function game.ticked() return G.native_tick() ~= marked end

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

-- The game's maps are numbered ("selectors"): its own first, then the installed ones.
game.BUILT_IN_MAPS = 5
-- (Starting a match draws random numbers, for looks only; with a seed they are the same every time.)
function game.start_match(selector, seed)
  if seed then G.set_rng_seed(seed) end
  G.set_map_selector(selector)
  return G.start_match(selector)
end
function game.map_count() return G.map_count() end

-- An entry in the game's main menu; `fn` runs when it is chosen.
function game.menu_entry(id, label, colour, fn)
  G.register_menu_mode({ id = id, label = label, color = colour, on_activate = function() fn() return false end })
end
function game.solid(x, y) return G.is_solid(x, y) end

-- Run the game's own update once, right now (lib/arcade.lua, A.bake).
function game.step() return G.simulate_ticks(1, 1) end

-- The game's own synth: the voices it makes its jump, landing and sword sounds
-- with (measured in the game: docs/yule-api.md, 6.9).
--   pip    a clean tone of 1046.5 Hz x `pitch` that fades away over `ms`
--          (the game's jump is pip(1, 150), its menu cursor pip(1, 10))
--   noise  a hiss with nothing above about `freq` Hz, fading over `ms`
--   thump  a thud of 220 ms; `freq` is how bright it is
--   ching  steel on steel, 220 ms; `level` (0..1) is how loud, `grit` (0..1)
--          how much hiss goes with the ring. The game plays one per tick at most.
-- All but the ching have one loudness, the game's own, and voices that sound
-- together add up, so they are played one after another rather than at once.
-- The synth has 12 voices; a thirteenth sound is simply not played.
-- (The game's other voices stay unused. One of them, "warble", must never be
-- asked for: Yule 2.1.2 hands the game a number where it expects a table, and
-- the whole synth is silent from then on.)
local play = mod.audio and mod.audio.play_sfx
local PIP, NOISE, THUMP, CHING = { pitch = 1, duration = 100 }, { freq = 250, duration = 100 }, { freq = 250 }, { pitch = 1, tone = 1 }
if play then
  function game.pip(pitch, ms) PIP.pitch, PIP.duration = pitch, ms return play("pip", PIP) end
  function game.noise(freq, ms) NOISE.freq, NOISE.duration = freq, ms return play("noise", NOISE) end
  function game.thump(freq) THUMP.freq = freq return play("thump", THUMP) end
  function game.ching(level, grit) CHING.pitch, CHING.tone = level, grit or 0 return play("sword_ching", CHING) end
else
  local function silent() return false end
  game.pip, game.noise, game.thump, game.ching = silent, silent, silent, silent
end

-- The full path of a file in the mod's folder.
function game.path(name) return mod.get_path(name) end

return game
