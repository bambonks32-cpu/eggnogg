return function(lab)
local C = lab.include("common"); C.init(lab)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function verdict(name, ok, msg) lab.note((ok and "WORKS " or "FAILS ") .. name .. ": " .. msg) end
-- running jump 48 px before a standing body: bounce on the head, land >= 90 px from the take-off
C.BUILD = flat
C.setup{ x = 560, y = C.FLOOR, sword = false, opp = { x = 840, y = C.FLOOR, facing = 1, sword = false } }
local jt
local r = C.trace(260, function(t, p) if not jt and p.x >= 840 - 48 then jt = t; return "right+jump" end; return "right" end)
local ld = C.land(r, jt)
verdict("head_bounce_double_jump", ld and r[ld].x - r[jt].x >= 90, ("landed %.1f px from take-off after %s ticks"):format(ld and r[ld].x - r[jt].x or -1, tostring(ld and ld - jt)))
end
