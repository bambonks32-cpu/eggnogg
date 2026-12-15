-- sword pickup tiles (ENV=swords)
return function(lab)
  local C = lab.include("common")
  local F = C.F
  local function list(tag)
    local l = {}
    for _, th in ipairs(lab.things()) do
      if th.type == 2 then local s = C.sread(lab, th.ptr); l[#l + 1] = F("s%d(%.1f,%.2f lie%d cd%d f88 %d v%.2f,%.2f)", th.slot, s.x, s.y, s.lie, s.cd, s.f88, s.vx, s.vy) end
    end
    lab.note(F("%s: %d swords: %s", tag, #l, table.concat(l, " ")))
    return #l
  end
  C.reset(lab)
  lab.section("base")
  list("base")
  lab.note(F("active room %d leader %s", lab.active_room(), tostring(lab.leader())))
  for k, v in pairs(lab.spots) do if type(v) == "table" and v.x then lab.note(F("spot %s x %.1f", k, v.x)) end end
  -- pick up sword1 by duck
  lab.section("pickup at tile")
  local sx = lab.spots.sword3.x
  local S0 = lab.save()
  for _, dx in ipairs({ -12, -11, -8, -4, 0, 4, 8, 11, 12 }) do
    lab.load(S0)
    lab.place(0, { x = sx + dx, sword = false, facing = 1 })
    lab.place(1, { x = 1040, sword = true, facing = -1 })
    C.q(lab, 12)
    local got = C.until_armed(lab, 0, 3, { { 1, 3, "down" }, { 1, 1, "jump" } }, nil)
    lab.note(F("duck at tile sword3 dx %d: armed %s", dx, tostring(got)))
  end
  -- does the tile refill?
  lab.load(S0)
  lab.place(0, { x = sx, sword = false, facing = 1 }); lab.place(1, { x = 1040, sword = true, facing = -1 })
  C.q(lab, 12)
  C.until_armed(lab, 0, 3, { { 1, 3, "down" }, { 1, 1, "jump" } }, nil)
  list("after taking sword3")
  lab.place(0, { x = 800, sword = true })
  C.q(lab, 1800)
  list("1800 ticks later")
  -- jump over a tile sword: catch?
  lab.load(S0)
  lab.place(0, { x = sx - 30, sword = false, facing = 1 }); lab.place(1, { x = 1040, sword = true, facing = -1 })
  C.q(lab, 12)
  local got = C.until_armed(lab, 0, 60, { { 1, 60, "right" }, { 6, 6, "jump" } }, nil)
  lab.note("running jump over tile sword: armed " .. tostring(got))
  -- slide over a tile sword
  lab.load(S0)
  lab.place(0, { x = sx - 60, sword = false, facing = 1 }); lab.place(1, { x = 1040, sword = true, facing = -1 })
  C.q(lab, 12)
  got = C.until_armed(lab, 0, 60, { { 1, 60, "right" }, { 12, 60, "down" }, { 12, 12, "jump" } }, nil)
  lab.note("slide over tile sword: armed " .. tostring(got))
  -- platform sword
  lab.load(S0)
  local sp = lab.spots.sword_on_platform
  lab.place(0, { x = sp.on.x - 4, y = sp.on.y, sword = false, facing = 1 }); lab.place(1, { x = 1040, sword = true, facing = -1 })
  C.q(lab, 12)
  got = C.until_armed(lab, 0, 3, { { 1, 3, "down" }, { 1, 1, "jump" } }, nil)
  lab.note("duck on platform next to platform sword: armed " .. tostring(got))
  lab.load(S0)
  lab.place(0, { x = sp.below.x, sword = false, facing = 1 }); lab.place(1, { x = 1040, sword = true, facing = -1 })
  C.q(lab, 12)
  got = C.until_armed(lab, 0, 3, { { 1, 3, "down" }, { 1, 1, "jump" } }, nil)
  lab.note("duck under the platform sword: armed " .. tostring(got))

  -- room change: move both players out and back
  lab.section("room change refill")
  lab.load(S0)
  lab.place(0, { x = sx, sword = false, facing = 1 }); lab.place(1, { x = 1040, sword = true, facing = -1 })
  C.q(lab, 12)
  C.until_armed(lab, 0, 3, { { 1, 3, "down" }, { 1, 1, "jump" } }, nil)
  list("taken one")
  for round = 1, 3 do
    lab.place(0, { x = 1200, sword = true }); lab.place(1, { x = 1260, sword = true })
    C.q(lab, 30)
    lab.note(F("round %d moved right: active room %d leader %s", round, lab.active_room(), tostring(lab.leader())))
    list("  while away")
    lab.place(0, { x = 760, sword = true }); lab.place(1, { x = 824, sword = true })
    C.q(lab, 30)
    lab.note(F("round %d back: active room %d", round, lab.active_room()))
    list("  back")
  end
  -- leader-driven: give p0 the lead and run him right out of the room
  lab.section("leader run")
  lab.load(S0)
  lab.place(1, { x = 560, sword = true })
  lab.run(400, "right", nil, { log = false, events = true, stop = function(t, lab) return lab.active_room() ~= 1 end })
  lab.note(F("p0 at %.1f, active room %d leader %s", lab.p(0).x, lab.active_room(), tostring(lab.leader())))
  list("after p0 leaves")
  -- respawn armed rule with 6 map swords in room
  lab.section("respawn with map swords")
  lab.load(S0)
  lab.kill(0)
  lab.run(200, nil, nil, { log = false, events = true, stop = function(t, lab) return (lab.p(0).respawn == 0 and not lab.p(0).dead) and t > 5 end })
  lab.note(F("p0 respawned: sword %s at x %.1f", tostring(lab.p(0).sword), lab.p(0).x))
  list("after respawn")
end
