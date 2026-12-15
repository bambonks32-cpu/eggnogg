return function(lab)
  local ffi = require("ffi")
  local C = lab.include("common")
  local mct = ffi.cast("uint8_t*(__cdecl*)(float,float)", 0x434b30)
  local ps, pe = mct(1000, 280), mct(960, 280)
  lab.note(("tile solid=%d empty=%d ptrdiff=%d"):format(ps[0], pe[0], tonumber(ffi.cast("uintptr_t", ps) - ffi.cast("uintptr_t", pe))))
  for _, xy in ipairs({ {0,0},{10,280},{600,20},{600,300},{1000,64},{1000,63} }) do
    local p = mct(xy[1], xy[2]); lab.note(("tile at %d,%d = %s"):format(xy[1], xy[2], p == nil and "nil" or tostring(p[0])))
  end
  local sid = ps[0]
  pe[0] = sid
  lab.note("after poke solid(960,280)=" .. tostring(lab.solid(960,280)))
  lab.place(0, { x = 940, facing = 1, sword = false })
  lab.place(1, { x = 780, sword = false })
  local rec = C.trace(lab, 30, "right")
  C.dump(lab, rec, 1, 30, "poke1")
  lab.reset(); mct(960,280)[0]=2; lab.place(0,{x=940,facing=1,sword=false}); lab.place(1,{x=780,sword=false}); rec=C.trace(lab,30,"right"); C.dump(lab, rec, 8, 22, "poke2")
  lab.reset()
  lab.note("after reset solid(960,280)=" .. tostring(lab.solid(960,280)) .. " tile=" .. mct(960,280)[0])
  pe[0] = 0
end
