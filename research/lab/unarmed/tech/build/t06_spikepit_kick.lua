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
-- MAP=<scratch>/lab/unarmed/maps/uhzA. Kick a dummy standing 20 px right of the 16 px deep spike pit (edge x=672) onto the spikes.
return function(lab)
  stand(lab, 720, -1, 692, 1)
  lab.run(80, { { 1, 80, "up" }, { 4, 4, "up+attack" } }, nil, { log = false })
  local p1, p0 = lab.p(1), lab.p(0)
  verdict(lab, "t06 spike pit kick", p1.dead and not p0.dead, ("victim dead=%s x=%.1f y=%.1f"):format(tostring(p1.dead), p1.x, p1.y))
end
