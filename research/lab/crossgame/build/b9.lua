-- common helpers (prepended to every experiment by go.sh)
local STN = { [0x428550]="stance", [0x428ab0]="run", [0x428f80]="jump", [0x4262b0]="duck",
  [0x41e4a0]="punch", [0x424680]="kick", [0x4272f0]="stab", [0x427000]="throw", [0x427ca0]="stun",
  [0x41f5f0]="dead", [0x421d50]="eggnogg", [0x41dea0]="nothing" }
local L  -- lab
local function stn(i) local p = L.peek(i, 0x158, "u32"); return STN[p] or ("%x"):format(p) end
local function P(i)
  local p = L.p(i)
  p.st = stn(i); p.c88 = L.peek(i, 0x88, "u8"); p.c89 = L.peek(i, 0x89, "u8"); p.wj = L.peek(i, 0x90, "u8")
  p.c99 = L.peek(i, 0x99, "i8"); p.c12 = L.peek(i, 0x12, "u8"); p.c91 = L.peek(i, 0x91, "u8")
  return p
end
local FLOOR = 143.85
local ffi = require("ffi")
local set_tile_fn = ffi.cast("void (__cdecl *)(int, int, int)", 0x434B00)
local SOLID, EMPTY = 1, 0x14
local RX = 33   -- first tile column of the centre room (world x 528)
-- world tile column c, row r
local function settile(c, r, id) set_tile_fn(c, r, id) end
-- rectangle in CENTRE-ROOM tile coords (col 0..32, row 0..11), inclusive
local function box(c1, r1, c2, r2, solid)
  for c = math.min(c1,c2), math.max(c1,c2) do for r = math.min(r1,r2), math.max(r1,r2) do
    settile(RX + c, r, solid == false and EMPTY or SOLID) end end
end
local function tx(c) return 528 + 16 * c end   -- left edge x of centre col c
local function ty(r) return 16 * r end         -- top edge y of row r
local function fy(r) return 16 * r - 0.15 end  -- feet y standing on a tile whose top row is r
-- empty centre room: rows 0-1 solid ceiling, rows 2..(floor-1) empty, floor rows floorrow..11
local function blank(floorrow)
  floorrow = floorrow or 9
  box(0, 0, 32, 1, true); box(0, 2, 32, floorrow - 1, false)
  if floorrow <= 11 then box(0, floorrow, 32, 11, true) end
end
local function park1() L.place(1, { x = 60, y = 143.85, facing = 1 }); L.poke(1, 0x0D, "i8", 120) end
-- reset, park p1, put p0 at x (feet y), sword flag, settle n ticks
local BUILD = nil   -- function() that edits tiles after each reset
local function setup(x, sword, y, facing, settle)
  L.reset()
  if BUILD then BUILD() end
  park1()
  L.place(0, { x = x, y = y or FLOOR, facing = facing or 1, sword = sword })
  L.run(settle or 20, nil, nil, { log = false, each = function() L.poke(1, 0x0D, "i8", 120) end })
end
local function f2(v) return ("%.2f"):format(v) end
local function f3(v) return ("%.3f"):format(v) end
-- run n ticks with input in0, collect per-tick table of P(0); stop(t,p) optional
local function trace(n, in0, stop, in1)
  local rows = {}
  L.run(n, in0, in1, { log = false, each = function(t) rows[t] = P(0); L.poke(1, 0x0D, "i8", 120) end,
    stop = stop and function(t) return stop(t, rows[t]) end or nil })
  return rows
end
local function rowstr(r, t)
  return ("%d:%s x%.2f y%.2f vx%.3f vy%.3f sp%d c%02x b%d w%d c88=%d"):format(t, r.st, r.x, r.y, r.vx, r.vy, r.sprite, r.col, r.jump_buf, r.wj, r.c88)
end
local function dump(rows, a, b, label)
  for t = a or 1, math.min(b or #rows, #rows) do L.note((label or "") .. rowstr(rows[t], t)) end
end
local function sec(name) L.section(name) end
local note = function(s) L.note(s) end
local DISTS = {16, 32, 48, 64, 100, 128, 160, 200, 300, 400, 500}
-- run strategy input for up to n ticks from current state; returns table dist->first tick reached, and rows
local function reach(n, in0, stopx)
  local x0 = P(0).x
  local got, rows = {}, {}
  L.run(n, in0, nil, { log = false, each = function(t)
      local p = P(0); rows[t] = p; L.poke(1, 0x0D, "i8", 120)
      for _, d in ipairs(DISTS) do if not got[d] and p.x - x0 >= d then got[d] = t end end
    end, stop = function(t) return got[500] ~= nil or (stopx and rows[t].x >= stopx) end })
  local s = {}
  for _, d in ipairs(DISTS) do s[#s+1] = d .. ":" .. tostring(got[d] or "-") end
  return got, rows, table.concat(s, " ")
end

return function(lab) L = lab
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

end
