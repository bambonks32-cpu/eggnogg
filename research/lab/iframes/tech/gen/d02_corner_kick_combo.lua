-- shared demo helper (prepended to every demo by run_all.sh)
local H = {}
function H.surface(lab, x) local y = 143; while y > 34 and lab.solid(x, y) do y = y - 1 end; return y end
function H.put(lab, i, x, f, sw) lab.place(i, { x = x, from_y = H.surface(lab, x) - 1, facing = f, sword = sw }) end
function H.hp(lab, i) return lab.peek(i, 0x9A, "i8") end
function H.st(lab, i) return lab.peek(i, 0x158, "u32") end
function H.res(lab, ok, msg) lab.note(("RESULT %s %s"):format(ok and "WORKS" or "FAILS", msg or "")) end
_G.H = H
-- MAP: geo_wall
-- Corner kick combo: victim's back to a wall, up-kick at gap 28, then a second kick pressed 12 ticks after the
-- hit lands while the victim is still stunned, even though the victim holds the matching (up) guard.
return function(lab)
  lab.reset()
  H.put(lab, 1, 1467, -1, false); H.put(lab, 0, 1439, 1, false)
  lab.run(22, "up", nil, { log = false })
  local hits, h, prev = {}, nil, H.hp(lab, 1)
  lab.run(80, function(t) if t == 1 then return "up+attack" end if h and t == h + 12 then return "up+right+attack" end if h and t > h + 6 and t < h + 12 then return "up+right" end return "up" end,
    function(t) if h and t > h then return "up" end end,
    { log = false, each = function(t) local x = H.hp(lab, 1); if x < prev then hits[#hits + 1] = t; h = h or t end; prev = x end })
  H.res(lab, #hits >= 2, ("hits on ticks %s, victim hp %d"):format(table.concat(hits, ","), H.hp(lab, 1)))
end
