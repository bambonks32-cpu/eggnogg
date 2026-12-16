-- shared helpers for the aerial demos. Maps: ../maps/blank24 (floor feet y 351.85) unless a demo says otherwise.
local ffi = require("ffi")
local D = {}
local mct = ffi.cast("uint8_t*(__cdecl*)(float,float)", 0x434b30)
D.FY = 351.85
function D.box(c0, c1, r0, r1, id) for c = c0, c1 do for r = r0, r1 do local p = mct(528 + 16 * c + 8, 16 * r + 8); if p ~= nil then p[0] = id or 1 end end end end
local STN = { [0x428550]="stance", [0x428ab0]="run", [0x428f80]="jump", [0x4262b0]="duck", [0x41e4a0]="punch", [0x424680]="kick",
  [0x4272f0]="stab", [0x427000]="throw", [0x427ca0]="stun", [0x41f5f0]="dead" }
function D.st(lab, i) return STN[lab.peek(i, 0x158, "u32")] or "?" end
function D.hp(lab, i) return lab.peek(i, 0x9A, "i8") end
function D.armed(lab, i) return lab.peek(i, 0x11, "u8") == 0 end
function D.dead(lab, i) local s = lab.peek(i, 0x78, "u8"); return s == 8 or s == 9 or D.st(lab, i) == "dead" end
function D.squashed(lab, i) return D.st(lab, i) == "duck" and lab.peek(i, 0x88, "u8") == 2 end
function D.tile(x, y) local p = mct(x, y); return p ~= nil and p[0] or nil end
-- run with the RNG guard (frames drawn between ticks use the generator at 0x496DA0)
function D.run(lab, n, in0, in1, each, stop)
  local rng = lab.peek(0x496DA0, 0, "u32")
  return lab.run(n, function(t)
    lab.poke(0x496DA0, 0, "u32", rng)
    if type(in0) == "function" then return in0(t) or "" end
    return in0 or ""
  end, in1, { log = false, each = function(t) rng = lab.peek(0x496DA0, 0, "u32"); if each then each(t) end end, stop = stop })
end
function D.ok(lab, num, name, cond, msg)
  lab.note(("DEMO %02d %s: %s | %s"):format(num, name, cond and "WORKS" or "FAILS", msg))
  return cond
end
-- standard pair: p0 at x0 facing right, p1 at x0+gap facing left
function D.pair(lab, x0, gap, s0, s1, pre1)
  lab.reset()
  lab.place(0, { x = x0, facing = 1, sword = s0 })
  lab.place(1, { x = x0 + gap, facing = -1, sword = s1 })
  D.run(lab, 20, nil, pre1)
end
return D
