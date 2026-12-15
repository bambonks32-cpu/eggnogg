-- shared helpers for the wall demos (map: <scratch>/lab/walls/maps/blankarmed; floor top y 352, centre room x 528..1056)
local ffi = require("ffi")
local L = {}
local mct = ffi.cast("uint8_t*(__cdecl*)(float,float)", 0x434b30)
L.FL = 351.85
function L.box(c0, c1, r0, r1, id) for c = c0, c1 do for r = r0, r1 do local p = mct(528 + 16 * c + 8, 16 * r + 8); if p ~= nil then p[0] = id or 1 end end end end
-- opponent parked inside the ceiling, frozen (side "L" = x 560, default right x 1000). Call L.keep(lab) each tick in long runs.
function L.park(lab, side) lab.place(1, { x = side == "L" and 560 or 1000, y = 12, sword = false }); lab.poke(1, 0x0D, "u8", 250) end
function L.keep(lab) lab.poke(1, 0x0D, "u8", 250) end
local STN = { [0x428550]="stance", [0x428ab0]="run", [0x428f80]="jump", [0x4262b0]="duck", [0x41e4a0]="punch", [0x424680]="kick",
  [0x4272f0]="stab", [0x427000]="throw", [0x427ca0]="stun", [0x41f5f0]="dead" }
function L.st(lab, i) return STN[lab.peek(i, 0x158, "u32")] or "?" end
function L.wj(lab, i) return lab.peek(i or 0, 0x90, "u8") end
function L.frz(lab, i) return lab.peek(i or 0, 0x0D, "u8") end
function L.ok(lab, name, cond, msg) lab.note(("DEMO %s: %s | %s"):format(name, cond and "OK" or "FAIL", msg)); return cond end
-- tall wall cols 14-15 rows 3..21 (right face x 784); p0 hangs on it at 23.7 px
function L.hang(lab, armed)
  lab.reset(); L.box(14, 15, 3, 21)
  lab.place(0, { x = 786, facing = -1, sword = armed or false }); L.park(lab)
  lab.run(40, { {1, 1, "jump"}, {1, 40, "left"} }, nil, { log = false })
end
return L
