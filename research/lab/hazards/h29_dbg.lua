return function(lab)
  local C = lab.include("common")
  local function frz() lab.poke(1, 0x0D, "i8", 120) end
  for _, v in ipairs({ { "park", 820 }, { "park", 790 }, { "park", 860 }, { "p1far", 820 }, { "parknoerase", 820 } }) do
    lab.reset()
    if v[1] ~= "p1far" then C.park(lab, 1) else lab.place(1, { x = 1040, facing = -1 }) end
    if v[1] ~= "parknoerase" then for _, m in ipairs({3, 9, 23, 29}) do C.set(m, 9, C.SOLID) end end
    lab.place(0, { x = v[2], facing = -1, sword = false, from_y = 120 }) lab.run(20, nil, nil, { log = false, each = frz })
    local d
    lab.run(100, "left", nil, { log = false, each = function(t) if v[1] ~= "p1far" then frz() end if not d and lab.p(0).dead then d = ("%d at x %.1f"):format(t, lab.p(0).x) end end })
    lab.note(("%s start %d: died %s; p0 hp field 0x9A=%d"):format(v[1], v[2], tostring(d), lab.peek(0, 0x9A, "i8")))
  end
end
