return { map = 0, settle_ticks = 0, run = function(lab)
  local PC = lab.include("plan_common")
  PC(lab, { sel = 0, opp = "none", unarmed_terrain = true, label = "terrain-unarmed", actions = { "jump" } })
  PC(lab, { sel = 0, opp = "none", label = "terrain-armed", actions = { "jump", "slide" } })
end }
