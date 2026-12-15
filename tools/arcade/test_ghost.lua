-- Offline check of lib/ghost.lua:  luajit tools/arcade/test_ghost.lua [poses_dump.txt]
-- Packs poses into a ghost file's text and reads them back. Without a dump of real
-- poses (tab-separated columns as game.pose() names them) it makes some up.
local ghost = dofile("mods/arcade/lib/ghost.lua")
local f32 = ghost.f32

local function check(ok, what) if not ok then error("FAILED: " .. what, 2) end end

-- floats: the hex form must be exactly what C would store
for _, case in ipairs({ { 1, "0000803f" }, { -2.5, "000020c0" }, { 0, "00000000" }, { 0.15, "9a99193e" }, { 1208, "00009744" }, { 303.85000610352, "cdec9743" } }) do
  check(f32(case[1]) == case[2], ("f32(%s) = %s, expected %s"):format(case[1], f32(case[1]), case[2]))
end

local function unf(hex, i)
  local b = {}
  for k = 0, 3 do b[k] = tonumber(hex:sub(i + k * 2, i + k * 2 + 1), 16) end
  local sign = b[3] >= 128 and -1 or 1
  local exp = (b[3] % 128) * 2 + math.floor(b[2] / 128)
  local frac = (b[2] % 128) * 65536 + b[1] * 256 + b[0]
  if exp == 0 then return sign * math.ldexp(frac, -149) end
  return sign * math.ldexp(frac + 8388608, exp - 150)
end

local poses = {}
local path = arg and arg[1]
if path then
  local keys
  for line in io.lines(path) do
    local row = {}
    for cell in (line:gsub("\r$", "") .. "\t"):gmatch("([^\t]*)\t") do row[#row + 1] = cell end
    if not keys then keys = row
    else
      local p = {}
      for i, k in ipairs(keys) do p[k] = row[i] end
      poses[#poses + 1] = {
        x = tonumber(p.x), y = tonumber(p.y), sprite_index = tonumber(p.sprite_index), anim_phase = tonumber(p.anim_phase),
        has_sword = p.has_sword == "true", action_blob = p.action_blob, state_blob = p.state_blob:sub(1, 192),
      }
    end
  end
else
  local seed = 7
  local function rnd(n) seed = (seed * 1103515245 + 12345) % 2147483648 return seed % n end
  local state = {}
  for i = 1, 96 do state[i] = 0 end
  local tail = {}
  for i = 1, 20 do tail[i] = 0 end
  local x, y = 1300.5, 280.25
  for t = 1, 900 do
    x, y = x + (rnd(500) - 200) / 100, y + (rnd(300) - 150) / 100
    for _ = 1, rnd(6) do state[rnd(96) + 1] = rnd(256) end
    if rnd(10) == 0 then tail[rnd(20) + 1] = rnd(256) end
    local hx, tx = x + (rnd(3) - 1) * 6, x + (rnd(3) - 1) * 12.9
    local hex = {}
    for i = 1, 96 do hex[i] = ("%02x"):format(state[i]) end
    local th = {}
    for i = 1, 20 do th[i] = ("%02x"):format(tail[i]) end
    local phase = rnd(800) / 7
    local blob = table.concat(hex)
    blob = blob:sub(1, 0x1C * 2) .. f32(phase) .. blob:sub(0x1C * 2 + 9)      -- anim_phase is a float of the state blob
    poses[t] = {
      x = x, y = y, sprite_index = rnd(40), anim_phase = unf(blob, 0x1C * 2 + 1), has_sword = rnd(20) > 0,
      action_blob = f32(hx) .. f32(y) .. f32(tx) .. f32(y - rnd(2)) .. table.concat(th), state_blob = blob,
    }
  end
end

local n = #poses
local room = { x = 1168, y = 144, hash = "abc123" }
local t0 = os.clock()
local text = ghost.pack("t_test", room, n, poses)
local packed = os.clock() - t0
t0 = os.clock()
local back, ticks = ghost.unpack(text, "t_test", room)
local unpacked = os.clock() - t0
check(back, "unpack: " .. tostring(ticks))
check(ticks == n, "tick count")

local worst = 0
for t = 1, n do
  local a, b = poses[t], back[t]
  worst = math.max(worst, math.abs(a.x - b.x), math.abs(a.y - b.y))
  check(a.sprite_index == b.sprite_index and a.has_sword == b.has_sword, "tick " .. t .. " small fields")
  -- (a dump holds 14 digits of anim_phase, the ghost the float itself)
  check(math.abs(a.anim_phase - b.anim_phase) < 1e-9 * math.max(1, math.abs(a.anim_phase)), ("tick %d anim_phase %.17g ~= %.17g"):format(t, a.anim_phase, b.anim_phase))
  check(a.state_blob == b.state_blob, "tick " .. t .. " state blob")
  check(a.action_blob:sub(33) == b.action_blob:sub(33), "tick " .. t .. " action blob tail")
  for i = 1, 25, 8 do worst = math.max(worst, math.abs(unf(a.action_blob, i) - unf(b.action_blob, i))) end
  check(b.prev_x == b.x and b.prev_y == b.y, "tick " .. t .. " prev")
end
check(worst < 0.002, "positions off by " .. worst)

-- the same ghost in a room that has moved
local moved = { x = room.x + 320, y = room.y - 48, hash = room.hash }
local far = ghost.unpack(text, "t_test", moved)
check(far and math.abs(far[n].x - poses[n].x - 320) < 0.002 and math.abs(far[n].y - poses[n].y + 48) < 0.002, "moved room")
check(math.abs(unf(far[n].action_blob, 1) - unf(poses[n].action_blob, 1) - 320) < 0.002, "moved room, sword")

-- refusals
check(not ghost.unpack(text, "other", room), "another room's ghost was accepted")
check(not ghost.unpack(text, "t_test", { x = 0, y = 0, hash = "zzz" }), "a ghost of a changed room was accepted")
check(not ghost.unpack(text:sub(1, #text - 40), "t_test", room), "a cut file was accepted")
check(not ghost.unpack(text:gsub("\n[^\n]*\n", "\nxx,yy\n", 1), "t_test", room), "a damaged line was accepted")
check(not ghost.unpack("", "t_test", room) and not ghost.unpack(nil, "t_test", room), "nothing was accepted")

print(("%d ticks -> %d characters (%.1f per tick); packed in %.1f ms, read in %.1f ms; positions within %.4f px"):format(
  n, #text, #text / n, packed * 1000, unpacked * 1000, worst))
print("ghost: all checks passed")
