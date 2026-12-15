return function(lab)
  local C = lab.include("common")
  local F = C.F
  for k = 1, 4 do
    lab.reset()
    lab.place(0, { x = 760, sword = false }); C.park(lab, 1, 1000, true)
    local b = C.spawn(lab, 765, 135, 0, 0, 0)
    lab.section("rep " .. k .. " slot " .. ((b - 0x542080) / 0x15C))
    lab.run(60, nil, nil, { log = false, events = true })
    lab.note("p0 " .. C.pstr(lab.p(0)) .. " sw " .. C.dump(lab, b))
  end
end
