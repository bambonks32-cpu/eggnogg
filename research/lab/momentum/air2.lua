return function(lab)
  local C = lab.include("common")
  lab.section("A3 bunny hop on flat")
  for _, armed in ipairs({ false, true }) do
    for _, pre in ipairs({ -2, 0, 1, 3, 5, 9, 10, 11, -1 }) do
      C.setup(lab, 545, 1, armed, 539)
      lab.run(50, "right", nil, { log = false })
      local start_x = lab.p(0).x
      local air_t, tr = 0, {}
      local N = 190
      lab.run(N, function(t, lab)
        local p = lab.p(0)
        if t == 1 then return "right+jump" end
        if pre == -2 then return "right" end -- plain run reference (no jump after t1?) 
        if not p.grounded then air_t = air_t + 1 else air_t = 0 end
        if pre >= 0 and not p.grounded and air_t == 36 - pre then return "right+jump" end
        if pre == -1 and p.grounded then return "right+jump" end
        return "right"
      end, nil, { log = false, each = function(t, lab)
        local p = lab.p(0)
        tr[t] = { x = p.x, vx = p.vx, g = p.grounded, vy = p.vy }
      end })
      local s, n = {}, 0
      for t = 2, #tr do if tr[t].vy < -2 and tr[t - 1].vy >= -2 then n = n + 1; s[#s + 1] = string.format("%d:%.2f", t, tr[t].vx) end end
      local g = 0 for t = 1, #tr do if tr[t].g then g = g + 1 end end
      lab.note(("bhop armed=%s pre=%d avg_speed=%.3f grounded_ticks=%d hops=%d takeoffs(t:vx)=%s"):format(tostring(armed), pre, (tr[N].x - start_x) / N, g, n + 1, table.concat(s, " ")))
    end
    -- reference plain run
    C.setup(lab, 545, 1, armed, 539)
    lab.run(50, "right", nil, { log = false })
    local sx = lab.p(0).x
    lab.run(190, "right", nil, { log = false })
    lab.note(("plain run armed=%s avg=%.3f"):format(tostring(armed), (lab.p(0).x - sx) / 190))
  end
  lab.section("A4 single jump from full run: cost vs run")
  for _, armed in ipairs({ false, true }) do
    for _, mode in ipairs({ "hold", "release_air", "back_air" }) do
      C.setup(lab, 545, 1, armed, 539)
      lab.run(90, "right", nil, { log = false })
      local sx = lab.p(0).x
      local tr = C.trace(lab, 120, function(t)
        if t == 1 then return "right+jump" end
        if mode == "hold" then return "right" end
        local air = C.sn(lab, 0) == "jump"
        if air then return mode == "back_air" and "left" or nil end
        return "right"
      end)
      local lt = -1 for t = 2, #tr do if tr[t].g and tr[t].st ~= "jump" then lt = t break end end
      local vr = armed and 2.1 or 2.52
      lab.note(("jump1 armed=%s mode=%s land_t=%d air_dist=%.1f run_same_ticks=%.1f vx_after_land=%.2f d120=%.1f run120=%.1f lost_ticks=%.1f"):format(tostring(armed), mode, lt,
        tr[lt].x - sx, vr * lt, tr[lt].vx, tr[120].x - sx, vr * 120, (vr * 120 - (tr[120].x - sx)) / vr))
    end
  end
  lab.section("A5 jump halving by run speed")
  for _, armed in ipairs({ false, true }) do
    local s = {}
    for _, k in ipairs({ 1, 3, 5, 10, 20, 40, 90 }) do
      C.setup(lab, 545, 1, armed, 539)
      lab.run(k, "right", nil, { log = false })
      local v0 = lab.p(0).vx
      local tr = C.trace(lab, 3, { {1, 1, "jump"} })
      s[#s + 1] = ("k%d:%.3f->%.3f"):format(k, v0, tr[1].vx)
    end
    lab.note(("halving armed=%s (no dir on jump tick) %s"):format(tostring(armed), table.concat(s, " ")))
  end
end
