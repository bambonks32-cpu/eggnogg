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
-- ENV=pits. Walk into a passive dummy 20 px from the pit edge and push it off; release when it leaves the floor.
return function(lab)
  stand(lab, 847, 1, 860, -1)
  local rel
  lab.run(140, function(t) local q = lab.p(1); if q.dead or not q.grounded then rel = rel or t; return nil end
    if rel then return nil end return "right" end, nil, { log = false })
  local p1, p0 = lab.p(1), lab.p(0)
  verdict(lab, "t02 push off", p1.dead and not p0.dead, ("released t%s victim dead=%s attacker dead=%s"):format(tostring(rel), tostring(p1.dead), tostring(p0.dead)))
end
