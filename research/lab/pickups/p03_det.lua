return function(lab)
  local C = lab.include("common")
  local F = C.F
  for k = 1, 2 do
    lab.reset()
    lab.place(0, { x = 760, sword = false }); C.park(lab, 1, 1000, true)
    local b = C.spawn(lab, 765, 135, 0, 0, 0)
    lab.section("variant " .. k)
    if k == 1 then lab.run(60, nil, nil, { log = false, events = true })
    else for t = 1, 60 do lab.run(1, nil, nil, { log = false, events = true }) end end
    lab.note("p0 " .. C.pstr(lab.p(0)) .. " sw " .. C.dump(lab, b))
  end
end
