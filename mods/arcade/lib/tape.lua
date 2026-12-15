-- Tapes: the buttons held on every tick of a run, packed into text.
--
-- A run is saved as its tape and nothing else. The game is deterministic, so
-- playing a tape from a room's first tick gives the same run again, down to
-- the last pixel: that is how ghosts are shown, how a saved best time is
-- checked when it is loaded, and what a shared run would consist of.
--
-- Text: "t1", then one pair of characters per stretch of unchanged buttons:
-- the buttons (6 bits) and the stretch's length minus one (up to 64 ticks),
-- each as one of the 64 characters below. They survive mod.storage (strings of
-- at most 255 bytes, hence the chunks) and can be pasted anywhere.

local ALPHABET = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
local CHAR, VALUE = {}, {}
for i = 1, 64 do
  CHAR[i - 1] = ALPHABET:sub(i, i)
  VALUE[ALPHABET:byte(i)] = i - 1
end

local VERSION = "t1"
local LONGEST = 36000                       -- ten minutes

local tape = { CHUNK = 230 }

-- masks[1..n] (the six play buttons per tick) -> text.
function tape.pack(masks, n)
  local out, k = { VERSION }, 1
  local t = 1
  while t <= n do
    local mask, len = masks[t] % 64, 1
    while len < 64 and t + len <= n and masks[t + len] % 64 == mask do len = len + 1 end
    out[k + 1], out[k + 2] = CHAR[mask], CHAR[len - 1]
    k, t = k + 2, t + len
  end
  return table.concat(out)
end

-- Text -> masks, n. Returns nil and a reason for anything malformed.
function tape.unpack(text)
  if type(text) ~= "string" or text:sub(1, #VERSION) ~= VERSION then return nil, "not a tape" end
  if (#text - #VERSION) % 2 ~= 0 then return nil, "cut short" end
  local masks, n = {}, 0
  for i = #VERSION + 1, #text, 2 do
    local mask, len = VALUE[text:byte(i)], VALUE[text:byte(i + 1)]
    if not mask or not len then return nil, "bad character" end
    for _ = 0, len do
      n = n + 1
      masks[n] = mask
    end
    if n > LONGEST then return nil, "too long" end
  end
  return masks, n
end

-- Text <-> pieces of at most tape.CHUNK characters.
function tape.split(text)
  local parts = {}
  for from = 1, #text, tape.CHUNK do parts[#parts + 1] = text:sub(from, from + tape.CHUNK - 1) end
  return parts
end

return tape
