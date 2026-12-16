-- ENV=flat: an unarmed player slides into an enemy neutral throw from 200 px and takes it
return function(lab)
  local C = lab.include("common"); C.reset(lab)
  lab.place(0, { x = 640, sword = false, facing = 1 }); lab.place(1, { x = 840, sword = true, facing = -1 }); C.q(lab, 8)
  local got, dead
  lab.run(120, { { 1, 120, "right" }, { 20, 120, "down" }, { 20, 20, "jump" } }, { { 1, 16, "left" }, { 2, 18, "attack" } },
    { log = false, each = function(t, lab) if lab.p(0).sword and not got then got = t end; if lab.p(0).dead then dead = dead or t end end })
  lab.note(((got and not dead) and "WORKS" or "FAILS") .. (" t04_slide_catch: armed t%s, dead %s"):format(tostring(got), tostring(dead)))
end
