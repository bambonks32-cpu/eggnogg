-- ENV=flat. Hit resolution order: trades, same-tick deaths, posthumous throws, buffer decay in hitstop.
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
  local function aimprep(a0, a1)
    -- both hold aims for 8 ticks first
    lab.run(8, a0, a1, { log = false })
  end

  -- A: simultaneous stabs, aims (p0, p1); p1 presses d ticks after p0. Gap sweep.
  lab.section("A stab vs stab")
  local aims = { { "mid", nil }, { "high", "up" }, { "low", "down" } }
  for _, a0 in ipairs(aims) do
    for _, a1 in ipairs(aims) do
      local rows = {}
      for _, d in ipairs({ -3, -2, -1, 0, 1, 2, 3 }) do
        local cells = {}
        for gap = 16, 44, 4 do
          C.duel(gap, true, true, 800)
          aimprep(a0[2], a1[2])
          local in0 = { { 1, 60, a0[2] or "" } }
          local in1 = { { 1, 60, a1[2] or "" } }
          local t0, t1 = 4, 4 + d
          in0[#in0 + 1] = { t0, t0, "attack" }
          in1[#in1 + 1] = { t1, t1, "attack" }
          local r = C.trial(40, in0, in1)
          cells[#cells + 1] = C.cell(r)
        end
        rows[#rows + 1] = ("d%+d: %s"):format(d, table.concat(cells, " "))
      end
      lab.note(("A p0 %s vs p1 %s (gaps 16..44 step 4; K=p1 dies, R=p0 dies, X=both):"):format(a0[1], a1[1]))
      for _, r in ipairs(rows) do lab.note("   " .. r) end
    end
  end

  -- B: unarmed both, mirrored kills: p0 stabs unarmed p1 and p1 stabs unarmed? (both armed, both facing, high vs low)
  -- covered by A. B: loose-sword death on the same tick as own stab contact.
  lab.section("B sword death vs own stab same tick")
  for _, who in ipairs({ 0, 1 }) do
    for _, off in ipairs({ -2, -1, 0, 1, 2 }) do
      lab.reset()
      local att, vic = who, 1 - who
      local ax, vx = 800, 816
      if who == 1 then ax, vx = 816, 800 end
      C.put(att, ax, who == 0 and 1 or -1, true)
      C.put(vic, vx, who == 0 and -1 or 1, false)
      lab.run(10, nil, nil, { log = false })
      -- stab at tick 3 -> HP drop on tick 3 at gap 16. Sword hits attacker on tick 3+off.
      local sdir = who == 0 and 1 or -1
      local inA = { { 3, 3, "attack" } }
      local spawned = false
      local r = C.trial(30, who == 0 and inA or nil, who == 1 and inA or nil, { each = function(t)
        if not spawned and t == 2 + off then
          local p = lab.p(att)
          lethal(p.x - sdir * 3 - sdir, p.y - 4, sdir * 1.0, -0.075, vic)
          spawned = true
        end
      end })
      lab.note(("B attacker p%d stab hits on t3, sword hits attacker ~t%d: %s"):format(att, 3 + off, C.out(r)))
    end
  end

  -- C: throw vs stab: p1 throws at p0; p0 stabs p1 at tick d. Posthumous kill?
  lab.section("C throw then die")
  for _, gap in ipairs({ 40, 60 }) do
    local line = {}
    for d = 1, 30, 1 do
      C.duel(gap, true, true, 800)
      local deaths = {}
      local r = C.trial(80, { { 1, 60, "up" }, { d, d, "attack" } }, { { 1, 3, "left" }, { 1, 30, "attack" } })
      line[#line + 1] = ("%d:%s"):format(d, C.cell(r))
    end
    lab.note(("C gap %d p1 throws (left+attack held), p0 high stab at d: %s"):format(gap, table.concat(line, " ")))
  end
  -- C2: kill p1 after the throw release with lab.kill / with a loose sword, check the flying sword still kills p0
  for _, how in ipairs({ "kill", "sword" }) do
    C.duel(120, false, true, 700)
    local rel
    local r = C.trial(80, nil, { { 1, 3, "left" }, { 1, 30, "attack" } }, { each = function(t)
      if not rel then for _, th in ipairs(lab.things()) do if th.type == 2 then rel = t end end
        if rel then
          if how == "kill" then lab.kill(1) else local p = lab.p(1); lethal(p.x + 3, p.y - 4, -1, -0.075, 0) end
        end
      end
    end })
    lab.note(("C2 %s p1 right after its throw release (t%s): %s"):format(how, tostring(rel), C.out(r)))
  end

  -- D: buffer decay during hitstop. p0 jumps at s; p1 killed by a sword on tick 6 (frozen 7..12).
  -- p0 presses jump on tick 8 (inside the freeze). Does it jump on landing?
  lab.section("D buffer decay in hitstop")
  for _, kill in ipairs({ true, false }) do
    local line = {}
    for s = 1, 7 do
      lab.reset()
      C.put(0, 700, 1, true)
      C.put(1, 900, -1, false)
      lab.run(10, nil, nil, { log = false })
      if kill then lethal(890, 139.85, 1.0, -0.075, 0) end
      -- jump at tick 6-s-?: we vary the first jump tick so the landing comes at different live ticks after the freeze
      local first = -12 + s   -- may be negative: then jump happened before; we emulate by running pre-ticks
      local land, second
      local pre = 30
      -- reset again with pre-run: p0 jumps pre-run so that landing is near the freeze end
      lab.reset()
      C.put(0, 700, 1, true)
      C.put(1, 900, -1, false)
      lab.run(10, nil, nil, { log = false })
      lab.run(14 + s, { { 1, 1, "jump" } }, nil, { log = false })   -- jump; airborne ~34 ticks
      if kill then lethal(890, 139.85, 1.0, -0.075, 0) end      -- dies at tick 6 of the next run
      local takeoff2
      lab.run(40, { { 8, 8, "jump" } }, nil, { log = false, each = function(t)
        local p = lab.p(0)
        if not land and p.grounded then land = t end
        if land and not takeoff2 and p.vy < -1 then takeoff2 = t end
      end })
      line[#line + 1] = ("s%d:land%s jump%s"):format(s, tostring(land), tostring(takeoff2))
    end
    lab.note(("D kill=%s, press on t8: %s"):format(tostring(kill), table.concat(line, " | ")))
  end
end
