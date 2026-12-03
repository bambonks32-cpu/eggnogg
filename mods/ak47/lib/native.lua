-- Direct access to the game through LuaJIT's FFI.
--
-- Yule's Lua API has no way to kill a player, read every player field, shove a
-- loose sword or shake the camera, so this file reads and writes the game's own
-- memory. The addresses and struct offsets are the ones Yule's source uses
-- (hooks.c / lua_manager.c) for the one EGGNOGG+ executable Yule supports. If
-- Yule runs, they are valid; on any other executable Yule itself would not start.

local ffi = require("ffi")
local bit = require("bit")

local native = {}

local U8, I8, U32, F32 = ffi.typeof("uint8_t*"), ffi.typeof("int8_t*"), ffi.typeof("uint32_t*"), ffi.typeof("float*")
local I32 = ffi.typeof("int32_t*")

local ADDR_PLAYER_ARRAY = 0x542058     -- two pointers to the player "things"
local ADDR_THINGS = 0x542080           -- 16 native things (players, swords, hazards)
local THING_SIZE, THING_SLOTS = 0x15C, 16
local ADDR_CAMERA_SHAKE = 0x55A37C     -- float: current shake strength in pixels
local ADDR_CAMERA_SHAKE_DECAY = 0x55A380

local OFS_TYPE, OFS_HAS_SWORD = 0x01, 0x11   -- 0x11 is really an "unarmed" flag
local OFS_X, OFS_Y, OFS_VX, OFS_VY = 0x24, 0x28, 0x34, 0x38
local OFS_STATE, OFS_FACING = 0x78, 0x98
local TYPE_PLAYER, TYPE_SWORD = 1, 2
local TILE_MINE = 0x06

local player_die = ffi.cast("void (__cdecl *)(int)", 0x422830)
local trigger_mine_pos = ffi.cast("void (__cdecl *)(float, float)", 0x41E900)
local map_coord_tile = ffi.cast("uint8_t* (__cdecl *)(float, float)", 0x434B30)

local function f32(addr) return ffi.cast(F32, addr) end
local function u8(addr) return ffi.cast(U8, addr) end

local function is_dead_state(state) return state == 8 or state == 9 end

-- player: 0 or 1. Returns nil when the player object does not exist.
function native.player(index)
  local ptr = tonumber(ffi.cast(U32, ADDR_PLAYER_ARRAY)[index])
  if ptr == 0 then return nil end
  local bytes = u8(ptr)
  local state = bytes[OFS_STATE]
  local facing = ffi.cast(I8, ptr)[OFS_FACING]
  return {
    index = index, ptr = ptr,
    x = f32(ptr + OFS_X)[0], y = f32(ptr + OFS_Y)[0],
    vx = f32(ptr + OFS_VX)[0], vy = f32(ptr + OFS_VY)[0],
    state = state, dead = is_dead_state(state),
    sprite = ffi.cast(I32, ptr + 0x04)[0],     -- body frame the game is showing (cell in sprites.png)
    has_sword = bytes[OFS_HAS_SWORD] == 0,   -- the game stores "unarmed", so 0 means armed
    facing = facing > 0 and 1 or (facing < 0 and -1 or 0),
  }
end

function native.set_velocity(ptr, vx, vy)
  f32(ptr + OFS_VX)[0] = vx
  f32(ptr + OFS_VY)[0] = vy
end

-- Runs the game's own death routine: corpse, blood, leader change, respawn.
function native.kill(player)
  if player and not player.dead then
    player_die(player.ptr)
    return true
  end
  return false
end

-- The game's own screen shake (what mines use): strength in pixels, multiplied
-- by decay every frame.
function native.shake(amount, decay, cap)
  local shake = f32(ADDR_CAMERA_SHAKE)
  shake[0] = math.min(shake[0] + amount, cap or 8)
  f32(ADDR_CAMERA_SHAKE_DECAY)[0] = decay or 0.85
end

function native.mine_at(x, y)
  local tile = map_coord_tile(x, y)
  return tile ~= nil and tile[0] == TILE_MINE
end

function native.trigger_mine(x, y)
  trigger_mine_pos(x, y)
end

-- Calls fn(kind, ptr, x, y) for every loose sword ("sword") and corpse ("corpse").
function native.each_loose_thing(fn)
  for slot = 0, THING_SLOTS - 1 do
    local ptr = ADDR_THINGS + slot * THING_SIZE
    local bytes = u8(ptr)
    if bytes[0] ~= 0 then
      local kind = bytes[OFS_TYPE]
      if kind == TYPE_SWORD then
        fn("sword", ptr, f32(ptr + OFS_X)[0], f32(ptr + OFS_Y)[0])
      elseif kind == TYPE_PLAYER and is_dead_state(bytes[OFS_STATE]) then
        fn("corpse", ptr, f32(ptr + OFS_X)[0], f32(ptr + OFS_Y)[0])
      end
    end
  end
end

-- A thing's velocity (swords and corpses: same struct as a player).
function native.thing_velocity(ptr)
  return f32(ptr + OFS_VX)[0], f32(ptr + OFS_VY)[0]
end

-- The game's own score mode (a map's rules.score_target): the target, both
-- players' scores, and the "shudder" that shakes a score when it changes. The
-- game draws the scores and ends the match when one reaches the target.
local ADDR_SCORE_TARGET, ADDR_SCORE_P0, ADDR_SCORE_P1 = 0x55A30C, 0x55A314, 0x55A318
local ADDR_SHUDDER_P0, ADDR_SHUDDER_P1 = 0x542068, 0x54206C

function native.score_target() return ffi.cast(I32, ADDR_SCORE_TARGET)[0] end

function native.scores()
  return ffi.cast(I32, ADDR_SCORE_P0)[0], ffi.cast(I32, ADDR_SCORE_P1)[0]
end

function native.add_score(index, points)
  local addr = index == 0 and ADDR_SCORE_P0 or ADDR_SCORE_P1
  local cell = ffi.cast(I32, addr)
  cell[0] = cell[0] + points
  ffi.cast(I32, index == 0 and ADDR_SHUDDER_P0 or ADDR_SHUDDER_P1)[0] = 120
end

-- The game's camera (it moves it every update; a write after the update holds
-- for the frame drawn next).
local ADDR_CAMERA_X, ADDR_CAMERA_Y = 0x55A360, 0x55A364
function native.set_camera(x, y)
  f32(ADDR_CAMERA_X)[0] = x
  f32(ADDR_CAMERA_Y)[0] = y
end

-- The map is one array of four-byte cells: [type, frame, flip, state]. The game
-- draws and collides straight from it every frame, so clearing a cell removes
-- the tile for the rest of the match (the map is rebuilt when a match starts).
local ADDR_TILEMAP_PTR, ADDR_MAP_W, ADDR_MAP_H = 0x54A1E4, 0x54A1E8, 0x54A1EC
local ADDR_TILE_W, ADDR_TILE_H = 0x54A1F0, 0x54A1F4
local ADDR_TILE_INFO, TILE_INFO_STRIDE, TILE_INFO_COUNT = 0x55AB40, 0x2C, 33

local function i32(addr) return ffi.cast(I32, addr)[0] end

-- Map size in cells and the size of a cell in pixels.
function native.map_cells()
  return i32(ADDR_MAP_W), i32(ADDR_MAP_H), i32(ADDR_TILE_W), i32(ADDR_TILE_H)
end

-- The four bytes of a cell, or nil outside the map.
function native.tile(col, row)
  local w, h = i32(ADDR_MAP_W), i32(ADDR_MAP_H)
  local base = tonumber(ffi.cast(U32, ADDR_TILEMAP_PTR)[0])
  if base == 0 or col < 0 or row < 0 or col >= w or row >= h then return nil end
  return u8(base + (col + row * w) * 4)
end

function native.tile_is_solid(id)
  if id <= 0 or id >= TILE_INFO_COUNT then return false end
  return u8(ADDR_TILE_INFO + id * TILE_INFO_STRIDE)[6] ~= 0
end

-- Removes a solid tile. Returns its type, frame and colour, or nil if there was
-- nothing solid there. Mines are left alone (set them off instead).
function native.destroy_tile(col, row)
  local cell = native.tile(col, row)
  if cell == nil then return nil end
  local id, frame = cell[0], cell[1]
  if id == TILE_MINE or not native.tile_is_solid(id) then return nil end
  -- The tile type's colour in the current room (three floats in its definition).
  local tint = f32(ADDR_TILE_INFO + id * TILE_INFO_STRIDE + 0x0C)
  local r, g, b = tint[0], tint[1], tint[2]
  if not (r >= 0 and r <= 1 and g >= 0 and g <= 1 and b >= 0 and b <= 1) or r + g + b < 0.15 then
    r, g, b = 0.6, 0.6, 0.6
  end
  cell[0], cell[1], cell[2], cell[3] = 0, 0, 0, 0
  return id, frame, r, g, b
end

-- The game's own sword spawner (what it uses when a player drops a rapier).
local sword_new = ffi.cast("uint8_t* (__cdecl *)(void)", 0x421C30)

-- A loose rapier at (x, y) moving at (vx, vy), owned by `owner` the way the
-- game's own drop marks it (so it does not hurt them). Returns its address or nil.
function native.spawn_sword(owner, x, y, vx, vy)
  local sword = sword_new()
  if sword == nil then return nil end
  local addr = tonumber(ffi.cast("uintptr_t", sword))
  f32(addr + OFS_X)[0], f32(addr + OFS_Y)[0] = x, y
  f32(addr + OFS_VX)[0], f32(addr + OFS_VY)[0] = vx or 0, vy or 0
  u8(addr)[0x89] = 0x0F
  local bytes = u8(owner.ptr)
  u8(addr)[0x0C] = bytes[0x0C]
  u8(addr)[0x0B] = bytes[0x0B]
  return addr
end

-- Undo a rapier pickup: the player is unarmed again and the rapier is back on
-- the floor, a little behind them and at rest (a moving rapier can kill), so
-- the duck does not grab it straight back. Mirrors the game's own drop routine.
function native.return_sword(player, face)
  u8(player.ptr)[OFS_HAS_SWORD] = 1            -- "unarmed"
  return native.spawn_sword(player, player.x - (face or 1) * 10, player.y - 1, 0, 0) ~= nil
end

function native.set_position(ptr, x, y)
  f32(ptr + OFS_X)[0] = x
  f32(ptr + OFS_Y)[0] = y
end

-- Move a player somewhere else entirely: the game also keeps the last position
-- (0x2C, 0x30) and sweeps from it, which stops a long jump at the other player.
function native.teleport(ptr, x, y)
  f32(ptr + OFS_X)[0] = x
  f32(ptr + OFS_Y)[0] = y
  f32(ptr + 0x2C)[0] = x
  f32(ptr + 0x30)[0] = y
end

-- Tell the game the player is standing on something (this tick and last), so
-- they can walk and jump on top of the tank, which is not a map tile.
local OFS_PREV_COLLISION, OFS_COLLISION, COLLIDE_GROUNDED = 0xAC, 0xAD, 0x01
function native.set_grounded(ptr)
  local bytes = u8(ptr)
  bytes[OFS_COLLISION] = bit.bor(bytes[OFS_COLLISION], COLLIDE_GROUNDED)
  bytes[OFS_PREV_COLLISION] = bit.bor(bytes[OFS_PREV_COLLISION], COLLIDE_GROUNDED)
end

-- The body frame the game draws for a player (a cell of its sprites.png).
function native.set_sprite(ptr, frame)
  ffi.cast(I32, ptr + 0x04)[0] = frame
end

function native.add_velocity(ptr, dvx, dvy)
  local vx, vy = f32(ptr + OFS_VX), f32(ptr + OFS_VY)
  vx[0] = vx[0] + dvx
  vy[0] = vy[0] + dvy
end

native.bit = bit
return native
