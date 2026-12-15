return function(lab)
  local C = lab.include("common"); C.init(lab)
  local A = lab.include("actions")
  local L = A.make(C, lab, { armed = true })
  local t0 = os.clock()
  for _, k in ipairs({ "idle", "guard_up", "guard_down", "run_start", "run_turn", "glide", "jump_stand", "jump_run",
    "duck", "crawl", "slide", "attack_mid", "attack_high", "attack_low", "run_attack_tap", "run_attack_hold",
    "run_attack_hold_up", "run_attack_hold_down", "air_attack_tap", "air_attack_hold", "run_jump_attack", "frozen" }) do
    C.matrix(L[k])
  end
  lab.note(("time %.2f s"):format(os.clock() - t0))
end
