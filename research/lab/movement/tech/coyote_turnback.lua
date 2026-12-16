return function(lab)
local C = lab.include("common"); C.init(lab)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function verdict(name, ok, msg) lab.note((ok and "WORKS " or "FAILS ") .. name .. ": " .. msg) end
-- run off a ledge over a bottomless pit, press left+jump on leave+3 (3 ticks after the first airborne tick), hold left 16: back on the ledge
C.BUILD = function() flat(); C.box(16, 9, 32, 11, false) end
C.setup{ x = 600, y = C.FLOOR, sword = false }
local lv
local r = C.trace(220, function(t, p) if not lv and p.col % 2 == 0 then lv = t end
  if not lv or t < lv + 2 then return "right" end; if t == lv + 2 then return "left+jump" end; if t <= lv + 18 then return "left" end; return "" end,
  function(t, p) return (lv and t > lv + 1 and p.col % 2 == 1) or p.dead or p.y > 200 end)
local fin = r[#r]
verdict("coyote_turnback", fin.col % 2 == 1 and fin.x < 784 and not fin.dead, ("back on the ledge at t%d x %.1f (left at t%s)"):format(#r, fin.x, tostring(lv)))
end
