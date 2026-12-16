-- ENV=flat: unarmed punch disarms an idle armed opponent at 22 px; the attacker jumps 20 ticks later and catches the sword
return function(lab)
  local C = lab.include("common"); C.reset(lab)
  lab.place(0, { x = 760, sword = false, facing = 1 }); lab.place(1, { x = 782, sword = true, facing = -1 }); C.q(lab, 12)
  local got
  lab.run(100, { { 1, 1, "attack" }, { 20, 20, "jump" } }, nil, { log = false, each = function(t, lab) if t > 5 and lab.p(0).sword and not got then got = t end end })
  lab.note(((got and not lab.p(1).sword) and "WORKS" or "FAILS") .. (" t10_disarm_steal: attacker armed t%s, victim armed %s"):format(tostring(got), tostring(lab.p(1).sword)))
end
