-- batch 9 (ENV=flat): room-transition respawn: buffer through the freeze (XG-SPN-1), squash the frozen spawn (XG-SPN-3),
-- invulnerable aggression (XG-INV-3)
local function cross()
  L.reset()
  L.place(0, { x = 1530, facing = 1, sword = true })
  L.place(1, { x = 1430, facing = 1, sword = true })
  L.run(3, nil, nil, { log = false })
  L.kill(1)
  local rt
  L.run(80, "right", nil, { log = false, stop = function() return L.peek(1, 0x0D, "u8") > 0 end })
  return L.p(0), L.p(1)
end
sec("respawn basics")
do
  local p0, p1 = cross()
  note(("after crossing: P0 x=%.1f room %d, P1 x=%.1f y=%.1f frz=%d inv=%d st=%s armed=%s leader=%s"):format(p0.x, p0.room, p1.x, p1.y,
    L.peek(1, 0x0D, "u8"), L.peek(1, 0x7C, "u8"), stn(1), tostring(p1.sword), tostring(L.leader())))
  L.run(60, nil, nil, { events = true })
end

sec("buffer through freeze")
-- P1 presses attack (or jump) at freeze tick f; P0 stands still far away. When does P1 act?
local function buf(f, btn)
  local p0, p1 = cross()
  local act
  L.run(60, nil, function(t) if t == f then return btn end return nil end, { log = false, each = function(t)
    if not act then local s = stn(1); if (s ~= "stance" and s ~= "jump" and s ~= "dead" and s ~= "nothing") or (btn == "jump" and s == "jump" and L.p(1).vy < -1) then act = t .. ":" .. s end end end })
  return tostring(act)
end
local r = {}
for f = 1, 34, 3 do r[#r+1] = f .. "->" .. buf(f, "attack") end
note("attack pressed at freeze tick f -> first tick P1 is in an action state: " .. table.concat(r, "  "))
r = {}
for f = 1, 34, 3 do r[#r+1] = f .. "->" .. buf(f, "jump") end
note("jump pressed at freeze tick f -> first rising tick: " .. table.concat(r, "  "))

sec("invulnerable spawn stab")
-- P0 placed right next to the frozen spawn; P1 buffers attack at freeze tick 25; P0 stabs at tick k. Who dies?
local function inv(k, f, gap)
  local p0, p1 = cross()
  L.place(0, { x = p1.x - gap, y = p1.y, facing = 1, sword = true })
  L.poke(0, 0x98, "i8", 1)
  L.run(80, function(t) if t == k then return "attack" end return nil end, function(t) if t == f then return "attack" end return nil end,
    { log = false, events = "quiet" })
  local d0, d1 = L.find_event("p0", "st", 8), L.find_event("p1", "st", 8)
  return (d0 and ("0@" .. d0.t) or "") .. (d1 and ("1@" .. d1.t) or "") .. ((not d0 and not d1) and "." or "")
end
for _, gap in ipairs({ 20, 28 }) do
  lab.table(("P0 next to the frozen spawn (gap %d px, facing it); rows: P1 presses attack at f; cols: P0 attacks at k; cell = who died @tick"):format(gap),
    { 0, 20, 28, 31, 35, 40, 999 }, lab.range(1, 50, 4), function(f, k) return inv(k, f, gap) end, { corner = "f / k" })
end

sec("squash the frozen spawn")
local function sqs(dropat)
  local p0, p1 = cross()
  local log = {}
  L.run(70, nil, nil, { log = false, each = function(t)
    if t == dropat then L.place(0, { x = L.p(1).x, y = L.p(1).y - 30, facing = -1, sword = true }) end
    local s = stn(1) .. (L.peek(1, 0x88, "u8") == 2 and "SQ" or "")
    local fr, iv = L.peek(1, 0x0D, "u8"), L.peek(1, 0x7C, "u8")
    if s ~= log.last then log[#log+1] = ("%d:%s(f%d,i%d)"):format(t, s, fr, iv); log.last = s end
  end })
  return table.concat(log, " ")
end
for _, dt in ipairs({ 1, 10, 20, 25, 30, 35 }) do note("drop P0 on the spawn at tick " .. dt .. ": " .. sqs(dt)) end
