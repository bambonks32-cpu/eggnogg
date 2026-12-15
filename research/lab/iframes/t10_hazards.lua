-- ENV=hazards (and ENV=pits for the pit case). Invulnerability (0x7C poked) vs each hazard.
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local S = lab.spots
  lab.note("env " .. tostring(lab.env and lab.env.name))
  local function base()
    lab.reset()
    C.put(0, 560, 1, true)
    lab.place(1, { x = 800, y = 143.85, facing = -1, sword = false })
    lab.run(5, nil, nil, { log = false })
  end
  local function test(name, setup, n, in1)
    for _, inv in ipairs({ 0, 15, 300 }) do
      base()
      setup()
      lab.poke(1, 0x7C, "i32", inv)
      local dt, invAt
      lab.run(n or 80, nil, in1, { log = false, each = function(t)
        if not dt and lab.p(1).dead then dt = t; invAt = C.inv(1) end end })
      local p = lab.p(1)
      lab.note(("HAZ %s inv=%d: %s (inv left at death %s) end x%.1f y%.1f vx%.2f"):format(name, inv,
        dt and ("DIES t" .. dt) or "survives", tostring(invAt), p.x, p.y, p.vx))
    end
  end
  if S.spikes then
    test("ground spikes, dropped from 10px", function() lab.place(1, { x = 712, y = 133.85, facing = -1 }) end)
    test("ground spikes, walk onto", function() lab.place(1, { x = 670, y = 143.85, facing = 1 }) end, 60, "right")
    test("hanging spikes, jump into", function() lab.place(1, { x = 880, y = 143.85, facing = 1 }) end, 40, { { 1, 1, "jump" } })
    test("water, drop in", function() lab.place(1, { x = 936, y = 135, facing = 1 }) end)
    test("spike ball, walk into", function() lab.place(1, { x = 990, y = 143.85, facing = 1 }) end, 60, "right")
    test("spike ball, touching", function() lab.place(1, { x = 1008, y = 143.85, facing = 1 }) end, 20)
    -- mine: p0 lights it, p1 stands next to it when it blows (44 ticks after lighting)
    for _, inv in ipairs({ 0, 15 }) do
      for _, dx in ipairs({ 0, 12, 20, 28 }) do
        base()
        lab.place(0, { x = 584, y = 143.85, facing = 1 })
        lab.run(2, nil, nil, { log = false })
        lab.place(0, { x = 760, y = 143.85, facing = 1 })
        lab.place(1, { x = 584 + dx, y = 143.85, facing = -1 })
        local dt, invAt, vmax = nil, nil, 0
        lab.run(60, nil, nil, { log = false, each = function(t)
          if t == 32 then lab.poke(1, 0x7C, "i32", inv) end      -- invulnerable for ticks 33..47 (blast ~43)
          local p = lab.p(1)
          vmax = math.max(vmax, math.abs(p.vx))
          if not dt and p.dead then dt = t; invAt = C.inv(1) end end })
        lab.note(("HAZ mine blast dx=%d inv=%d (from t32): %s inv left %s; max |vx| %.2f; dead p0? %s"):format(dx, inv, dt and ("DIES t" .. dt) or "survives", tostring(invAt), vmax, tostring(lab.p(0).dead)))
      end
    end
  end
  if S.pit4 then
    local x = (S.pit4.x0 and (S.pit4.x0 + S.pit4.x1) / 2) or nil
    lab.note("pit4 spot: " .. tostring(x))
    if x then test("pit", function() lab.place(1, { x = x, y = 130, facing = 1 }) end, 200) end
  end
end
