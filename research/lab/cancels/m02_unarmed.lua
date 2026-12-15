return function(lab)
  local C = lab.include("common"); C.init(lab)
  local A = lab.include("actions")
  local L = A.make(C, lab, { armed = false })
  for _, k in ipairs({ "idle", "run_start", "run_turn", "glide", "jump_stand", "jump_run",
    "duck", "crawl", "slide", "attack_mid", "run_attack_tap", "run_attack_hold", "air_attack_tap", "run_jump_attack", "frozen" }) do
    L[k].name = "U_" .. L[k].name
    C.matrix(L[k])
  end
  -- punch: opponent within 22
  local L2 = A.make(C, lab, { armed = false, gap = 18, opp_armed = false })
  L2.attack_mid.name = "U_punch"; C.matrix(L2.attack_mid)
  L2.idle.name = "U_idle_near18"; C.matrix(L2.idle)
end
