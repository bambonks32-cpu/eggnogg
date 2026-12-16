return { map = 0, settle_ticks = 0, run = function(lab)
  local PC = lab.include("plan_common"); local O = lab.include("openings")
  PC(lab, { opp = "none", unarmed_terrain = true, label = "m0-terrain-unarmed", actions = { "jump", "jj", "slidec" } })
end }
