-- MAP=maps/hzG. Running across floor spikes is safe; jumping in place on them kills.
return function(lab)
  local C = lab.include("common")
  lab.reset() lab.place(1, { x = 560, facing = 1 }) lab.place(0, { x = 820, facing = 1, sword = false }) lab.run(10, nil, nil, { log = false })
  lab.run(70, "right", nil, { log = false })
  local a = not lab.p(0).dead and lab.p(0).x > 960
  lab.reset() lab.place(1, { x = 560, facing = 1 }) lab.place(0, { x = 900, facing = 1, sword = false }) lab.run(10, nil, nil, { log = false })
  lab.run(60, { { 1, 1, "jump" } }, nil, { log = false })
  local b = lab.p(0).dead
  lab.note(("t06 spikes: run across alive=%s, jump in place dead=%s -> %s"):format(tostring(a), tostring(b), (a and b) and "WORKS" or "FAILS"))
end
