-- Shared body: replay named routes, seed sweep, timing windows. ROUTES = { {label, opp, unarmed, plan string}, ... }
return function(lab, ROUTES, opts)
  opts = opts or {}
  local P = lab.include("planner"); local R = lab.include("replay"); local C = lab.include("common")
  for _, rt in ipairs(ROUTES) do
    local label, opp, unarmed, str = rt[1], rt[2], rt[3], rt[4]
    local plan = R.parse(lab, str)
    local spec = R.spec(lab, opp, unarmed, nil)
    local s = P.sim(lab, plan, spec)
    lab.note(("ROUTE %s seedR %s splits %s p1deaths %s"):format(label, R.res(s), C.fmt_splits(s), C.list(s.d1)))
    if opp ~= "none" and (opts.seeds or 0) > 0 then
      local res, okn, sum, worst, best = {}, 0, 0, 0, 1e9
      for seed = 1, opts.seeds do
        local s2 = P.sim(lab, plan, R.spec(lab, opp, unarmed, seed * 7919))
        res[#res + 1] = R.res(s2)
        if s2.t_end then okn = okn + 1; sum = sum + s2.t_end; worst = math.max(worst, s2.t_end); best = math.min(best, s2.t_end) end
      end
      lab.note(("SEEDS %s ok %d/%d mean %s best %s worst %s | %s"):format(label, okn, opts.seeds,
        okn > 0 and ("%.0f"):format(sum / okn) or "-", okn > 0 and best or "-", okn > 0 and worst or "-", table.concat(res, " ")))
    end
    if (opts.win or 0) > 0 then
      local w = P.windows(lab, plan, spec, opts.win)
      for i, g in ipairs(plan) do lab.note(("WIN %s %s@%d: %s"):format(label, g.name, g.t, table.concat(w[i], " "))) end
    end
  end
end
