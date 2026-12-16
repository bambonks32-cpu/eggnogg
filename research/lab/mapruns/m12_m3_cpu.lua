return { map = 3, settle_ticks = 0, run = function(lab)
  local PC = lab.include("plan_common"); local O = lab.include("openings")
  PC(lab, { opp = "cpu", label = "m3-cpu", actions = { "jump", "jj" }, near_actions = { "slidec", "slide", "jump", "jj", "throwd", "wait" }, opening = O.throwd, min_t = 41 })
end }
