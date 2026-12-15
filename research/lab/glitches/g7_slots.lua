return function(lab)
  local C = lab.include("common")
  local function n(s) lab.note(s) end
  local function desc()
    local l = {}
    for _, t in ipairs(lab.things()) do l[#l + 1] = ("s%d:t%d@%.0f,%.0f"):format(t.slot, t.type, t.x, t.y) end
    return ("used=%d latest=%d [%s]"):format(C.slots(lab), lab.peek(0x54204C, 0, "i32"), table.concat(l, " "))
  end
  local function fill(k, x0)
    local list = {}
    for i = 1, k do list[#list + 1] = lab.spawn_sword((x0 or 560) + 22 * i, 120, 0, 0, 0) end
    lab.run(30, nil, nil, { log = false })
    return list
  end
  lab.section("S1 fill one by one")
  lab.reset(); lab.place(0, { x = 760 }); lab.place(1, { x = 824 })
  n("base " .. desc())
  for i = 1, 16 do
    local a = lab.spawn_sword(560 + 22 * i, 120, 0, 0, 0)
    lab.run(1, nil, nil, { log = false })
    n(("spawn %d -> %s | %s"):format(i, a and ("%x"):format(a) or "nil", desc()))
  end
  -- S2: pool full, p0 throws
  local function fullstate(k)
    lab.reset(); lab.place(0, { x = 700, facing = 1, sword = true }); lab.place(1, { x = 900, facing = -1, sword = true })
    fill(k, 540)
  end
  for _, k in ipairs({ 12, 13, 14 }) do
    lab.section("S2 throw with " .. k .. " swords spawned")
    fullstate(k)
    n("before " .. desc())
    lab.run(40, function(t) if t <= 12 then return "right" elseif t <= 30 then return "right+attack" end return nil end, nil, { events = true, log = false })
    n("after throw: p0 sword " .. tostring(lab.p(0).sword) .. " st " .. C.st(lab, 0) .. " | " .. desc())
    lab.section("S3 kill armed p1 with " .. k)
    fullstate(k)
    lab.kill(1)
    lab.run(5, nil, nil, { events = true, log = false })
    n("after kill armed p1: " .. desc())
    lab.section("S4 stab kill with " .. k)
    fullstate(k)
    lab.place(0, { x = 860, facing = 1, sword = true })
    lab.run(30, function(t) if t == 2 then return "attack" end return nil end, nil, { events = true, log = false })
    n("after stab: p1 dead " .. tostring(lab.p(1).dead) .. " | " .. desc())
    lab.run(130, nil, nil, { events = true, log = false })
    n("after respawn: p1 sword " .. tostring(lab.p(1).sword) .. " | " .. desc())
  end
  -- S5: recycled sword while in flight: throw first, then spawn swords until recycled
  lab.section("S5 thrown sword recycled in flight")
  lab.reset(); lab.place(0, { x = 600, facing = 1, sword = true }); lab.place(1, { x = 1000, facing = -1, sword = false, from_y = 100 })
  fill(12, 540)
  n("12 spawned " .. desc())
  lab.run(30, function(t) if t <= 12 then return "right" elseif t <= 30 then return "right+attack" end return nil end, nil, { log = false })
  n("after throw " .. desc())
  lab.run(1, nil, nil, { log = false })
  local a = lab.spawn_sword(800, 60, 0, 0, 0)
  n("spawned one more: " .. desc())
end
