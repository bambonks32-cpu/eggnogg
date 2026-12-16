return { map = 2, settle_ticks = 0, run = function(lab)
  local PC = lab.include("plan_common"); local O = lab.include("openings")
  PC(lab, { opp = "cpu", label = "m2-cpu", actions = { "jump", "jj" }, near_actions = { "slidec", "slide", "jump", "jj", "throwd", "wait" }, opening = O.throwd3, min_t = 39, stuck = 60, block_limit = 200 })
end }
