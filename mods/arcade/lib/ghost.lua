-- Ghost files: what a player looked like on every tick of a run, as text.
--
-- A ghost is shown by giving the idle second player the recorded state of the
-- run, tick by tick (lib/arcade.lua, "the ghost"). The state is whatever
-- game.pose() reports that the game needs to draw a player:
--
--   x, y                    where
--   sprite_index            the body's cell
--   has_sword
--   action_blob             36 bytes; the first 16 are the sword's two ends in
--                           world pixels (four floats), the rest goes in as is
--   state_blob              96 bytes of the player's inner state (the colours
--                           that follow them are the ghost's own tint)
--   anim_phase              a copy of one float of the state blob
--
-- The file has one line per tick; a field that did not change since the tick
-- before is left empty. Places are written relative to the room (and the
-- sword's ends relative to the player), so a ghost stays right when a later
-- version of the map puts the room somewhere else:
--
--   arcade ghost 1 <room> <room hash> <ticks>
--   x,y,sprite,sword,hand_x,hand_y,tip_x,tip_y,bytes
--
-- `bytes` lists the bytes that changed among the other 116 (20 of the action
-- blob, then the 96 of the state blob): groups of <first byte, 2 hex digits>
-- <how many, 1 hex digit> <the bytes in hex>.

local ghost = {}

local VERSION = 1
local SWORD_BYTES, REST_BYTES = 16, 116
local ACTION_HEX, STATE_HEX = 72, 192
local PHASE_AT = 0x1C * 2 + 1                 -- anim_phase inside the state blob's hex

---------------------------------------------------------------- floats

-- A number as the 4 bytes of a float, in hex (the way the game stores it).
local function f32(v)
  if v == 0 then return "00000000" end
  local m, e = math.frexp(math.abs(v))
  local exp, frac = e + 126, math.floor((m * 2 - 1) * 8388608 + 0.5)
  if frac == 8388608 then exp, frac = exp + 1, 0 end
  return ("%02x%02x%02x%02x"):format(frac % 256, math.floor(frac / 256) % 256,
    (exp % 2) * 128 + math.floor(frac / 65536), (v < 0 and 128 or 0) + math.floor(exp / 2))
end
ghost.f32 = f32

-- The float whose 8 hex digits start at character `i` of `s`.
local function unf32(s, i)
  local b0, b1 = tonumber(s:sub(i, i + 1), 16), tonumber(s:sub(i + 2, i + 3), 16)
  local b2, b3 = tonumber(s:sub(i + 4, i + 5), 16), tonumber(s:sub(i + 6, i + 7), 16)
  local sign = b3 >= 128 and -1 or 1
  local exp = (b3 % 128) * 2 + math.floor(b2 / 128)
  local frac = (b2 % 128) * 65536 + b1 * 256 + b0
  if exp == 0 then return sign * math.ldexp(frac, -149) end
  return sign * math.ldexp(frac + 8388608, exp - 150)
end

-- A number with at most three decimals, as short as it goes.
local function short(v)
  local s = ("%.3f"):format(v)
  s = s:gsub("0+$", ""):gsub("%.$", "")
  return s == "-0" and "0" or s
end

---------------------------------------------------------------- text

-- The bytes of `cur` that differ from `prev` (hex strings of equal length).
local function changes(prev, cur)
  local out, k = {}, 0
  local i, n = 0, #cur / 2
  local byte = string.byte
  while i < n do
    local a = 2 * i + 1
    if byte(cur, a) ~= byte(prev, a) or byte(cur, a + 1) ~= byte(prev, a + 1) then
      local j = i + 1
      while j < n and j - i < 15 and (byte(cur, 2 * j + 1) ~= byte(prev, 2 * j + 1) or byte(cur, 2 * j + 2) ~= byte(prev, 2 * j + 2)) do j = j + 1 end
      k = k + 1
      out[k] = ("%02x%x"):format(i, j - i) .. cur:sub(a, 2 * j)
      i = j
    else
      i = i + 1
    end
  end
  return table.concat(out)
end

-- poses[1..ticks] (tables as lib/arcade.lua keeps them) -> the file's text.
-- `room` gives the room's place (x, y) and `hash`.
function ghost.pack(id, room, ticks, poses)
  local lines = { ("arcade ghost %d %s %s %d"):format(VERSION, id, room.hash, ticks) }
  local was = {}                                    -- the fields of the tick before, as written
  local rest_was = ("0"):rep(REST_BYTES * 2)
  for t = 1, ticks do
    local p = poses[t]
    local a = p.action_blob
    local now = {
      short(p.x - room.x), short(p.y - room.y), tostring(p.sprite_index), p.has_sword and "1" or "0",
      short(unf32(a, 1) - p.x), short(unf32(a, 9) - p.y), short(unf32(a, 17) - p.x), short(unf32(a, 25) - p.y),
    }
    local rest = a:sub(SWORD_BYTES * 2 + 1) .. p.state_blob:sub(1, STATE_HEX)
    local fields = {}
    for i = 1, 8 do
      fields[i] = now[i] == was[i] and "" or now[i]
    end
    fields[9] = changes(rest_was, rest)
    lines[t + 1] = table.concat(fields, ",")
    was, rest_was = now, rest
  end
  lines[#lines + 1] = ""
  return table.concat(lines, "\n")
end

-- The file's text -> poses, ticks. Nil and a reason when the text is not a
-- ghost of this room as it is now, or is damaged.
function ghost.unpack(text, id, room)
  if type(text) ~= "string" then return nil, "no text" end
  local pos = text:find("\n", 1, true)
  if not pos then return nil, "no lines" end
  local version, name, hash, ticks = text:sub(1, pos - 1):match("^arcade ghost (%d+) (%S+) (%S+) (%d+)\r?$")
  ticks = tonumber(ticks)
  if tonumber(version) ~= VERSION or name ~= id then return nil, "not this room's ghost" end
  if hash ~= room.hash then return nil, "the room has changed" end
  local poses = {}
  local x, y, sprite, sword, hx, hy, tx, ty = 0, 0, 0, false, 0, 0, 0, 0
  local bytes = {}
  for i = 1, REST_BYTES do bytes[i] = "00" end
  local action_tail, state, phase = nil, nil, 0
  local t = 0
  for line in text:sub(pos + 1):gmatch("([^\n]*)\n") do
    local f1, f2, f3, f4, f5, f6, f7, f8, runs = line:match("^([^,]*),([^,]*),([^,]*),([^,]*),([^,]*),([^,]*),([^,]*),([^,]*),(%x*)\r?$")
    if not f1 then return nil, "damaged line " .. (t + 2) end
    t = t + 1
    if f1 ~= "" then x = tonumber(f1) end
    if f2 ~= "" then y = tonumber(f2) end
    if f3 ~= "" then sprite = tonumber(f3) end
    if f4 ~= "" then sword = f4 == "1" end
    if f5 ~= "" then hx = tonumber(f5) end
    if f6 ~= "" then hy = tonumber(f6) end
    if f7 ~= "" then tx = tonumber(f7) end
    if f8 ~= "" then ty = tonumber(f8) end
    if not (x and y and sprite and hx and hy and tx and ty) then return nil, "damaged line " .. (t + 1) end
    if runs ~= "" or not state then
      local i, n = 1, #runs
      while i <= n do
        local first, count = tonumber(runs:sub(i, i + 1), 16), tonumber(runs:sub(i + 2, i + 2), 16)
        if not first or not count or count == 0 or first + count > REST_BYTES or i + 2 + count * 2 > n then return nil, "damaged line " .. (t + 1) end
        for k = 1, count do
          bytes[first + k] = runs:sub(i + 1 + k * 2, i + 2 + k * 2)
        end
        i = i + 3 + count * 2
      end
      action_tail = table.concat(bytes, "", 1, REST_BYTES - STATE_HEX / 2)
      state = table.concat(bytes, "", REST_BYTES - STATE_HEX / 2 + 1, REST_BYTES)
      phase = unf32(state, PHASE_AT)
    end
    local px, py = room.x + x, room.y + y
    poses[t] = {
      x = px, y = py, prev_x = px, prev_y = py, sprite_index = sprite, anim_phase = phase, has_sword = sword,
      action_blob = f32(px + hx) .. f32(py + hy) .. f32(px + tx) .. f32(py + ty) .. action_tail,
      state_blob = state,
    }
  end
  if t ~= ticks then return nil, "cut short" end
  return poses, ticks
end

---------------------------------------------------------------- files

function ghost.save(path, text)
  local f, err = io.open(path, "wb")
  if not f then return false, err end
  f:write(text)
  f:close()
  return true
end

function ghost.load(path)
  local f = io.open(path, "rb")
  if not f then return nil end
  local text = f:read("*a")
  f:close()
  return text
end

assert(ACTION_HEX == (SWORD_BYTES + REST_BYTES) * 2 - STATE_HEX)

return ghost
