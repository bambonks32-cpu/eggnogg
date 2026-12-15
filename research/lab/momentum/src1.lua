return function(lab)
  local C = lab.include("common")
  local function prep(armed, k, x0)
    C.setup(lab, x0 or 545, 1, armed, 1045)
    if k > 0 then lab.run(k, "right", nil, { log = false }) end
    return lab.p(0)
  end
  local function report(tag, armed, k, inp, n, x0)
    local p = prep(armed, k, x0)
    local xs, v0 = p.x, p.vx
    local tr = C.trace(lab, n, inp)
    local dx, mx, mxt = {}, 0, 0
    local px = xs
    for t = 1, #tr do
      local d = tr[t].x - px; px = tr[t].x
      dx[#dx + 1] = string.format("%.2f", d)
      if d > mx then mx = d; mxt = t end
    end
    local vrun = armed and 2.1 or 2.52
    lab.note(("%s armed=%s v0=%.2f maxdx=%.3f@%d d30=%.1f d60=%.1f (run30=%.1f run60=%.1f) states=%s"):format(tag, tostring(armed), v0, mx, mxt,
      tr[math.min(30, n)].x - xs, tr[math.min(60, n)].x - xs, (k > 0 and v0 or 0) * 30, (k > 0 and v0 or 0) * 60, C.states(tr)))
    lab.note("   dx: " .. table.concat(dx, " ", 1, math.min(40, #dx)))
    return tr
  end
  lab.section("L1 attack from full run, held h ticks (dir held)")
  for _, armed in ipairs({ true, false }) do
    for _, h in ipairs({ 1, 2, 4, 5, 6, 7, 8, 10, 14, 15, 16, 20, 40 }) do
      report("run+atk h=" .. h, armed, 90, { {1, 80, "right"}, {1, h, "attack"} }, 80)
    end
    -- release direction at the attack
    report("run+atk h=1 dir released", armed, 90, { {1, 1, "attack"} }, 80)
    report("run+atk h=20 dir released", armed, 90, { {1, 20, "attack"} }, 80)
    report("run+atk h=1 back held", armed, 90, { {1, 1, "attack"}, {1, 80, "left"} }, 80)
  end
  lab.section("L2 standing attacks (no opponent near)")
  for _, armed in ipairs({ true, false }) do
    for _, dirs in ipairs({ "", "right", "left", "down", "up" }) do
      local inp = { {1, 1, "attack"} }
      if dirs ~= "" then inp[2] = { 1, 60, dirs } end
      report("stand atk dir=" .. dirs, armed, 0, inp, 60, 700)
    end
  end
  lab.section("L2b punch near opponent (unarmed, opp at d)")
  for _, d in ipairs({ 14, 18, 22, 24, 30 }) do
    C.setup(lab, 700, 1, false, 700 + d, false)
    lab.place(1, { x = 700 + d, facing = -1 })
    local xs = lab.p(0).x
    local tr = C.trace(lab, 30, { {1, 1, "attack"} })
    local mx = 0
    for t = 2, #tr do mx = math.max(mx, tr[t].x - tr[t - 1].x) end
    lab.note(("punch d=%d states=%s maxdx=%.2f d30=%.1f p1x_moved=%.1f"):format(d, C.states(tr), mx, tr[30].x - xs, lab.p(1).x - 700 - d))
  end
  lab.section("L3 air attack carry: full run, jump at 1, attack at air tick a")
  for _, armed in ipairs({ true, false }) do
    report("jump only", armed, 90, { {1, 120, "right"}, {1, 1, "jump"} }, 120)
    report("jump only no dir", armed, 90, { {1, 1, "right+jump"} }, 120)
    for _, a in ipairs({ 1, 2, 3, 5, 8, 12, 17, 22, 26, 28, 30 }) do
      report("jump+atk@" .. a, armed, 90, { {1, 120, "right"}, {1, 1, "jump"}, {a + 1, a + 1, "attack"} }, 120)
    end
    for _, a in ipairs({ 5, 17 }) do
      report("jump+atk@" .. a .. " hold20", armed, 90, { {1, 120, "right"}, {1, 1, "jump"}, {a + 1, a + 20, "attack"} }, 120)
    end
  end
end
