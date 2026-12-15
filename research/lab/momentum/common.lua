-- shared helpers for momentum experiments
local C = {}
local NAMES = { [0x428550]="stance", [0x428ab0]="run", [0x428f80]="jump", [0x4262b0]="duck",
  [0x41e4a0]="punch", [0x424680]="kick", [0x4272f0]="stab", [0x427000]="throw", [0x427ca0]="stun",
  [0x41f5f0]="dead", [0x421d50]="eggnogg", [0x41dea0]="nothing" }
C.NAMES = NAMES
function C.sn(lab, i)
  local v = lab.peek(i, 0x158, "u32")
  return NAMES[v] or string.format("%x", v)
end
-- duck sub: 0x88 (1 slide, 2 squashed, 0 duck)
function C.aux(lab, i) return lab.peek(i, 0x88, "u8") end
function C.f(v) return string.format("%.3f", v) end
-- standard setup: P0 at x facing f, armed?; P1 parked far (x1) facing away
function C.setup(lab, x0, f0, armed, x1, armed1)
  lab.reset()
  x1 = x1 or (x0 < 792 and 1040 or 544)
  lab.place(0, { x = x0, facing = f0, sword = armed })
  lab.place(1, { x = x1, facing = (x1 > x0) and 1 or -1, sword = (armed1 ~= false) })
  lab.run(20, nil, nil, { log = false })
end
-- run n ticks quietly with per-tick collector; returns array of {x,vx,vy,st,aux,y,g}
function C.trace(lab, n, in0, in1, stop)
  local tr = {}
  lab.run(n, in0, in1, { log = false, each = function(t)
    local p = lab.p(0)
    tr[t] = { x = p.x, y = p.y, vx = p.vx, vy = p.vy, st = C.sn(lab, 0), aux = C.aux(lab, 0), g = p.grounded,
      sp = p.sprite, f = p.facing, col = p.col, tm = p.timer }
  end, stop = stop })
  return tr
end
function C.strace(tr, a, b, key)
  local s = {}
  for t = a, math.min(b, #tr) do s[#s + 1] = string.format("%.2f", tr[t][key or "vx"]) end
  return table.concat(s, " ")
end
function C.states(tr)
  local s, last = {}, nil
  for t = 1, #tr do
    local k = tr[t].st .. (tr[t].st == "duck" and ("/" .. tr[t].aux) or "")
    if k ~= last then s[#s + 1] = t .. ":" .. k; last = k end
  end
  return table.concat(s, " ")
end
return C
