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
-- batch 1: waveland slide (XG-MOM-1), squash-no-block (XG-UNA-1), stationary catch (XG-THR-1), slide cross-up (XG-UNA-3)
local function hp(i) return L.peek(i, 0x9A, "i8") end

------------------------------------------------------------ A. landing-buffered slide
sec("A waveland slide")
for _, armed in ipairs({ false, true }) do
  setup(560, armed)
  local ref = trace(90, function(t) if t == 20 then return "right+jump" end return "right" end)
  local Lt
  for t = 22, 90 do if ref[t].st ~= "jump" and ref[t-1].st == "jump" then Lt = t break end end
  note(("armed=%s reference landing tick %s vx at landing %.3f"):format(tostring(armed), tostring(Lt), ref[Lt].vx))
  -- plain way: land, then press down+jump on the first tick that can slide
  for o = -12, 8 do
    setup(560, armed)
    local P0 = Lt + o
    local rows = trace(110, function(t)
      local s = "right"
      if t == 20 then s = s .. "+jump" end
      if t >= P0 then s = s .. "+down" end
      if t == P0 then s = s .. "+jump" end
      return s end)
    local land, sl, svx
    for t = 22, 110 do
      if not land and rows[t].st ~= "jump" and rows[t-1].st == "jump" then land = t end
      if not sl and rows[t].st == "duck" then sl = t; svx = rows[t].vx end
    end
    local kind = sl and (rows[sl].c88 == 1 and "SLIDE" or "duck") or "none"
    local dist = rows[110].x - rows[Lt].x
    note(("armed=%s press=land%+d land=%s %s at %s (land+%s) vx=%s x110-xLand=%.1f"):format(tostring(armed), o, tostring(land), kind,
      tostring(sl), sl and land and (sl - land) or "-", svx and f3(svx) or "-", dist))
  end
end

------------------------------------------------------------ B. squashed defender cannot block?
sec("B squash vs block")
local function duel(D, guard, squash, k)
  L.reset()
  L.place(0, { x = 780, facing = 1, sword = true })
  L.place(1, { x = 780 + D, facing = -1, sword = true })
  local g = guard ~= "" and guard or nil
  L.run(25, g, g, { log = false })
  if squash then
    L.poke(1, 0x84, "u32", bit.bor(L.peek(1, 0x84, "u32"), 0x80))
  end
  local a0 = function(t) local s = guard; if t == k then s = (s ~= "" and s .. "+" or "") .. "attack" end; return s ~= "" and s or nil end
  L.run(60, a0, g, { log = false, events = "quiet" })
  local d1 = L.find_event("p1", "st", 8) local d0 = L.find_event("p0", "st", 8)
  local sw1 = L.find_event("p1", "sw", 0)
  return (d1 and "K" or "") .. (d0 and "X" or "") .. (sw1 and not d1 and "d" or "") .. ((not d1 and not d0 and not sw1) and "." or "")
end
for _, D in ipairs({ 18, 24, 30, 36 }) do
  for _, guard in ipairs({ "", "up", "down" }) do
    lab.table(("D=%d guard(both)=%s  K=P1 killed X=P0 killed d=P1 disarmed"):format(D, guard == "" and "mid" or guard),
      { "normal", "squashed" }, lab.range(1, 16, 3), function(r, k) return duel(D, guard, r == "squashed", k) end, { corner = "P1 / stab tick" })
  end
end

------------------------------------------------------------ C. stationary catch of a frontal sword
sec("C catch")
local function catch(h, k, mode)
  L.reset()
  L.place(1, { x = 60, y = 143.85, facing = 1 }); L.poke(1, 0x0D, "i8", 120)
  L.place(0, { x = 760, facing = 1, sword = false })
  L.run(10, nil, nil, { log = false, each = function() L.poke(1, 0x0D, "i8", 120) end })
  local s = L.spawn_sword(760 + 60, 143.85 - h, -3.5, 0, 1)
  L.poke(s, 0x89, "u8", 0)
  local inp = function(t)
    local b = ""
    if t == k then b = "jump" end
    if t >= k and mode ~= "" then b = b .. (b ~= "" and "+" or "") .. mode end
    return b ~= "" and b or nil end
  L.run(50, inp, nil, { log = false, events = "quiet", each = function() L.poke(1, 0x0D, "i8", 120) end })
  local d = L.find_event("p0", "st", 8)
  local c = L.find_event("p0", "sw", 1)
  if c and (not d or c.t < d.t) then return "C" .. c.t end
  if d then return "D" end
  return "."
end
for _, mode in ipairs({ "", "right", "left" }) do
  lab.table("catch, P0 unarmed jumps at tick k, sword from the front at height h above floor, vx -3.5; mode=" .. (mode == "" and "still" or mode),
    lab.range(0, 30, 3), lab.range(1, 16, 1), function(h, k) return catch(h, k, mode) end, { corner = "h / k" })
end
-- control: no jump at all
lab.table("catch control: P0 unarmed standing still", lab.range(0, 30, 3), { "nojump" }, function(h) return catch(h, 999, "") end)

------------------------------------------------------------ D. slide-through cross-up
sec("D slide crossup")
local function crossup(rel, d, armedP1)
  L.reset()
  L.place(0, { x = 690, facing = 1, sword = false })
  L.place(1, { x = 824, facing = -1, sword = armedP1 })
  L.run(5, nil, nil, { log = false })
  local passt, rt
  local hp0 = hp(1)
  L.run(140, function(t)
    local p0, p1 = L.p(0), L.p(1)
    if not passt and p0.x > p1.x + 12 then passt = t end
    if t < 30 then return "right" end
    if not passt then return (t == 30) and "right+down+jump" or "right+down" end
    if t < passt + rel then return "down" end
    if t < passt + rel + d then return nil end
    if t == passt + rel + d then return "left+attack" end
    return "left"
  end, nil, { log = false, events = "quiet" })
  local dmg = hp0 - hp(1)
  local d1 = L.find_event("p1", "st", 8)
  local d0 = L.find_event("p0", "st", 8)
  return (passt and "" or "nopass ") .. dmg .. (d1 and "K" or "") .. (d0 and "X" or "")
end
lab.table("slide through idle unarmed P1, release down at pass+rel, left+attack d ticks later -> P1 damage", lab.range(0, 12, 2), lab.range(0, 10, 2),
  function(rel, d) return crossup(rel, d, false) end, { corner = "rel / d" })
lab.table("same vs armed P1", lab.range(0, 12, 4), lab.range(0, 10, 2), function(rel, d) return crossup(rel, d, true) end, { corner = "rel / d" })

end
