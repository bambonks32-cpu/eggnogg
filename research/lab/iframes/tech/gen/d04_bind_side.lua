-- shared demo helper (prepended to every demo by run_all.sh)
local H = {}
function H.surface(lab, x) local y = 143; while y > 34 and lab.solid(x, y) do y = y - 1 end; return y end
function H.put(lab, i, x, f, sw) lab.place(i, { x = x, from_y = H.surface(lab, x) - 1, facing = f, sword = sw }) end
function H.hp(lab, i) return lab.peek(i, 0x9A, "i8") end
function H.st(lab, i) return lab.peek(i, 0x158, "u32") end
function H.res(lab, ok, msg) lab.note(("RESULT %s %s"):format(ok and "WORKS" or "FAILS", msg or "")) end
_G.H = H
-- MAP: geo_flat
-- Bind side: in a high-vs-low bind (gap 16) a high stab from the LEFT player offbalances the opponent
-- (here at x 1300); the same stab from the right player is only blocked.
return function(lab)
  local function go(side)
    lab.reset()
    local f = side == "L" and 1 or -1
    H.put(lab, 0, 1300, f, true); H.put(lab, 1, 1300 + 16 * f, -f, true)
    lab.run(22, "up", "down", { log = false })
    local stun
    lab.run(40, function(t) return t == 1 and "up+attack" or "up" end, "down", { log = false, each = function(t) if H.st(lab, 1) == 0x427ca0 then stun = stun or t end end })
    return stun
  end
  local l, r = go("L"), go("R")
  H.res(lab, l ~= nil and r == nil, ("left attacker: victim stunned at %s; right attacker: %s"):format(tostring(l), tostring(r)))
end
