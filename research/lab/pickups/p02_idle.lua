-- does an idle unarmed player pick up a sword? when?
return function(lab)
  local C = lab.include("common")
  local F = C.F
  for _, dx in ipairs({ 0, 5, 8, 12, 14, 20 }) do
    lab.reset()
    lab.place(0, { x = 760, sword = false }); C.park(lab, 1, 1000, true)
    local b = C.spawn(lab, 760 + dx, 135, 0, 0, 0)
    lab.section("idle dx " .. dx)
    local got
    for t = 1, 120 do
      C.q(lab, 1)
      local p = lab.p(0)
      if p.sword and not got then
        got = t
        lab.note(F("dx %d armed at t%d, p0 %s", dx, t, C.pstr(p)))
      end
      if t <= 60 and (t % 1 == 0) and not got then
        local s = C.sread(lab, b)
      end
    end
    if not got then lab.note(F("dx %d never armed; sword %s p0 %s", dx, C.dump(lab, b), C.pstr(lab.p(0)))) end
  end
  -- trace for dx 5
  lab.reset()
  lab.place(0, { x = 760, sword = false }); C.park(lab, 1, 1000, true)
  local b = C.spawn(lab, 765, 135, 0, 0, 0)
  lab.section("trace dx5")
  for t = 1, 60 do
    C.q(lab, 1)
    lab.note(F("t%d p0 %s un=%d | sw %s", t, C.pstr(lab.p(0)), lab.peek(0, 0x11, "u8"), C.dump(lab, b)))
    if lab.p(0).sword then break end
  end
end
