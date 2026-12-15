-- Offline check of mods/arcade/lib/tape.lua:  luajit tools/arcade/test_tape.lua
local tape = dofile("mods/arcade/lib/tape.lua")
math.randomseed(7)

local function case(name, n, mask_at)
  local masks = {}
  for t = 1, n do masks[t] = mask_at(t) end
  local text = tape.pack(masks, n)
  local back, count = tape.unpack(text)
  assert(back, count)
  assert(count == n, ("%s: %d ticks came back as %d"):format(name, n, count))
  for t = 1, n do assert(back[t] == masks[t] % 64, name .. ": tick " .. t) end
  assert(not text:find("[^%w%-_]"), name .. ": unsafe character")
  local parts = tape.split(text)
  assert(table.concat(parts) == text)
  for _, part in ipairs(parts) do assert(#part <= tape.CHUNK) end
  print(("%-24s %5d ticks -> %4d chars, %d piece(s)"):format(name, n, #text, #parts))
end

case("nothing pressed", 600, function() return 0 end)
case("hold right", 601, function() return 4 end)
case("one tick", 1, function() return 2 end)
case("a real run", 900, function(t) return (t % 37 < 3 and 6 or 4) + (t % 113 < 16 and 1 or 0) end)
case("every tick different", 500, function() return math.random(0, 63) end)
case("menu bit is dropped", 100, function(t) return 0x40 + (t % 2) end)
case("ten minutes", 36000, function(t) return math.floor(t / 20) % 64 end)

assert(tape.unpack("nonsense") == nil)
assert(tape.unpack("t1!") == nil)
assert(tape.unpack("t1a") == nil)
assert(tape.unpack("t1a!") == nil)
local empty, n = tape.unpack("t1")
assert(empty and n == 0)
print("tape: all checks passed")
