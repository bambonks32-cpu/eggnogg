-- shared demo helper (prepended to every demo by run_all.sh)
local H = {}
function H.surface(lab, x) local y = 143; while y > 34 and lab.solid(x, y) do y = y - 1 end; return y end
function H.put(lab, i, x, f, sw) lab.place(i, { x = x, from_y = H.surface(lab, x) - 1, facing = f, sword = sw }) end
function H.hp(lab, i) return lab.peek(i, 0x9A, "i8") end
function H.st(lab, i) return lab.peek(i, 0x158, "u32") end
function H.res(lab, ok, msg) lab.note(("RESULT %s %s"):format(ok and "WORKS" or "FAILS", msg or "")) end
_G.H = H
-- MAP: geo_flat
-- Jump-over skewer: against a HIGH stab at gap 22 (pressed on t5), the mid-guarded defender jumps toward on t2..t5,
-- clears the stab, lands and walks (left held) into the stabber's high guard: the mid blade kills it (death t57-60).
-- Standing still the defender would be offbalanced by the stab instead.
return function(lab)
  local function go(jump)
    lab.reset(); H.put(lab, 0, 1300, 1, true); H.put(lab, 1, 1322, -1, true)
    lab.run(22, "up", nil, { log = false })
    lab.run(60, function(t) return t == 5 and "up+attack" or "up" end, function(t) if jump and t == 5 then return "jump+left" end if jump and t > 5 then return "left" end end, { log = false })
    return lab.p(0).dead, lab.p(1).dead
  end
  local a1, v1 = go(true)
  local a2, v2 = go(false)
  H.res(lab, a1 and not v1 and not a2, ("jump: stabber dead %s, defender dead %s | stand: stabber dead %s"):format(tostring(a1), tostring(v1), tostring(a2)))
end
