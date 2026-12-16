-- MAP=maps/rooms9: move a * sword with mod.game.apply_sword_snapshot, then duck-pick it there; arm/disarm through the API
return function(lab)
  local C = lab.include("common"); C.reset(lab)
  local s = mod.game.sword_snapshot()
  s.swords[1].x = 1300; s.swords[1].prev_x = 1300
  mod.game.apply_sword_snapshot(s)
  lab.run(5, nil, nil, { log = false })
  lab.place(0, { x = 1296, sword = false }); C.q(lab, 12)
  lab.run(3, { { 1, 3, "down" }, { 1, 1, "jump" } }, nil, { log = false })
  local a = lab.p(0).sword
  local s2 = mod.game.sword_snapshot(); s2.p1_has_sword = false; mod.game.apply_sword_snapshot(s2)
  lab.run(2, nil, nil, { log = false })
  local b = not lab.p(1).sword
  lab.note(((a and b) and "WORKS" or "FAILS") .. (" t08_api_move_sword: picked the moved sword %s, P1 disarmed by API %s"):format(tostring(a), tostring(b)))
end
