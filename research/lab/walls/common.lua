-- shared helpers for the walls experiments
local ffi = require("ffi")
local C = {}
local STN = { [0x428550]="stance", [0x428ab0]="run", [0x428f80]="jump", [0x4262b0]="duck",
  [0x41e4a0]="punch", [0x424680]="kick", [0x4272f0]="stab", [0x427000]="throw",
  [0x427ca0]="stun", [0x41f5f0]="dead", [0x421d50]="eggnogg", [0x41dea0]="nothing" }
C.STN = STN

function C.S(lab, i)
  local p = lab.p(i)
  local sp = lab.peek(i, 0x158, "u32")
  p.st = STN[sp] or ("0x%x"):format(sp)
  p.cling = lab.peek(i, 0x88, "u8")
  p.c89 = lab.peek(i, 0x89, "u8")
  p.wj = lab.peek(i, 0x90, "u8")
  p.frz = lab.peek(i, 0x0D, "u8")
  p.c91 = lab.peek(i, 0x91, "u8")
  p.c99 = lab.peek(i, 0x99, "i8")
  p.hp = lab.peek(i, 0x9A, "i8")
  return p
end

-- run n ticks, return list of per-tick snapshots of player `who` (default 0)
function C.trace(lab, n, in0, in1, who, stop)
  local rec = {}
  lab.run(n, in0, in1, { log = false, each = function(t)
    rec[t] = C.S(lab, who or 0)
  end, stop = stop })
  return rec
end

function C.fmt(r)
  return ("%s x%.2f y%.2f vx%.3f vy%.3f cl%d 89=%d wj%d co%02x jb%d ab%d sp%d f%d frz%d"):format(
    r.st, r.x, r.y, r.vx, r.vy, r.cling, r.c89, r.wj, r.col, r.jump_buf, r.attack_buf, r.sprite, r.facing, r.frz)
end

function C.dump(lab, rec, a, b, label)
  for t = a or 1, b or #rec do
    if rec[t] then lab.note(("%s t%d %s"):format(label or "", t, C.fmt(rec[t]))) end
  end
end

-- park player 1 far away (unarmed, still)
function C.park(lab, x)
  lab.place(1, { x = x or C.PARKX, facing = -1, sword = false })
end
C.PARKX = 560

-- runtime tile drawing (blank map: center room x 528..1056, floor top y = 352)
local mct = ffi.cast("uint8_t*(__cdecl*)(float,float)", 0x434b30)
C.SOLID, C.EMPTY = 1, 20
C.RX0, C.FLOOR = 528, 352
function C.cx(c) return C.RX0 + 16 * c end      -- left x of column c
function C.ry(r) return 16 * r end              -- top y of row r
function C.tile(x, y, id) local p = mct(x, y); if p ~= nil then p[0] = id end end
-- fill columns c0..c1, rows r0..r1 of the centre room
function C.box(c0, c1, r0, r1, id)
  for c = c0, c1 do for r = r0, r1 do C.tile(C.cx(c) + 8, C.ry(r) + 8, id or C.SOLID) end end
end
-- a wall standing on the floor: columns c0..c1, h tiles high
function C.wall(c0, c1, h) C.box(c0, c1, 22 - h, 21) end

-- place p0 and settle
function C.setup(lab, x, opts)
  opts = opts or {}
  lab.reset()
  if opts.draw then opts.draw() end
  lab.place(0, { x = x, y = opts.y, facing = opts.facing or 1, sword = opts.sword or false, from_y = opts.from_y })
  C.park(lab, opts.p1x)
  if opts.p1sword ~= nil then lab.place(1, { sword = opts.p1sword }) end
  lab.run(opts.settle or 8, nil, nil, { log = false })
end

-- min y (highest point) in a trace
function C.apex(rec)
  local m, mt = 1e9, 0
  for t = 1, #rec do if rec[t].y < m then m, mt = rec[t].y, t end end
  return m, mt
end

-- first tick where wj changes to value v
function C.first(rec, f)
  for t = 1, #rec do if f(rec[t], t) then return t end end
  return nil
end


-- scripted climb: ground jump at t=1 (unless spec.nojump), then the i-th extra jump press
-- spec.ks[i] ticks after the previous wall jump (or after t=1 for i=1).
-- spec.hold: "toward" (spec.dir all the time), "none", "next" (spec.dir until the first
-- wall jump, then the direction of vx after each wall jump), or a function(t, wjc, p).
-- spec.extra: function(t, wjc, p) returning extra buttons.
-- Returns { apex = feet height above spec.floor, tapex, wj = max count, rec, wjt = {ticks} }
function C.climb(lab, spec)
  local wjc, last, after = 0, 1, spec.dir
  local wjt = {}
  local n = spec.n or 160
  local floor = spec.floor or (C.FLOOR - 0.15)
  local function inp(t)
    local p = C.S(lab, 0)
    if p.wj > wjc then wjc = p.wj; last = t - 1; wjt[#wjt + 1] = t - 1; after = p.vx > 0 and "right" or "left"
    elseif p.wj < wjc then wjc = p.wj end
    local b = {}
    if t == 1 and not spec.nojump then b[#b + 1] = "jump" end
    local k = spec.ks and spec.ks[#wjt + 1]
    if k and t == last + k then b[#b + 1] = "jump" end
    local h = spec.hold
    if type(h) == "function" then local d = h(t, wjc, p); if d and d ~= "" then b[#b + 1] = d end
    elseif h == "toward" then b[#b + 1] = spec.dir
    elseif h == "next" then b[#b + 1] = after end
    if spec.extra then local e = spec.extra(t, wjc, p); if e and e ~= "" then b[#b + 1] = e end end
    return table.concat(b, "+")
  end
  local rec = C.trace(lab, n, inp, nil, 0, spec.stop)
  local m, mt = 1e9, 0
  local mwj = 0
  for t = 1, #rec do
    if rec[t].y < m then m, mt = rec[t].y, t end
    if rec[t].wj > mwj then mwj = rec[t].wj end
  end
  return { apex = floor - m, tapex = mt, wj = mwj, rec = rec, wjt = wjt, last = rec[#rec] }
end

return C
