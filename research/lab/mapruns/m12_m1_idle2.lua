return { map = 1, settle_ticks = 0, run = function(lab)
  local PC = lab.include("plan_common"); local O = lab.include("openings")
  PC(lab, { opp = "idle", label = "m1-idle-punch", actions = { "jump", "jj" }, near_actions = { "slidec", "slide", "jump", "jj", "throw", "fleche", "wait" }, opening = O.m1punch, min_t = 75, stuck = 90, block_limit = 200 })
  PC(lab, { opp = "idle", label = "m1-idle-slide", actions = { "jump", "jj" }, near_actions = { "slidec", "slide", "jump", "jj", "throw", "fleche", "wait" }, opening = O.slide, min_t = 91, stuck = 100, block_limit = 200 })
end }
