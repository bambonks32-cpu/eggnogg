-- Glitch demo: the leader dies in the end room (here: the arena's end-room mine) -> permanent softlock.
-- Natural: P0 stabs P1 in the centre room, runs right into the end room, steps on the floor mine.
return function(lab)
  local C = lab.include("common")
  local function g() local s, e = lab.countdown() return ("leader=%s aroom=%d end=%d"):format(tostring(lab.leader()), lab.active_room(), e) end
  local function pinfo(i) local p = lab.p(i) return ("p%d x%.1f y%.1f %s rm%d tmr%d"):format(i, p.x, p.y, C.st(lab, i), p.room, p.respawn) end
  lab.reset()
  lab.section("kill")
  -- P0 walks to P1 and stabs (both armed at start)
  local fired = false
  lab.run(80, function(t, L) if fired then return "up" end if L.p(1).x - L.p(0).x <= 34 and t > 6 then fired = true return "up+attack" end return "right+up" end, nil, { events = true, log = false, stop = function(t, L) return L.p(1).dead end })
  lab.note("after kill: " .. g() .. " | " .. pinfo(0) .. " | " .. pinfo(1))
  lab.section("run to the end room and over the obstacles")
  local lastx, stuck = 0, 0
  local died
  lab.run(1500, function(t, L)
    local p = L.p(0)
    if p.dead then return nil end
    local q = L.p(1)
    local gap = q.x - p.x
    if not q.dead and q.room == p.room and gap > 0 and gap <= 34 and math.abs(q.y - p.y) < 8 then
      if t % 3 == 0 then return "up+attack" end return "up"
    end
    local wall = L.bit.band(p.col, 4) ~= 0
    if wall and p.grounded and t % 2 == 0 then return "right+jump" end
    return "right"
  end, nil, { events = true, log = false, stop = function(t, L) if L.p(0).dead and not died then died = t end return died and t > died + 400 end })
  local p0, p1 = lab.p(0), lab.p(1)
  local lock = p0.dead and p1.dead and lab.leader() == nil and lab.active_room() == 2
  lab.note(("RESULT p0 died at tick %s; 400 ticks later: %s | %s | %s => %s"):format(tostring(died), g(), pinfo(0), pinfo(1), lock and "SOFTLOCK (works)" or "no softlock"))
end
