-- s2 block ring-out: a drop starts 4-19 px behind the defender. p0's mid stab at gap 30 is BLOCKED by p1's mid guard,
-- but the block pushback (about 18 px) carries p1 over the edge and p1 dies from the fall (t35). Control: same stab on flat ground is only blocked.
local ffi = require("ffi")
local set_tile = ffi.cast("void (__cdecl *)(int, int, int)", 0x434B00)
local function col(x) return math.floor((x - 528) / 16) end
return function(lab)
  local C = lab.include("s2c"); C.setup(lab)
  local det, ok = {}, true
  for _, pit in ipairs({ true, false }) do
    local g = ""
    lab.reset()
    local L = 776 - 15; local R = L + 30
    if pit then for c = col(R + 4) + 1, 32 do for row = 9, 11 do set_tile(33 + c, row, 0x14) end end end
    lab.place(0, { x = L, facing = 1, sword = true }); lab.place(1, { x = R, facing = -1, sword = true })
    lab.run(20, nil, g, { log = false })
    local r = C.trial(120, C.sched({ { 1, 1, "attack" } }), g)
    det[#det + 1] = (pit and "pit" or "flat") .. "=" .. C.oc(r) .. ((r.b0 or r.b1) and "(block flag seen)" or "")
    if pit and not (r.d1 and not r.d0) then ok = false end
    if (not pit) and (r.d0 or r.d1) then ok = false end
  end
  lab.note(("RESULT s2_block_ringout %s (%s)"):format(ok and "WORKS" or "FAILS", table.concat(det, " ")))
end
