return { map = 3, settle_ticks = 0, run = function(lab)
  local PC = lab.include("plan_common"); local O = lab.include("openings")
  PC(lab, { opp = "idle", label = "m3-idle-throw", actions = { "jump", "jj", "slidec" }, near_actions = { "slidec", "slide", "jump", "jj", "flecheu", "fleched", "throw", "wait" }, opening = O.throw, min_t = 30 })
end }
