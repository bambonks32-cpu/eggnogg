-- pickups in environments, round 2 (MAP = maps/pkenv)
return function(lab)
  local C = lab.include("common")
  local F = C.F
  local function cx(c) return 528 + 16 * c + 8 end
  C.reset(lab)
  lab.place(1, { x = 300, sword = true, facing = 1 })
  lab.place(0, { x = cx(13), sword = false, facing = 1 })
  C.q(lab, 12)
  lab.note(F("active room %d, leader %s, p1 room %d", lab.active_room(), tostring(lab.leader()), lab.p(1).room))
  local S = lab.save()

  local function settle(sx, sy, ticks)
    lab.load(S)
    lab.place(0, { x = cx(15), y = 95.85, sword = false })
    local a = C.spawn(lab, sx, sy, 0, 0, 200)
    C.q(lab, ticks or 150)
    return a, C.sread(lab, a)
  end
  local function slide_to(label, sx, sy, startx, dir, runT, n)
    local a, s = settle(sx, sy)
    lab.place(0, { x = startx, from_y = 100, sword = false, facing = dir == "right" and 1 or -1 })
    C.q(lab, 12)
    local got, dead, tr = nil, nil, {}
    local trace = {}
    lab.run(n or 240, { { 1, 400, dir }, { runT, 400, "down" }, { runT, runT, "jump" } }, nil, { log = false, stop = function(t, lab)
      local p = lab.p(0)
      if t % 4 == 0 and #trace < 30 then trace[#trace + 1] = F("%d:%.0f,%.0f,%s%.2f", t, p.x, p.y, C.sname(lab, 0):sub(1, 2), p.vx) end
      if p.sword and not got then got = t; tr[#tr + 1] = F("armed@%d x%.1f y%.1f %s vx %.2f", t, p.x, p.y, C.sname(lab, 0), p.vx) end
      if p.dead then dead = t; return true end
      return got ~= nil
    end })
    lab.note(F("%s: sword (%.1f,%.1f lie %d) start %d %s slide at %d -> armed %s dead %s %s", label, s.x, s.y, s.lie, startx, dir, runT, tostring(got), tostring(dead), table.concat(tr, " ")))
    lab.note("   trace " .. table.concat(trace, " "))
  end
  lab.section("slides")
  slide_to("slide into corner (sword at wall x547) from tunnel side? start 600", 547, 120, 600, "left", 10)
  slide_to("slide into 1-tile tunnel", cx(3) + 8, 136, 700, "left", 20, 300)
  slide_to("slide into 2-tile tunnel from left (start 600 is inside tunnel1)", 672, 125, 630, "right", 6)
  slide_to("slide to foot of step from left", 700, 120, 640, "right", 6)
  slide_to("slide right off the step top, sword on floor 30 px beyond", 750, 120, 712, "right", 6)
  slide_to("slide off pit edge, sword at 845", 845, 120, 760, "right", 20)
  slide_to("slide toward pit, no sword", 2000, 120, 760, "right", 20, 120)
  slide_to("slide left onto spikes, sword on spikes", 976, 120, cx(30), "left", 6)
  slide_to("slide left from mine side, no sword", 2000, 120, cx(30), "left", 6, 60)

  lab.section("duck on spikes / mine / water edge")
  -- standing duck on spikes
  for _, px in ipairs({ 964, 976, 988 }) do
    local a, s = settle(976, 140)
    lab.place(0, { x = px, from_y = 100, sword = false })
    local tr = {}
    lab.run(40, { { 13, 40, "down" }, { 13, 13, "jump" } }, nil, { log = false, events = "quiet" })
    lab.note(F("player at %d on spikes (sword %.1f,%.1f): armed %s dead %s state %s", px, s.x, s.y, tostring(lab.p(0).sword), tostring(lab.p(0).dead), C.sname(lab, 0)))
  end
  -- jump onto spikes to air-catch a floating sword above them? landing kills
  -- mine: trace a sword dropped on the mine
  lab.load(S)
  lab.place(0, { x = cx(15), y = 95.85, sword = false })
  local a = C.spawn(lab, 1032, 125, 0, 0, 200)
  lab.run(140, nil, nil, { log = false, events = true })
  lab.note("after mine drop: " .. C.dump(lab, a))
  -- a lying sword next to the mine; player walks onto the mine to pick it up
  lab.load(S)
  lab.place(0, { x = cx(15), y = 95.85, sword = false })
  local b = C.lying(lab, 1018)
  C.q(lab, 5)
  lab.place(0, { x = 1004, sword = false, facing = 1 })
  lab.section("walk onto mine")
  lab.run(80, { { 1, 6, "right" }, { 8, 40, "down" }, { 8, 8, "jump" } }, nil, { log = false, events = true })
  lab.note("p0 " .. C.pstr(lab.p(0)) .. " dead " .. tostring(lab.p(0).dead) .. " sword " .. C.dump(lab, b))
  -- lying sword launched by the mine blast: trigger mine with the player stepping on it while sword lies 20 px away
  lab.section("mine launches lying sword")
  for _, off in ipairs({ -30, -20, -12, 12, 20, 30 }) do
    lab.load(S)
    lab.place(0, { x = cx(15), y = 95.85, sword = false })
    local c = C.lying(lab, 1032 + off)
    -- trigger the mine by dropping a sword on it
    C.spawn(lab, 1032, 125, 0, 2.0, 200)
    local maxv, path = 0, {}
    lab.run(120, nil, nil, { log = false, each = function(t, lab)
      if lab.peek(c, 0, "u8") ~= 0 then
        local s = C.sread(lab, c)
        local v = math.sqrt(s.vx * s.vx + s.vy * s.vy)
        if v > maxv then maxv = v end
        if t % 6 == 0 then path[#path + 1] = F("%d:%.0f,%.0f%s", t, s.x, s.y, (v * v >= 0.5 and s.cd == 0) and "!" or "") end
      end
    end })
    lab.note(F("lying sword at mine%+d: max speed %.2f path %s", off, maxv, table.concat(path, " ")))
  end
end
