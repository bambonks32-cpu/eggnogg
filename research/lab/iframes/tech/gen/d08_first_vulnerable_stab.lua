-- shared demo helper (prepended to every demo by run_all.sh)
local H = {}
function H.surface(lab, x) local y = 143; while y > 34 and lab.solid(x, y) do y = y - 1 end; return y end
function H.put(lab, i, x, f, sw) lab.place(i, { x = x, from_y = H.surface(lab, x) - 1, facing = f, sword = sw }) end
function H.hp(lab, i) return lab.peek(i, 0x9A, "i8") end
function H.st(lab, i) return lab.peek(i, 0x158, "u32") end
function H.res(lab, ok, msg) lab.note(("RESULT %s %s"):format(ok and "WORKS" or "FAILS", msg or "")) end
_G.H = H
-- MAP: geo_flat
-- Meaty stab on the first vulnerable tick: the opponent respawns at tick R (invulnerable until R+14). It is moved to
-- gap 30 from the attacker; stabs pressed on R+1..R+14 are swept. A stab whose tip arrives early pushes the
-- invulnerable body away and misses; the right press tick kills on R+16 (hit on R+15).
return function(lab)
  lab.reset(); H.put(lab, 0, 1300, 1, true); H.put(lab, 1, 1400, -1, false)
  lab.run(22, nil, nil, { log = false })
  lab.kill(1)
  local R = 0
  lab.run(200, nil, nil, { log = false, stop = function(t) R = t; return not lab.p(1).dead end })
  lab.place(1, { x = 1330, from_y = 120, facing = -1, sword = false })
  local snap = lab.save()
  local res, best = {}, nil
  for p = 1, 14 do
    lab.load(snap)
    local dead
    lab.run(40, { { p, p, "attack" } }, nil, { log = false, each = function(t) if lab.p(1).dead then dead = dead or (R + t) end end })
    res[#res + 1] = ("R+%d:%s"):format(p, dead and ("D" .. (dead - R)) or ".")
    if dead == R + 16 then best = best or p end
  end
  H.res(lab, best ~= nil, ("press -> death tick (relative to R): %s"):format(table.concat(res, " ")))
end
