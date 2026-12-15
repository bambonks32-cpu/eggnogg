-- Mine fuse timeline and blast field (standing). ENV=hazards
return function(lab)
  local C = lab.include("common")
  local S = lab.spots
  lab.reset()
  lab.place(1, { x = 800, facing = -1 })
  lab.place(0, { x = S.hanging_spikes.below.x + 8, facing = 1 })
  lab.run(3, nil, nil, { log = false })
  lab.section("hanging jump rows")
  lab.run(40, { { 1, 1, "jump" } }, nil)

  -- fuse timeline: walk onto the mine
  lab.reset()
  lab.place(1, { x = 800, facing = -1 })
  lab.place(0, { x = S.mine.left.x, facing = 1 })
  lab.run(3, nil, nil, { log = false })
  lab.section("walk onto mine timeline")
  local spawn_t, last
  lab.run(80, { { 1, 30, "right" } }, nil, { log = true, events = true, each = function(t)
    local f = C.thing(lab, 4)
    if f then
      if not spawn_t then spawn_t = t lab.note(("fuse spawned t=%d at %.1f,%.1f fuse=%d p0x=%.2f"):format(t, f.x, f.y, C.fuse(lab, f.ptr), lab.p(0).x)) end
      last = t
      lab.note(("t=%d fuse=%d"):format(t, C.fuse(lab, f.ptr)))
    end
  end })
  lab.note(("fuse spawned %s, last seen %s"):format(tostring(spawn_t), tostring(last)))

  -- blast tick via direct trigger, p0 far away
  lab.reset()
  lab.place(1, { x = 800, facing = -1 })
  lab.place(0, { x = 700, facing = 1 })
  lab.run(3, nil, nil, { log = false })
  C.trigger(584, 150)
  local f = C.thing(lab, 4)
  lab.note("after direct trigger fuse thing: " .. (f and ("%.1f,%.1f fuse=%d"):format(f.x, f.y, C.fuse(lab, f.ptr)) or "none"))
  local tb = C.until_(lab, 100, nil, nil, function() return C.thing(lab, 4) == nil end)
  lab.note("fuse gone after ticks: " .. tostring(tb))

  -- save just before blast
  lab.reset()
  lab.place(1, { x = 1000, facing = -1 })
  lab.place(0, { x = 700, facing = 1 })
  lab.run(3, nil, nil, { log = false })
  C.trigger(584, 150)
  lab.run(tb - 1, nil, nil, { log = false })
  local pre = lab.save()
  lab.section("blast field standing")
  for dx = -40, 40, 1 do
    lab.load(pre)
    lab.place(0, { x = 584 + dx, facing = 1 })
    lab.run(1, nil, nil, { log = false })
    local p = lab.p(0)
    local vx, vy = p.vx, p.vy
    local r = C.track(lab, 0, 150, nil, nil)
    lab.note(("dx=%3d after: vx=%.3f vy=%.3f hp=%d dead=%s | apex y=%.1f at x=%.1f t=%d, end x=%.1f"):format(dx, vx, vy, C.hp(lab, 0), tostring(p.dead), r.miny, r.minyx, r.minyt or -1, r.x))
  end
end
