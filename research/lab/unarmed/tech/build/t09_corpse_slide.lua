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
-- MAP=tools/cloud/test_arena. A killing kick from behind slides the corpse about 41 px (a living victim slides 27).
return function(lab)
  stand(lab, 760, 1, 788, 1)
  lab.poke(1, 0x9A, "i8", 50)
  local x0 = lab.p(1).x
  lab.run(100, { { 1, 1, "attack" } }, nil, { log = false })
  local dx = lab.p(1).x - x0
  verdict(lab, "t09 corpse slide", lab.p(1).dead and dx > 35, ("corpse dx=%.1f"):format(dx))
end
