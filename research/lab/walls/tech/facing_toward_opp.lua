-- During an air attack after a wall jump the player can turn only toward the opponent (here parked to the LEFT).
-- Wall jump off a left wall (flying right), attack+left next tick: faces left. Off a right wall (flying left), attack+right:
-- stays facing left.
return function(lab) local L = lab.include("twlib")
  lab.reset(); L.box(14, 15, 3, 21); lab.place(0, { x = 786, facing = 1, sword = true }); L.park(lab, "L")
  lab.run(40, { {1, 1, "jump"}, {1, 40, "left"} }, nil, { log = false })
  lab.run(1, "jump", nil, { log = false }); lab.run(3, "attack+left", nil, { log = false }); local f1 = lab.p(0).facing
  lab.reset(); L.box(24, 25, 3, 21); lab.place(0, { x = 910, facing = -1, sword = true }); L.park(lab, "L")
  lab.run(40, { {1, 1, "jump"}, {1, 40, "right"} }, nil, { log = false })
  lab.run(1, "jump", nil, { log = false }); lab.run(3, "attack+right", nil, { log = false }); local f2 = lab.p(0).facing
  return L.ok(lab, "facing_toward_opp", f1 == -1 and f2 == -1, ("opponent left: attack+left -> %d, attack+right -> %d"):format(f1, f2)) end
