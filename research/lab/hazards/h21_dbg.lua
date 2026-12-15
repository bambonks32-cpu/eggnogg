return function(lab)
  local C = lab.include("common")
  local function frz() lab.poke(1, 0x0D, "i8", 120) end
  lab.reset() C.park(lab, 1) lab.place(0, { x = 856 + 26 }) lab.run(20, nil, nil, { log = false, each = frz })
  C.trigger(856, 150)
  lab.section("dbg")
  lab.run(50, nil, nil, { each = frz, things = true })
end
