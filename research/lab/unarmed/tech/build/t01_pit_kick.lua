-- shared preamble pasted at the top of each demo by run_all.sh (demos are also complete on their own with it)
local function HP(lab, i) return lab.peek(i, 0x9A, "i8") end
local function stand(lab, x0, f0, x1, f1, s0, s1)
  lab.reset()
  for k = 1, 2 do
    lab.place(0, { x = x0, facing = f0, sword = s0 or false }); lab.place(1, { x = x1, facing = f1, sword = s1 or false })
    lab.run(14, nil, nil, { log = false })
  end
end
local function verdict(lab, name, ok, detail) lab.note(("%s: %s %s"):format(name, detail, ok and "WORKS" or "FAILED")) end
-- ENV=pits. Kick an unarmed mid-guard dummy standing 20 px from the pit edge (x=880) into the pit (up-aimed kick).
return function(lab)
  stand(lab, 832, 1, 860, -1)
  lab.run(120, { { 1, 120, "up" }, { 4, 4, "up+attack" } }, nil, { log = false })
  local p1, p0 = lab.p(1), lab.p(0)
  verdict(lab, "t01 pit kick", p1.dead and p1.y > 180 and not p0.dead, ("victim dead=%s y=%.1f attacker dead=%s"):format(tostring(p1.dead), p1.y, tostring(p0.dead)))
end
