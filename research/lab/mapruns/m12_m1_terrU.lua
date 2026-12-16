return { map = 1, settle_ticks = 0, run = function(lab)
  local PC = lab.include("plan_common"); local O = lab.include("openings")
  PC(lab, { opp = "none", label = "m1-terrain", actions = { "jump", "jj", "slidec" }, opening = O.m1terr, min_t = 164 })
end }
