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
-- MAP=tools/cloud/test_arena. A dummy that holds up during the hop chain blocks hop 3+; relaunching with
-- right+jump+attack (punches at mid) kills it anyway at tick 135.
return function(lab)
  stand(lab, 700, 1, 728, -1)
  local dead
  lab.run(240, function(t) if t == 1 then return "down+right+jump+attack" end
      return (t % 2 == 1) and "right+jump+attack" or "right" end,
    function(t) if t > 10 then return "up" end end,
    { log = false, stop = function(t) if lab.p(1).dead then dead = t; return true end end })
  verdict(lab, "t10 hop lock vs up guard", dead and dead <= 140, ("victim died t%s (expected 135)"):format(tostring(dead)))
end
