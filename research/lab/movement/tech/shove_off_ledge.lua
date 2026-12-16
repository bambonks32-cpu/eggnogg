return function(lab)
local C = lab.include("common"); C.init(lab)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function verdict(name, ok, msg) lab.note((ok and "WORKS " or "FAILS ") .. name .. ": " .. msg) end
-- push an idle dummy off a 3-tile ledge, let go 6 ticks after contact: he falls, you stay on top
C.BUILD = function() flat(); C.box(0, 6, 15, 8, true) end
C.setup{ x = 700, y = 95.85, sword = false, opp = { x = 774, y = 95.85, facing = -1, sword = false } }
C.rec_o = true
local ct
local r = C.trace(160, function(t, p) if not ct and p.o and p.o.x - p.x < 14 then ct = t end; if ct and t >= ct + 6 then return "" end; return "right" end)
local fin = r[#r]
verdict("shove_off_ledge", fin.o.y > 100 and fin.y < 96.5, ("dummy y %.1f, you x %.1f y %.1f"):format(fin.o.y, fin.x, fin.y))
end
