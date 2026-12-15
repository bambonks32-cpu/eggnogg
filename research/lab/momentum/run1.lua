return function(lab)
  local C = lab.include("common")
  local function ticks_to(tr, target)
    for t = 1, #tr do if math.abs(tr[t].vx) >= target then return t end end
    return -1
  end
  lab.section("A accel from standstill")
  for _, armed in ipairs({ false, true }) do
    for _, dir in ipairs({ 1, -1 }) do
      local x0 = dir == 1 and 545 or 1039
      C.setup(lab, x0, dir, armed, dir == 1 and 1045 or 539)
      local key = dir == 1 and "right" or "left"
      local tr = C.trace(lab, 150, key)
      local vmax = math.abs(tr[150].vx)
      lab.note(("accel armed=%s dir=%d vmax=%.4f t50=%d t90=%d t99=%d t100(>=vmax-0.001)=%d"):format(tostring(armed), dir, vmax,
        ticks_to(tr, 0.5 * vmax), ticks_to(tr, 0.9 * vmax), ticks_to(tr, 0.99 * vmax), ticks_to(tr, vmax - 0.001)))
      lab.note("  vx 1-30: " .. C.strace(tr, 1, 30))
      lab.note("  states: " .. C.states(tr))
      local d = {}
      for _, n in ipairs({ 10, 20, 30, 60, 100, 150 }) do d[#d + 1] = n .. ":" .. string.format("%.1f", math.abs(tr[n].x - x0)) end
      lab.note("  dist after n ticks: " .. table.concat(d, " "))
    end
  end
  lab.section("B release brake")
  for _, armed in ipairs({ false, true }) do
    for _, dir in ipairs({ 1, -1 }) do
      local x0 = dir == 1 and 545 or 1039
      C.setup(lab, x0, dir, armed, dir == 1 and 1045 or 539)
      local key = dir == 1 and "right" or "left"
      lab.run(80, key, nil, { log = false })
      local xs = lab.p(0).x
      local tr = C.trace(lab, 60, nil)
      local stop = -1
      for t = 1, #tr do if tr[t].vx == 0 then stop = t break end end
      lab.note(("release armed=%s dir=%d stop_tick=%d dist=%.2f final_x_delta=%.2f"):format(tostring(armed), dir, stop,
        math.abs((stop > 0 and tr[stop].x or tr[60].x) - xs), math.abs(tr[60].x - xs)))
      lab.note("  vx: " .. C.strace(tr, 1, 40))
      lab.note("  states: " .. C.states(tr))
    end
  end
  lab.section("C reverse")
  for _, armed in ipairs({ false, true }) do
    for _, dir in ipairs({ 1, -1 }) do
      local x0 = dir == 1 and 700 or 880
      C.setup(lab, x0, dir, armed, dir == 1 and 1045 or 539)
      local key = dir == 1 and "right" or "left"
      local back = dir == 1 and "left" or "right"
      lab.run(60, key, nil, { log = false })
      local xs = lab.p(0).x
      local vmax = math.abs(lab.p(0).vx)
      local tr = C.trace(lab, 80, back)
      local t0, tf, xmax = -1, -1, xs
      for t = 1, #tr do
        if (tr[t].x - xmax) * dir > 0 then xmax = tr[t].x end
        if t0 < 0 and tr[t].vx * dir <= 0 then t0 = t end
        if tf < 0 and -tr[t].vx * dir >= vmax - 0.001 then tf = t end
      end
      lab.note(("reverse armed=%s dir=%d vmax=%.3f t_vx_sign_flip=%d overshoot=%.2f t_full_back=%d"):format(tostring(armed), dir, vmax, t0,
        math.abs(xmax - xs), tf))
      lab.note("  vx: " .. C.strace(tr, 1, 30))
      lab.note("  facing: " .. (function() local s = {} for t = 1, 12 do s[#s+1] = tr[t].f end return table.concat(s, " ") end)())
      lab.note("  states: " .. C.states(tr))
    end
  end
  lab.section("D fencing walk")
  -- P0 armed at 760 facing right; P1 at 760+d facing toward or away; P0 holds toward/away
  for _, armed in ipairs({ true, false }) do
    for _, opf in ipairs({ -1, 1 }) do
      for _, hold in ipairs({ "right", "left" }) do
        local row = {}
        for _, d in ipairs({ 14, 20, 30, 40, 50, 56, 58, 60, 70, 100 }) do
          C.setup(lab, 700, 1, armed, 700 + d, armed)
          lab.place(1, { x = 700 + d, facing = opf })
          lab.run(2, nil, nil, { log = false })
          local tr = C.trace(lab, 6, hold)
          row[#row + 1] = ("d%d:%s/%.2f"):format(d, tr[6].st, tr[6].vx)
        end
        lab.note(("fence armed=%s opp_facing=%d hold=%s  %s"):format(tostring(armed), opf, hold, table.concat(row, " ")))
      end
    end
  end
  lab.section("D2 fencing walk speed curve")
  for _, armed in ipairs({ true, false }) do
    for _, hold in ipairs({ "right", "left" }) do
      C.setup(lab, 700, 1, armed, 740, armed)
      lab.place(1, { x = 740, facing = -1 })
      lab.run(2, nil, nil, { log = false })
      local tr = C.trace(lab, 30, hold, nil, nil)
      lab.note(("walk armed=%s hold=%s vx: %s | states %s"):format(tostring(armed), hold, C.strace(tr, 1, 25), C.states(tr)))
    end
  end
  lab.section("E force run near opponent")
  for _, armed in ipairs({ true, false }) do
    for _, combo in ipairs({ "down+right then jump", "jump only", "down+right+jump same", "right+jump", "down then right+jump" }) do
      C.setup(lab, 700, 1, armed, 740, armed)
      lab.place(1, { x = 760, facing = -1 })
      lab.run(6, nil, nil, { log = false })
      local inp
      if combo == "down+right then jump" then inp = { {1, 20, "down+right"}, {3, 3, "jump"}, {4, 40, "right"} }
      elseif combo == "jump only" then inp = { {1, 40, "right"}, {3, 3, "jump"} }
      elseif combo == "down+right+jump same" then inp = { {1, 1, "down+right+jump"}, {2, 40, "right"} }
      elseif combo == "right+jump" then inp = { {1, 1, "right+jump"}, {2, 40, "right"} }
      else inp = { {1, 5, "down"}, {6, 6, "down+right+jump"}, {7, 40, "right"} } end
      local tr = C.trace(lab, 40, inp)
      lab.note(("force armed=%s %s: states %s vx@10=%.2f vx@20=%.2f x@20=%.1f"):format(tostring(armed), combo, C.states(tr), tr[10].vx, tr[20].vx, tr[20].x))
    end
  end
end
