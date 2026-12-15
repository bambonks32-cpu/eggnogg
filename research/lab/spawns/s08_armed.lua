-- s08: armed respawn limit. Does the opponent come back unarmed? counting rule
return function(lab)
  local C = lab.include("common")(lab)
  local function census()
    local n2, n1, n3, n4 = 0, 0, 0, 0
    local parts = {}
    for _, t in ipairs(lab.things()) do
      if t.type == 2 then n2 = n2 + 1 elseif t.type == 1 then n1 = n1 + 1 elseif t.type == 3 then n3 = n3 + 1 else n4 = n4 + 1 end
      parts[#parts + 1] = ("s%d:ty%d@%.0f,%.0f"):format(t.slot, t.type, t.x, t.y)
    end
    return ("swords=%d type1=%d other=%d [%s]"):format(n2, n1, n3 + n4, table.concat(parts, " "))
  end
  lab.section("A base census")
  lab.note("A base: " .. census() .. (" P0sw=%s P1sw=%s limit=%d"):format(tostring(lab.p(0).sword), tostring(lab.p(1).sword), lab.peek(0x55A310, 0, "i32")))

  lab.section("B repeated lab.kill of P1 (armed P0)")
  for _, p0armed in ipairs({ true, false }) do
    lab.reset()
    if not p0armed then lab.place(0, { x = 760, sword = false }) end
    lab.run(3, nil, nil, { log = false })
    for n = 1, 8 do
      lab.kill(1)
      local i = C.wait_respawn(1)
      lab.note(("B P0armed=%s kill %d: P1 back armed=%s | %s"):format(tostring(p0armed), n, tostring(i and i.sword), census()))
      lab.run(5, nil, nil, { log = false })
    end
  end

  lab.section("C limit edge: add loose swords by hand before the respawn")
  for extra = 0, 4 do
    for _, p0armed in ipairs({ true, false }) do
      lab.reset()
      if not p0armed then lab.place(0, { x = 760, sword = false }) end
      lab.run(3, nil, nil, { log = false })
      lab.kill(1)    -- drops one sword
      for e = 1, extra do lab.spawn_sword(600 + e * 30, 120, 0, 0, 0) end
      lab.run(30, nil, nil, { log = false })
      local before = census()
      local i = C.wait_respawn(1)
      lab.note(("C P0armed=%s extra=%d: P1 back armed=%s | before: %s"):format(tostring(p0armed), extra, tostring(i and i.sword), before))
    end
  end

  lab.section("D thrown sword in flight counts? P0 throws, P1 respawns while the sword flies or lies")
  lab.reset()
  lab.kill(1)
  lab.run(100, nil, nil, { log = false })
  lab.spawn_sword(700, 100, 0, 0, 0); lab.spawn_sword(720, 100, 0, 0, 0)
  lab.note("D before: " .. census())
  local i = C.wait_respawn(1)
  lab.note(("D P1 back armed=%s"):format(tostring(i and i.sword)))

  lab.section("E real stab kills in a row: does the victim come back unarmed from the 3rd kill?")
  lab.reset()
  local kills = 0
  local log = {}
  lab.run(3000, function(t, lab)
    local p0, p1 = lab.p(0), lab.p(1)
    if p1.dead or C.inv(1) > 0 then return nil end
    local dx = p1.x - p0.x
    if dx > 30 then return "right" end
    if dx < -30 then return "left" end
    if t % 3 == 0 then return "attack" end
    return nil
  end, nil, { log = false, each = function(t)
    local p1 = lab.p(1)
    if p1.dead and not log.dead then log.dead = true; kills = kills + 1 end
    if not p1.dead and log.dead then log.dead = false
      lab.note(("E respawn after kill %d at t=%d: P1 armed=%s P0 armed=%s | %s"):format(kills, t, tostring(p1.sword), tostring(lab.p(0).sword), census()))
    end
  end, stop = function() return kills >= 6 and not lab.p(1).dead end })
end
