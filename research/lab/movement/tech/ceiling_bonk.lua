return function(lab)
local C = lab.include("common"); C.init(lab)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function verdict(name, ok, msg) lab.note((ok and "WORKS " or "FAILS ") .. name .. ": " .. msg) end
-- standing jump holding right under a 1-tile ceiling: bonk on air tick 8, vy 0, vx halved, 23 air ticks
C.BUILD = function() flat(); C.box(0, 7, 32, 7, true) end
C.setup{ x = 700, y = C.FLOOR, sword = false }
local r = C.trace(40, function(t) return t == 1 and "right+jump" or "right" end)
local tc = C.first(r, function(p) return p.col % 4 >= 2 end)
local ld = C.land(r)
local ok = tc and r[tc].vy == 0 and r[tc].vx < 0.7 * r[tc-1].vx and ld and ld - 2 == 23
verdict("ceiling_bonk", ok, ("bonk t%s vx %.2f>%.2f, air ticks %s"):format(tostring(tc), tc and r[tc-1].vx or 0, tc and r[tc].vx or 0, tostring(ld and ld - 2)))
end
