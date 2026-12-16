return function(lab)
local C = lab.include("common"); C.init(lab)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function verdict(name, ok, msg) lab.note((ok and "WORKS " or "FAILS ") .. name .. ": " .. msg) end
-- walk off a floating 1-tile platform, left+jump on leave+2, hold left 8 ticks, let go: back on the platform
C.BUILD = function() C.box(0, 1, 32, 11, false); C.box(0, 0, 32, 0, true); C.box(0, 11, 32, 11, true); C.box(16, 6, 16, 6, true) end
C.setup{ x = 796, y = 95.85, sword = false }
local lv
local r = C.trace(120, function(t, p) if not lv and p.col % 2 == 0 then lv = t end; if not lv then return "right" end
  if t == lv + 1 then return "left+jump" end; if t > lv + 1 and t <= lv + 9 then return "left" end; return "" end,
  function(t, p) return lv and t > lv + 1 and p.col % 2 == 1 end)
local fin = r[#r]
verdict("platform_save", fin.col % 2 == 1 and fin.y < 96.5, ("landed y %.2f x %.1f at t%d"):format(fin.y, fin.x, #r))
end
