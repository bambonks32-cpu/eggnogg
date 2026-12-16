return { map = 0, settle_ticks = 0, run = function(lab)
  local PC = lab.include("plan_common")
  local acts = { "jump", "jj", "slide", "slidec", "throw", "flecheu", "fleched", "wait" }
  PC(lab, { sel = 0, opp = "idle", label = "idle-throwopen", actions = acts,
    opening = { t = 1, name = "open_throw", parts = { { 0, "right", 1 }, { 1, "right+attack", 18 } } } })
  PC(lab, { sel = 0, opp = "idle", label = "idle-flecheopen", actions = acts,
    opening = { t = 1, name = "open_fleche", parts = { { 0, "right+up", 7 }, { 7, "right+up+attack", 1 }, { 8, "right+up", 10 } } } })
end }
