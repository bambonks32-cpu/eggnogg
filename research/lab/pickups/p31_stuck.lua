return function(lab)
  local C = lab.include("common")
  local F = C.F
  C.reset(lab)
  lab.place(0, { x = 600, sword = false, facing = 1 }); C.park(lab, 1, 1040, true)
  C.q(lab, 12)
  local S = lab.save()
  lab.section("trace drop 60")
  local a = C.spawn(lab, 760, 83.85, 0, 0, 0)
  for t = 1, 45 do C.q(lab, 1); if t > 25 then lab.note(F("t%d %s", t, C.dump(lab, a))) end end
  lab.section("drop height sweep")
  for h = 2, 100, 2 do
    lab.load(S)
    local a = C.spawn(lab, 760, 143.85 - h, 0, 0, 0)
    C.q(lab, 200)
    lab.note(F("drop from feet-%d: %s", h, C.dump(lab, a)))
  end
  lab.section("drop with prev pos untouched (lab.spawn_sword raw)")
  lab.load(S)
  local b = lab.spawn_sword(760, 83.85, 0, 0, 1)
  C.q(lab, 200)
  lab.note("raw spawn: " .. C.dump(lab, b))
end
