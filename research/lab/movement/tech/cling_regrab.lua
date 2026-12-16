return function(lab)
local C = lab.include("common"); C.init(lab)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function verdict(name, ok, msg) lab.note((ok and "WORKS " or "FAILS ") .. name .. ": " .. msg) end
-- hang on a wall, hold down 10 ticks (still toward), release: hangs again lower, wall-jump count still 0
C.BUILD = function() flat(); C.box(20, 3, 21, 8, true) end
C.setup{ x = 846, y = 70, sword = false, settle = 0 }
local r = C.trace(80, function(t) if t < 40 then return "right" end; if t < 50 then return "right+down" end; return "right" end)
local y0 = r[39].y
local re = C.first(r, function(p, t) return t > 50 and math.abs(p.vy) < 0.01 and p.col % 2 == 0 end)
verdict("cling_regrab", re and r[re].y > y0 + 3 and r[#r].wj == 0, ("hang y %.1f, re-hang y %s, count %d"):format(y0, re and ("%.1f"):format(r[re].y) or "-", r[#r].wj))
end
