return function(lab)
local C = lab.include("common"); C.init(lab)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function verdict(name, ok, msg) lab.note((ok and "WORKS " or "FAILS ") .. name .. ": " .. msg) end
-- walk into a 2-wide, 8-deep pit holding right (auto-hang), mash jump: out on top
C.BUILD = function() C.box(0, 1, 32, 11, false); C.box(0, 0, 32, 0, true); C.box(0, 3, 32, 11, true); C.box(20, 3, 21, 10, false) end
C.setup{ x = 820, y = 47.85, sword = false }
local r = C.trace(500, function(t, p) return (t > 30 and t % 2 == 0) and "right+jump" or "right" end,
  function(t, p) return t > 40 and p.col % 2 == 1 and p.y < 48.5 end)
local fin = r[#r]
local depth = select(2, C.minmax(r, "y")) - 47.85
verdict("pit_escape", fin.col % 2 == 1 and fin.y < 48.5, ("out at t%d x %.1f, deepest %.1f px below the lip"):format(#r, fin.x, depth))
end
