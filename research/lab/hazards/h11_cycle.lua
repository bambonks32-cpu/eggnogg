-- Room cycle done properly; respawn falling onto spikes. ENV=hazards
return function(lab)
  local C = lab.include("common")
  local function ball() return C.thing(lab, 3) end
  local function bs() local b = ball() return b and ("%.1f,%.1f"):format(b.x, b.y) or "none" end
  lab.section("cycle")
  lab.reset()
  lab.place(0, { x = 980, facing = 1 }) lab.place(1, { x = 800, facing = -1 })
  lab.run(2, nil, nil, { log = false })
  lab.kill(1)
  lab.run(130, nil, nil, { log = false })
  lab.note(("p1 respawned: x=%.1f dead=%s leader=%s"):format(lab.p(1).x, tostring(lab.p(1).dead), tostring(lab.leader())))
  lab.place(1, { x = 780, facing = 1 }) lab.place(0, { x = 1000, facing = 1 }) lab.run(2, nil, nil, { log = false })
  local b = ball()
  lab.poke(b.ptr, 0x24, "f32", 960) lab.poke(b.ptr, 0x2C, "f32", 960)
  C.trigger(584, 150)
  local n = lab.run(80, "right", nil, { log = false, events = true, stop = function() return lab.active_room() == 2 end })
  lab.note(("room 2 entered after %d ticks; ball=%s; p1 x=%.1f dead=%s"):format(n, bs(), lab.p(1).x, tostring(lab.p(1).dead)))
  lab.run(40, nil, nil, { log = false, events = true })
  lab.kill(0)
  lab.run(2, nil, nil, { log = false })
  lab.note(("p0 killed: leader=%s p1 goal=%d p1 x=%.1f"):format(tostring(lab.leader()), lab.peek(1, 0x9C, "i8"), lab.p(1).x))
  n = lab.run(400, nil, "left", { log = false, events = true, stop = function() return lab.active_room() == 1 end })
  lab.note(("after %d ticks room=%d p1 x=%.1f ball=%s mine fuse=%s"):format(n, lab.active_room(), lab.p(1).x, bs(), tostring(C.thing(lab, 4) ~= nil)))
  lab.run(3, nil, nil, { log = false })
  lab.note("3 later ball=" .. bs())
  lab.section("respawn above spikes")
  for _, x0 in ipairs({ 600, 620, 636, 650 }) do
    lab.reset()
    lab.place(0, { x = x0 }) lab.place(1, { x = 820 }) lab.run(2, nil, nil, { log = false })
    lab.kill(1)
    local rx, died
    lab.run(160, nil, nil, { log = false, each = function(t)
      local p = lab.p(1)
      if not rx and not p.dead and t > 5 then rx = p.x end
      if rx and not died and p.dead then died = t end
    end })
    lab.note(("p0 at %d: p1 respawned at x=%s, then died=%s"):format(x0, tostring(rx), tostring(died)))
  end
end
