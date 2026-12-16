return { map = 1, settle_ticks = 0, run = function(lab)
  local PC = lab.include("plan_common"); local O = lab.include("openings")
  PC(lab, { opp = "idle", label = "m1-idle", actions = { "jump", "jj" }, near_actions = { "slidec", "slide", "jump", "jj", "throw", "fleche", "wait" } })
end }
