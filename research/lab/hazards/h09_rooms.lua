-- Head height under hanging spikes, room re-entry (ball, lit mine), credit/leader/score, double kill. ENV=hazards
return function(lab)
  local C = lab.include("common")
  local FL = 143.85
  local function ball() return C.thing(lab, 3) end
  lab.section("A: head height (rising into hanging spikes bottom y=112 at x=880)")
  local rows = {}
  for y = 112, 140, 1 do
    lab.reset() lab.place(1, { x = 760 })
    lab.place(0, { x = 880, y = y, vx = 0, vy = -1.0 })
    local died lab.run(3, nil, nil, { log = false, each = function(t) if not died and lab.p(0).dead then died = t end end })
    rows[#rows + 1] = ("%d:%s"):format(y, died and "K" or "ok")
  end
  lab.note("feet y with vy=-1: " .. table.concat(rows, " "))
  rows = {}
  for y = 112, 140, 1 do
    lab.reset() lab.place(1, { x = 760 })
    lab.place(0, { x = 880, y = y, vx = 0, vy = -1.0 })
    lab.run(1, "down", nil, { log = false })
    local died lab.run(3, "down", nil, { log = false, each = function(t) if not died and lab.p(0).dead then died = t end end })
    rows[#rows + 1] = ("%d:%s"):format(y, died and "K" or "ok")
  end
  lab.note("same holding down: " .. table.concat(rows, " "))
  -- normal ceiling for comparison (row 1 bottom y=32)
  rows = {}
  for y = 32, 60, 2 do
    lab.reset() lab.place(1, { x = 760 })
    lab.place(0, { x = 800, y = y, vx = 0, vy = -1.0 })
    lab.run(1, nil, nil, { log = false })
    rows[#rows + 1] = ("%d:%s"):format(y, (bit.band(lab.p(0).col, 2) ~= 0 or lab.p(0).vy > -0.9) and "bonk" or "-")
  end
  lab.note("plain ceiling contact (bottom y=32): " .. table.concat(rows, " "))

  lab.section("B: credit")
  local function credit(name, f, n)
    lab.reset()
    local s0, s1 = lab.scores()
    f()
    local d0, d1
    lab.run(n or 200, nil, nil, { log = false, events = "quiet", each = function(t)
      if not d0 and lab.p(0).dead then d0 = t end
      if not d1 and lab.p(1).dead then d1 = t end
    end })
    local e = lab.find_event("game", "leader")
    local r = lab.find_event("p0", "inv", 1)
    local s0b, s1b = lab.scores()
    local ev = {}
    for _, x in ipairs(lab.last_events) do if x.who == "game" or (x.who == "p0" and (x.what == "st" or x.what == "inv")) or (x.who == "p1" and (x.what == "st" or x.what == "inv")) then ev[#ev + 1] = ("t%d %s %s %s>%s"):format(x.t, x.who, x.what, tostring(x.from), tostring(x.to)) end end
    lab.note(("%-36s p0died=%s p1died=%s leader=%s scores %d:%d -> %d:%d | %s"):format(name, tostring(d0), tostring(d1), tostring(lab.leader()), s0, s1, s0b, s1b, table.concat(ev, ", ")))
  end
  credit("p0 on mine", function() lab.place(0, { x = 584 }) lab.place(1, { x = 800 }) end)
  credit("p1 on mine", function() lab.place(1, { x = 584 }) lab.place(0, { x = 800 }) end)
  credit("both in blast (p0 584, p1 600)", function() lab.place(0, { x = 584 }) lab.place(1, { x = 600 }) end)
  credit("both in blast (p1 584, p0 570)", function() lab.place(1, { x = 584 }) lab.place(0, { x = 570 }) end)
  credit("p0 lands on spikes", function() lab.place(0, { x = 712, y = 120, vx = 0, vy = 0 }) lab.place(1, { x = 800 }) end)
  credit("p0 walks into water", function() lab.place(0, { x = 905 }) lab.place(1, { x = 800 }) end, 200)
  lab.reset()
  -- respawned player vs mine: kill p1 far, wait for its respawn, then put it on a lit mine
  lab.section("C: respawn invulnerability vs hazards")
  lab.reset()
  lab.place(0, { x = 760 }) lab.place(1, { x = 820 }) lab.run(2, nil, nil, { log = false })
  lab.kill(1)
  local rt
  lab.run(300, nil, nil, { log = false, stop = function(t) if not lab.p(1).dead then rt = t return true end end })
  local p = lab.p(1)
  lab.note(("p1 respawned after %s ticks at %.1f,%.1f inv=%d frozen=%d"):format(tostring(rt), p.x, p.y, C.inv(lab, 1), lab.peek(1, 0x0D, "u8")))
  local resp = lab.save()
  for _, k in ipairs({ 0, 5, 10, 14, 15, 16, 20 }) do
    lab.load(resp)
    lab.run(k, nil, nil, { log = false })
    local inv = C.inv(lab, 1)
    lab.place(1, { x = 584 + 10, y = FL })
    -- blast now: light the mine 44 ticks earlier is not possible; poke a fuse at 1
    C.trigger(584, 150)
    local f = C.thing(lab, 4)
    lab.poke(f.ptr, 0x89, "i8", 1)
    lab.run(1, nil, nil, { log = false })
    lab.note(("blast %d ticks after respawn (inv before=%d): p1 dead=%s vx=%.2f"):format(k, inv, tostring(lab.p(1).dead), lab.p(1).vx))
  end
  for _, k in ipairs({ 0, 10, 14, 16 }) do
    lab.load(resp)
    lab.run(k, nil, nil, { log = false })
    local inv = C.inv(lab, 1)
    lab.place(1, { x = 712, y = FL - 16, vx = 0, vy = 0 })
    local died lab.run(20, nil, nil, { log = false, each = function(t) if not died and lab.p(1).dead then died = t end end })
    lab.note(("drop onto spikes %d ticks after respawn (inv=%d): died=%s"):format(k, inv, tostring(died)))
  end
  for _, k in ipairs({ 0, 10, 16 }) do
    lab.load(resp)
    lab.run(k, nil, nil, { log = false })
    local inv = C.inv(lab, 1)
    lab.place(1, { x = 1012, y = FL })
    local died lab.run(5, nil, nil, { log = false, each = function(t) if not died and lab.p(1).dead then died = t end end })
    lab.note(("stand on spike ball %d ticks after respawn (inv=%d): died=%s"):format(k, inv, tostring(died)))
  end
  for _, k in ipairs({ 0, 16 }) do
    lab.load(resp)
    lab.run(k, nil, nil, { log = false })
    lab.place(1, { x = 930, y = FL })
    local died lab.run(5, nil, nil, { log = false, each = function(t) if not died and lab.p(1).dead then died = t end end })
    lab.note(("step into water %d ticks after respawn: died=%s"):format(k, tostring(died)))
  end

  lab.section("D: room re-entry")
  lab.reset()
  lab.place(0, { x = 1030, facing = 1 }) lab.place(1, { x = 700, facing = -1 })
  lab.run(2, nil, nil, { log = false })
  lab.kill(1)
  lab.run(2, nil, nil, { log = false })
  local b = ball()
  lab.poke(b.ptr, 0x24, "f32", 960) lab.poke(b.ptr, 0x2C, "f32", 960)
  C.trigger(584, 150)
  lab.note(("p0 leader=%s goal=%d room=%d; ball moved to 960; mine lit"):format(tostring(lab.leader()), lab.peek(0, 0x9C, "i8"), lab.active_room()))
  lab.run(40, "right", nil, { log = false, events = true })
  lab.note(("after p0 runs right: room=%d p0 x=%.1f ball=%s fuse=%s"):format(lab.active_room(), lab.p(0).x, tostring(ball() ~= nil), tostring(C.thing(lab, 4) ~= nil)))
  lab.run(60, nil, nil, { log = false })
  lab.kill(0)
  lab.run(3, nil, nil, { log = false })
  lab.note(("p0 killed: leader=%s p1 x=%.1f dead=%s goal=%d"):format(tostring(lab.leader()), lab.p(1).x, tostring(lab.p(1).dead), lab.peek(1, 0x9C, "i8")))
  lab.run(200, nil, "left", { log = false, events = true, stop = function() return lab.active_room() == 1 and lab.p(1).x < 1000 end })
  lab.run(5, nil, nil, { log = false })
  b = ball()
  lab.note(("p1 back in room %d at x=%.1f: ball=%s fuse=%s"):format(lab.active_room(), lab.p(1).x, b and ("%.1f,%.1f"):format(b.x, b.y) or "none", tostring(C.thing(lab, 4) ~= nil)))
  local s = lab.spawn_sword(584, 130, 0, 1, 0) lab.poke(s, 0x89, "u8", 0)
  local lit lab.run(60, nil, nil, { log = false, each = function(t) if not lit and C.thing(lab, 4) then lit = t end end })
  lab.note("mine still works after the room cycle: lit=" .. tostring(lit))
  -- lit fuse and leaving the room before the blast
  lab.section("E: leave the room with a lit fuse")
  lab.reset()
  lab.place(0, { x = 1040, facing = 1 }) lab.place(1, { x = 700, facing = -1 })
  lab.run(2, nil, nil, { log = false })
  lab.kill(1)
  lab.run(2, nil, nil, { log = false })
  C.trigger(584, 150)
  local f = C.thing(lab, 4)
  lab.run(10, "right", nil, { log = false })
  lab.note(("10 ticks later room=%d fuse thing=%s (fuse %s)"):format(lab.active_room(), tostring(C.thing(lab, 4) ~= nil), C.thing(lab, 4) and C.fuse(lab, C.thing(lab, 4).ptr) or "-"))
  lab.run(60, nil, nil, { log = false, events = true })
  lab.note(("70 ticks later: fuse thing=%s; mine tile arg (armed flag) = %s"):format(tostring(C.thing(lab, 4) ~= nil), tostring(mod.game.room_tiles(1) and "?" or "?")))
end
