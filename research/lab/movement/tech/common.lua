-- movement lab helpers v2 (lab.include("common"))
local C = {}
local L
local STN = { [0x428550]="stance", [0x428ab0]="run", [0x428f80]="jump", [0x4262b0]="duck",
  [0x41e4a0]="punch", [0x424680]="kick", [0x4272f0]="stab", [0x427000]="throw", [0x427ca0]="stun",
  [0x41f5f0]="dead", [0x421d50]="eggnogg", [0x41dea0]="nothing" }
C.STN = STN
local ffi = require("ffi")
local set_tile_fn = ffi.cast("void (__cdecl *)(int, int, int)", 0x434B00)
C.SOLID, C.EMPTY = 1, 20
C.FLOOR = 143.85
C.RX = 33
function C.init(lab) L = lab; C.L = lab end
function C.stn(i) local p = L.peek(i, 0x158, "u32"); return STN[p] or ("%x"):format(p) end
function C.P(i)
  local p = L.p(i)
  p.st = C.stn(i); p.c88 = L.peek(i, 0x88, "u8"); p.c89 = L.peek(i, 0x89, "u8"); p.wj = L.peek(i, 0x90, "u8")
  p.c99 = L.peek(i, 0x99, "i8"); p.c12 = L.peek(i, 0x12, "u8"); p.c91 = L.peek(i, 0x91, "u8")
  p.inv = L.peek(i, 0x7C, "i32"); p.c11 = L.peek(i, 0x11, "u8"); p.hp = L.peek(i, 0x9A, "i8")
  return p
end
-- centre-room tile coords (col 0..32, row 0..11)
function C.box(c1, r1, c2, r2, solid)
  for c = math.min(c1,c2), math.max(c1,c2) do for r = math.min(r1,r2), math.max(r1,r2) do
    set_tile_fn(C.RX + c, r, solid == false and C.EMPTY or (type(solid) == "number" and solid or C.SOLID)) end end
end
function C.tx(c) return 528 + 16 * c end
function C.fy(r) return 16 * r - 0.15 end
-- empty centre room with floor at floorrow (rows 0-1 ceiling)
function C.blank(floorrow)
  floorrow = floorrow or 9
  C.box(0, 2, 32, 11, false)
  C.box(0, floorrow, 32, 11, true)
end
C.BUILD = nil
C.W = 0              -- performer
C.O = 1              -- opponent
C.parked = true
local function keep_parked() if C.parked then L.poke(C.O, 0x0D, "i8", 120) end end
-- opts: x,y,facing,sword (performer), who (0/1), opp = nil (parked far) | {x,y,facing,sword}
function C.setup(o)
  o = o or {}
  C.W = o.who or 0; C.O = 1 - C.W
  L.reset()
  if C.BUILD then C.BUILD() end
  if o.opp then
    C.parked = false
    L.place(C.O, { x = o.opp.x, y = o.opp.y, facing = o.opp.facing or -1, sword = o.opp.sword ~= false })
  else
    C.parked = true
    -- parked inside the solid ceiling, frozen: no fencing, no body contact
    C.park_x = ((o.x or 792) < 792) and 1000 or 580
    L.place(C.O, { x = C.park_x, y = 12, facing = 1 })
  end
  L.place(C.W, { x = o.x or 792, y = o.y, vx = o.vx, vy = o.vy, facing = o.facing or 1, sword = o.sword ~= false })
  L.run(o.settle or 20, nil, nil, { log = false, each = keep_parked })
end
-- performer input fn(t, prevrow) -> buttons ; opponent input oin (lab input source) ; returns rows
function C.trace(n, fn, stop, oin)
  local rows = {}
  local prev = C.P(C.W)
  local function inW(t) local b = fn(t, rows[t-1] or prev); return b or "" end
  local in0, in1
  if C.W == 0 then in0, in1 = inW, oin else in0, in1 = oin, inW end
  L.run(n, in0, in1, { log = false, each = function(t) rows[t] = C.P(C.W); if C.rec_o or not C.parked then rows[t].o = C.P(C.O) end; keep_parked() end,
    stop = stop and function(t) return stop(t, rows[t]) end or nil })
  rows.start = prev
  return rows
end
function C.f2(v) return ("%.2f"):format(v) end
function C.f3(v) return ("%.3f"):format(v) end
function C.short(r) return ("%s x%.2f y%.2f vx%.3f vy%.3f sp%d c%02x jb%d wj%d 88=%d 89=%d"):format(r.st, r.x, r.y, r.vx, r.vy, r.sprite, r.col, r.jump_buf, r.wj, r.c88, r.c89) end
function C.dump(rows, a, b, label)
  for t = a or 1, math.min(b or #rows, #rows) do L.note((label or "") .. t .. ":" .. C.short(rows[t])) end
end
-- first tick where pred(row,t) true
function C.first(rows, pred) for t = 1, #rows do if pred(rows[t], t) then return t end end end
function C.minmax(rows, key, a, b)
  local mn, mx, tmn, tmx = 1e9, -1e9
  for t = a or 1, b or #rows do local v = rows[t][key]; if v < mn then mn, tmn = v, t end; if v > mx then mx, tmx = v, t end end
  return mn, mx, tmn, tmx
end
function C.died(rows) return C.first(rows, function(r) return r.dead or r.st == "dead" end) end
-- buttons helper: press set (table of ticks) of "jump" plus held string
function C.btn(...)
  local out = {}
  for k = 1, select("#", ...) do local v = select(k, ...); if v and v ~= "" then out[#out+1] = v end end
  return table.concat(out, "+")
end
function C.taps(held, taps) return function(t) return C.btn(held, taps[t]) end end
C.DISTS = {16, 32, 48, 64, 100, 128, 160, 200, 300, 400, 500}
-- ticks to reach each distance along dir from x0
function C.reach(rows, x0, dir)
  local got = {}
  for t = 1, #rows do local d = (rows[t].x - x0) * (dir or 1)
    for _, D in ipairs(C.DISTS) do if not got[D] and d >= D then got[D] = t end end end
  local s = {}
  for _, D in ipairs(C.DISTS) do s[#s+1] = D .. ":" .. tostring(got[D] or "-") end
  return got, table.concat(s, " ")
end
-- s2 helpers
function C.land(rows, from) -- first grounded tick after having been airborne (from tick 'from')
  local air = false
  for t = from or 1, #rows do local g = rows[t].col % 2 == 1
    if not g then air = true elseif air then return t end end
end
function C.leave(rows, from) for t = from or 1, #rows do if rows[t].col % 2 == 0 then return t end end end
function C.g(r) return r.col % 2 == 1 end
function C.run_to(rows, x, dir) dir = dir or 1; for t = 1, #rows do if (rows[t].x - x) * dir >= 0 then return t end end end
return C
