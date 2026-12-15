local C = {}
local STATES = { [0x428550]="stance", [0x428ab0]="run", [0x428f80]="jump", [0x4262b0]="duck", [0x41e4a0]="punch",
  [0x424680]="kick", [0x4272f0]="stab", [0x427000]="throw", [0x427ca0]="stun", [0x41f5f0]="dead", [0x421d50]="eggnogg", [0x41dea0]="nothing" }
function C.st(lab, i)
  local v = lab.peek(i, 0x158, "u32")
  return STATES[v] or string.format("%x", v)
end
function C.f(v) return string.format("%.2f", v) end
function C.pos(lab, i) local p = lab.p(i) return string.format("(%.2f,%.2f)", p.x, p.y) end
-- run n ticks recording a trajectory of player i; returns list of {x,y,vx,vy,st,solid}
function C.trace(lab, n, in0, in1, i, opts)
  local tr = {}
  opts = opts or {}
  lab.run(n, in0, in1, { log = opts.log or false, events = opts.events, each = function(t, L)
    if opts.each then opts.each(t, L) end
    local p = L.p(i)
    tr[#tr+1] = { x = p.x, y = p.y, vx = p.vx, vy = p.vy, st = C.st(L, i), solid = L.solid(p.x, p.y), dead = p.dead, col = p.col }
  end, stop = opts.stop })
  return tr
end
function C.count_things(lab)
  local n = {}
  for _, t in ipairs(lab.things()) do n[t.type] = (n[t.type] or 0) + 1 end
  return n
end
function C.slots(lab)
  local ffi = lab.ffi
  local used = 0
  for s = 0, 15 do
    local a = 0x542080 + s * 0x15C
    if lab.peek(a, 0, "u8") ~= 0 then used = used + 1 end
  end
  return used
end
return C
