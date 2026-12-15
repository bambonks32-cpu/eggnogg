-- Ghosts: what a player looked like on every tick of a run, packed into text.
--
-- A recording holds, per tick: position (half pixels), sprite cell, facing,
-- whether a sword is in hand, and the buttons held. It is packed into the 64
-- printable characters below so it survives mod.storage (strings of at most
-- 255 bytes, hence the chunks) and can be pasted anywhere as plain text.
--
-- Stream: one token per tick, "dx dy" (two characters, each 1..63 meaning
-- -31..31 half pixels). Character 0 starts a command that applies before the
-- next tick: S sprite, F facing flip, W sword toggle, I buttons, P absolute
-- position, R repeat the last tick n more times.

local ALPHABET = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
local CHAR, VALUE = {}, {}
for i = 1, 64 do
  CHAR[i - 1] = ALPHABET:sub(i, i)
  VALUE[ALPHABET:byte(i)] = i - 1
end

local CMD_SPRITE, CMD_FLIP, CMD_SWORD, CMD_INPUT, CMD_POS, CMD_REPEAT = 1, 2, 3, 4, 5, 6
local VERSION = "g1"
local CHUNK = 250

local ghost = { CHUNK = CHUNK }

local function round(v) return math.floor(v + 0.5) end

-- A recorder: call rec:add(...) once per tick, then rec:finish().
function ghost.recorder()
  local rec = { n = 0, x = {}, y = {}, sprite = {}, facing = {}, sword = {}, input = {} }
  function rec:add(x, y, sprite, facing, sword, input)
    local n = self.n + 1
    self.n = n
    self.x[n], self.y[n] = round(x * 2), round(y * 2)
    self.sprite[n], self.facing[n] = sprite or 0, (facing or 1) < 0 and -1 or 1
    self.sword[n], self.input[n] = sword and true or false, input or 0
  end
  function rec:finish() return ghost.encode(self) end
  return rec
end

-- Recording (n and the per-tick arrays, positions in half pixels) -> text.
function ghost.encode(rec)
  local out, k = { VERSION }, 1
  local function put(v) k = k + 1; out[k] = CHAR[v] end
  local function put24(v)
    put(math.floor(v / 262144) % 64); put(math.floor(v / 4096) % 64); put(math.floor(v / 64) % 64); put(v % 64)
  end
  local x, y, sprite, facing, sword, input = 0, 0, -1, 1, false, 0
  local last_dx, last_dy, repeats = nil, nil, 0
  local function flush_repeats()
    while repeats > 0 do
      local n = math.min(repeats, 63)
      put(0); put(CMD_REPEAT); put(n)
      repeats = repeats - n
    end
  end
  for t = 1, rec.n do
    local changed = false
    if rec.sprite[t] ~= sprite or rec.facing[t] ~= facing or rec.sword[t] ~= sword or rec.input[t] ~= input then
      changed = true
    end
    local dx, dy = rec.x[t] - x, rec.y[t] - y
    local jump = t == 1 or dx < -31 or dx > 31 or dy < -31 or dy > 31
    if not changed and not jump and dx == last_dx and dy == last_dy then
      repeats = repeats + 1
    else
      flush_repeats()
      if rec.sprite[t] ~= sprite then
        sprite = rec.sprite[t]
        put(0); put(CMD_SPRITE); put(math.floor(sprite / 64) % 64); put(sprite % 64)
      end
      if rec.facing[t] ~= facing then facing = rec.facing[t]; put(0); put(CMD_FLIP) end
      if rec.sword[t] ~= sword then sword = rec.sword[t]; put(0); put(CMD_SWORD) end
      if rec.input[t] ~= input then input = rec.input[t]; put(0); put(CMD_INPUT); put(input % 64) end
      if jump then
        put(0); put(CMD_POS); put24(rec.x[t] + 0x800000); put24(rec.y[t] + 0x800000)
        dx, dy = 0, 0
      end
      put(dx + 32); put(dy + 32)
      last_dx, last_dy = dx, dy
    end
    x, y = rec.x[t], rec.y[t]
  end
  flush_repeats()
  return table.concat(out)
end

-- Text -> playable ghost: { n, x, y, sprite, facing, sword, input } with
-- positions in pixels. Returns nil and a reason for anything malformed.
function ghost.decode(text)
  if type(text) ~= "string" or text:sub(1, #VERSION) ~= VERSION then return nil, "not a ghost" end
  local g = { n = 0, x = {}, y = {}, sprite = {}, facing = {}, sword = {}, input = {} }
  local i, len = #VERSION + 1, #text
  local function take()
    local v = VALUE[text:byte(i)]
    i = i + 1
    return v
  end
  local function take24()
    local a, b, c, d = take(), take(), take(), take()
    if not (a and b and c and d) then return nil end
    return a * 262144 + b * 4096 + c * 64 + d - 0x800000
  end
  local x, y, sprite, facing, sword, input = 0, 0, 0, 1, false, 0
  local dx, dy = 0, 0
  local function emit()
    x, y = x + dx, y + dy
    local n = g.n + 1
    g.n = n
    g.x[n], g.y[n], g.sprite[n], g.facing[n], g.sword[n], g.input[n] = x / 2, y / 2, sprite, facing, sword, input
  end
  while i <= len do
    local a = take()
    if a == nil then return nil, "bad character" end
    if a == 0 then
      local cmd = take()
      if cmd == CMD_SPRITE then
        local hi, lo = take(), take()
        if not (hi and lo) then return nil, "cut short" end
        sprite = hi * 64 + lo
      elseif cmd == CMD_FLIP then facing = -facing
      elseif cmd == CMD_SWORD then sword = not sword
      elseif cmd == CMD_INPUT then
        input = take()
        if not input then return nil, "cut short" end
      elseif cmd == CMD_POS then
        local px, py = take24(), take24()
        if not (px and py) then return nil, "cut short" end
        x, y = px, py
      elseif cmd == CMD_REPEAT then
        local n = take()
        if not n then return nil, "cut short" end
        for _ = 1, n do emit() end
      else
        return nil, "bad command"
      end
    else
      local b = take()
      if not b or b == 0 then return nil, "cut short" end
      dx, dy = a - 32, b - 32
      emit()
    end
    if g.n > 36000 then return nil, "too long" end        -- ten minutes
  end
  return g
end

-- Text <-> chunks of at most CHUNK characters (for mod.storage).
function ghost.split(text)
  local parts = {}
  for from = 1, #text, CHUNK do parts[#parts + 1] = text:sub(from, from + CHUNK - 1) end
  return parts
end

return ghost
