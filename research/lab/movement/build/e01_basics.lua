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
local function park1(x, y) L.place(1, { x = x or 552, y = y or 63.85, facing = 1 }) end
-- reset, park p1, put p0 at x (feet y), sword flag, settle n ticks
local function setup(x, sword, y, facing, settle)
  L.reset()
  park1()
  L.place(0, { x = x, y = y or FLOOR, facing = facing or 1, sword = sword })
  L.run(settle or 20, nil, nil, { log = false })
end
local function f2(v) return ("%.2f"):format(v) end
local function f3(v) return ("%.3f"):format(v) end
-- run n ticks with input in0, collect per-tick table of P(0); stop(t,p) optional
local function trace(n, in0, stop, in1)
  local rows = {}
  L.run(n, in0, in1, { log = false, each = function(t) rows[t] = P(0) end,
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

return function(lab) L = lab
sec("grid")
for r = 0, 11 do
  local s = ""
  for c = 0, 98 do s = s .. (L.solid(c*16+8, r*16+8) and "@" or ".") end
  note(("r%02d %s"):format(r, s))
end
local p0, p1 = P(0), P(1)
note(("base p0 %s x%.2f y%.2f sw%s  p1 %s x%.2f y%.2f room %d"):format(p0.st, p0.x, p0.y, tostring(p0.sword), p1.st, p1.x, p1.y, L.active_room()))
for _, sw in ipairs({false, true}) do
  sec("run accel sword=" .. tostring(sw))
  setup(560, sw)
  local r = trace(40, "right")
  dump(r, 1, 40)
  sec("release glide sword=" .. tostring(sw))
  local x0 = P(0).x
  r = trace(30, nil)
  dump(r, 1, 30)
  sec("jump standstill sword=" .. tostring(sw))
  setup(700, sw)
  r = trace(45, {{1,1,"jump"}})
  dump(r, 1, 45)
  sec("jump from full run sword=" .. tostring(sw))
  setup(560, sw)
  L.run(60, "right", nil, {log=false})
  local xs = P(0).x
  note("start x " .. f2(xs) .. " vx " .. f3(P(0).vx))
  r = trace(45, {{1,1,"right+jump"},{2,45,"right"}})
  dump(r, 1, 45)
end

end
