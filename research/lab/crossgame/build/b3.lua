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
-- batch 3 (ENV=hazards): mine boost (XG-MOM-3), invulnerable mine launch (XG-HAZ-2), mine DI (XG-MOM-6), water immunity (XG-HAZ-3)
local S = L.spots
local MX = S.mine.on.x
local function fuse() for _, t in ipairs(L.things()) do if t.type == 4 then return t end end end

-- P1 (invulnerable) triggers the mine; P0 at MX+d does `mode`; returns outcome string
local function blast(d, mode, inv0, hold)
  L.reset()
  L.place(1, { x = MX, facing = 1, sword = false })
  L.place(0, { x = MX + d, facing = d >= 0 and 1 or -1, sword = false })
  local keep = function() L.poke(1, 0x7C, "u8", 100); if inv0 then L.poke(0, 0x7C, "u8", 100) end end
  -- find fuse start
  local ft
  L.run(10, nil, nil, { log = false, each = function(t) keep(); if not ft and fuse() then ft = t end end })
  if not ft then return "nofuse" end
  local boom = ft + 45     -- expected explosion tick (relative to the first run)
  local tb = boom - 10     -- run until 10 ticks before the blast
  local t0 = 10
  local maxv, dead, x0, maxh = 0, false, nil, 0
  local bt
  local yb = L.p(0).y
  L.run(120, function(t)
    local tt = t0 + t
    local s = hold or ""
    if mode == "jump" and tt == boom - 8 then s = s .. "+jump" end          -- airborne (rising) at the blast
    if mode == "late" and tt == boom - 2 then s = s .. "+jump" end
    if mode == "slide" then if tt >= boom - 40 then s = s .. "+right+down" end; if tt == boom - 20 then s = s .. "+jump" end end
    if mode == "kick" then if tt == boom - 12 then s = s .. "+jump" end; if tt == boom - 6 then s = s .. "+attack" end end
    s = s:gsub("^%+", "")
    return s ~= "" and s or nil end, nil, { log = false, each = function(t)
      keep()
      local p = L.p(0)
      if p.dead then dead = true end
      local v = math.abs(p.vx)
      if v > maxv then maxv = v; bt = bt or t end
      if yb - p.y > maxh then maxh = yb - p.y end
    end })
  local p = L.p(0)
  return ("%s maxvx=%.2f dx=%.0f maxh=%.0f"):format(dead and "DEAD" or "ok", maxv, p.x - (MX + d), maxh)
end

sec("mine boost: P0 standing at MX+d, no input")
for d = 8, 40, 2 do note(("d=%d stand: %s | jump(rising): %s | jump late: %s"):format(d, blast(d, "stand"), blast(d, "jump"), blast(d, "late"))) end
for d = -40, -8, 4 do note(("d=%d stand: %s"):format(d, blast(d, "stand"))) end
sec("mine boost: air kick / DI")
for d = 16, 40, 4 do
  note(("d=%d kick: %s | jump+hold right: %s | jump+hold left: %s"):format(d, blast(d, "kick"), blast(d, "jump", false, "right"), blast(d, "jump", false, "left")))
end
sec("invulnerable P0 at the mine")
for d = 0, 24, 2 do
  note(("d=%d INV stand: %s | INV jump: %s | INV hold right: %s"):format(d, blast(d, "stand", true), blast(d, "jump", true), blast(d, "stand", true, "right")))
end

-- slide from far: P0 slides toward/past the mine as it blows (slide keeps speed > 3?)
sec("slide through a blast")
local function slideblast(start, slt)
  L.reset()
  L.place(1, { x = MX, facing = 1, sword = false })
  L.place(0, { x = start, facing = 1, sword = false })
  local ft
  local maxv, dead = 0, false
  local vs = {}
  L.run(160, function(t)
    if ft and t >= ft + 45 - slt - 25 then
      if t == ft + 45 - slt then return "right+down+jump" end
      if t > ft + 45 - slt then return "right+down" end
      return "right"
    end
    return nil end, nil, { log = false, each = function(t)
      L.poke(1, 0x7C, "u8", 100)
      if not ft and fuse() then ft = t end
      local p = L.p(0); if p.dead then dead = true end
      if math.abs(p.vx) > maxv then maxv = math.abs(p.vx) end
      if ft and t >= ft + 44 and t <= ft + 56 then vs[#vs+1] = ("%.2f"):format(p.vx) end
    end })
  return ("%s maxvx=%.2f vx around blast: %s  st=%s"):format(dead and "DEAD" or "ok", maxv, table.concat(vs, " "), stn(0))
end
for _, start in ipairs({ 480 + 0, 500 }) do end
for slt = 0, 12, 3 do note(("P0 from x=640 running left?"):format()) break end
-- P0 starts right of the mine and runs LEFT into the blast region? keep simple: start left of mine in left outer area is another room.
-- Use P0 starting right at 700, run left, slide at various ticks before the blast.
local function slideblast2(slt, start)
  L.reset()
  L.place(1, { x = MX, facing = 1, sword = false })
  L.place(0, { x = start, facing = -1, sword = false })
  local ft
  local maxv, dead = 0, false
  local vs = {}
  L.run(160, function(t)
    if ft then
      local b = ft + 45
      if t == b - slt then return "left+down+jump" end
      if t > b - slt then return "left+down" end
      if t >= b - slt - 40 then return "left" end
    end
    return nil end, nil, { log = false, each = function(t)
      L.poke(1, 0x7C, "u8", 100)
      if not ft and fuse() then ft = t end
      local p = L.p(0); if p.dead then dead = true end
      if math.abs(p.vx) > maxv then maxv = math.abs(p.vx) end
      if ft and t >= ft + 44 and t <= ft + 60 then vs[#vs+1] = ("%.2f@%.0f"):format(p.vx, p.x) end
    end })
  return ("%s maxvx=%.2f : %s st=%s"):format(dead and "DEAD" or "ok", maxv, table.concat(vs, " "), stn(0))
end
for slt = 0, 24, 4 do note(("slide toward mine from 720, slide pressed %d before blast: %s"):format(slt, slideblast2(slt, 720))) end

------------------------------------------------------------ water immunity
sec("water: unarmed stance glide")
local WX0 = S.water.x0
local function glide(rel, armed)
  L.reset()
  L.place(1, { x = 60, y = 143.85, facing = 1 }); L.poke(1, 0x0D, "i8", 120)
  L.place(0, { x = WX0 - 90, facing = 1, sword = armed })
  local died, enterx, stx
  L.run(150, function(t, lab)
    local p = L.p(0)
    if p.x < WX0 - rel then return "right" end
    return nil end, nil, { log = false, each = function(t)
      L.poke(1, 0x0D, "i8", 120)
      local p = L.p(0)
      if p.dead and not died then died = t; stx = p.x end
    end })
  local p = L.p(0)
  return ("%s final x=%.1f st=%s"):format(died and ("DIED x=" .. f2(stx)) or "alive", p.x, stn(0))
end
for rel = 2, 18, 2 do note(("release %d px before water edge (x0=%d): unarmed %s | armed %s"):format(rel, WX0, glide(rel, false), glide(rel, true))) end
-- place unarmed standing directly in the water
sec("water: placed inside")
for _, armed in ipairs({ false, true }) do
  L.reset()
  L.place(1, { x = 60, y = 143.85, facing = 1 }); L.poke(1, 0x0D, "i8", 120)
  L.place(0, { x = WX0 + 24, y = 143.85, facing = 1, sword = armed })
  L.run(30, nil, nil, { log = false, events = "quiet", each = function() L.poke(1, 0x0D, "i8", 120) end })
  local d = L.find_event("p0", "st", 8)
  note(("placed in water armed=%s: %s, st=%s"):format(tostring(armed), d and ("died t" .. d.t) or "alive 30 ticks", stn(0)))
  if not d then
    L.run(40, { { 1, 1, "jump" } }, nil, { log = false, events = "quiet", each = function() L.poke(1, 0x0D, "i8", 120) end })
    local d2 = L.find_event("p0", "st", 8)
    note("  then jump: " .. (d2 and ("died t" .. d2.t) or "alive"))
  end
end

end
