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
-- ENV=flat. Unarmed jump toward an armed mid-guard dummy 44 px away, air kick 14 ticks after the jump: 25 damage and the sword is knocked loose.
return function(lab)
  stand(lab, 700, 1, 744, -1, false, true)
  lab.run(80, { { 1, 1, "right+jump" }, { 1, 30, "right" }, { 15, 15, "attack" } }, nil, { log = false })
  local ok = not lab.p(1).sword and HP(lab, 1) == 75 and not lab.p(0).dead
  verdict(lab, "t08 air kick disarm", ok, ("dummy sword=%s hp=%d kicker dead=%s"):format(tostring(lab.p(1).sword), HP(lab, 1), tostring(lab.p(0).dead)))
end
