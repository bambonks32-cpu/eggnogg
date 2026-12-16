-- Session 2, Q5: frame advantage. For each scenario: contact tick, and the first tick on which a FRESH press of
-- jump (or attack) by the attacker / the victim acts on that very tick ("first actionable tick").
-- Advantage = victim's first actionable tick - attacker's first actionable tick (positive = attacker acts first).
-- Ticks count from 1 = the attack press. MAP = maps/geo_flat (run through run_geo.sh flat).
return function(lab)
  local C = lab.include("c2"); C.init(lab)
  local X0 = 1300

  local function F(spec)   -- input spec -> function(t)
    if spec == nil then return function() return nil end end
    if type(spec) == "table" and spec.factory then return spec.factory() end
    if type(spec) == "string" then return function() return spec end end
    if type(spec) == "function" then return spec end
    return function(t)
      local s = {}
      for _, seg in ipairs(spec) do if t >= seg[1] and t <= seg[2] then s[#s + 1] = seg[3] end end
      return #s > 0 and table.concat(s, "+") or nil
    end
  end
  local function plus(f, T, b) return function(t, l) local o = f(t, l); if t == T then return o and (o .. "+" .. b) or b end return o end end

  -- scenario: setup(gap) places players and runs a preroll; a = 0 attacker (left, facing right), v = 1
  local function std(gap, swa, swv, pre0, pre1)
    lab.reset()
    C.put(0, X0, 1, swa); C.put(1, X0 + gap, -1, swv)
    lab.run(22, F(pre0), F(pre1), { log = false })
  end
  local function runup(gap, swa, swv, pre1)  -- attacker 150 px further back
    lab.reset()
    C.put(0, X0 - 150, 1, swa); C.put(1, X0 + gap, -1, swv)
    lab.run(22, nil, F(pre1), { log = false })
  end
  local function trig(aim, par, extra)    -- run toward, press attack when gap <= par (extra: hold attack n ticks)
    return { factory = function() return trig1(aim, par, extra) end }
  end
  function trig1(aim, par, extra)
    local fired
    return function(t, l)
      local s = "right" .. (aim and ("+" .. aim) or "")
      local g = math.abs(l.p(0).x - l.p(1).x)
      if not fired and g <= par and t >= 20 then fired = t end
      if fired and t <= fired + (extra or 0) then s = s .. "+attack" end
      return s
    end
  end

  local SC = {
    { "stab M whiff (gap 90 vs U)", function() std(90, true, false) end, { { 1, 1, "attack" } }, nil },
    { "stab M blocked gap 20", function() std(20, true, true) end, { { 1, 1, "attack" } }, nil },
    { "stab M blocked gap 30", function() std(30, true, true) end, { { 1, 1, "attack" } }, nil },
    { "stab M blocked gap 40", function() std(40, true, true) end, { { 1, 1, "attack" } }, nil },
    { "stab H blocked gap 30", function() std(30, true, true, "up", "up") end, { { 1, 60, "up" }, { 1, 1, "attack" } }, "up" },
    { "stab L blocked gap 30", function() std(30, true, true, "down", "down") end, { { 1, 60, "down" }, { 1, 1, "attack" } }, "down" },
    { "stab H into mid bind gap 20 (offbalance)", function() std(20, true, true, "up", nil) end, { { 1, 60, "up" }, { 1, 1, "attack" } }, nil },
    { "stab M into high bind gap 20 (self-offb.)", function() std(20, true, true, nil, "up") end, { { 1, 1, "attack" } }, "up" },
    { "press disarm gap 20 (up 4 then attack)", function() std(20, true, true) end, { { 1, 60, "up" }, { 5, 5, "attack" } }, nil },
    { "fleche M blocked (trig 40)", function() runup(40, true, true) end, trig(nil, 40), nil },
    { "fleche M whiff (vs far U)", function() runup(300, true, false) end, trig(nil, 400), nil },
    { "throw M blocked (trig 120)", function() runup(160, true, true) end, trig(nil, 999, 20), nil },
    { "jstab k12 blocked gap 28", function() std(28, true, true) end, { { 1, 1, "jump" }, { 1, 60, "right" }, { 13, 13, "attack" } }, nil },
    { "jstab k12 whiff", function() std(140, true, false) end, { { 1, 1, "jump" }, { 1, 60, "right" }, { 13, 13, "attack" } }, nil },
    { "punch U hit gap 14", function() std(14, false, false, "up", nil) end, { { 1, 60, "up" }, { 1, 1, "attack" } }, nil },
    { "punch M blocked gap 14", function() std(14, false, false) end, { { 1, 1, "attack" } }, nil },
    { "punch U whiff over ducker gap 14", function() std(14, false, false, "up", { { 10, 10, "down+jump" }, { 10, 99, "down" } }) end, { { 1, 60, "up" }, { 1, 1, "attack" } }, "down" },
    { "kick U hit gap 28", function() std(28, false, false, "up", nil) end, { { 1, 60, "up" }, { 1, 1, "attack" } }, nil },
    { "kick M blocked gap 28", function() std(28, false, false) end, { { 1, 1, "attack" } }, nil },
    { "kick whiff gap 60", function() std(60, false, false) end, { { 1, 1, "attack" } }, nil },
    { "hop kick hit (trig 30, victim up)", function() runup(30, false, false, "up") end, trig(nil, 30), "up" },
    { "hop kick blocked (trig 30)", function() runup(30, false, false) end, trig(nil, 30), nil },
    { "air kick hit (jump gap 44 k14, victim up)", function() std(44, false, false, nil, "up") end, { { 1, 1, "jump" }, { 1, 60, "right" }, { 15, 15, "attack" } }, "up" },
    { "air kick blocked (jump gap 44 k14)", function() std(44, false, false) end, { { 1, 1, "jump" }, { 1, 60, "right" }, { 15, 15, "attack" } }, nil },
    { "air kick vs armed mid (disarm)", function() std(44, false, true) end, { { 1, 1, "jump" }, { 1, 60, "right" }, { 15, 15, "attack" } }, nil },
    { "kick vs armed mid gap 30 (disarm)", function() std(30, false, true) end, { { 1, 1, "attack" } }, nil },
    { "punch vs armed high gap 16 (offbalance)", function() std(16, false, true, nil, "up") end, { { 1, 1, "attack" } }, "up" },
  }

  local function first_act(sc, who, btn, from)
    for T = from or 1, (from or 1) + 70 do
      sc[2]()
      local fa, fv = F(sc[3]), F(sc[4])
      if who == 0 then fa = plus(fa, T, btn) else fv = plus(fv, T, btn) end
      local acted = false
      local prev = nil
      lab.run(T, fa, fv, { log = false, each = function(t, l)
        if t == T then
          local s = C.stname(who)
          if btn == "jump" then acted = (s == "jump" and prev ~= "jump" and lab.p(who).vy < 0)
          else acted = (s ~= prev) and (s == "stab" or s == "punch" or s == "kick" or s == "throw") end
        end
        prev = C.stname(who)
      end })
      if acted then return T end
    end
    return nil
  end

  for _, sc in ipairs(SC) do
    sc[2]()
    local log = {}
    local ch, r = C.trial(170, 0, 1, F(sc[3]), F(sc[4]), { each = function(t, l)
      local s0, s1 = C.stname(0), C.stname(1)
      if s0 ~= log.s0 or s1 ~= log.s1 then log[#log + 1] = ("%d:%s/%s"):format(t, s0, s1); log.s0, log.s1 = s0, s1 end
    end })
    local contact = r.vh or r.vst or r.vb or r.vdis or r.kd
    local from = contact and (contact + 1) or 2
    local aj, aa = first_act(sc, 0, "jump", from), first_act(sc, 0, "attack", from)
    local vj, va = first_act(sc, 1, "jump", from), first_act(sc, 1, "attack", from)
    local function mn(x, y) if x and y then return math.min(x, y) end return x or y end
    local A, V = mn(aj, aa), mn(vj, va)
    lab.note(("F %-42s | out %s contact %s | att jump %s atk %s | vic jump %s atk %s | adv %s"):format(sc[1], ch,
      tostring(contact), tostring(aj), tostring(aa), tostring(vj), tostring(va),
      (A and V) and tostring(V - A) or "?"))
    lab.note("  states " .. table.concat(log, " "))
  end
end
