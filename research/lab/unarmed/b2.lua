-- b2: guard heights and timing, strike height after press, counter after block, follow-ups after hit
local AIMS = { "mid", "up", "down" }
local function d(a) return a == "mid" and "" or a end
return function(L) lab = L
  -- aim dynamics for unarmed stance: 0xc0 and hand y 0x58 while holding up then down then nothing
  setup(760, 1, 900, -1)
  local s = ""
  lab.run(24, { { 1, 8, "up" }, { 9, 16, "down" } }, nil, { log = false, each = function(t)
    s = s .. fmt(" %d:%.0f/%.1f", t, F(0, 0xc0, "f32"), F(0, 0x58, "f32")) end })
  N("AIM unarmed up1-8 down9-16 none17-24 (0xc0/handY):%s", s)
  -- A: settled attacker aim a, victim v1 -> v2 at tick s relative to press (press at tick 12)
  lab.section("A guard switch timing")
  for _, kind in ipairs({ { "punch", 14 }, { "kick", 28 } }) do
    for _, a in ipairs(AIMS) do
      for _, v1 in ipairs(AIMS) do
        for _, v2 in ipairs(AIMS) do
          if v1 ~= v2 then
            local line = ""
            for sw = -6, 8 do
              setup(760, 1, 760 + kind[2], -1)
              local P = 12
              local in0 = { { P, P, "attack" } }
              if a ~= "mid" then in0[2] = { 1, 60, a } end
              local in1 = {}
              if v1 ~= "mid" then in1[#in1 + 1] = { 1, P + sw - 1, v1 } end
              if v2 ~= "mid" then in1[#in1 + 1] = { P + sw, 60, v2 } end
              local r = rec(60, in0, in1)
              line = line .. ((r.p[1].dmg > 0) and "H" or (r.p[0].dmg > 0 and "c" or "."))
            end
            N("GSW %s att=%s vic %s->%s switch -6..+8: %s", kind[1], a, v1, v2, line)
          end
        end
      end
    end
  end
  -- B: attacker changes aim after the press (victim settled at a1)
  lab.section("B attacker aim change after press")
  for _, kind in ipairs({ { "punch", 14 }, { "kick", 28 } }) do
    for _, a1 in ipairs(AIMS) do
      for _, a2 in ipairs(AIMS) do
        if a1 ~= a2 then
          local line = ""
          for sw = 0, 8 do
            setup(760, 1, 760 + kind[2], -1)
            local P = 12
            local in0 = { { P, P, "attack" } }
            if a1 ~= "mid" then in0[#in0 + 1] = { 1, P + sw - 1, a1 } end
            if a2 ~= "mid" then in0[#in0 + 1] = { P + sw, 60, a2 } end
            local in1 = (a1 ~= "mid") and a1 or nil
            local r = rec(60, in0, in1)
            line = line .. ((r.p[1].dmg > 0) and "H" or ".")
          end
          N("ASW %s victim=%s att %s->%s at press+0..8: %s", kind[1], a1, a1, a2, line)
        end
      end
    end
  end
  -- C: counter after a block: victim (P1) presses attack (with dir) at tick k after the attacker's press
  lab.section("C counter after block")
  for _, kind in ipairs({ { "punch", 14 }, { "kick", 28 } }) do
    for _, vd in ipairs({ "", "up", "down", "left" }) do
      local line = ""
      for k = 1, 26 do
        setup(760, 1, 760 + kind[2], -1)
        local in1 = { { k, k, cat(vd, "attack") } }
        if vd == "up" or vd == "down" then in1[2] = { k, 60, vd } end
        local r = rec(70, { { 1, 1, "attack" } }, in1)
        local c = "."
        if r.p[0].dmg > 0 and r.p[1].dmg > 0 then c = "T" elseif r.p[0].dmg > 0 then c = (r.p[0].dmg >= 24 and "B" or "A") elseif r.p[1].dmg > 0 then c = "v" end
        line = line .. c
      end
      N("CTR %s victim counter dir=%s k=1..26: %s  (A=attacker hit, B=attacker hit for >=24, v=victim hit, T=both)", kind[1], vd == "" and "none" or vd, line)
    end
  end
  -- D: after a hit (from the front, victim guard up so a mid strike lands), victim tries to escape the follow-up
  lab.section("D follow-up vs escape")
  local escapes = {
    none = function(t) return "up" end,
    guardmid = function(t) return nil end,         -- releases up -> mid guard during stun
    guarddown = function(t) return "down" end,
    jumpmash = function(t) return (t % 2 == 0) and "up+jump" or "up" end,
    atkmash = function(t) return (t % 2 == 0) and "up+attack" or "up" end,
    back = function(t) return "right" end,
    duck = function(t) return (t % 2 == 0) and "down+jump" or "down" end,
  }
  local order = { "none", "guardmid", "guarddown", "jumpmash", "atkmash", "back", "duck" }
  for _, kind in ipairs({ { "punch", 14 }, { "kick", 28 } }) do
    for _, fa in ipairs({ "", "down" }) do
      for _, en in ipairs(order) do
        setup(760, 1, 760 + kind[2], -1)
        -- victim holds up for the first 12 ticks so the first strike (mid or down) lands
        local esc = escapes[en]
        local in1 = function(t, lab) if t <= 14 then return "up" end return esc(t) end
        -- attacker: press attack at 12, then re-press every time it is back in stance
        local last = false
        local in0 = function(t, lab)
          local b = fa
          if t >= 12 and S(0) == "stance" and not last then b = cat(fa, "attack"); last = true else last = false end
          return b
        end
        local r = rec(200, { { 1, 200, fa ~= "" and fa or "" } } and in0, in1)
        N("FUP %s att=%s escape=%s -> vic hits[%s] dead=%s ; att hits[%s]", kind[1], fa == "" and "mid" or fa, en, hs(r.p[1]), tostring(r.p[1].dead), hs(r.p[0]))
      end
    end
  end
end
