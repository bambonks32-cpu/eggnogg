-- single-action push on built-in maps: CASES = { {leader, L, Ly, armed=, vx0=} }
return function(lab, CASES, ACTS, RS, SEEDS, VINS, KS)
  local C = lab.include("common")
  local P = lab.include("pushlib")
  for _, cs in ipairs(CASES) do
    local Lp = cs[1]; local V = 1 - Lp
    lab.section(("leader p%d x%d"):format(Lp, cs[2]))
    for s = 1, SEEDS do
      local seed = s * 7919 + 13
      local r0 = P.trial(lab, C, { leader = Lp, L = cs[2], Ly = cs[3], armed = cs.armed, seed = seed, only_spawn = true, lface = Lp == 0 and 1 or -1, vx0 = cs.vx0 })
      for _, vin in ipairs(VINS) do
        for _, act in ipairs(ACTS) do
          local cells = {}
          for _, R in ipairs(RS) do
            for _, k in ipairs(KS) do
              local r = P.trial(lab, C, { leader = Lp, L = cs[2], Ly = cs[3], armed = cs.armed, seed = seed, lface = Lp == 0 and 1 or -1, vx0 = cs.vx0,
                lin = P.once(lab, Lp, V, R, act, k, 24), vin = vin[2], T = 150 })
              local c = "."
              if r.vdeath then c = (r.vdeath.y > r0.sy + 30) and "D" or "S" end
              if r.ldeath then c = c .. ((r.vdeath and r.ldeath.t > r.vdeath.t) and "x" or "X") end
              cells[#cells + 1] = ("%-3s"):format(c)
            end
          end
          lab.note(("spawn %.0f,%.0f v=%-6s %-8s %s"):format(r0.sx, r0.sy, vin[1], act, table.concat(cells, "")))
        end
      end
    end
  end
end
