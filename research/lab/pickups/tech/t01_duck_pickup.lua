-- ENV=flat: duck pickup on the duck's first tick
return function(lab)
  local C = lab.include("common"); C.reset(lab)
  lab.place(0, { x = 760, sword = false, facing = 1 }); lab.place(1, { x = 1030, sword = true }); C.q(lab, 12)
  C.lying(lab, 768)
  lab.run(2, { { 1, 2, "down" }, { 1, 1, "jump" } }, nil, { log = false })
  lab.note((lab.p(0).sword and "WORKS" or "FAILS") .. " t01_duck_pickup: armed on the press tick")
end
