-- shared demo helper (prepended to every demo by run_all.sh)
local H = {}
function H.surface(lab, x) local y = 143; while y > 34 and lab.solid(x, y) do y = y - 1 end; return y end
function H.put(lab, i, x, f, sw) lab.place(i, { x = x, from_y = H.surface(lab, x) - 1, facing = f, sword = sw }) end
function H.hp(lab, i) return lab.peek(i, 0x9A, "i8") end
function H.st(lab, i) return lab.peek(i, 0x158, "u32") end
function H.res(lab, ok, msg) lab.note(("RESULT %s %s"):format(ok and "WORKS" or "FAILS", msg or "")) end
_G.H = H
-- MAP: geo_flat
-- A flat running throw kills a DUCKING unarmed player (myth: duck dodges throws). Attack held from the
-- moment the gap is about 66 px.
return function(lab)
  lab.reset(); H.put(lab, 1, 1500, -1, false); H.put(lab, 0, 1376, 1, true)
  lab.run(12, nil, { { 10, 10, "down+jump" }, { 10, 99, "down" } }, { log = false })
  local dead
  lab.run(150, function(t) local s = t <= 46 and "right" or nil; if t >= 30 and t <= 50 then s = (s and s .. "+" or "") .. "attack" end return s end,
    "down", { log = false, each = function(t) if lab.p(1).dead then dead = dead or t end end })
  H.res(lab, dead ~= nil, ("ducker dead on %s"):format(tostring(dead)))
end
