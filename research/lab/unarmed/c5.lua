-- c5: unarmed attacker (p0) vs armed defender (p1) holding a guard; ENV=flat
local function acode(r, v)
  local dis = not lab.p(v).sword
  if r.vdead and r.adead then return "T" end
  if r.vdead then return "K" end
  if r.adead then return dis and "x" or "X" end
  if dis then return r.vlost > 0 and "E" or "D" end
  if r.vlost > 0 then return "h" end
  return "."
end
local METH = {
  { "punch/kick aimU", { { 1, 100, "up" }, { 4, 4, "up+attack" } } },
  { "punch/kick aimM", { { 4, 4, "attack" } } },
  { "punch/kick aimD", { { 1, 100, "down" }, { 4, 4, "down+attack" } } },
  { "hop stance", { { 1, 1, "down+T+jump+attack" } } },
  { "hop run4 N", { { 1, 4, "T" }, { 5, 5, "T+attack" } } },
  { "hop run4 U", { { 1, 4, "T+up" }, { 5, 5, "up+T+attack" }, { 6, 100, "up" } } },
  { "hop run4 D", { { 1, 4, "T+down" }, { 5, 5, "down+T+attack" }, { 6, 100, "down" } } },
  { "runkick4 U", { { 1, 4, "T+up" }, { 5, 5, "up+attack" }, { 6, 100, "up" } } },
  { "runkick4 N", { { 1, 4, "T" }, { 5, 5, "attack" } } },
  { "runkick4 D", { { 1, 4, "T+down" }, { 5, 5, "down+attack" }, { 6, 100, "down" } } },
  { "airkick k10", { { 1, 1, "T+jump" }, { 1, 30, "T" }, { 10, 10, "attack" } } },
  { "airkick k15", { { 1, 1, "T+jump" }, { 1, 30, "T" }, { 15, 15, "attack" } } },
  { "airkick k20", { { 1, 1, "T+jump" }, { 1, 30, "T" }, { 20, 20, "attack" } } },
  { "airkick k25", { { 1, 1, "T+jump" }, { 1, 30, "T" }, { 25, 25, "attack" } } },
  { "jumpU k15", { { 1, 1, "T+jump" }, { 1, 30, "T+up" }, { 15, 15, "up+attack" } } },
  { "jumpD k15", { { 1, 1, "T+jump" }, { 1, 30, "T+down" }, { 15, 15, "down+attack" } } },
  { "slide", { { 1, 100, "T" }, { 0, 0, "SLIDE" } } },
  { "walk in", "T" },
}
return function(L) lab = L
  lab.section("A unarmed vs armed guard (p0 unarmed attacks p1 armed); cols gap 6..80 step 2")
  N("codes: K armed died, X unarmed died (x = and the sword was knocked loose), D disarmed no damage, E disarmed + damage, h damage only, . nothing, T both died")
  for _, g in ipairs({ { "up", "up" }, { "mid", nil }, { "down", "down" } }) do
    for _, m in ipairs(METH) do
      local s = ""
      for gap = 6, 80, 2 do
        setup2(0, 700, 1, 1, 700 + gap, -1, false, true)
        local ia = m[2]
        if type(ia) == "table" and ia[2] and ia[2][3] == "SLIDE" then
          ia = function(t) if lab.p(1).x - lab.p(0).x < gap - 0 and false then end
            if t <= 25 then return "T" end
            if t == 26 then return "down+jump" end
            return "down" end
          -- slide: run from 80 px further back
          put(0, 700 - 60, 1, false); lab.run(2, nil, nil, { log = false })
        end
        local r = trial(0, 1, ia, g[2], 120)
        s = s .. acode(r, 1)
      end
      N("UVA guard=%-4s %-16s %s", g[1], m[1], s)
    end
  end
  -- B punish a whiffed stab: armed p1 stabs at t1 from gap G (miss), unarmed p0 acts at tick k
  lab.section("B punish a whiffed stab")
  for _, G in ipairs({ 50, 60 }) do
    for _, act in ipairs({ { "hop", "down+T+jump+attack" }, { "kickU", "up+attack" }, { "airkick", "JUMPK" }, { "walkkick", "WALKK" } }) do
      local s = ""
      for k = 1, 40 do
        setup2(0, 700, 1, 1, 700 + G, -1, false, true)
        local ia
        if act[2] == "JUMPK" then ia = { { k, k, "T+jump" }, { k, k + 30, "T" }, { k + 14, k + 14, "attack" } }
        elseif act[2] == "WALKK" then ia = { { k, k + 6, "T+up" }, { k + 7, k + 7, "up+attack" }, { k + 8, k + 30, "up" } }
        elseif act[2] == "up+attack" then ia = { { k - 3, k + 40, "up" }, { k, k, "up+attack" } }
        else ia = { { k, k, act[2] } } end
        local r = trial(0, 1, ia, { { 1, 1, "attack" } }, 120)
        s = s .. acode(r, 1)
      end
      N("PUNISH stab-whiff gap%d %-8s action tick k=1..40: %s", G, act[1], s)
    end
  end
end
