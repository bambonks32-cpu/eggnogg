-- MAP=maps/hzD. Probes: start positions, blast tick vs trigger, runtime water/pit/mine erase, reset restores tiles?
return function(lab)
  local C = lab.include("common")
  local function frz() lab.poke(1, 0x0D, "i8", 120) end
  lab.section("start")
  local p0, p1 = lab.p(0), lab.p(1)
  lab.note(("p0 %.2f,%.2f p1 %.2f,%.2f room %d"):format(p0.x, p0.y, p1.x, p1.y, lab.active_room()))
  lab.section("blast tick after C.trigger")
  lab.reset() C.park(lab, 1) lab.place(0, { x = 600 }) lab.run(20, nil, nil, { log = false, each = frz })
  C.trigger(856, 150)
  local f = C.thing(lab, 4)
  lab.note("fuse right after trigger: " .. tostring(f and C.fuse(lab, f.ptr)))
  local gone
  lab.run(60, nil, nil, { log = false, each = function(t) frz() if not gone and not C.thing(lab, 4) then gone = t end end })
  lab.note("fuse thing gone on run tick " .. tostring(gone))
  -- player standing at dx=26 to see the push tick
  lab.reset() C.park(lab, 1) lab.place(0, { x = 856 + 26 }) lab.run(20, nil, nil, { log = false, each = frz })
  C.trigger(856, 150)
  local pt
  lab.run(60, nil, nil, { log = false, each = function(t) frz() if not pt and math.abs(lab.p(0).vx) > 0.5 then pt = t end end })
  lab.note("push seen on run tick " .. tostring(pt) .. " (trigger before tick 1)")
  lab.section("runtime water")
  for _, id in ipairs({ 0x0f, 0x0e }) do
    lab.reset() C.park(lab, 1)
    C.set(5, 9, id)
    lab.place(0, { x = C.tx(5) - 30, facing = 1 }) lab.run(10, nil, nil, { log = false, each = frz })
    local died
    lab.run(60, "right", nil, { log = false, each = function(t) frz() if not died and lab.p(0).dead then died = t end end })
    lab.note(("water id %x at col5: walked in -> died=%s x=%.1f y=%.1f"):format(id, tostring(died), lab.p(0).x, lab.p(0).y))
  end
  lab.reset()
  lab.note("after reset: solid(col5 row9)=" .. tostring(lab.solid(C.tx(5) + 8, 150)))
  lab.section("runtime pit")
  lab.reset() C.park(lab, 1)
  C.box(5, 9, 7, 11, C.EMPTY)
  lab.place(0, { x = C.tx(5) - 30, facing = 1 }) lab.run(10, nil, nil, { log = false, each = frz })
  local died
  lab.run(100, "right", nil, { log = false, each = function(t) frz() if not died and lab.p(0).dead then died = t end end })
  lab.note(("pit: died=%s y=%.1f"):format(tostring(died), lab.p(0).y))
  lab.section("erase mine col 22")
  lab.reset() C.park(lab, 1)
  C.set(22, 9, C.SOLID)
  lab.place(0, { x = C.tx(22) + 8 }) lab.run(60, nil, nil, { log = false, each = frz })
  lab.note("erased mine: fuse thing=" .. tostring(C.thing(lab, 4) ~= nil) .. " dead=" .. tostring(lab.p(0).dead))
  lab.reset() C.park(lab, 1)
  lab.place(0, { x = C.tx(22) + 8 }) lab.run(5, nil, nil, { log = false, each = frz })
  lab.note("after reset mine col22 lit by standing: " .. tostring(C.thing(lab, 4) ~= nil))
  lab.note("state name test: " .. C.sn(lab, 0))
end
