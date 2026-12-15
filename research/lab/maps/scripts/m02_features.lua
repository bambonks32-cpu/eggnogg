-- m02: map.lua running under simulate_ticks, targets, spring, door entity, exit lock.
return { settle_ticks = 30, run = function(lab)
  local C = lab.include("common")
  local K = { "loaded", "tick", "np", "targets", "target_x", "target_y", "target_kind", "target_tick",
    "springs", "spring_tick", "door_open", "exit_opened", "locked1", "p1x", "p1y", "p1rm", "p1in", "p2x", "p2y", "cmd", "cmd_result" }
  local st = C.state(lab.base)
  lab.note("base state: " .. C.fmt_state(st))
  -- 1. map.tick advances with simulate_ticks
  lab.reset()
  lab.run(10, nil, nil, { log = false })
  st = C.state()
  lab.note(("after 10 simulated ticks: tick=%s (base %s)"):format(tostring(st.tick), tostring(C.state(lab.base).tick)))
  -- input mirror: p1 holds right+jump -> map.state.p1in
  lab.run(1, "right+attack", "left+up", { log = false })
  st = C.state()
  lab.note(("input mirror: p1in=%s (exp 5) p2in=%s (exp 40)"):format(tostring(st.p1in), tostring(st.p2in)))

  -- 2. target: a sword flying into target cell (18,11) -> centre 296,184
  lab.reset()
  lab.section("target")
  local s = lab.spawn_sword(250, 184, 3, 0, 1)
  lab.run(30, nil, nil, { log = false, things = false, each = function(t)
    local v = C.state()
    if v.targets and not lab._tt then lab._tt = t lab.note(("target fired tick %d: %s"):format(t, C.fmt_state(v, K))) end
  end })
  lab._tt = nil
  st = C.state()
  lab.note("after sword: " .. C.fmt_state(st, K))
  -- does the tile sprite change show in room_tiles / room_tile?
  local rt = mod.game.room_tile(18, 11)
  local rt1 = mod.game.room_tile(19, 12)
  local function dump(t) local l = {} for k, v in pairs(t or {}) do l[#l+1] = k .. "=" .. tostring(v) end table.sort(l) return table.concat(l, " ") end
  lab.note("room_tile(18,11): " .. dump(rt))
  lab.note("room_tile(19,12): " .. dump(rt1))
  lab.show(2)
  lab.place(0, { x = 300 }) lab.place(1, { x = 330 })
  lab.show(40)
  lab.shot("m02_target_hit")

  -- 3. a player walking through the target (sensor is swords only)
  lab.reset()
  lab.place(0, { x = 296, y = 190, vx = 0, vy = 0 })
  lab.run(20, nil, nil, { log = false })
  lab.note("player through target: targets=" .. tostring(C.state().targets))

  -- 4. spring: player walks onto spring cell (12,17) from x=150
  lab.reset()
  lab.section("spring")
  lab.place(1, { x = 700 })
  local top = 999
  lab.run(80, "right", nil, { log = true, stop = function(t) local p = lab.p(0) if p.y < top then top = p.y end return p.x > 230 end })
  st = C.state()
  lab.note(("spring: springs=%s spring_tick=%s min y=%.2f (floor 271.85)"):format(tostring(st.springs), tostring(st.spring_tick), top))

  -- 5. door entity: walk right from x=380 into x=416
  lab.reset()
  lab.section("door")
  lab.place(0, { x = 380 })
  lab.run(60, "right", nil, { log = false })
  lab.note(("door closed: p0 x after walking right 60 ticks = %.2f"):format(lab.p(0).x))
  lab.reset()
  lab.spawn_sword(250, 184, 3, 0, 1)
  lab.run(20, nil, nil, { log = false })
  lab.place(0, { x = 380 })
  lab.run(60, "right", nil, { log = false })
  lab.note(("door after 1 target: p0 x = %.2f door_open=%s"):format(lab.p(0).x, tostring(C.state().door_open)))

  -- 6. exit lock: p0 in chamber C at the right edge door rows 13-16 (y < 272 floor row 17)
  lab.reset()
  lab.section("exit")
  lab.place(0, { x = 1480 })
  lab.place(1, { x = 1200 })
  lab.run(80, "right", nil, { log = false })
  local p = lab.p(0)
  lab.note(("exit locked: p0 x=%.2f y=%.2f room=%d active=%d locked1=%s"):format(p.x, p.y, p.room, lab.active_room(), tostring(C.state().locked1)))
  lab.reset()
  lab.spawn_sword(250, 184, 3, 0, 1)
  lab.spawn_sword(282, 184, 3, 0, 1)
  lab.run(20, nil, nil, { log = false })
  lab.note("two swords: " .. C.fmt_state(C.state(), { "targets", "exit_opened", "locked1" }))
  lab.place(0, { x = 1480 })
  lab.place(1, { x = 1200 })
  lab.run(80, "right", nil, { log = false, events = true })
  p = lab.p(0)
  lab.note(("exit unlocked: p0 x=%.2f y=%.2f room=%d active=%d"):format(p.x, p.y, p.room, lab.active_room()))
  lab.show(30, "right")
  lab.shot("m02_small_room")
end }
