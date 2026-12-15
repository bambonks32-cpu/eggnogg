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
-- batch 5 (ENV=flat + set_tile geometry): pogo escape (fixed), push clip (XG-GLI-1), pit recovery (XG-WAL-2), L+R (XG-MOV-3)
local function sq(i) return stn(i) == "duck" and L.peek(i, 0x88, "u8") == 2 end

------------------------------------------------------------ pogo escape, inputs start at the first squash
sec("pogo escape v2")
local function pogo(esc, armed1, armed0, delay)
  L.reset()
  L.place(1, { x = 790, facing = -1, sword = armed1 })
  L.run(5, nil, nil, { log = false })
  L.place(0, { x = 790, y = 100, facing = -1, sword = armed0 })
  local s0, n, starts, was, broke = nil, 0, 0, false, nil
  L.run(300, nil, function(t)
    if s0 and t >= s0 + delay then return esc(t - s0 - delay) end
    return nil end, { log = false, events = "quiet", each = function(t)
      local s = sq(1); if s then n = n + 1; s0 = s0 or t end
      if s and not was then starts = starts + 1 end
      was = s
      if s0 and not broke and L.p(0).grounded then broke = t - s0 end
    end })
  local d0, d1 = L.find_event("p0", "st", 8), L.find_event("p1", "st", 8)
  return ("squashes %d, pogo broken %s ticks after first squash, P0 died %s, P1 died %s, dx=%.1f"):format(starts, tostring(broke),
    d0 and (d0.t - s0) or "-", d1 and (d1.t - s0) or "-", L.p(0).x - L.p(1).x)
end
local function mash(b, other) return function(t) if t % 2 == 0 then return b end return other end end
local opts = {
  { "none", function() return nil end }, { "hold left", function() return "left" end }, { "hold right", function() return "right" end },
  { "mash attack", mash("attack") }, { "mash up+attack", mash("up+attack", "up") }, { "mash jump", mash("jump") },
  { "down+mash jump", mash("down+jump", "down") }, { "left+mash jump", mash("left+jump", "left") },
  { "right+down+mash jump", mash("right+down+jump", "right+down") },
}
for _, delay in ipairs({ 0, 15 }) do
  for _, a in ipairs({ { true, true }, { false, false } }) do
    for _, o in ipairs(opts) do
      note(("delay %d P1 armed=%s P0 armed=%s P1 %s: %s"):format(delay, tostring(a[1]), tostring(a[2]), o[1], pogo(o[2], a[1], a[2], delay)))
    end
  end
end

------------------------------------------------------------ push clip
sec("push clip")
-- wall: centre cols wc..wc+th-1, height h tiles standing on the floor (floor row 9)
local function pushclip(th, h, armed0, mode, p1hold)
  L.reset()
  box(0, 2, 32, 8, false)
  local wc = 22
  box(wc, 9 - h, wc + th - 1, 8, true)
  local wl = tx(wc)
  L.place(1, { x = wl - 6.5, y = FLOOR, facing = -1, sword = false })
  L.place(0, { x = wl - 120, y = FLOOR, facing = 1, sword = armed0 })
  L.run(3, nil, nil, { log = false })
  local inside, minx, maxx, maxy, miny = 0, 1e9, -1e9, -1e9, 1e9
  L.run(160, function(t)
    if mode == "slide" then if t == 30 then return "right+down+jump" end; if t > 30 then return "right+down" end end
    if mode == "jumpin" and t == 40 then return "right+jump" end
    return "right" end, p1hold, { log = false, each = function(t)
      local p = L.p(1)
      if L.solid(p.x, p.y) then inside = inside + 1 end
      maxx = math.max(maxx, p.x); miny = math.min(miny, p.y)
    end })
  local p = L.p(1)
  return ("P1 feet inside solid %d ticks, max x %.2f (wall left edge %d), min y %.1f, final %.1f,%.1f st=%s"):format(inside, maxx, wl, miny, p.x, p.y, stn(1))
end
for _, th in ipairs({ 1, 2 }) do
  for _, h in ipairs({ 1, 2, 6 }) do
    for _, armed in ipairs({ false, true }) do
      for _, mode in ipairs({ "run", "jumpin" }) do
        note(("wall %dx%d P0 armed=%s %s, P1 idle: %s"):format(th, h, tostring(armed), mode, pushclip(th, h, armed, mode)))
      end
    end
    note(("wall %dx%d P0 unarmed run, P1 holds right into wall: %s"):format(th, h, pushclip(th, h, false, "run", "right")))
  end
end

------------------------------------------------------------ pit recovery
sec("pit recovery")
local function pit(w, k, speed, hold)
  L.reset()
  park1()
  box(0, 2, 32, 8, false)
  box(20, 9, 19 + w, 11, false)          -- bottomless pit cols 20..19+w
  L.place(0, { x = tx(20) - 40, y = FLOOR, facing = 1, sword = false })
  local leave, res
  L.run(200, function(t)
    local p = L.p(0)
    if not leave and not p.grounded and t > 2 then leave = t end
    local s = ""
    if not leave then
      if speed == "run" or (speed == "walk" and t % 3 == 0) then s = "right" end
    else
      s = hold or ""
      if t == leave + k then s = s .. (s ~= "" and "+" or "") .. "jump" end
    end
    return s ~= "" and s or nil end, nil, { log = false, events = "quiet", each = function() L.poke(1, 0x0D, "i8", 120) end })
  local p = L.p(0)
  if L.find_event("p0", "st", 8) then return "D" end
  if p.x > tx(20 + w) then return "R" end
  if p.x < tx(20) then return "L" end
  return "?"
end
for _, w in ipairs({ 3, 4 }) do
  for _, sp in ipairs({ "run", "walk" }) do
    for _, hold in ipairs({ "", "left", "right" }) do
      lab.table(("pit %d wide, approach %s, hold %s after leaving; jump at leave+k; R/L = landed right/left side, D = died"):format(w, sp, hold == "" and "none" or hold),
        { "k" }, lab.range(0, 40, 2), function(_, k) return pit(w, k, sp, hold ~= "" and hold or nil) end)
    end
  end
end

------------------------------------------------------------ left+right held
sec("L+R")
local function lr(armed, face, fencing, extra)
  L.reset()
  if fencing then L.place(1, { x = 820, facing = -1, sword = true }) else park1() end
  L.place(0, { x = 780, facing = face, sword = armed })
  L.run(5, nil, nil, { log = false, each = function() if not fencing then L.poke(1, 0x0D, "i8", 120) end end })
  local fs = {}
  L.run(40, function(t) if extra and t == 20 then return "left+right+" .. extra end return "left+right" end, nil,
    { log = false, each = function(t) if not fencing then L.poke(1, 0x0D, "i8", 120) end; if t % 5 == 0 then local p = P(0); fs[#fs+1] = ("%d:%s f%d vx%.2f"):format(t, p.st, p.facing, p.vx) end end })
  return table.concat(fs, " ")
end
for _, armed in ipairs({ false, true }) do
  for _, face in ipairs({ 1, -1 }) do
    for _, fen in ipairs({ false, true }) do
      for _, ex in ipairs({ "", "attack", "jump" }) do
        note(("armed=%s face=%d fencing=%s extra=%s: %s"):format(tostring(armed), face, tostring(fen), ex, lr(armed, face, fen, ex ~= "" and ex or nil)))
      end
    end
  end
end

end
