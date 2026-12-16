-- shared body for b4 map tests: CASES = { {leader, L, Ly}, ... }
return function(lab, CASES, ACTS, RS, SEEDS, VINS)
  local C = lab.include("common")
  local P = lab.include("pushlib")
  for _, cs in ipairs(CASES) do
    local Lp, Lx, Ly = cs[1], cs[2], cs[3]
    local V = 1 - Lp
    lab.section(("leader p%d x%d y%s"):format(Lp, Lx, tostring(Ly)))
    local spots = {}
    for s = 1, SEEDS do
      local r = P.trial(lab, C, { leader = Lp, L = Lx, Ly = Ly, armed = cs.armed, seed = s * 7919 + 13, only_spawn = true, lface = Lp == 0 and 1 or -1, vx0 = cs.vx0 })
      local k = ("%.0f,%.0f"):format(r.sx, r.sy); spots[k] = (spots[k] or 0) + 1
    end
    local l = {} for k, v in pairs(spots) do l[#l + 1] = k .. "x" .. v end
    lab.note("spawns " .. table.concat(l, " "))
    for _, vin in ipairs(VINS) do
      for _, act in ipairs(ACTS) do
        local cells = {}
        for _, R in ipairs(RS) do
          local kill, ld, tot, ex = 0, 0, 0, nil
          for s = 1, SEEDS do
            local r = P.trial(lab, C, { leader = Lp, L = Lx, Ly = Ly, armed = cs.armed, seed = s * 7919 + 13, lface = Lp == 0 and 1 or -1, vx0 = cs.vx0,
              lin = P.approach(lab, Lp, V, R, act, 0), vin = vin[2], T = 150 })
            tot = tot + 1
            if r.vdeath then kill = kill + 1; ex = ex or ("t%d@%.0f,%.0f"):format(r.vdeath.t, r.vdeath.x, r.vdeath.y) end
            if r.ldeath then ld = ld + 1 end
          end
          cells[#cells + 1] = ("R%d:%d/%d%s%s"):format(R, kill, tot, ld > 0 and ("X" .. ld) or "", ex and ("[" .. ex .. "]") or "")
        end
        lab.note(("v=%-6s %-8s %s"):format(vin[1], act, table.concat(cells, " ")))
      end
    end
  end
end
