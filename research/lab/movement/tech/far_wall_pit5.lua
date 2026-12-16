return function(lab)
local C = lab.include("common"); C.init(lab)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function verdict(name, ok, msg) lab.note((ok and "WORKS " or "FAILS ") .. name .. ": " .. msg) end
-- 5-tile pit (80 px): run, coyote jump on leave+3, hold right and mash jump: kick up the far wall
C.BUILD = function() flat(); C.box(20, 9, 24, 11, false) end
C.setup{ x = 600, y = C.FLOOR, sword = false }
local lv, jt
local r = C.trace(300, function(t, p) if not lv and p.col % 2 == 0 then lv = t end
  if not jt then if lv and t == lv + 2 then jt = t; return "right+jump" end; return "right" end
  return (t % 2 == 0) and "right+jump" or "right" end, function(t, p) return (p.col % 2 == 1 and t > 5 and p.x > 848) or p.dead or p.y > 200 end)
local fin = r[#r]
local mwj = select(2, C.minmax(r, "wj"))
local miny = select(2, C.minmax(r, "y"))
verdict("far_wall_pit5", fin.col % 2 == 1 and fin.x > 928 and fin.y < 145 and not fin.dead and mwj >= 1, ("on the far side at t%d x %.1f; wall jumps used %d, lowest feet %.1f px below the lip"):format(#r, fin.x, mwj, miny - 143.85))
end
