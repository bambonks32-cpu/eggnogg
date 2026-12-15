-- MAP=tools/cloud/test_arena. A killing kick from behind slides the corpse about 41 px (a living victim slides 27).
return function(lab)
  stand(lab, 760, 1, 788, 1)
  lab.poke(1, 0x9A, "i8", 50)
  local x0 = lab.p(1).x
  lab.run(100, { { 1, 1, "attack" } }, nil, { log = false })
  local dx = lab.p(1).x - x0
  verdict(lab, "t09 corpse slide", lab.p(1).dead and dx > 35, ("corpse dx=%.1f"):format(dx))
end
