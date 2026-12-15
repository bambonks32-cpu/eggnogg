-- MAP=maps/hzD. Stand on a lit mine, jump 11 ticks before the blast (lighting+33), no direction: apex >= 47 px.
return function(lab)
  local C = lab.include("common")
  lab.reset() C.park(lab, 1) C.set(22, 9, C.SOLID) C.set(24, 9, C.SOLID)
  lab.place(0, { x = 700, facing = 1, sword = false }) lab.run(20, nil, nil, { log = false, each = function() lab.poke(1, 0x0D, "i8", 120) end })
  C.trigger(856, 150) lab.place(0, { x = 856, y = C.FL, vx = 0, vy = 0, facing = 1 })
  local miny = 999
  lab.run(80, { { 34, 34, "jump" } }, nil, { log = false, each = function() lab.poke(1, 0x0D, "i8", 120) if lab.p(0).y < miny then miny = lab.p(0).y end end })
  local h = C.FL - miny
  lab.note(("t01 mine high jump: apex %.1f px, alive %s -> %s"):format(h, tostring(not lab.p(0).dead), (h >= 47 and not lab.p(0).dead) and "WORKS" or "FAILS"))
end
