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
-- batch 4 (ENV=hazards): blast jump timing table, pogo escapes, real thrown-sword catch
local S = L.spots
local MX = S.mine.on.x
local function fuse() for _, t in ipairs(L.things()) do if t.type == 4 then return t end end end
local function sq(i) return stn(i) == "duck" and L.peek(i, 0x88, "u8") == 2 end

sec("blast jump")
local function bj(d, j, armed, hold)
  L.reset()
  L.place(1, { x = MX, facing = 1, sword = false })
  L.place(0, { x = MX + d, facing = 1, sword = armed })
  local ft, dead, ymin = nil, false, 999
  local y0
  L.run(110, function(t)
    if ft and t == ft + 45 - j then return "jump" .. (hold and ("+" .. hold) or "") end
    if ft and hold and t > ft + 45 - j and t < ft + 45 - j + 30 then return hold end
    return nil end, nil, { log = false, each = function(t)
      L.poke(1, 0x7C, "u8", 100)
      if not ft and fuse() then ft = t; y0 = L.p(0).y end
      local p = L.p(0)
      if p.dead then dead = true end
      if ft and p.y < ymin then ymin = p.y end
    end })
  if dead then return "D" end
  return ("%.0f"):format(y0 - ymin)
end
for _, armed in ipairs({ false, true }) do
  lab.table(("blast jump height (px, plain jump = 24; D = died), armed=%s; rows d = P0 x - mine x, cols j = jump pressed j ticks before the blast"):format(tostring(armed)),
    lab.range(0, 28, 2), lab.range(0, 20, 2), function(d, j) return bj(d, j, armed) end, { corner = "d / j" })
end
lab.table("blast jump unarmed, hold LEFT (toward the mine) 30 ticks", lab.range(0, 28, 4), lab.range(0, 20, 2), function(d, j) return bj(d, j, false, "left") end, { corner = "d / j" })

------------------------------------------------------------ pogo escapes
sec("pogo escape")
local function pogo(p1in, armed1, armed0)
  L.reset()
  L.place(1, { x = 790, facing = -1, sword = armed1 })
  L.run(5, nil, nil, { log = false })
  L.place(0, { x = 790, y = 100, facing = -1, sword = armed0 })
  local n, starts, was, grounded0 = 0, 0, false, nil
  L.run(300, nil, p1in, { log = false, events = "quiet", each = function(t)
      local s = sq(1); if s then n = n + 1 end
      if s and not was then starts = starts + 1 end
      was = s
      if not grounded0 and t > 30 and L.p(0).grounded then grounded0 = t end
    end })
  local d0, d1 = L.find_event("p0", "st", 8), L.find_event("p1", "st", 8)
  return ("squashed %d/300, %d squashes, P0 back on floor at %s, P0 died %s, P1 died %s, x0-x1=%.1f"):format(n, starts, tostring(grounded0),
    d0 and d0.t or "-", d1 and d1.t or "-", L.p(0).x - L.p(1).x)
end
local function mash(b) return function(t) if t % 2 == 0 then return b end return nil end end
local opts = {
  { "none", nil }, { "hold left", "left" }, { "hold right", "right" }, { "mash attack", mash("attack") },
  { "mash up+attack", function(t) return t % 2 == 0 and "up+attack" or "up" end }, { "mash jump", mash("jump") },
  { "down+mash jump", function(t) return t % 2 == 0 and "down+jump" or "down" end },
  { "left+mash jump", function(t) return t % 2 == 0 and "left+jump" or "left" end },
  { "right+down+mash jump", function(t) return t % 2 == 0 and "right+down+jump" or "right+down" end },
}
for _, a in ipairs({ { true, true }, { false, false }, { true, false }, { false, true } }) do
  for _, o in ipairs(opts) do
    note(("P1 armed=%s P0 armed=%s P1 %s: %s"):format(tostring(a[1]), tostring(a[2]), o[1], pogo(o[2], a[1], a[2])))
  end
end

------------------------------------------------------------ real throw caught
sec("real throw catch")
local function throwcatch(k, mode, aim, dist)
  L.reset()
  L.place(0, { x = 760, facing = 1, sword = false })
  L.place(1, { x = 760 + dist, facing = -1, sword = true })
  L.run(5, nil, nil, { log = false })
  L.run(70, function(t)
    local b = ""
    if t == k then b = "jump" end
    if t >= k and mode ~= "" then b = b .. (b ~= "" and "+" or "") .. mode end
    return b ~= "" and b or nil end,
    function(t) if t <= 2 then return "left" .. aim end; if t <= 20 then return "left+attack" .. aim end; return nil end,
    { log = false, events = "quiet" })
  local d = L.find_event("p0", "st", 8)
  local c = L.find_event("p0", "sw", 1)
  local thr = L.find_event("p1", "sw", 0)
  if not thr then return "nothrow" end
  if c and (not d or c.t < d.t) then return "C" .. (c.t - thr.t) end
  if d then return "D" end
  return "."
end
for _, aim in ipairs({ "", "+up" }) do
  for _, mode in ipairs({ "", "right" }) do
    lab.table(("P1 runs left and throws (aim %s) from 80/110 px; P0 unarmed jumps at tick k (mode %s); C<n> = caught n ticks after release"):format(aim, mode == "" and "still" or mode),
      { 80, 110, 140 }, lab.range(4, 40, 2), function(dist, k) return throwcatch(k, mode, aim, dist) end, { corner = "dist / k" })
  end
end

end
