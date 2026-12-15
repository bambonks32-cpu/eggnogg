return function(lab)
  local C = lab.include("common")
  local function g() local s, e = lab.countdown() return ("leader=%s aroom=%d end=%d"):format(tostring(lab.leader()), lab.active_room(), e) end
  local function pinfo(i) local p = lab.p(i) return ("p%d x%.1f y%.1f %s rm%d hp%d tmr%d"):format(i, p.x, p.y, C.st(lab, i), p.room, lab.peek(i,0x9A,"i8"), p.respawn) end
  lab.reset()
  lab.place(0, { x = 760 }); lab.place(1, { x = 700 })
  lab.kill(1)
  lab.run(130, nil, nil, { log = false })
  lab.note("setup: " .. g() .. " | " .. pinfo(0) .. " | " .. pinfo(1))
  local base = lab.save()
  local function outcome()
    local p0, p1 = lab.p(0), lab.p(1)
    local s, e = lab.countdown()
    if p0.dead and p1.dead and lab.leader() == nil and (lab.active_room() == 2 or lab.active_room() == 0) then return "SOFTLOCK" end
    return ("%s/%s L=%s ar=%d end=%d"):format(p0.dead and "dead" or "alive", p1.dead and "dead" or "alive", tostring(lab.leader()), lab.active_room(), e)
  end
  lab.section("stab from behind as the leader crosses")
  local rows, cols = lab.range(1022, 1046, 3), lab.range(1, 14, 1)
  lab.table("P0 start x (rows) vs P1 attack tick (cols): outcome after 300", rows, cols, function(x0, at)
    lab.load(base)
    lab.place(0, { x = x0, facing = 1, from_y = 100, vx = 2.0 })
    lab.place(1, { x = x0 - 20, facing = 1, from_y = 100, vx = 2.0, sword = true })
    local died_room
    lab.run(300, "right", function(t) if t == at then return "right+attack" end if t < at then return "right" end return nil end, { log = false,
      each = function(t, L) if not died_room and L.p(0).dead then died_room = L.p(0).room end end })
    local o = outcome()
    return (o == "SOFTLOCK" and "LOCK" or (died_room and ("d" .. died_room) or "-"))
  end)
  lab.section("forced: HP 0 poked k ticks before crossing")
  for k = 0, 3 do
    lab.load(base)
    lab.place(0, { x = 1040, facing = 1, from_y = 100, vx = 2.0 })
    local crossed
    -- find crossing tick first
    local b2 = lab.save()
    lab.run(30, "right", nil, { log = false, stop = function(t, L) if L.p(0).room == 2 then crossed = t return true end end })
    lab.load(b2)
    local pokeat = crossed - k
    lab.run(300, "right", nil, { log = false, each = function(t, L) if t == pokeat - 1 then L.poke(0, 0x9A, "i8", 0) end end })
    lab.note(("crossing at tick %d, HP=0 written after tick %d: %s | %s | %s"):format(crossed, pokeat - 1, outcome(), pinfo(0), pinfo(1)))
  end
end
