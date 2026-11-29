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
function native.shake(amount, decay)
  local shake = f32(ADDR_CAMERA_SHAKE)
  shake[0] = math.min(shake[0] + amount, 8)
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

function native.add_velocity(ptr, dvx, dvy)
  local vx, vy = f32(ptr + OFS_VX), f32(ptr + OFS_VY)
  vx[0] = vx[0] + dvx
  vy[0] = vy[0] + dvy
end

native.bit = bit
return native
