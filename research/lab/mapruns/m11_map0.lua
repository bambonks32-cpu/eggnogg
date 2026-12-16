return { map = 0, settle_ticks = 0, run = function(lab)
  local PC = lab.include("plan_common"); local O = lab.include("openings")
  PC(lab, { opp = "idle", label = "m0-idle-unarmed", actions = { "jump", "jj" }, near_actions = { "slidec", "slide", "jump", "jj", "wait" }, opening = O.throw })
  PC(lab, { opp = "idle", label = "m0-idle-armed", actions = { "jump", "jj" }, near_actions = { "slidec", "slide", "jump", "flecheu", "fleched", "throw", "wait" }, opening = O.fleche })
end }
