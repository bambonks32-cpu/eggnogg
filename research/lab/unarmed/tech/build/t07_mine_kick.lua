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
-- MAP=<scratch>/lab/unarmed/maps/uhzB. Kick a passive dummy 10 px left of a mine (tile 832..848) across it: it lights the
-- mine while stunned and is still within the blast 44 ticks later. The kicker (24+ px away) survives.
return function(lab)
  stand(lab, 794, 1, 822, -1)
  local lit
  lab.run(120, { { 1, 120, "up" }, { 4, 4, "up+attack" } }, nil, { log = false, each = function(t)
    for _, th in ipairs(lab.things()) do if th.type == 4 then lit = lit or t end end end })
  local p1, p0 = lab.p(1), lab.p(0)
  verdict(lab, "t07 mine kick", p1.dead and not p0.dead and lit ~= nil, ("mine lit t%s victim dead=%s attacker dead=%s"):format(tostring(lit), tostring(p1.dead), tostring(p0.dead)))
end
