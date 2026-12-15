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
local START = 540
for _, sw in ipairs({false, true}) do
  local tag = sw and "ARMED" or "UNARMED"
  sec("time to distance " .. tag)
  setup(START, sw)
  local g, r, s = reach(400, "right"); note(tag .. " run: " .. s)
  setup(START, sw)
  g, r, s = reach(400, function(t) return t % 2 == 1 and "right+jump" or "right" end)
  note(tag .. " hop from start: " .. s)
  local hops = {}
  for t = 2, #r do if r[t].st == "jump" and r[t-1].st ~= "jump" then hops[#hops+1] = t end end
  note(tag .. " hop takeoff ticks: " .. table.concat(hops, ","))
  for _, k in ipairs({10, 20, 30, 40, 60}) do
    setup(START, sw)
    g, r, s = reach(400, function(t) if t <= k then return "right" end return (t % 2 == 1) and "right+jump" or "right" end)
    note(tag .. (" run %d then hop: "):format(k) .. s)
  end
  for _, k in ipairs({5, 6, 8, 10, 15, 20, 30, 40, 60, 80}) do
    setup(START, sw)
    g, r, s = reach(400, function(t) if t <= k then return "right" elseif t == k+1 then return "right+down+jump" end return "right+down" end)
    local stx = {}
    note(tag .. (" run %d then slide(hold down+right): "):format(k) .. s .. "  states@k+1..k+3 " .. r[k+1].st .. "," .. r[k+2].st .. " vx " .. f3(r[k+1].vx) .. " sp" .. r[k+1].sprite)
  end
end
sec("slide trace unarmed run 40 then slide, hold down only")
setup(START, false)
local r = trace(200, function(t) if t <= 40 then return "right" elseif t == 41 then return "down+jump" end return "down" end)
dump(r, 38, 140)
sec("slide trace then release down at various ticks")
for _, rel in ipairs({10, 15, 16, 20, 30}) do
  setup(START, false)
  r = trace(80, function(t) if t <= 40 then return "right" elseif t == 41 then return "down+jump" elseif t < 41 + rel then return "down" end return "" end)
  local seq = {}
  for t = 41, 41 + rel + 6 do seq[#seq+1] = r[t].st .. "/" .. r[t].sprite .. "/" .. f2(r[t].vx) end
  note("release after " .. rel .. ": " .. table.concat(seq, " "))
end
sec("slide then jump press")
for _, jt in ipairs({2, 5, 10, 14, 15, 16, 17, 20}) do
  setup(START, false)
  r = trace(60, function(t) if t <= 40 then return "right" elseif t == 41 then return "down+jump" elseif t == 41 + jt then return "down+jump+right" end return "down+right" end)
  local seq = {}
  for t = 41 + jt - 1, 41 + jt + 6 do seq[#seq+1] = r[t].st .. "/" .. r[t].sprite .. "/" .. f2(r[t].vx) .. "/" .. f2(r[t].vy) end
  note("slide jump at +" .. jt .. ": " .. table.concat(seq, " "))
end
sec("duck walk and crawl")
setup(700, false)
r = trace(60, {{1, 60, "down"}, {8, 8, "jump"}, {30, 60, "right"}})
dump(r, 6, 40)

end
