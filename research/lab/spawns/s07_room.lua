-- s07: room entry respawn, leader/room rules, warp, double deaths, end room. MAP=maps/rooms (5 rooms of flat floor, ends = outer)
return function(lab)
  local C = lab.include("common")(lab)
  local R = lab.active_room()
  local RL, RR = R * 528, R * 528 + 528
  local function st(i)
    local p = lab.p(i)
    return ("x=%.1f y=%.1f st=%d dead=%s inv=%d frz=%d f=%d sw=%s rm=%d hp=%d"):format(p.x, p.y, p.state, tostring(p.dead), C.inv(i), C.frz(i), p.facing, tostring(p.sword), p.room, C.hp(i))
  end
  lab.note(("start room=%d RL=%d P0 %s | P1 %s cam=%s"):format(R, RL, st(0), st(1), tostring(lab.camera())))

  -------------------------------------------------------------------------
  lab.section("A room entry: P1 dead (killed at t0), P0 runs over the right edge")
  for _, case in ipairs({ { "p1 dead 20 ticks", 20 }, { "p1 dead 100 ticks", 100 }, { "p1 alive (respawned)", 200 } }) do
    lab.reset()
    lab.kill(1)
    lab.run(case[2], nil, nil, { log = false })
    lab.place(0, { x = RR - 40, facing = 1, vx = 2.5 })
    local cross, info
    local tr = {}
    lab.run(120, "right", nil, { log = false, each = function(t)
      local p0, p1 = lab.p(0), lab.p(1)
      if not cross and lab.active_room() ~= R then cross = t end
      if cross and t <= cross + 50 then
        if t - cross <= 3 or (t - cross) % 5 == 0 or C.inv(1) <= 1 then
          tr[#tr + 1] = ("+%d:P0x=%.1f P1(%.1f,%.1f st%d dead=%s inv%d frz%d f%d sw%s rm%d)"):format(t - cross, p0.x, p1.x, p1.y, p1.state, tostring(p1.dead), C.inv(1), C.frz(1), p1.facing, tostring(p1.sword), p1.room)
        end
      end
    end })
    lab.note(("A %s: cross at t=%s aroom=%d hp0=%d | %s"):format(case[1], tostring(cross), lab.active_room(), C.hp(0), table.concat(tr, " ")))
  end
  -- A2 spawn x after room entry over 100 seeds and entry speeds
  for _, vx in ipairs({ 0.5, 1.5, 2.5 }) do
    local h, hf = {}, {}
    for k = 1, 100 do
      lab.reset(); lab.kill(1); lab.run(20, nil, nil, { log = false })
      lab.place(0, { x = RR - 12, facing = 1, vx = vx })
      C.setseed(C.mix(k))
      local cross, px, lx
      lab.run(60, "right", nil, { log = false, each = function(t)
        if not cross and lab.active_room() ~= R then cross = t; px = lab.p(1).x; lx = lab.p(0).x end
      end, stop = function() return cross ~= nil end })
      if px then C.add(h, ("%.0f(rel%.0f)"):format(px, px - lx)) end
    end
    lab.note(("A2 entry vx=%.1f P1 x at entry tick: %s"):format(vx, C.hist_str(h)))
  end
  -- A3 leader HP heal on entry
  for _, hp in ipairs({ 10, 50, 74, 75, 90 }) do
    lab.reset(); lab.kill(1); lab.run(20, nil, nil, { log = false })
    lab.poke(0, 0x9A, "i8", hp)
    lab.place(0, { x = RR - 12, facing = 1, vx = 2.5 })
    lab.run(20, "right", nil, { log = false })
    lab.note(("A3 hp before %d -> after entry %d"):format(hp, C.hp(0)))
  end

  -------------------------------------------------------------------------
  lab.section("B earliest kill after entering: run in and stab when in range")
  for _, vsw in ipairs({ true, false }) do
    for _, aim in ipairs({ "", "up", "down" }) do
      local res = {}
      for a = 20, 70, 2 do
        lab.reset(); lab.kill(1); lab.run(20, nil, nil, { log = false })
        lab.place(0, { x = RR - 30, facing = 1, vx = 2.5 })
        local cross, dt
        lab.run(200, function(t)
          if cross and t == cross + a then return aim ~= "" and ("right+attack+" .. aim) or "right+attack" end
          if aim ~= "" then return "right+" .. aim end
          return "right"
        end, nil, { log = false, each = function(t)
          if not cross and lab.active_room() ~= R then cross = t
            if not vsw then lab.place(1, { x = lab.p(1).x, sword = false }) end
          end
          if cross and not dt and lab.p(1).dead and t > cross then dt = t - cross end
        end, stop = function(t) return dt ~= nil or (cross and t > cross + a + 30) end })
        res[#res + 1] = dt and tostring(dt) or "."
      end
      lab.note(("B victim sword=%s aim=%s press at +20..70/2 -> kill tick: %s"):format(tostring(vsw), aim, table.concat(res, " ")))
    end
  end
  -- B2: what happens when the leader runs into the frozen body (no attack)
  lab.reset(); lab.kill(1); lab.run(20, nil, nil, { log = false })
  lab.place(0, { x = RR - 30, facing = 1, vx = 2.5 })
  do
    local cross; local tr = {}
    lab.run(110, "right", nil, { log = false, each = function(t)
      if not cross and lab.active_room() ~= R then cross = t end
      if cross and (t - cross) % 3 == 0 then tr[#tr + 1] = ("+%d:%.1f/%.1f(%d)%s"):format(t - cross, lab.p(0).x, lab.p(1).x, C.frz(1), lab.p(0).dead and "P0DEAD" or (lab.p(1).dead and "P1DEAD" or "")) end
    end })
    lab.note("B2 run into frozen body: " .. table.concat(tr, " "))
  end
  -- B3 jump over the frozen body
  for _, jt in ipairs({ 5, 10, 15, 20, 25 }) do
    lab.reset(); lab.kill(1); lab.run(20, nil, nil, { log = false })
    lab.place(0, { x = RR - 30, facing = 1, vx = 2.5 })
    local cross, passed, died
    lab.run(140, function(t) if cross and t == cross + jt then return "right+jump" end return "right" end, nil, { log = false, each = function(t)
      if not cross and lab.active_room() ~= R then cross = t end
      if cross and not passed and lab.p(0).x > lab.p(1).x + 4 then passed = t - cross end
      if cross and not died and lab.p(0).dead then died = t - cross end
    end })
    lab.note(("B3 jump at +%d: passed over at %s, P0 died %s, P1 alive=%s"):format(jt, tostring(passed), tostring(died), tostring(not lab.p(1).dead)))
  end

  -------------------------------------------------------------------------
  lab.section("C edges: non-leader clamp, leader backwards clamp")
  lab.reset()
  lab.run(200, "right", "right", { log = false })
  lab.note(("C no leader, both hold right 200: P0 x=%.2f P1 x=%.2f room %d"):format(lab.p(0).x, lab.p(1).x, lab.active_room()))
  lab.reset()
  lab.run(200, "left", "left", { log = false })
  lab.note(("C no leader, both hold left 200: P0 x=%.2f P1 x=%.2f"):format(lab.p(0).x, lab.p(1).x))
  lab.reset(); lab.kill(1)
  lab.run(100, "left", nil, { log = false })
  lab.note(("C P0 leader holds left 100: x=%.2f (room left edge %d)"):format(lab.p(0).x, RL))
  lab.reset(); lab.kill(0)
  lab.run(100, nil, "right", { log = false })
  lab.note(("C P1 leader holds right (own back) 100: x=%.2f (room right %d)"):format(lab.p(1).x, RR))
  lab.reset(); lab.kill(0)
  lab.run(300, nil, "left", { log = false })
  lab.note(("C P1 leader holds left 300: x=%.2f room=%d aroom=%d"):format(lab.p(1).x, lab.p(1).room, lab.active_room()))
  -- non-leader (P1, alive, loser) tries to go right past the edge while P0 leads
  lab.reset(); lab.kill(1); lab.run(130, nil, nil, { log = false })
  lab.place(0, { x = RL + 100, facing = 1 })
  lab.run(200, nil, "right", { log = false })
  lab.note(("C loser P1 holds right 200 (P0 leader at %.1f): P1 x=%.2f dead=%s"):format(lab.p(0).x, lab.p(1).x, tostring(lab.p(1).dead)))

  -------------------------------------------------------------------------
  lab.section("D warp of a living loser: P1 behind the leader by gap")
  for gap = 100, 200, 4 do
    lab.reset(); lab.kill(1); lab.run(130, nil, nil, { log = false })
    -- P1 alive loser. put P0 at RL+300 and P1 at RL+300-gap; let camera settle 60 ticks with both frozen in place
    lab.place(0, { x = RL + 330, facing = 1 })
    lab.place(1, { x = RL + 330 - gap, facing = 1 })
    local warped
    local x0 = lab.p(1).x
    lab.run(60, nil, nil, { log = false, each = function(t)
      if not warped and math.abs(lab.p(1).x - x0) > 20 then warped = t end
    end })
    lab.note(("D gap=%d cam=%.1f warped at %s P1 x now %.1f (P0 %.1f) inv=%d"):format(gap, lab.camera(), tostring(warped), lab.p(1).x, lab.p(0).x, C.inv(1)))
  end

  -------------------------------------------------------------------------
  lab.section("E double deaths, killing the leader, leader dies while victim dead")
  lab.reset(); C.setseed(5)
  lab.kill(0); lab.kill(1)
  do
    local r0, r1
    lab.run(300, nil, nil, { log = false, each = function(t)
      if not r0 and not lab.p(0).dead then r0 = t; lab.note(("E same tick: P0 back t=%d %s leader=%s"):format(t, st(0), tostring(lab.leader()))) end
      if not r1 and not lab.p(1).dead then r1 = t; lab.note(("E same tick: P1 back t=%d %s"):format(t, st(1))) end
    end, stop = function() return r0 and r1 end })
  end
  for k = 1, 40 do
    lab.reset(); C.setseed(C.mix(k)); lab.kill(0); lab.kill(1)
    local s = {}
    lab.run(130, nil, nil, { log = false })
    s[#s + 1] = ("%.0f/%.0f"):format(lab.p(0).x, lab.p(1).x)
    if k <= 40 then lab.note(("E2 seed%d both back at x %s"):format(k, s[1])) end
  end
  lab.reset(); lab.kill(1); lab.run(60, nil, nil, { log = false }); lab.kill(0)
  do
    local r0, r1
    lab.run(300, nil, nil, { log = false, each = function(t)
      if not r1 and not lab.p(1).dead then r1 = t; lab.note(("E3 leader died 60 ticks after victim: P1 back t=+%d %s leader=%s"):format(t + 60, st(1), tostring(lab.leader()))) end
      if not r0 and not lab.p(0).dead then r0 = t; lab.note(("E3 P0 back t=+%d after own death %s leader=%s"):format(t, st(0), tostring(lab.leader()))) end
    end, stop = function() return r0 and r1 end })
  end
  -- kill the leader: P0 leads, P1 respawned, then P1 kills P0 (lab.kill(0))
  lab.reset(); lab.kill(1); lab.run(130, nil, nil, { log = false }); lab.kill(0)
  lab.note(("E4 leader killed: leader now %s"):format(tostring(lab.leader())))
  do
    local i = C.wait_respawn(0)
    lab.note(("E4 P0 back after +%d at x=%.1f (P1 leader at %.1f) rel=%.1f"):format(i.t, i.x, i.lx, i.x - i.lx))
  end

  -------------------------------------------------------------------------
  lab.section("F end room")
  lab.reset(); lab.kill(1); lab.run(10, nil, nil, { log = false })
  -- teleport P0 to the edge of the room before the end room and run in
  local ent
  lab.run(800, "right", nil, { log = false, each = function(t)
    if not lab.p(1).dead and not ent then lab.kill(1) end
    if not ent and lab.active_room() == 2 * R then ent = t; lab.note(("F entered end room t=%d P0 %s P1 %s endcd=%d"):format(t, st(0), st(1), lab.peek(0x542044, 0, "i32"))) end
  end, stop = function() return ent ~= nil end })
  if not ent then lab.note(("F never reached end room: aroom=%d P0 %s"):format(lab.active_room(), st(0))) end
  lab.run(30, "right", nil, { log = false })
  lab.note(("F +30: P1 %s leader=%s endcd=%d"):format(st(1), tostring(lab.leader()), lab.peek(0x542044, 0, "i32")))
  lab.kill(0)
  lab.run(200, nil, nil, { log = false })
  lab.note(("F P0 killed in end room, +200: aroom=%d leader=%s P0 %s P1 %s"):format(lab.active_room(), tostring(lab.leader()), st(0), st(1)))
end
