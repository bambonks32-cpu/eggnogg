return { map = 0, settle_ticks = 0, run = function(lab)
  local PC = lab.include("plan_common"); local O = lab.include("openings")
  PC(lab, { opp = "idle", label = "m0-idle-fleche", actions = { "jump", "jj", "slidec" }, near_actions = { "slidec", "slide", "jump", "jj", "flecheu", "fleched", "throw", "wait" }, opening = O.fleche, min_t = 26, block_limit = 30 })
end }
