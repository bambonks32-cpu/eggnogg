return function(lab)
  local C = lab.include("common")
  local function n(s) lab.note(s) end
  local function pinfo(i) local p = lab.p(i) return ("p%d x%.2f y%.2f vx%.3f vy%.2f %s rm%d"):format(i, p.x, p.y, p.vx, p.vy, C.st(lab, i), p.room) end
  -- A. non-leader pinned at the right edge
  lab.section("A pinned non-leader")
  for _, arm in ipairs({ true, false }) do
    lab.reset()
    lab.place(1, { x = 700, facing = -1 })
    lab.place(0, { x = 1000, facing = 1, sword = arm, from_y = 100 })
    lab.run(40, "right", nil, { log = false })
    n(("arm=%s after 40 right: %s"):format(tostring(arm), pinfo(0)))
    local base = lab.save()
    lab.run(1, nil, nil, { log = false }); n("  release 1 tick: " .. pinfo(0))
    lab.run(10, nil, nil, { log = false }); n("  release 11 ticks: " .. pinfo(0))
    lab.load(base); lab.run(1, "left", nil, { log = false }); n("  press left 1: " .. pinfo(0))
    lab.run(5, "left", nil, { log = false }); n("  press left 6: " .. pinfo(0))
    lab.load(base); lab.run(1, "right+jump", nil, { log = false }); n("  jump: " .. pinfo(0))
    lab.run(20, "right", nil, { log = false }); n("  jump +20: " .. pinfo(0))
    lab.load(base); lab.run(1, "right+down+jump", nil, { log = false }); n("  slide: " .. pinfo(0))
    lab.run(20, "down", nil, { log = false }); n("  slide +20: " .. pinfo(0))
    lab.load(base); lab.run(1, "right+attack", nil, { log = false }); n("  attack: " .. pinfo(0))
    lab.run(3, nil, nil, { log = false }); n("  attack +3: " .. pinfo(0))
    -- become leader while pinned: kill p1
    lab.load(base); lab.kill(1)
    local t0
    lab.run(80, "right", nil, { log = false, stop = function(t, L) if L.p(0).room ~= 1 then t0 = t return true end end })
    n(("  kill p1 while pinned+holding right: leader=%s crossed at tick %s %s"):format(tostring(lab.leader()), tostring(t0), pinfo(0)))
    -- compare: standing at the edge with vx=0 then kill
    lab.load(base); lab.poke(0, 0x34, "f32", 0); lab.kill(1)
    t0 = nil
    lab.run(80, "right", nil, { log = false, stop = function(t, L) if L.p(0).room ~= 1 then t0 = t return true end end })
    n(("  same but vx zeroed: crossed at tick %s"):format(tostring(t0)))
  end
  -- B. what is stored: vx kept for how long with the direction held
  lab.section("B vx while pinned")
  lab.reset(); lab.place(1, { x = 700, facing = -1 }); lab.place(0, { x = 1040, facing = 1, sword = false, from_y = 100 })
  lab.run(30, "right", nil)
  -- C. wrong room: place p1 into another room
  lab.section("C wrong room")
  for _, x in ipairs({ 400, 520, 527, 1057, 1100, 1300 }) do
    lab.reset(); lab.place(0, { x = 760 })
    lab.place(1, { x = x, facing = -1, from_y = 100 })
    local tr = C.trace(lab, 60, nil, "left", 1)
    local s1, s20, s60 = tr[1], tr[20], tr[60]
    n(("p1 placed x=%d (room %d) holding left: t1 %.2f,%.2f t20 %.2f,%.2f t60 %.2f,%.2f st %s room %d dead %s"):format(x, math.floor(x / 528), s1.x, s1.y, s20.x, s20.y, s60.x, s60.y, s60.st, lab.p(1).room, tostring(s60.dead)))
    lab.reset(); lab.place(0, { x = 760 }); lab.place(1, { x = x, facing = -1, from_y = 100 })
    tr = C.trace(lab, 60, nil, function(t) if t == 1 then return "right+jump" end return "right" end, 1)
    s60 = tr[60]
    n(("   holding right+jump: t60 %.2f,%.2f st %s"):format(s60.x, s60.y, s60.st))
  end
  lab.section("C2 wrong room raw x=400")
  lab.reset(); lab.place(0, { x = 760 }); lab.place(1, { x = 400, facing = -1, from_y = 100 })
  lab.run(12, nil, function(t) if t < 6 then return "left" end return "right" end)
  -- D. loose sword crossing the border
  lab.section("D sword across border")
  for _, v in ipairs({ { 3, -1 }, { 6, -2 }, { 3, 0 } }) do
    lab.reset(); lab.place(0, { x = 760 }); lab.place(1, { x = 824 })
    local a = lab.spawn_sword(1030, 110, v[1], v[2], 0)
    local log = {}
    for t = 1, 40 do
      lab.run(1, nil, nil, { log = false })
      local found
      for _, th in ipairs(lab.things()) do if th.ptr == a then found = th end end
      if t % 4 == 0 or t <= 3 then log[#log + 1] = found and ("%d:%.0f,%.0f"):format(t, found.x, found.y) or (t .. ":gone") end
    end
    n(("sword from 1030 v=%s,%s: %s"):format(v[1], v[2], table.concat(log, " ")))
  end
  -- E. leader death exactly at forward edge / leader out of clamp then loses leadership
  lab.section("E leader dies at edge")
  lab.reset(); lab.place(0, { x = 1000, from_y = 100 }); lab.place(1, { x = 700 })
  lab.kill(1); lab.run(10, nil, nil, { log = false })
  n("after kill p1: leader " .. tostring(lab.leader()) .. " p0 dir " .. lab.peek(0, 0x9C, "i8"))
  lab.run(25, "right", nil, { log = false, stop = function(t, L) return L.p(0).x > 1053 end })
  n("leader near edge: " .. pinfo(0))
  local b = lab.save()
  lab.kill(0)
  lab.run(3, nil, nil, { events = true })
  n("leader killed beyond clamp: " .. pinfo(0) .. " leader now " .. tostring(lab.leader()))
  lab.run(30, nil, nil, { log = false })
  n("  +30: " .. pinfo(0) .. " | " .. pinfo(1))
end
