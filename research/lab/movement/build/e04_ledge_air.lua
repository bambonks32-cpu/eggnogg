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
  for t = a, math.min(b, #r) do s[#s+1] = f(r[t], t) end
  return table.concat(s, " ")
end
-- ledge at x = tx(16) = 784, lower floor row 11
BUILD = function() blank(9); box(16, 9, 32, 10, false) end
sec("run off ledge, no jump (T3)")
setup(tx(2), false)
local r = trace(140, "right")
local leave
for t = 1, #r do if r[t].st == "jump" then leave = t break end end
note("leave tick " .. leave .. " x " .. f2(r[leave].x))
dump(r, leave - 2, leave + 22)
sec("coyote sweep (T1), unarmed full run, press jump at leave+d")
for d = -4, 9 do
  setup(tx(2), false)
  local jt = leave + d
  r = trace(leave + 30, function(t) if t == jt then return "right+jump" end return "right" end)
  local minvy, jumped = 99, false
  for t = jt, jt + 3 do if r[t] and r[t].vy < -2 then jumped = true end end
  note(("d=%d jumped=%s  %s"):format(d, tostring(jumped), seqs(r, jt - 1, jt + 3, function(p) return p.st .. "/" .. f2(p.x) .. "/" .. f2(p.y) .. "/" .. f3(p.vx) .. "/" .. f3(p.vy) .. "/w" .. p.wj end)))
end
sec("coyote with jump pressed (buffered) before leaving while holding down")
for d = -10, 0 do
  setup(tx(2), false)
  local jt = leave + d
  r = trace(leave + 20, function(t) if t == jt then return "right+down+jump" end if t >= jt and t < leave then return "right+down" end return "right" end)
  note(("d=%d  %s"):format(d, seqs(r, leave - 1, leave + 2, function(p) return p.st .. "/" .. f2(p.y) .. "/" .. f3(p.vx) .. "/" .. f3(p.vy) end)))
end
sec("slow walk-off ledge kick (T6)")
-- stand at various x near the edge, tap right 1 tick (stance glide) and press jump at various ticks
for _, x0 in ipairs({778, 780, 782, 783}) do
  for _, tap in ipairs({1, 2, 3}) do
    setup(x0, false)
    r = trace(40, {{1, tap, "right"}})
    local lv
    for t = 1, #r do if r[t].st == "jump" then lv = t break end end
    if lv then
      local out = {}
      for d = 0, 12 do
        setup(x0, false)
        local rr = trace(lv + d + 6, function(t) if t <= tap then return "right" end if t == lv + d then return "jump" end return "" end)
        local p = rr[lv + d]
        local q = rr[lv + d + 1]
        out[#out+1] = ("d%d:%s x%.1f y%.1f vx%.2f vy%.2f w%d"):format(d, p.st, p.x, p.y, q.vx, q.vy, q.wj)
      end
      note(("x0 %d tap %d leave %d x%.2f: "):format(x0, tap, lv, r[lv].x) .. table.concat(out, " | "))
    else note(("x0 %d tap %d: never left"):format(x0, tap)) end
  end
end
sec("fall from height, terminal and strafe (T22)")
BUILD = function() blank(11); box(0, 3, 10, 3, true) end
for _, inp in ipairs({"", "right", "left"}) do
  setup(tx(10) + 10, false, fy(3), -1)
  -- walk off left edge? platform cols 0..10, player at right end; push right off it
  r = trace(120, function(t) if t <= 6 then return "right" end return inp end)
  local mx, land = 0, nil
  for t = 1, #r do if r[t].vy > mx then mx = r[t].vy end if not land and r[t].st ~= "jump" and t > 8 then land = t end end
  note(("hold '%s': max vy %.3f land tick %s"):format(inp, mx, tostring(land)))
  dump(r, 1, land and land + 1 or 60)
end
sec("air kick carry (T10) and plain jump compare, unarmed")
BUILD = function() blank(9) end
for _, at in ipairs({0, 1, 3, 5, 10, 17, 25, 30, 33, 34, 35}) do
  setup(tx(1), false)
  L.run(60, "right", nil, { log = false })
  local xs = P(0).x
  r = trace(80, function(t) if t == 1 then return "right+jump" end if at > 0 and t == 1 + at then return "right+attack" end return "right" end)
  local land
  for t = 2, #r do if r[t].st ~= "jump" and r[t].st ~= "kick" then land = t break end end
  local kst = {}
  note(("attack at jump+%d: land/end tick %s x %.2f  dist %.2f | %s"):format(at, tostring(land), land and r[land].x or -1, land and r[land].x - xs or -1,
    seqs(r, 1 + at, 1 + at + 4, function(p) return p.st .. "/sp" .. p.sprite .. "/" .. f3(p.vx) .. "/" .. f3(p.vy) end)))
  if at == 10 or at == 33 or at == 34 then dump(r, 1, math.min(#r, (land or 70) + 30)) end
end

end
