return function(lab)
local C = lab.include("common"); C.init(lab)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function verdict(name, ok, msg) lab.note((ok and "WORKS " or "FAILS ") .. name .. ": " .. msg) end
-- walk off a 6-tile ledge; an air kick at the leave tick lands 5 ticks sooner than a plain fall
C.BUILD = function() flat(); C.box(12, 3, 16, 3, true) end
local function go(kick)
  C.setup{ x = 790, y = 47.85, sword = false }
  local lv
  local r = C.trace(120, function(t, p) if not lv and p.col % 2 == 0 then lv = t end; if lv and kick and t == lv then return "attack" end; return lv and "" or "right" end,
    function(t, p) return lv and t > lv and p.col % 2 == 1 end)
  return #r, r[#r - 1].vy
end
local a, va = go(false); local b, vb = go(true)
verdict("kick_dive", b <= a - 4, ("plain lands t%d (vy %.2f), kick lands t%d (vy %.2f)"):format(a, va, b, vb))
end
