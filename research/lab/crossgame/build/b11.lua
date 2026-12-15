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
-- batch 11 (ENV=flat): border speed storage (XG-MOM-5), infinite climb (XG-WAL-4), disarm steal (XG-PIK-1), up+down (XG-GLI-5)
local function cat(a, b) if a and b then return a .. "+" .. b end return a or b end

sec("border storage")
do
  L.reset()
  L.place(1, { x = 1000, facing = -1, sword = false })
  L.place(0, { x = 600, facing = -1, sword = false })
  L.run(60, "left", nil, { log = false })
  local p = L.p(0)
  note(("pinned at left border: x=%.2f vx=%.3f st=%s"):format(p.x, p.vx, stn(0)))
  L.run(1, nil, nil, { log = false }); p = L.p(0)
  note(("release 1 tick: x=%.2f vx=%.3f st=%s"):format(p.x, p.vx, stn(0)))
  L.run(10, nil, nil, { log = false }); p = L.p(0)
  note(("release 11 ticks: x=%.2f vx=%.3f st=%s"):format(p.x, p.vx, stn(0)))
  -- slide while pinned
  L.reset(); L.place(1, { x = 1000, facing = -1, sword = false }); L.place(0, { x = 600, facing = -1, sword = false })
  L.run(60, "left", nil, { log = false })
  L.run(20, { { 1, 1, "left+down+jump" }, { 2, 20, "left+down" } }, nil, { log = false })
  p = L.p(0); note(("slide while pinned: x=%.2f vx=%.3f st=%s c88=%d"):format(p.x, p.vx, stn(0), L.peek(0, 0x88, "u8")))
  -- pinned at the right border (own goal side), then become leader
  for _, mode in ipairs({ "hold", "release" }) do
    L.reset(); L.place(1, { x = 700, facing = 1, sword = false }); L.place(0, { x = 1000, facing = 1, sword = false })
    L.run(40, "right", nil, { log = false })
    local x1 = L.p(0).x
    L.kill(1)
    local xs = {}
    L.run(12, mode == "hold" and "right" or nil, nil, { log = false, each = function(t) local q = L.p(0); xs[#xs+1] = ("%.1f/%.2f"):format(q.x, q.vx) end })
    note(("pinned right at x=%.2f, kill P1 (P0 leader), %s: x/vx per tick %s"):format(x1, mode, table.concat(xs, " ")))
  end
end

sec("infinite climb")
local function climb(kind, armed, attackAt)
  L.reset()
  L.place(1, { x = 600, facing = 1, sword = false })
  box(0, 2, 32, 8, false)
  if kind == "wall" then box(22, 2, 22, 8, true) else box(20, 2, 20, 8, true); box(22, 2, 22, 8, true) end
  local startx = kind == "wall" and (tx(22) - 6.5) or (tx(21) + 4)
  L.place(0, { x = startx, y = FLOOR, facing = 1, sword = armed })
  L.run(3, nil, nil, { log = false })
  local miny, maxwj, attacks = 999, 0, 0
  L.run(400, function(t)
    local s = kind == "wall" and "right" or nil
    local wj = L.peek(0, 0x90, "u8")
    if attackAt and wj >= attackAt and stn(0) == "jump" and t % 2 == 1 then attacks = attacks + 1; return cat(s, "attack") end
    if t % 2 == 0 then s = cat(s, "jump") end
    return s end, nil, { log = false, each = function()
      local p = L.p(0); if p.y < miny then miny = p.y end
      local wj = L.peek(0, 0x90, "u8"); if wj > maxwj then maxwj = wj end end })
  return ("min y %.1f (floor 143.85, rose %.0f px), max wall-jump count %d, attack presses %d, final y %.1f st %s"):format(miny, FLOOR - miny, maxwj, attacks, L.p(0).y, stn(0))
end
for _, kind in ipairs({ "wall", "shaft1" }) do
  for _, armed in ipairs({ false, true }) do
    for _, at in ipairs({ false, 2, 3 }) do
      note(("%s armed=%s attack after %s wall jumps: %s"):format(kind, tostring(armed), tostring(at), climb(kind, armed, at or nil)))
    end
  end
end

sec("disarm steal")
local G = { mid = nil, up = "up", down = "down" }
local function steal(d, k, g)
  L.reset()
  L.place(1, { x = 820, facing = -1, sword = true })
  L.place(0, { x = 820 - d, facing = 1, sword = false })
  L.run(20, nil, G[g], { log = false })
  local dis
  L.run(120, function(t)
    local s = (t <= 25) and "right" or nil
    if t == 1 then s = cat(s, "jump") end
    if t == k then s = cat(s, "attack") end
    if dis and t > dis + 2 and L.p(0).grounded and t % 2 == 0 then s = "down+jump" elseif dis and t > dis + 2 and L.p(0).grounded then s = "down" end
    return s end, G[g], { log = false, events = "quiet", each = function(t) if not dis and not L.p(1).sword and not L.p(1).dead then dis = t end end })
  local d0, d1 = L.find_event("p0", "st", 8), L.find_event("p1", "st", 8)
  local got = L.find_event("p0", "sw", 1)
  if d0 then return "X" end
  if d1 then return "K" end
  if dis then return got and ("S" .. (got.t - dis)) or (L.p(1).sword and "r" or "d") end
  return "."
end
for _, g in ipairs({ "mid", "up", "down" }) do
  lab.table(("unarmed P0 running jump-kick at armed idle P1 (guard %s); X P0 dies, K P1 dies, d disarm, S<n> P0 picked the sword n ticks after the disarm, r P1 re-armed"):format(g),
    lab.range(30, 80, 10), lab.range(2, 26, 3), function(d, k) return steal(d, k, g) end, { corner = "d / k" })
end

sec("up+down")
for _, inp in ipairs({ "", "up", "down", "up+down" }) do
  L.reset(); L.place(1, { x = 1000, facing = -1, sword = false }); L.place(0, { x = 760, facing = 1, sword = true })
  L.run(20, inp ~= "" and inp or nil, nil, { log = false })
  local hy = L.peek(0, 0x58, "f32") - L.p(0).y
  L.run(10, { { 1, 1, cat(inp ~= "" and inp or nil, "jump") } }, nil, { log = false })
  note(("hold %s: hand y - feet y = %.2f, after jump press st=%s vy=%.2f"):format(inp == "" and "none" or inp, hy, stn(0), L.p(0).vy))
end

end
