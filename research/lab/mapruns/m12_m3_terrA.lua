return { map = 3, settle_ticks = 0, run = function(lab)
  local PC = lab.include("plan_common"); local O = lab.include("openings")
  PC(lab, { opp = "none", label = "m3-terrain-armed", actions = { "jump", "jj", "slidec" } })
end }
