return { map = 0, settle_ticks = 0, run = function(lab)
  local PC = lab.include("plan_common"); local O = lab.include("openings")
  PC(lab, { opp = "cpu", label = "m0-cpu-throwd", actions = { "jump", "jj" }, near_actions = { "slidec", "slide", "jump", "jj", "throwd", "wait" }, opening = O.throwd, min_t = 41 })
end }
