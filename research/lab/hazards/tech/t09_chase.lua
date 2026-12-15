-- MAP=maps/hzD. You run over the mine from 700; an unarmed dummy 100 px behind runs after you and dies in the blast.
return function(lab)
  local C = lab.include("common")
  lab.reset() C.set(22, 9, C.SOLID) C.set(24, 9, C.SOLID)
  lab.place(0, { x = 700, facing = 1, sword = false }) lab.place(1, { x = 600, facing = 1, sword = false }) lab.run(1, nil, nil, { log = false })
  lab.run(140, "right", "right", { log = false })
  lab.note(("t09 mine chase: dummy dead=%s you dead=%s -> %s"):format(tostring(lab.p(1).dead), tostring(lab.p(0).dead), (lab.p(1).dead and not lab.p(0).dead) and "WORKS" or "FAILS"))
end
