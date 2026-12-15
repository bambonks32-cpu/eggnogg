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
local function seqs(r, a, b, f)
  local s = {}
  for t = a, math.min(b, #r) do if r[t] then s[#s+1] = f(r[t], t) end end
  return table.concat(s, " ")
end
local function short(p) return ("%s/%.2f,%.2f/%.3f,%.3f/w%d/c%d/sp%d/col%02x"):format(p.st, p.x, p.y, p.vx, p.vy, p.wj, p.c88, p.sprite, p.col) end
-- tall wall at centre col 20 (x 848..864), rows 2..8
BUILD = function() blank(9); box(20, 2, 20, 8, true) end
local WX = tx(20)
sec("jump at wall holding right, no second press")
setup(WX - 1, false)
local r = trace(80, {{1, 1, "right+jump"}, {2, 80, "right"}})
dump(r, 1, 50)
sec("jump at wall holding right, then release at 25 (hang?)")
setup(WX - 1, false)
r = trace(250, {{1, 1, "right+jump"}, {2, 24, "right"}})
note(seqs(r, 20, 250, function(p, t) return (t % 10 == 0) and (t .. ":" .. short(p)) or nil end))
sec("cling then hold left (away)")
setup(WX - 1, false)
r = trace(120, {{1, 1, "right+jump"}, {2, 30, "right"}, {31, 120, "left"}})
note(seqs(r, 28, 60, function(p, t) return t .. ":" .. short(p) end))
sec("cling then hold down")
setup(WX - 1, false)
r = trace(120, {{1, 1, "right+jump"}, {2, 30, "right"}, {31, 120, "down"}})
note(seqs(r, 28, 75, function(p, t) return t .. ":" .. short(p) end))
sec("wall jump second press sweep (T4) standing jump, hold right, press jump at 1+k")
for k = 1, 40, 1 do
  setup(WX - 1, false)
  r = trace(60, function(t) if t == 1 then return "right+jump" elseif t == 1 + k then return "jump" end return "right" end)
  local wjt
  for t = 2, #r do if r[t].wj > 0 then wjt = t break end end
  if wjt then
    note(("k=%d walljump tick %d: before %s | at %s | next %s"):format(k, wjt, short(r[wjt-1]), short(r[wjt]), short(r[wjt+1])))
  else note(("k=%d no walljump; tick 1+k: %s"):format(k, short(r[math.min(1+k, #r)]))) end
end
sec("wall jump with no direction held (released after takeoff)")
for _, k in ipairs({5, 10, 20, 30}) do
  setup(WX - 1, false)
  r = trace(60, function(t) if t == 1 then return "right+jump" elseif t == 1 + k then return "jump" end if t < 4 then return "right" end return "" end)
  local wjt
  for t = 2, #r do if r[t].wj > 0 then wjt = t break end end
  note(("k=%d noinput: wj tick %s %s"):format(k, tostring(wjt), wjt and (short(r[wjt]) .. " | " .. short(r[wjt+1])) or short(r[1+k])))
end
sec("down wall kick (T5)")
setup(WX - 1, false)
r = trace(60, function(t) if t == 1 then return "right+jump" elseif t == 12 then return "down+jump" end if t < 12 then return "right" end return "" end)
note(seqs(r, 10, 30, function(p, t) return t .. ":" .. short(p) end))
sec("wall attack launch (T9) unarmed and armed, from cling")
for _, sw in ipairs({false, true}) do
  setup(WX - 1, sw)
  r = trace(90, function(t) if t == 1 then return "right+jump" elseif t == 30 then return "attack" end if t < 30 then return "right" end return "" end)
  note("sword=" .. tostring(sw) .. " " .. seqs(r, 28, 90, function(p, t) return t .. ":" .. short(p) end))
end
sec("spam jump while holding right toward wall (single wall)")
setup(WX - 1, false)
r = trace(150, function(t) return (t % 2 == 1) and "right+jump" or "right" end)
local miny = 999
for t = 1, #r do miny = math.min(miny, r[t].y) end
note("min y " .. f2(miny))
note(seqs(r, 1, 100, function(p, t) return t .. ":" .. short(p) end))

end
