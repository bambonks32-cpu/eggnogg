-- ENV=flat. Pit recovery: walk off into a bottomless 3-wide pit, hold back toward the near wall and mash jump. XG-WAL-2
return function(lab)
  local ffi = require("ffi")
  local set_tile = ffi.cast("void (__cdecl *)(int, int, int)", 0x434B00)
  lab.reset()
  for c = 33 + 20, 33 + 22 do for r = 9, 11 do set_tile(c, r, 0x14) end end   -- empty tiles: pit x 848..896
  lab.place(1, { x = 1000, facing = -1, sword = false })
  lab.place(0, { x = 808, facing = 1, sword = false })
  local leave
  lab.run(200, function(t)
    local p = lab.p(0)
    if not leave and not p.grounded and t > 2 then leave = t end
    if not leave then return (t % 4 == 0) and "right" or nil end
    if t >= leave + 10 and (t - leave) % 2 == 0 then return "left+jump" end
    return "left" end, nil, { log = false, events = "quiet" })
  local dead, p = lab.find_event("p0", "st", 8), lab.p(0)
  lab.note(("pit_recovery: died=%s final x=%.1f -> %s"):format(tostring(dead and dead.t), p.x, (not dead and p.x < 848) and "WORKS" or "FAILED"))
end
