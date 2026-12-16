return function(lab)
local C = lab.include("common"); C.init(lab)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function verdict(name, ok, msg) lab.note((ok and "WORKS " or "FAILS ") .. name .. ": " .. msg) end
-- full-run jump 24 px before a 1-tile tunnel mouth: the player hangs on the roof face (trap)
C.BUILD = function() flat(); C.box(20, 2, 27, 7, true) end
C.setup{ x = 560, y = C.FLOOR, sword = false }
local jt
local r = C.trace(200, function(t, p) if not jt and p.x >= 848 - 24 then jt = t; return "right+jump" end; return "right" end)
local fin = r[#r]
verdict("tunnel_mouth_cling", fin.col % 2 == 0 and math.abs(fin.vy) < 0.01 and fin.y < 130, ("end x %.1f y %.1f vy %.2f contact %02x"):format(fin.x, fin.y, fin.vy, fin.col))
end
