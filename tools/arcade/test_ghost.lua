-- Offline check of mods/arcade/lib/ghost.lua:  luajit tools/arcade/test_ghost.lua
local ghost = dofile("mods/arcade/lib/ghost.lua")
math.randomseed(7)
local function run_case(name, ticks, step)
  local rec = ghost.recorder()
  local st = { x = 760, y = 143.85, sprite = 9, facing = 1, sword = true, input = 0 }
  for t = 1, ticks do
    step(st, t)
    rec:add(st.x, st.y, st.sprite, st.facing, st.sword, st.input)
  end
  local text = rec:finish()
  local g, err = ghost.decode(text)
  assert(g, err)
  assert(g.n == ticks, ("%s: %d ticks came back as %d"):format(name, ticks, g.n))
  for t = 1, ticks do
    assert(math.abs(g.x[t] * 2 - rec.x[t]) < 1e-9 and math.abs(g.y[t] * 2 - rec.y[t]) < 1e-9, name .. ": position at tick " .. t)
    assert(g.sprite[t] == rec.sprite[t] and g.facing[t] == rec.facing[t] and g.sword[t] == rec.sword[t] and g.input[t] == rec.input[t], name .. ": state at tick " .. t)
  end
  assert(not text:find("[^%w%-_]"), name .. ": unsafe character")
  local parts = ghost.split(text)
  assert(table.concat(parts) == text)
  print(("%-22s %5d ticks -> %5d chars (%.2f per tick, %d chunks)"):format(name, ticks, #text, #text / ticks, #parts))
end
run_case("standing still", 600, function() end)
run_case("steady run", 600, function(s) s.x = s.x + 2.52; if s.x % 9 < 3 then s.sprite = 8 + math.floor(s.x / 9) % 3 end end)
run_case("jumps and turns", 1200, function(s, t)
  s.x = s.x + s.facing * 2.52
  s.y = 143.85 - math.abs(math.sin(t / 17)) * 24
  if t % 90 == 0 then s.facing = -s.facing end
  if t % 40 == 0 then s.sword = not s.sword end
  s.sprite = (t % 7 == 0) and math.random(0, 71) or s.sprite
  s.input = (t % 11 == 0) and math.random(0, 63) or s.input
end)
run_case("teleports", 300, function(s, t) if t % 50 == 0 then s.x, s.y = math.random(0, 4000), math.random(0, 900) end; s.x = s.x + 0.4 end)
run_case("far and negative", 50, function(s, t) s.x, s.y = -300 + t, 2000 - t * 30 end)
assert(ghost.decode("nonsense") == nil and ghost.decode("g1!") == nil and ghost.decode("g10") == nil)
print("ghost: all checks passed")
