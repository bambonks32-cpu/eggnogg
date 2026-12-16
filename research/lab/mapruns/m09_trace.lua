return { map = 0, settle_ticks = 0, run = function(lab)
  local P = lab.include("planner"); local TR = lab.include("trace_common")
  local A = P.A
  local plan = { { t = 1, name = "open_fleche", parts = { { 0, "right+up", 7 }, { 7, "right+up+attack", 1 }, { 8, "right+up", 10 } } } }
  for _, g in ipairs({ { "jump", 116 }, { "jump", 432 }, { "jump", 512 }, { "slidec", 524 }, { "slidec", 630 }, { "jump", 832 }, { "jump", 1096 }, { "jump", 1279 }, { "jump", 1439 }, { "slidec", 1513 }, { "jump", 1584 } }) do
    plan[#plan + 1] = { t = g[2], name = g[1], parts = A[g[1]].parts }
  end
  TR(lab, plan, { max = 3000 }, 150, 1700, 6)
end }
