-- shared demo helper (prepended to every demo by run_all.sh)
local H = {}
function H.surface(lab, x) local y = 143; while y > 34 and lab.solid(x, y) do y = y - 1 end; return y end
function H.put(lab, i, x, f, sw) lab.place(i, { x = x, from_y = H.surface(lab, x) - 1, facing = f, sword = sw }) end
function H.hp(lab, i) return lab.peek(i, 0x9A, "i8") end
function H.st(lab, i) return lab.peek(i, 0x158, "u32") end
function H.res(lab, ok, msg) lab.note(("RESULT %s %s"):format(ok and "WORKS" or "FAILS", msg or "")) end
_G.H = H
-- MAP: geo_flat
-- Duck vs a flat running throw: an unarmed ducker survives the throw that kills the same player standing
-- (attack held from about 64 px).
return function(lab)
  local function go(duck)
    lab.reset(); H.put(lab, 1, 1500, -1, false); H.put(lab, 0, 1376, 1, true)
    lab.run(22, nil, duck and { { 10, 10, "down+jump" }, { 10, 99, "down" } } or nil, { log = false })
    local dead
    lab.run(150, function(t) local s = t <= 46 and "right" or nil; if t >= 30 and t <= 50 then s = (s and s .. "+" or "") .. "attack" end return s end,
      duck and "down" or nil, { log = false, each = function(t) if lab.p(1).dead then dead = dead or t end end })
    return dead
  end
  local a, b = go(true), go(false)
  H.res(lab, a == nil and b ~= nil, ("ducker dead on %s, stander dead on %s"):format(tostring(a), tostring(b)))
end
