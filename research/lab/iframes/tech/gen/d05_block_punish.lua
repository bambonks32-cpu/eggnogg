-- shared demo helper (prepended to every demo by run_all.sh)
local H = {}
function H.surface(lab, x) local y = 143; while y > 34 and lab.solid(x, y) do y = y - 1 end; return y end
function H.put(lab, i, x, f, sw) lab.place(i, { x = x, from_y = H.surface(lab, x) - 1, facing = f, sword = sw }) end
function H.hp(lab, i) return lab.peek(i, 0x9A, "i8") end
function H.st(lab, i) return lab.peek(i, 0x158, "u32") end
function H.res(lab, ok, msg) lab.note(("RESULT %s %s"):format(ok and "WORKS" or "FAILS", msg or "")) end
_G.H = H
-- MAP: geo_flat
-- Block punish: block a mid stab at gap 20, hold down, stab 13 ticks after the block -> the stabber dies.
return function(lab)
  lab.reset(); H.put(lab, 0, 1300, 1, true); H.put(lab, 1, 1320, -1, true)
  lab.run(22, nil, nil, { log = false })
  local contact, dead
  lab.run(80, { { 1, 1, "attack" } }, function(t)
    if not contact and lab.peek(1, 0x99, "i8") < 0 then contact = t end
    if contact then if t == contact + 13 then return "down+attack" end if t >= contact + 8 then return "down" end end
  end, { log = false, each = function(t) if lab.p(0).dead then dead = dead or t end end })
  H.res(lab, dead ~= nil and not lab.p(1).dead, ("block on %s, stabber dead on %s"):format(tostring(contact), tostring(dead)))
end
