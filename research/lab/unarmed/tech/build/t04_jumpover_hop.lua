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
-- MAP=tools/cloud/test_arena. Jump over a dummy 28 px away, then hop-kick its back twice: kill in about 65 ticks,
-- whatever guard it holds (here it holds up the whole time).
return function(lab)
  stand(lab, 760, 1, 788, -1)
  local phase, dead = 0, nil
  lab.run(140, function(t)
    local p = lab.p(0)
    local tw = (lab.p(1).x >= p.x) and "right" or "left"
    if t == 1 then return "right+jump" end
    if phase == 0 then if t > 3 and p.grounded then phase = 1 else return "right" end end
    return (t % 2 == 0) and ("down+" .. tw .. "+jump+attack") or ("down+" .. tw)
  end, "up", { log = false, stop = function(t) if lab.p(1).dead then dead = t; return true end end })
  verdict(lab, "t04 jump-over hop", dead and dead <= 70, ("victim died t%s (search found 65)"):format(tostring(dead)))
end
