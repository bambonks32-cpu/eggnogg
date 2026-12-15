-- shared helpers for the thrown-sword demos
local K = {}
function K.clear(lab) for _, t in ipairs(lab.things()) do if t.type == 2 then lab.poke(t.ptr, 0, "u8", 0) end end end
-- thrower p0 at x0 facing right, p1 at x1 facing left (armed1 = p1 armed)
function K.setup(lab, x0, x1, armed1, armed0)
  lab.reset()
  lab.place(0, { x = x0, facing = 1, sword = armed0 ~= false })
  lab.place(1, { x = x1, facing = -1, sword = armed1 == true })
  K.clear(lab); lab.run(10, nil, nil, { log = false })
end
-- standing throw pressed on tick P, aim = nil | "up"/"down" held for n last wind-up ticks (n=15: whole wind-up)
function K.throw(P, aim, n)
  local s = { {P - 1, P + 14, "right"}, {P, P + 19, "attack"} }
  if aim then n = n or 15; s[#s + 1] = { P + 15 - n, P + 14, aim } end
  return s
end
-- jump on tick 1, attack on jump tick j
function K.jthrow(j, aim, n)
  local s = { {1, 1, "jump"}, {j, j + 19, "attack"} }
  if aim then n = n or 15; s[#s + 1] = { j + 15 - n, j + 14, aim } end
  return s
end
function K.report(lab, name, ok, detail)
  lab.note(string.format("%s %s: %s", ok and "PASS" or "FAIL", name, detail or ""))
  return ok
end
-- run until p1 dies or n ticks; returns death tick of p1, p0
function K.go(lab, n, in0, in1)
  local d0, d1
  lab.run(n, in0, in1, { log = false, each = function(t)
    if lab.p(1).dead and not d1 then d1 = t end
    if lab.p(0).dead and not d0 then d0 = t end
  end })
  return d1, d0
end
return K
