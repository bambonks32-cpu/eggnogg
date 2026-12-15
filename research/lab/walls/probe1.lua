return function(lab)
  local C = lab.include("common")
  local sp = lab.spots
  lab.reset()
  local p0, p1 = C.S(lab, 0), C.S(lab, 1)
  lab.note(("base: leader=%s room=%s p0 %s | p1 %s"):format(tostring(lab.leader()), lab.active_room(), C.fmt(p0), C.fmt(p1)))
  -- A: walk into w6 from left, holding right, and observe touching
  C.setup(lab, 900)
  lab.section("walk into w6 left")
  local rec = C.trace(lab, 40, "right")
  C.dump(lab, rec, 1, 40, "walk")
  -- B: standing at wall, jump then hold toward, press jump at t=8
  C.setup(lab, 924)
  local rec = C.trace(lab, 70, { {1,1,"jump"}, {1,70,"right"}, {8,8,"jump"} })
  C.dump(lab, rec, 1, 70, "wj8")
  -- C: jump, hold toward wall, no second press: cling?
  C.setup(lab, 924)
  local rec = C.trace(lab, 120, { {1,1,"jump"}, {1,120,"right"} })
  C.dump(lab, rec, 1, 120, "cling")
end
