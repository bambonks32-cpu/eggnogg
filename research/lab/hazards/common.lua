-- Shared helpers for the hazard experiments.
local ffi = require("ffi")
local C = {}
local trigger = ffi.cast("void (__cdecl *)(float, float)", 0x41E900)

-- Fire the game's own trigger_mine_pos at a world point (the mine tile under it arms).
function C.trigger(x, y) trigger(x, y) end

-- The first loose thing of a type (4 = mine fuse, 3 = spike ball, 2 = sword).
function C.thing(lab, ty)
  for _, t in ipairs(lab.things()) do if t.type == ty then return t end end
  return nil
end
function C.things(lab, ty)
  local r = {}
  for _, t in ipairs(lab.things()) do if t.type == ty then r[#r + 1] = t end end
  return r
end
function C.fuse(lab, ptr) return lab.peek(ptr, 0x89, "i8") end

function C.hp(lab, i) return lab.peek(i, 0x9A, "i8") end
function C.inv(lab, i) return lab.peek(i, 0x7C, "i32") end

-- Run until a predicate, return tick or nil.
function C.until_(lab, n, in0, in1, pred)
  local hit
  lab.run(n, in0, in1, { log = false, stop = function(t) if pred(t) then hit = t return true end end })
  return hit
end

-- Run n ticks tracking player i: returns dict with died tick, min y, max |x - x0|, landing.
function C.track(lab, i, n, in0, in1, other)
  local r = { miny = 1e9, maxy = -1e9, died = nil }
  local p = lab.p(i)
  r.x0, r.y0 = p.x, p.y
  local o = { died = nil }
  lab.run(n, in0, in1, { log = false, each = function(t)
    local q = lab.p(i)
    if q.y < r.miny then r.miny, r.minyx, r.minyt = q.y, q.x, t end
    if q.y > r.maxy then r.maxy = q.y end
    if not r.died and q.dead then r.died, r.dx, r.dy = t, q.x, q.y end
    if other then local w = lab.p(1 - i) if not o.died and w.dead then o.died = t end end
  end })
  local q = lab.p(i)
  r.x, r.y, r.vx, r.vy, r.state = q.x, q.y, q.vx, q.vy, q.state
  r.other_died = o.died
  return r
end


-- ===== session 2 additions =====
local set_tile_fn = ffi.cast("void (__cdecl *)(int, int, int)", 0x434B00)
C.SOLID, C.EMPTY, C.WATER = 1, 0x14, 0x0f
C.FL = 143.85
-- centre-room tile col c (0..32), row r (0..11)
function C.set(c, r, id) set_tile_fn(33 + c, r, id) end
function C.box(c1, r1, c2, r2, id)
  for c = math.min(c1, c2), math.max(c1, c2) do for r = math.min(r1, r2), math.max(r1, r2) do C.set(c, r, id) end end
end
function C.tx(c) return 528 + 16 * c end
local STN = { [0x428550]="stance", [0x428ab0]="run", [0x428f80]="jump", [0x4262b0]="duck",
  [0x41e4a0]="punch", [0x424680]="kick", [0x4272f0]="stab", [0x427000]="throw", [0x427ca0]="stun",
  [0x41f5f0]="dead", [0x421d50]="eggnogg", [0x41dea0]="nothing" }
function C.sn(lab, i) local v = lab.peek(i, 0x158, "u32") return STN[v] or ("%x"):format(v) end
-- park player i out of the way (inside the ceiling, frozen); call park_tick every tick
function C.park(lab, i) lab.place(i, { x = 60, y = 12, facing = 1 }) lab.poke(i, 0x0D, "i8", 120) end

function C.f(v) return v and ("%.2f"):format(v) or "-" end
return C
