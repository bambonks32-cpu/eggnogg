return function(lab)
  local C = lab.include("common")
  local function leave_tick(tr) for t = 1, #tr do if not tr[t].g and tr[t].st == "jump" then return t end end return -1 end
  local function land_tick(tr, from) for t = from + 1, #tr do if tr[t].g then return t end end return -1 end
  if false then lab.section("A1 standing jump air control (lower floor)")
  for _, armed in ipairs({ false, true }) do
    for _, hold in ipairs({ "none", "right", "left", "right_from_apex", "left_after_8" }) do
      C.setup(lab, 900, 1, armed, 1045)
      local inp = { {1, 1, "jump"} }
      if hold == "right" then inp[2] = { 1, 60, "right" } elseif hold == "left" then inp[2] = { 1, 60, "left" }
      elseif hold == "right_from_apex" then inp[2] = { 18, 60, "right" } elseif hold == "left_after_8" then inp[2] = { 1, 8, "right" }; inp[3] = { 9, 60, "left" } end
      local tr = C.trace(lab, 45, inp)
      local lt = land_tick(tr, 1)
      lab.note(("jump armed=%s hold=%s land_t=%d dx_total=%.2f apex_y=%.2f vx: %s"):format(tostring(armed), hold, lt, tr[lt > 0 and lt or 45].x - 900,
        (function() local m = 999 for t = 1, #tr do m = math.min(m, tr[t].y) end return m end)(), C.strace(tr, 1, 40)))
    end
  end
  end
  lab.section("A2 run off ledge at full speed")
  for _, armed in ipairs({ false, true }) do
    for _, hold in ipairs({ "right", "none_after_edge", "left_after_edge" }) do
      C.setup(lab, 540, 1, armed, 1045)
      local tr = C.trace(lab, 200, function(t, lab)
        local p = lab.p(0)
        if hold == "right" then return "right" end
        if p.x < 784 then return "right" end
        return hold == "left_after_edge" and "left" or nil
      end, nil, function(t, lab) return lab.p(0).grounded and lab.p(0).x > 790 end)
      local lv = leave_tick(tr)
      lab.note(("runoff armed=%s hold=%s leave_t=%d land_t=%d x_leave=%.1f x_land=%.1f vx from leave: %s"):format(tostring(armed), hold, lv, #tr,
        tr[lv].x, tr[#tr].x, C.strace(tr, lv - 1, #tr)))
    end
  end
  lab.section("A2b coyote jump from run-off: jump press at leave+c")
  for _, armed in ipairs({ false, true }) do
    local row = {}
    for c = -3, 8 do
      C.setup(lab, 540, 1, armed, 1045)
      local leave = nil
      local tr = C.trace(lab, 200, function(t, lab)
        local p = lab.p(0)
        if not leave and C.sn(lab, 0) == "jump" then leave = t end
        if c < 0 and p.x > 784 + c * 2.52 and p.x <= 784 + (c + 1) * 2.52 then return "right+jump" end
        if leave and t == leave + c then return "right+jump" end
        return "right"
      end, nil, function(t, lab) return t > 5 and lab.p(0).grounded and lab.p(0).x > 790 end)
      local miny = 999
      for t = 1, #tr do miny = math.min(miny, tr[t].y) end
      row[#row + 1] = ("c%d:land_x=%.0f miny=%.1f"):format(c, tr[#tr].x, miny)
    end
    lab.note(("coyote armed=%s %s"):format(tostring(armed), table.concat(row, " ")))
  end
  lab.section("A3 bunny hop (flat lower part is short; use full-run then hops, measure per hop)")
  for _, armed in ipairs({ false, true }) do
    for _, pre in ipairs({ 0, 1, 3, 5, 9, 10, -1 }) do
      -- pre = jump press this many ticks before predicted landing (0 = landing tick unknown: press on first grounded tick)
      C.setup(lab, 540, 1, armed, 1045)
      lab.run(60, "right", nil, { log = false })
      local hops, last_land, takeoffs = 0, nil, {}
      local tr = {}
      local start_x = lab.p(0).x
      local air_t = 0
      local airlen = 36
      local t0 = 0
      lab.run(240, function(t, lab)
        local p = lab.p(0)
        if t == 1 then return "right+jump" end
        if not p.grounded then air_t = air_t + 1 else air_t = 0 end
        if pre >= 0 and not p.grounded and air_t == airlen - pre then return "right+jump" end
        if pre == -1 and p.grounded then return "right+jump" end
        return "right"
      end, nil, { log = false, each = function(t, lab)
        local p = lab.p(0)
        tr[t] = { x = p.x, vx = p.vx, g = p.grounded, st = C.sn(lab, 0), vy = p.vy }
      end })
      local land, s = {}, {}
      for t = 2, #tr do if tr[t].vy < -2 and tr[t - 1].vy >= -2 then land[#land + 1] = t; s[#s + 1] = string.format("%d:%.2f", t, tr[t].vx) end end
      local avg = (tr[240].x - start_x) / 240
      lab.note(("bhop armed=%s pre=%d avg_speed=%.3f takeoffs(t:vx)=%s"):format(tostring(armed), pre, avg, table.concat(s, " ")))
    end
  end
end
