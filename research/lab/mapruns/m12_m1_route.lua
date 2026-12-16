return { map = 1, settle_ticks = 0, run = function(lab)
  local PC = lab.include("plan_common"); local O = lab.include("openings")
  PC(lab, { opp = "idle", label = "m1-idle", actions = { "jump", "jj", "slidec" }, near_actions = { "slidec", "slide", "jump", "jj", "throw", "fleche", "wait" }, opening = O.m1idle, min_t = 186 })
  PC(lab, { opp = "cpu", label = "m1-cpu", actions = { "jump", "jj", "slidec" }, near_actions = { "slidec", "slide", "jump", "jj", "throw", "fleche", "wait" }, opening = O.m1cpu, min_t = 184 })
end }
