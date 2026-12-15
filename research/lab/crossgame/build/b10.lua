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
-- batch 10 (ENV=flat): port priority / trades (XG-INV-1/2), self-catch (XG-THR-3), armed jump-in (XG-SWD-1)
local G = { mid = nil, up = "up", down = "down" }
local function cat(a, b) if a and b then return a .. "+" .. b end return a or b end

sec("trade mirror")
-- left player L, right player R, distance D; L presses attack at tick 10, R at 10+o. side = which player index is on the left
local function duel(leftIdx, D, o, gL, gR, armed)
  L.reset()
  local rightIdx = 1 - leftIdx
  L.place(leftIdx, { x = 780, facing = 1, sword = armed })
  L.place(rightIdx, { x = 780 + D, facing = -1, sword = armed })
  local inL = function(t) return cat(G[gL], t == 10 and "attack" or nil) end
  local inR = function(t) return cat(G[gR], t == 10 + o and "attack" or nil) end
  L.run(15, G[leftIdx == 0 and gL or gR], G[leftIdx == 0 and gR or gL], { log = false })
  if leftIdx == 0 then L.run(70, inL, inR, { log = false, events = "quiet" }) else L.run(70, inR, inL, { log = false, events = "quiet" }) end
  local dL, dR = L.find_event("p" .. leftIdx, "st", 8), L.find_event("p" .. rightIdx, "st", 8)
  local sL, sR = L.find_event("p" .. leftIdx, "sw", 0), L.find_event("p" .. rightIdx, "sw", 0)
  local c = (dL and "L" or "") .. (dR and "R" or "")
  if c == "" then c = ((sL and "l" or "") .. (sR and "r" or "")) end
  if c == "" then c = "." end
  return c
end
local diffs = 0
for _, armed in ipairs({ true, false }) do
  for _, gg in ipairs(armed and { { "mid", "mid" }, { "up", "down" }, { "down", "up" }, { "mid", "up" } } or { { "mid", "mid" } }) do
    for _, D in ipairs(armed and { 24, 32, 40 } or { 16, 24, 32 }) do
      local cells = {}
      local t0 = lab.table(("armed=%s guards L=%s R=%s D=%d; P0 on the LEFT; cell: L/R died (l/r disarmed); cols: R attacks o ticks after L"):format(tostring(armed), gg[1], gg[2], D),
        { "P0 left", "P1 left" }, lab.range(-4, 4, 1), function(row, o) return duel(row == "P0 left" and 0 or 1, D, o, gg[1], gg[2], armed) end, { corner = "who is left / o" })
      for c = 1, #t0[1] do if t0[1][c] ~= t0[2][c] then diffs = diffs + 1; note(("PORT DIFF armed=%s %s/%s D=%d o=%d: P0-left %s vs P1-left %s"):format(tostring(armed), gg[1], gg[2], D, c - 5, t0[1][c], t0[2][c])) end end
    end
  end
end
note("total port-priority differences: " .. diffs)

sec("self catch")
local function selfcatch(k, hold, aim)
  L.reset()
  park1(); L.place(1, { x = 60, y = 143.85, facing = 1, sword = false })
  L.place(0, { x = 760, facing = 1, sword = true })
  L.run(5, nil, nil, { log = false, each = function() L.poke(1, 0x0D, "i8", 120) end })
  local rel
  L.run(120, function(t)
    if t <= 2 then return "right+" .. aim end
    if not rel then return "right+attack+" .. aim end
    local s = hold
    if t == rel + k then s = cat(s, "jump") end
    return s end, nil, { log = false, events = "quiet", each = function(t)
      L.poke(1, 0x0D, "i8", 120)
      if not rel and not L.p(0).sword then rel = t end end })
  local d = L.find_event("p0", "st", 8)
  local c
  for _, e in ipairs(L.last_events) do if e.who == "p0" and e.what == "sw" and e.to == 1 then c = e end end
  if c and (not d or c.t < d.t) then return "C" .. (c.t - rel) end
  if d then return "D" .. (d.t - rel) end
  return "."
end
for _, aim in ipairs({ "up" }) do
  for _, hold in ipairs({ "", "right", "left" }) do
    lab.table(("self-catch: run right, throw (aim %s), jump at release+k holding %s; C<n> caught n ticks after release, D<n> killed by own sword"):format(aim, hold == "" and "none" or hold),
      { "k" }, lab.range(0, 40, 2), function(_, k) return selfcatch(k, hold ~= "" and hold or nil, aim) end)
  end
end

sec("armed jump-in")
local function jumpin(d, k, aim, g1, hold)
  L.reset()
  L.place(1, { x = 820, facing = -1, sword = true })
  L.place(0, { x = 820 - d, facing = 1, sword = true })
  L.run(20, nil, G[g1], { log = false })
  L.run(80, function(t)
    local s = (t <= 30) and "right" or nil
    if t == 1 then s = cat(s, "jump") end
    if aim ~= "" then s = cat(s, aim) end
    if t >= k and t < k + hold then s = cat(s, "attack") end
    return s end, G[g1], { log = false, events = "quiet" })
  local d0, d1 = L.find_event("p0", "st", 8), L.find_event("p1", "st", 8)
  local s1 = L.find_event("p1", "sw", 0)
  return (d1 and "K" or "") .. (d0 and "X" or "") .. ((not d0 and not d1 and s1) and "d" or "") .. ((not d0 and not d1 and not s1) and "." or "")
end
for _, hold in ipairs({ 1, 20 }) do
  for _, aim in ipairs({ "", "down", "up" }) do
    for _, g1 in ipairs({ "mid", "up", "down" }) do
      lab.table(("P0 running jump from d px at idle armed P1 (guard %s); attack held %d ticks from tick k; aim %s; K=P1 dies X=P0 dies"):format(g1, hold, aim == "" and "mid" or aim),
        lab.range(30, 90, 10), lab.range(2, 26, 3), function(d, k) return jumpin(d, k, aim, g1, hold) end, { corner = "d / k" })
    end
  end
end

end
