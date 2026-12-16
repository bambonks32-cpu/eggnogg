-- shared demo helper (prepended to every demo by run_all.sh)
local H = {}
function H.surface(lab, x) local y = 143; while y > 34 and lab.solid(x, y) do y = y - 1 end; return y end
function H.put(lab, i, x, f, sw) lab.place(i, { x = x, from_y = H.surface(lab, x) - 1, facing = f, sword = sw }) end
function H.hp(lab, i) return lab.peek(i, 0x9A, "i8") end
function H.st(lab, i) return lab.peek(i, 0x158, "u32") end
function H.res(lab, ok, msg) lab.note(("RESULT %s %s"):format(ok and "WORKS" or "FAILS", msg or "")) end
_G.H = H
-- MAP: geo_up1
-- Step-down stab: from the edge of a 1-tile step a low stab carries you off the edge and kills a standing
-- player below at gap 30; the same stab from below never reaches the upper player.
return function(lab)
  lab.reset()
  H.put(lab, 0, 1400, -1, true)          -- p0 on the step (top y 128), 8 px from the edge at x 1392, facing left
  H.put(lab, 1, 1370, 1, false)          -- p1 unarmed on the floor below, gap 30
  lab.run(22, "down", nil, { log = false })
  local dead
  lab.run(40, { { 1, 40, "down" }, { 1, 1, "attack" } }, nil, { log = false, each = function(t) if lab.p(1).dead and not dead then dead = t end end })
  -- reverse: lower player stabs up at the upper one
  lab.reset()
  H.put(lab, 0, 1370, 1, true); H.put(lab, 1, 1400, -1, false)
  lab.run(22, nil, nil, { log = false })
  local dead2
  for _, aim in ipairs({ "up", "", "down" }) do
    lab.reset(); H.put(lab, 0, 1370, 1, true); H.put(lab, 1, 1400, -1, false)
    lab.run(22, aim ~= "" and aim or nil, nil, { log = false })
    lab.run(40, function(t) return t == 1 and ((aim ~= "" and aim .. "+" or "") .. "attack") or (aim ~= "" and aim or nil) end, nil, { log = false, each = function() if lab.p(1).dead then dead2 = true end end })
  end
  H.res(lab, dead ~= nil and not dead2, ("upper low stab kills on tick %s; lower stabs kill: %s"):format(tostring(dead), tostring(dead2)))
end
