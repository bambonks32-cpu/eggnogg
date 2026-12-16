-- b7: thing-pool overflow (16 slots, slot 0 unused, players 1-2)
return function(lab)
  local C = lab.include("common")
  local n = lab.note
  local function desc()
    local l = {}
    for _, t in ipairs(lab.things()) do l[#l + 1] = ("s%d:t%d@%.0f,%.0f%s"):format(t.slot, t.type, t.x, t.y, (math.abs(t.vx) + math.abs(t.vy) > 0.01) and "*" or "") end
    return ("used=%d latest=%d [%s]"):format(C.slots(lab), lab.peek(0x54204C, 0, "i32"), table.concat(l, " "))
  end
  local function nsw() local k = 0 for _, t in ipairs(lab.things()) do if t.type == 2 then k = k + 1 end end return k end
  local function fill(k, x0, y)
    for i = 1, k do lab.spawn_sword((x0 or 560) + 14 * i, y or 120, 0, 0, 0) end
    lab.run(20, nil, nil, { log = false })
  end
  local function place2(a0, a1, x0, x1)
    lab.reset(); lab.place(0, { x = x0 or 700, facing = 1, sword = a0 }); lab.place(1, { x = x1 or 900, facing = -1, sword = a1 })
    lab.run(3, nil, nil, { log = false })
  end
  lab.section("S0 base")
  lab.reset(); n("base " .. desc())
  lab.section("S1 fill one by one")
  place2(true, true)
  for i = 1, 15 do
    local a = lab.spawn_sword(560 + 14 * i, 120, 0, 0, 0)
    lab.run(1, nil, nil, { log = false })
    n(("spawn %d -> %s | %s"):format(i, a and ("%x"):format(a) or "nil", desc()))
  end
  -- S2 throw with k loose swords (pool full at 13)
  for _, k in ipairs({ 12, 13 }) do
    lab.section("S2 throw with " .. k .. " loose swords")
    place2(true, false, 780, 1020)
    fill(k, 540, 120)
    n("before " .. desc())
    lab.run(40, function(t) if t <= 8 then return "right" elseif t <= 24 then return "right+attack" end end, nil, { events = true, log = false })
    n("after throw: p0 sword " .. tostring(lab.p(0).sword) .. " | " .. desc())
    lab.run(80, nil, nil, { log = false })
    n("+80: " .. desc() .. " p1 dead " .. tostring(lab.p(1).dead))
    lab.section("S3 kill armed p1 with " .. k)
    place2(true, true, 780, 900)
    fill(k, 540, 120)
    lab.kill(1)
    lab.run(5, nil, nil, { events = true, log = false })
    n("after kill armed p1: " .. desc())
    lab.section("S3b pickup with " .. k .. " (p0 unarmed walks over a sword)")
    place2(false, false, 760, 1000)
    fill(k, 540, 120)
    lab.run(60, "left+down", nil, { events = true, log = false })
    n("after crawl over swords: p0 sword " .. tostring(lab.p(0).sword) .. " | " .. desc())
  end
  lab.section("S5 thrown sword recycled in flight")
  place2(true, false, 780, 1040)
  fill(12, 540, 120)
  n("12 loose " .. desc())
  local thrown
  lab.run(30, function(t) if t <= 8 then return "right" elseif t <= 24 then return "right+attack" end end, nil, { log = false, stop = function(t, L) if not L.p(0).sword and t > 10 then return true end end })
  for _, t in ipairs(lab.things()) do if t.type == 2 and math.abs(t.vx) > 1 then thrown = t end end
  n("after release: " .. desc() .. (thrown and (" thrown slot " .. thrown.slot) or " no flying sword"))
  local a = lab.spawn_sword(560, 60, 0, 0, 0)
  lab.run(1, nil, nil, { log = false })
  local still = false
  for _, t in ipairs(lab.things()) do if thrown and t.slot == thrown.slot and math.abs(t.vx) > 1 then still = true end end
  n(("spawned one more: %s | thrown sword still flying: %s"):format(desc(), tostring(still)))
  lab.run(60, nil, nil, { log = false })
  n("+60: p1 dead " .. tostring(lab.p(1).dead) .. " " .. desc())
  -- S6 two throws in flight with full pool: second throw recycles the first?
  lab.section("S6 both throw with full pool")
  place2(true, true, 760, 1000)
  fill(11, 540, 120)
  n("11 loose " .. desc())
  lab.run(60, function(t) if t <= 8 then return "right" elseif t <= 24 then return "right+attack" end end,
              function(t) if t <= 9 then return "left" elseif t <= 25 then return "left+attack" end end, { events = true, log = false })
  n("after: " .. desc() .. " p0dead " .. tostring(lab.p(0).dead) .. " p1dead " .. tostring(lab.p(1).dead))
end
