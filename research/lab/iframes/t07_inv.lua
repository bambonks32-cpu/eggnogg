-- MAP=map_ifr. Invulnerability windows vs attacks; hitting while invulnerable; room-entry freeze buffers.
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local NAMES = { [0x428550] = "stance", [0x428ab0] = "run", [0x428f80] = "jump", [0x4262b0] = "duck", [0x41e4a0] = "punch",
    [0x424680] = "kick", [0x4272f0] = "stab", [0x427000] = "throw", [0x427ca0] = "stun", [0x41f5f0] = "dead" }
  local function sname(i) local v = lab.peek(i, 0x158, "u32") return NAMES[v] or ("%x"):format(v) end
  local function lethal(x, y, vx, vy, owner)
    local s = lab.spawn_sword(x, y, vx, vy, owner or 0)
    lab.poke(s, 0x89, "u8", 0)
    return s
  end

  -- respawned p1 state at tick 120+j, saved
  lab.reset()
  C.put(0, 1250, 1, true)
  C.put(1, 1350, -1, true)
  lab.run(10, nil, nil, { log = false })
  lab.kill(1)
  local snaps = {}
  for t = 1, 160 do
    lab.run(1, nil, nil, { log = false })
    if t >= 118 then snaps[t] = lab.save() end
  end
  lab.load(snaps[120])
  lab.note(("respawn: p1 %s, p0 %s"):format(C.snap(1), C.snap(0)))

  -- A: attacks against the respawned player at contact tick 120+j.
  lab.section("A attacks vs respawn invulnerability")
  local attacks = {
    { "stab g16", true, 16, { { 1, 1, "attack" } } },
    { "punch g12 up", false, 12, { { 1, 6, "up" }, { 6, 6, "attack" } } },
    { "kick g24 up", false, 24, { { 1, 6, "up" }, { 6, 6, "attack" } } },
    { "loose sword", nil },
    { "held tip walk", true, 22, "right" },
  }
  for _, unarmed in ipairs({ true, false }) do
    for _, at in ipairs(attacks) do
      local line = {}
      for j = 0, 24 do
        local t0 = 118 + j
        if not snaps[t0] then break end
        lab.load(snaps[t0])
        if unarmed then lab.poke(1, 0x11, "u8", 1) end
        local p1 = lab.p(1)
        local kill, hit, dt
        if at[2] == nil then
          lethal(p1.x - 3, p1.y - 4, 1.0, -0.075, 0)
          local r = C.trial(30, nil, nil)
          kill, hit = r.d[1], r.hit[1]
        else
          lab.place(0, { x = p1.x - at[3], y = p1.y, facing = 1, sword = at[2] })
          lab.poke(1, 0x98, "i8", -1)
          local r = C.trial(30, at[4], nil)
          kill, hit = r.d[1], r.hit[1]
        end
        line[#line + 1] = ("%d:%s%s"):format(t0, kill and ("K" .. (t0 + kill)) or ".", hit and not kill and ("h" .. (t0 + hit) .. "hp" .. C.hp(1)) or "")
      end
      lab.note(("A %s victim %s (start tick: outcome Kabs): %s"):format(at[1], unarmed and "unarmed" or "armed", table.concat(line, " ")))
    end
  end

  -- B: the respawned player attacks during its own invulnerability (p0 unarmed adjacent)
  lab.section("B hit during own invulnerability")
  for _, mode in ipairs({ "stab", "held tip", "punch", "loose" }) do
    local line = {}
    for j = 0, 20 do
      local t0 = 118 + j
      lab.load(snaps[t0])
      local p1 = lab.p(1)
      local r
      if mode == "stab" then
        lab.place(0, { x = p1.x - 16, y = p1.y, facing = 1, sword = false })
        lab.poke(1, 0x98, "i8", -1)
        r = C.trial(30, nil, { { 1, 1, "attack" } })
      elseif mode == "held tip" then
        lab.place(0, { x = p1.x - 40, y = p1.y, facing = 1, sword = false })
        lab.poke(1, 0x98, "i8", -1)
        r = C.trial(30, "right", nil)
      elseif mode == "punch" then
        lab.place(0, { x = p1.x - 12, y = p1.y, facing = 1, sword = false })
        lab.poke(1, 0x11, "u8", 1)
        lab.poke(1, 0x98, "i8", -1)
        r = C.trial(30, nil, { { 1, 6, "up" }, { 6, 6, "attack" } })
      else
        lab.place(0, { x = p1.x - 40, y = p1.y, facing = 1, sword = false })
        lethal(p1.x - 6, p1.y - 4, 1.0, -0.075, 0)   -- sword passing through the invulnerable p1 first
        r = C.trial(30, nil, nil)
      end
      line[#line + 1] = ("%d:inv%d %s"):format(t0, C.inv(1), C.cell(r))
    end
    lab.note(("B %s: %s"):format(mode, table.concat(line, " ")))
  end

  -- C: room entry. p0 leader enters room 3 from the top step; p1 frozen.
  lab.section("C room entry")
  lab.reset()
  lab.kill(1)
  C.put(0, 1560, 1, true, 60)
  local E
  local rsnap = {}
  for t = 1, 120 do
    lab.run(1, "right", nil, { log = false })
    if not E and C.frz(1) > 0 then E = t end
    if E then rsnap[t - E] = lab.save() end
    if E and t - E > 70 then break end
  end
  lab.load(rsnap[0])
  lab.note(("room entry at tick E=%d: p1 %s p0 %s"):format(E, C.snap(1), C.snap(0)))
  -- C1: p1 presses during the freeze
  for _, btn in ipairs({ "jump", "attack", "hold jump", "hold attack", "hold up", "hold right" }) do
    local line = {}
    for j = 0, 44, 2 do
      lab.load(rsnap[0])
      local inp = btn:find("hold") and { { j + 1, 200, btn:gsub("hold ", "") } } or { { j + 1, j + 1, btn } }
      local first, what
      lab.run(60, nil, inp, { log = false, each = function(t)
        local p = lab.p(1)
        local s = sname(1)
        if not first and (p.vy < -1 or s == "stab" or s == "throw" or math.abs(p.vx) > 0.05) then first = t; what = s end
      end })
      line[#line + 1] = ("%d>%s%s"):format(j + 1, tostring(first), what and ("(" .. what .. ")") or "")
    end
    lab.note(("C1 p1 %s at tick (after entry) > first action tick: %s"):format(btn, table.concat(line, " ")))
  end
  -- C2: p0 stabs / sword hits the frozen p1 at E+j
  for _, mode in ipairs({ "stab", "loose", "run into" }) do
    local line = {}
    for j = 0, 50, 1 do
      if not rsnap[j] then break end
      lab.load(rsnap[j])
      lab.poke(1, 0x11, "u8", 1)
      local p1 = lab.p(1)
      local r
      if mode == "stab" then
        lab.place(0, { x = p1.x - 16, y = p1.y, facing = 1, sword = true })
        r = C.trial(25, { { 1, 1, "attack" } }, nil)
      elseif mode == "loose" then
        lethal(p1.x - 3, p1.y - 4, 1.0, -0.075, 0)
        r = C.trial(25, nil, nil)
      else
        lab.place(0, { x = p1.x - 30, y = p1.y, facing = 1, sword = true })
        r = C.trial(25, "right", nil)
      end
      line[#line + 1] = ("%d:%s"):format(j, r.d[1] and ("K+" .. r.d[1]) or (r.d[0] and "R" or "."))
    end
    lab.note(("C2 %s vs frozen/inv p1, start at E+j: %s"):format(mode, table.concat(line, " ")))
  end
  -- C3: is the frozen player solid? p0 walks into it; and its held sword lethal while frozen?
  lab.load(rsnap[2])
  local p1 = lab.p(1)
  lab.place(0, { x = p1.x - 40, y = p1.y, facing = 1, sword = false })
  lab.run(30, "right", nil, { log = false, each = function(t)
    if t % 3 == 0 then lab.note(("C3 t%d p0 x%.1f y%.1f st%s | p1 x%.1f y%.1f frz%d inv%d fl80=%x"):format(t, lab.p(0).x, lab.p(0).y, sname(0), lab.p(1).x, lab.p(1).y, C.frz(1), C.inv(1), lab.peek(1, 0x80, "u32"))) end
  end })
end
