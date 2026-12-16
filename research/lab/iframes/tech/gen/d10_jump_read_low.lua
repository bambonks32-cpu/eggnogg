-- shared demo helper (prepended to every demo by run_all.sh)
local H = {}
function H.surface(lab, x) local y = 143; while y > 34 and lab.solid(x, y) do y = y - 1 end; return y end
function H.put(lab, i, x, f, sw) lab.place(i, { x = x, from_y = H.surface(lab, x) - 1, facing = f, sword = sw }) end
function H.hp(lab, i) return lab.peek(i, 0x9A, "i8") end
function H.st(lab, i) return lab.peek(i, 0x158, "u32") end
function H.res(lab, ok, msg) lab.note(("RESULT %s %s"):format(ok and "WORKS" or "FAILS", msg or "")) end
_G.H = H
-- MAP: geo_flat
-- Jump read vs a low stab: dummy stabs LOW on t5 from gap 20; the mid-guarded player jumps toward 1-3 ticks before
-- (t2..t4) and its blade kills the stabber on tick 7-9. Jumping on t5 or later is too late for the quick kill.
return function(lab)
  local function go(j)
    lab.reset(); H.put(lab, 0, 1300, 1, true); H.put(lab, 1, 1320, -1, true)
    lab.run(22, "down", nil, { log = false })
    local dead, vd
    lab.run(30, function(t) return t == 5 and "down+attack" or "down" end, function(t) if t == j then return "jump+left" end if t > j then return "left" end end,
      { log = false, each = function(t) if lab.p(0).dead then dead = dead or t end; if lab.p(1).dead then vd = vd or t end end })
    return dead, vd
  end
  local d3, v3 = go(3)
  H.res(lab, d3 ~= nil and d3 <= 10 and not v3, ("jump on t3: stabber dead on %s, jumper dead %s"):format(tostring(d3), tostring(v3)))
end
