return function(lab)
  local C = lab.include("common"); C.init(lab)
  local A = lab.include("actions")
  local function S(name, N, setup, base, in1, extra)
    local s = { name = name, N = N, setup = setup, base = base or function() return 0 end, in1 = in1 }
    for k, v in pairs(extra or {}) do s[k] = v end
    C.matrix(s)
  end
  local J, AT, U, D, R, L = 2, 1, 32, 16, 4, 8
  -- 1 stun from an unblocked punch (p1 aims up, p0 unarmed mid)
  local function stunsetup(gap, s1)
    return function()
      C.place2(760, 1, false, 760 + gap, -1, s1 or false)
      lab.run(6, nil, "up", { log = false })
    end
  end
  S("stun_punch", 30, stunsetup(14), nil, function(t) return U + (t == 1 and AT or 0) end)
  S("stun_kick", 45, stunsetup(28), nil, function(t) return U + (t == 1 and AT or 0) end)
  -- 2 hitstop after p0 kills unarmed p1 with a stab
  S("killstab_hitstop", 32, function() C.place2(760, 1, true, 780, -1, false) end, function(t) return t == 1 and AT or 0 end)
  -- 3 respawn after death (rows 105..140)
  S("respawn", 140, function() C.place2(700, 1, true, 1000, -1, true); lab.kill(0) end, nil, nil, { from = 105 })
  -- 4 being blocked (my stab into a mid guard) and blocking (their stab into my mid guard)
  S("stab_blocked", 30, function() C.place2(760, 1, true, 800, -1, true) end, function(t) return t == 1 and AT or 0 end)
  S("blocking", 30, function() C.place2(760, 1, true, 800, -1, true) end, nil, function(t) return t == 1 and AT or 0 end)
  -- 5 unarmed strikes blocked
  S("U_punch_blocked", 25, function() C.place2(760, 1, false, 774, -1, false) end, function(t) return t == 1 and AT or 0 end)
  S("U_kick_blocked", 30, function() C.place2(760, 1, false, 788, -1, false) end, function(t) return t == 1 and AT or 0 end)
  -- 6 squashed (p1 falls on p0's head)
  S("squashed", 28, function()
      C.place2(760, 1, true, 900, -1, true)
      lab.place(1, { x = 762, y = 110, vy = 1 })
    end, nil, nil)
  -- 7 near duel (gap 40, facing each other)
  local N1 = A.make(C, lab, { armed = true, gap = 40, x0 = 760 })
  for _, k in ipairs({ "idle", "run_start", "run_turn", "attack_mid", "jump_stand", "duck" }) do
    N1[k].name = "NEAR_" .. N1[k].name; C.matrix(N1[k])
  end
  -- 8 player 1 as performer (opponent far)
  local P1 = A.make(C, lab, { armed = true, pi = 1 })
  for _, k in ipairs({ "idle", "run_start", "jump_stand", "attack_mid", "duck", "slide", "run_attack_tap", "air_attack_tap" }) do
    P1[k].name = "P1_" .. P1[k].name; C.matrix(P1[k])
  end
end
