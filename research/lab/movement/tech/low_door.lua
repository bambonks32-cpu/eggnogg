return function(lab)
local C = lab.include("common"); C.init(lab)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function verdict(name, ok, msg) lab.note((ok and "WORKS " or "FAILS ") .. name .. ": " .. msg) end
-- hurdle (1 tile, x 800) then a 1-tile tunnel at x 864: jump 20 px before the hurdle, run through: x 1000 at t201
C.BUILD = function() flat(); C.box(17, 8, 17, 8, true); C.box(21, 2, 27, 7, true) end
C.setup{ x = 560, y = C.FLOOR, sword = false }
local jt
local r = C.trace(300, function(t, p) if not jt and p.x >= 780 then jt = t; return "right+jump" end; return "right" end, function(t, p) return p.x >= 1000 end)
verdict("low_door", r[#r].x >= 1000 and #r <= 202, ("x 1000 at t%d"):format(#r))
end
