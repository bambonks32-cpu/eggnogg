return function(lab)
local C = lab.include("common"); C.init(lab)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function verdict(name, ok, msg) lab.note((ok and "WORKS " or "FAILS ") .. name .. ": " .. msg) end
-- 1-tile step at full speed: jump 24 px before the face, x 1000 on top at t199 without touching the face
C.BUILD = function() flat(); C.box(20, 8, 32, 8, true) end
C.setup{ x = 560, y = C.FLOOR, sword = false }
local jt, wall = nil, false
local r = C.trace(300, function(t, p) if p.col >= 4 then wall = true end; if not jt and p.x >= 848 - 24 then jt = t; return "right+jump" end; return "right" end, function(t, p) return p.x >= 1000 end)
verdict("step_hop", #r <= 200 and not wall and r[#r].y < 128.5, ("x 1000 at t%d, touched face %s (flat: 185)"):format(#r, tostring(wall)))
end
