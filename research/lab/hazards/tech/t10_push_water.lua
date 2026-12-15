-- MAP=maps/hzD. Dummy 26 px right of the mine centre, water from x 896: the blast push drowns it.
return function(lab)
  local C = lab.include("common")
  lab.reset() C.set(22, 9, C.SOLID) C.set(24, 9, C.SOLID) C.box(23, 9, 26, 9, C.WATER)
  lab.place(0, { x = 600, facing = 1, sword = false }) lab.place(1, { x = 882, facing = -1, sword = false }) lab.run(10, nil, nil, { log = false })
  C.trigger(856, 150) lab.run(80, nil, nil, { log = false })
  lab.note(("t10 push into water: dummy dead=%s -> %s"):format(tostring(lab.p(1).dead), lab.p(1).dead and "WORKS" or "FAILS"))
end
