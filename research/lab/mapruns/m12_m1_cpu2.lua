return { map = 1, settle_ticks = 0, run = function(lab)
  local PC = lab.include("plan_common"); local O = lab.include("openings")
  PC(lab, { opp = "cpu", label = "m1-cpu-slide", actions = { "jump", "jj" }, near_actions = { "slidec", "slide", "jump", "jj", "throw", "fleche", "wait" }, opening = O.slide, min_t = 80, stuck = 90, block_limit = 200 })
end }
