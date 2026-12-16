return function(lab)
local C = lab.include("common"); C.init(lab)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function verdict(name, ok, msg) lab.note((ok and "WORKS " or "FAILS ") .. name .. ": " .. msg) end
-- walk into a standing unarmed body: both move at ~0.70 px/t
C.BUILD = flat
C.setup{ x = 830, y = C.FLOOR, sword = false, opp = { x = 840, y = C.FLOOR, facing = -1, sword = false } }
C.rec_o = true
local r = C.trace(90, function() return "right" end)
local v = (r[90].o.x - r[60].o.x) / 30
verdict("body_push", math.abs(v - 0.70) < 0.05 and r[90].st == "stance", ("opp moved %.1f px in 90 t, speed %.3f, pusher state %s"):format(r[90].o.x - 840, v, r[90].st))
end
