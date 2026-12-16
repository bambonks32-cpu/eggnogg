return function(lab)
local C = lab.include("common"); C.init(lab)
local function flat() C.box(0, 2, 32, 11, false); C.box(0, 9, 32, 11, true) end
local function verdict(name, ok, msg) lab.note((ok and "WORKS " or "FAILS ") .. name .. ": " .. msg) end
-- armed: fleche pressed 12 px before a 1-tile drop carries 3.2 px/t through the air: lands ~62 px out (run-off 29)
local function drop() C.box(0, 2, 32, 11, false); C.box(0, 10, 32, 11, true); C.box(0, 9, 15, 9, true) end
C.BUILD = drop
local function go(fl)
  C.setup{ x = 560, y = C.FLOOR, sword = true }
  local pt
  local r = C.trace(300, function(t, p) if fl and not pt and p.x >= 784 - 12 then pt = t; return "right+attack" end; return "right" end)
  local lv = C.leave(r); local ld = C.land(r, lv); return r[ld].x - 784
end
local a = go(false); local b = go(true)
verdict("fleche_leap", b >= 55 and a < 35, ("run-off lands %.1f px out, fleche %.1f px out"):format(a, b))
end
