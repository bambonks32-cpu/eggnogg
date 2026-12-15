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
-- MAP=tools/cloud/test_arena. A kicked dummy buffers jump during its 27-tick stun: the jump fires on the exit tick hit+28.
return function(lab)
  stand(lab, 760, 1, 788, -1)
  local h, j
  lab.run(80, { { 1, 80, "up" }, { 4, 4, "up+attack" } }, function(t)
    if not h and HP(lab, 1) < 100 then h = t end
    if h and t == h + 20 then return "jump" end end,
    { log = false, each = function(t) if h and not j and lab.p(1).y < 143.5 then j = t end end })
  verdict(lab, "t05 stun exit jump", h and j and (j - h) == 28, ("hit t%s, jump leaves the floor t%s (hit+%s)"):format(tostring(h), tostring(j), tostring(h and j and j - h)))
end
