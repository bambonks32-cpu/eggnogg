-- Spike ball (K): rest, kill radius, pushes, swords, mines, room re-entry; lit mine and room change. ENV=hazards
return function(lab)
  local C = lab.include("common")
  local FL = 143.85
  local function ball() return C.thing(lab, 3) end
  local function setball(x, y, vx, vy)
    local b = ball()
    lab.poke(b.ptr, 0x24, "f32", x) lab.poke(b.ptr, 0x28, "f32", y)
    lab.poke(b.ptr, 0x2C, "f32", x) lab.poke(b.ptr, 0x30, "f32", y)
    lab.poke(b.ptr, 0x34, "f32", vx or 0) lab.poke(b.ptr, 0x38, "f32", vy or 0)
  end
  lab.reset()
  local b = ball()
  lab.note(("ball at start: %.2f,%.2f v %.3f,%.3f state=%d sprite=%d radius(0x6c)=%.2f pushflag(0x12)=%d"):format(b.x, b.y, b.vx, b.vy, b.state, b.sprite, lab.peek(b.ptr, 0x6C, "f32"), lab.peek(b.ptr, 0x12, "u8")))
  lab.run(200, nil, nil, { log = false })
  b = ball()
  lab.note(("ball after 200 idle ticks: %.2f,%.2f v %.3f,%.3f"):format(b.x, b.y, b.vx, b.vy))
  local BX, BY = b.x, b.y
  local base = lab.save()
  -- kill radius: player standing at dx (feet on floor), and airborne at (dx, dy)
  lab.section("kill radius")
  local function kr(dx, h, inv)
    lab.load(base)
    lab.place(1, { x = 700 })
    lab.place(0, { x = BX + dx, y = FL - h, vx = 0, vy = 0, facing = -1 })
    if inv then lab.poke(0, 0x7C, "i32", 15) end
    lab.run(1, nil, nil, { log = false })
    local p = lab.p(0)
    if p.dead then return "K" end
    local q = ball()
    if math.abs(q.vx) > 0.01 or math.abs(p.vx) > 0.01 then return ("p%.1f"):format(p.vx) end
    return "."
  end
  lab.table("standing/airborne player at (dx, h) from the ball (ball y=" .. ("%.2f"):format(BY) .. ")", lab.range(0, 24, 2), lab.range(-14, 14, 1), function(h, dx) return kr(dx, h) end, { corner = "h\\dx" })
  lab.table("same with invulnerability (p = pushed, value = player vx)", lab.range(0, 16, 4), lab.range(-12, 12, 2), function(h, dx) return kr(dx, h, true) end, { corner = "h\\dx" })
  -- walking into it
  lab.section("walk into ball")
  for _, inv in ipairs({ false, true }) do
    lab.load(base)
    lab.place(1, { x = 700 })
    lab.place(0, { x = BX - 30, facing = 1 })
    if inv then lab.poke(0, 0x7C, "i32", 40) end
    local rows = {}
    lab.run(40, "right", nil, { log = false, each = function(t)
      local p, q = lab.p(0), ball()
      if t % 3 == 0 or p.dead then rows[#rows + 1] = ("t%d p%.1f%s ball %.1f v%.2f"):format(t, p.x, p.dead and "D" or "", q and q.x or -1, q and q.vx or 0) end
    end })
    lab.note((inv and "invulnerable 40: " or "normal: ") .. table.concat(rows, " | "))
  end
  -- swords vs ball
  lab.section("sword into ball")
  for _, v in ipairs({ { 3, 0 }, { 4, -1 }, { 1, 0 } }) do
    lab.load(base)
    lab.place(0, { x = 760 }) lab.place(1, { x = 700 })
    local s = lab.spawn_sword(BX - 30, BY - 2, v[1], v[2], 0) lab.poke(s, 0x89, "u8", 0)
    local rows = {}
    lab.run(30, nil, nil, { log = false, each = function(t)
      local q = ball() local sw for _, th in ipairs(lab.things()) do if th.ptr == s and th.type == 2 then sw = th end end
      if t % 3 == 0 then rows[#rows + 1] = ("t%d sw %s ball %.1f,%.1f v%.2f"):format(t, sw and ("%.1f,%.1f v%.2f"):format(sw.x, sw.y, sw.vx) or "gone", q.x, q.y, q.vx) end
    end })
    lab.note(("sword v=(%g,%g): %s"):format(v[1], v[2], table.concat(rows, " | ")))
  end
  -- ball dropped onto a mine (mine at 584): does it light it?
  lab.section("ball onto mine")
  for _, h in ipairs({ 1, 4, 16, 40 }) do
    lab.load(base)
    lab.place(0, { x = 760 }) lab.place(1, { x = 800 })
    setball(584, BY - h, 0, 0)
    local lit
    local rows = {}
    lab.run(120, nil, nil, { log = false, each = function(t) if not lit and C.thing(lab, 4) then lit = t end
      local q = ball() if q and t % 10 == 0 then rows[#rows + 1] = ("%.1f,%.2f"):format(q.x, q.y) end end })
    local q = ball()
    lab.note(("ball dropped from %d px onto mine: lit=%s ; path %s"):format(h, tostring(lit), table.concat(rows, " ")))
  end
  lab.load(base)
  lab.place(0, { x = 760 }) lab.place(1, { x = 800 })
  setball(560, BY, 2, 0)
  local lit lab.run(60, nil, nil, { log = false, each = function(t) if not lit and C.thing(lab, 4) then lit = t end end })
  lab.note("ball rolling over mine at vx=2: lit=" .. tostring(lit) .. (" ball x=%.1f"):format(ball().x))
  -- blast moves the ball
  lab.section("blast vs ball")
  for _, dx in ipairs({ 0, 10, 20, 28, 34 }) do
    lab.load(base)
    lab.place(0, { x = 760 }) lab.place(1, { x = 800 })
    setball(584 + dx, BY, 0, 0)
    C.trigger(584, 150)
    lab.run(44, nil, nil, { log = false })
    local q0 = ball()
    lab.run(1, nil, nil, { log = false })
    local q = ball()
    lab.run(60, nil, nil, { log = false })
    local q2 = ball()
    lab.note(("ball at dx=%d: before %.1f,%.1f  after blast v=(%.2f,%.2f)  60 ticks later %s"):format(dx, q0.x, q0.y, q.vx, q.vy, q2 and ("%.1f,%.1f"):format(q2.x, q2.y) or "gone"))
  end
  -- room re-entry: make p0 leader, walk left out of the room and back
  lab.section("room re-entry")
  lab.load(base)
  lab.place(1, { x = 980, facing = -1 })
  lab.place(0, { x = 700, facing = -1 })
  lab.run(2, nil, nil, { log = false })
  lab.kill(1)
  lab.run(2, nil, nil, { log = false })
  setball(900, BY, 0, 0)         -- move the ball off its spawn
  C.trigger(584, 150)            -- light the mine
  lab.note(("leader=%s room=%d ball %.1f fuse=%s"):format(tostring(lab.leader()), lab.active_room(), ball().x, tostring(C.thing(lab, 4) ~= nil)))
  lab.place(0, { x = 540, facing = -1 })
  lab.run(30, "left", nil, { log = false, events = true, globals = false })
  lab.note(("after leaving: room=%d ball=%s fuse=%s p0 x=%.1f"):format(lab.active_room(), tostring(ball() ~= nil), tostring(C.thing(lab, 4) ~= nil), lab.p(0).x))
  lab.run(60, "right", nil, { log = false, events = true })
  local q = ball()
  lab.note(("after return: room=%d ball=%s fuse=%s p0 x=%.1f"):format(lab.active_room(), q and ("%.1f,%.1f"):format(q.x, q.y) or "none", tostring(C.thing(lab, 4) ~= nil), lab.p(0).x))
  -- is the mine still usable? drop a sword on it and see
  local s = lab.spawn_sword(584, 130, 0, 1, 0) lab.poke(s, 0x89, "u8", 0)
  local lit2 lab.run(60, nil, nil, { log = false, each = function(t) if not lit2 and C.thing(lab, 4) then lit2 = t end end })
  lab.note("mine after room change, sword dropped on it: lit=" .. tostring(lit2))
end
