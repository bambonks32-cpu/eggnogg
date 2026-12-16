return { map = 2, settle_ticks = 0, run = function(lab)
  local PC = lab.include("plan_common"); local O = lab.include("openings")
  PC(lab, { opp = "idle", label = "m2-idle", actions = { "jump", "jj" }, near_actions = { "slidec", "slide", "jump", "jj", "flecheu", "fleched", "throw", "wait" }, opening = O.fswnd, min_t = 26, stuck = 60, block_limit = 200 })
end }
