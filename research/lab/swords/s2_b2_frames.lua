-- Block B2: frame advantage (corrected probe) and bind option selects
local C
local function contact_of(r) local c = 999
  for _, k in ipairs({ "b0", "b1", "fs0", "fs1", "l0", "l1", "d0", "d1" }) do if r[k] and r[k] < c then c = r[k] end end
  return c ~= 999 and c or nil end
-- earliest tick >= kmin on which holding a new guard direction moves the guard angle on that same tick
local function first_guard(i, maxk, in0, in1, kmin)
  local blob = lab_.save()
  local mine = i == 0 and in0 or in1
  for k = kmin, maxk do
    lab_.load(blob)
    lab_.run(k, in0, in1, { log = false })
    local gb = C.guard(i)
    lab_.load(blob)
    local alt = function(t) local b = mine and mine(t) or ""; if t >= k then
        local keep = {}
        for tok in b:gmatch("[^+ ]+") do if tok ~= "up" and tok ~= "down" and tok ~= "attack" and tok ~= "jump" then keep[#keep + 1] = tok end end
        keep[#keep + 1] = (gb > 5) and "up" or "down"
        return table.concat(keep, "+") end
      return b end
    lab_.run(k, i == 0 and alt or in0, i == 1 and alt or in1, { log = false })
    if math.abs(C.guard(i) - gb) >= 4 then lab_.load(blob); return k end
  end
  lab_.load(blob)
  return nil
end
return function(lab)
  lab_ = lab
  C = lab.include("s2_common"); C.setup(lab)
  local HH = { M = "", H = "up", L = "down" }
  local events = {}
  for _, h in ipairs({ "M", "H", "L" }) do
    for _, gap in ipairs({ 16, 20, 24, 28, 32, 36, 40 }) do
      events[#events + 1] = { ("blocked stab %s gap %d"):format(h, gap), gap, HH[h], HH[h], { { 1, 99, HH[h] }, { 1, 1, "attack" } }, { { 1, 99, HH[h] } } }
    end
  end
  for _, gap in ipairs({ 46, 50, 54, 58 }) do events[#events + 1] = { "whiffed stab gap " .. gap, gap, nil, nil, { { 1, 1, "attack" } }, {}, 1 } end
  events[#events + 1] = { "press offbalance (up, attack t12) gap 20", 20, nil, nil, { { 1, 99, "up" }, { 12, 12, "attack" } }, {} }
  events[#events + 1] = { "press disarm (up, attack t4) gap 20", 20, nil, nil, { { 1, 99, "up" }, { 4, 4, "attack" } }, {} }
  events[#events + 1] = { "self-offbalance (mid stab into high) gap 20", 20, nil, "up", { { 1, 1, "attack" } }, { { 1, 99, "up" } } }
  for _, h in ipairs({ "M", "H", "L" }) do events[#events + 1] = { "clash same tick " .. h .. " gap 30", 30, HH[h], HH[h], { { 1, 99, HH[h] }, { 1, 1, "attack" } }, { { 1, 99, HH[h] }, { 1, 1, "attack" } } } end
  events[#events + 1] = { "parry: p1 high->mid at press (gap 30)", 30, nil, "up", { { 1, 1, "attack" } }, { { 1, 0, "up" } } }
  events[#events + 1] = { "blocked fleche (mid, run from 120, tap t32)", 120, nil, nil, { { 1, 99, "right" }, { 32, 32, "attack" } }, {} }
  events[#events + 1] = { "blocked jump-in (mid, gap 40, attack t24)", 40, nil, nil, { { 1, 99, "right" }, { 1, 1, "jump" }, { 24, 24, "attack" } }, {} }
  lab.section("B2a frame advantage: contact tick, first jump tick of p0 (attacker) and p1, first guard-change tick, advantage = p0 first - p1 first")
  for _, e in ipairs(events) do
    C.duel2(e[2], { pre0 = e[3], pre1 = e[4] })
    local i0, i1 = C.sched(e[5]), C.sched(e[6])
    local blob = lab.save()
    local r = C.trial(200, i0, i1)
    local c = e[7] or contact_of(r)
    lab.load(blob)
    if not c then lab.note(("B2a %s: no contact (%s)"):format(e[1], C.oc(r))) else
      local a0 = C.first_act(0, 150, i1, "jump", "jump", i0, c + 1)
      local a1 = C.first_act(1, 150, i0, "jump", "jump", i1, c + 1)
      local g0 = first_guard(0, 120, i0, i1, c + 1)
      local g1 = first_guard(1, 120, i0, i1, c + 1)
      lab.note(("B2a %-44s outcome %-6s contact t%-3d p0 jump t%-4s p1 jump t%-4s adv(p1 ahead) %-4s | guard move p0 t%s p1 t%s"):format(e[1], C.oc(r), c,
        tostring(a0), tostring(a1), (a0 and a1) and tostring(a0 - a1) or "?", tostring(g0), tostring(g1)))
    end
  end
  -- mirror: p1 attacks
  lab.section("B2a' mirror: p1 stabs (mid) into p0's mid guard")
  for _, gap in ipairs({ 20, 30, 40 }) do
    C.duel2(gap)
    local i0, i1 = nil, C.sched({ { 1, 1, "attack" } })
    local r = C.trial(100, i0, i1)
    local c = contact_of(r)
    local a0 = C.first_act(0, 150, i1, "jump", "jump", nil, c + 1)
    local a1 = C.first_act(1, 150, nil, "jump", "jump", i1, c + 1)
    lab.note(("B2a' blocked mid gap %d: contact t%d, p0 (blocker) jump t%s, p1 (attacker) jump t%s"):format(gap, c, tostring(a0), tostring(a1)))
  end
  -- B2b bind option selects: gap 20, attacker p0 sequences x defender p1 choices (defender starts at t1+lag)
  lab.section("B2b bind (gap 20) attacker sequence x defender choice; outcome codes from p0's view (K = p1 died, X = p0 died, d1/d0 disarm, u1/u0 stun)")
  local A = {
    { "lowpress4", { { 1, 99, "down" }, { 4, 4, "attack" } } },
    { "highpress4", { { 1, 99, "up" }, { 4, 4, "attack" } } },
    { "highpress9", { { 1, 99, "up" }, { 9, 9, "attack" } } },
    { "midstab1", { { 1, 1, "attack" } } },
    { "stepback", { { 1, 99, "left" } } },
    { "jumpback", { { 1, 99, "left" }, { 1, 1, "jump" } } },
    { "jumpfwdLow", { { 1, 99, "right+down" }, { 1, 1, "jump" }, { 7, 7, "attack" } } },
    { "low2press", { { 1, 99, "down" }, { 2, 2, "attack" } } },
    { "up1down3atk5", { { 1, 2, "up" }, { 3, 99, "down" }, { 5, 5, "attack" } } },
  }
  local D = {
    { "mid", {} }, { "holdH", { { 1, 99, "up" } } }, { "holdL", { { 1, 99, "down" } } },
    { "Hpress3", { { 1, 99, "up" }, { 3, 3, "attack" } } }, { "Lpress3", { { 1, 99, "down" }, { 3, 3, "attack" } } },
    { "midstab1", { { 1, 1, "attack" } } }, { "stepback", { { 1, 99, "right" } } }, { "jumpback", { { 1, 99, "right" }, { 1, 1, "jump" } } },
    { "lateRev", { { 5, 99, "down" }, { 7, 7, "attack" } } },
  }
  for _, lag in ipairs({ 0, 3 }) do
    for _, sides in ipairs({ "p0left", "p0right" }) do
      local cols = {}
      for _, d in ipairs(D) do cols[#cols + 1] = d[1] end
      lab.table(("bind OS, defender lag %d, %s"):format(lag, sides), (function() local t = {}; for _, a in ipairs(A) do t[#t + 1] = a[1] end; return t end)(), cols, function(an, dn)
        local al, dl
        for _, a in ipairs(A) do if a[1] == an then al = a[2] end end
        for _, d in ipairs(D) do if d[1] == dn then dl = d[2] end end
        local dsh = {}
        for _, e in ipairs(dl) do dsh[#dsh + 1] = { e[1] + lag, e[2] + lag, e[3] } end
        local function flip(list) local o = {}; for _, e in ipairs(list) do local s = e[3]:gsub("left", "TMP"):gsub("right", "left"):gsub("TMP", "right"); o[#o + 1] = { e[1], e[2], s } end; return o end
        if sides == "p0left" then
          C.duel2(20)
          local r = C.trial(120, C.sched(al), C.sched(dsh))
          return C.oc(r)
        else
          lab.reset(); lab.place(1, { x = 782, facing = 1, sword = true }); lab.place(0, { x = 802, facing = -1, sword = true })
          lab.run(20, nil, nil, { log = false })
          local r = C.trial(120, C.sched(flip(al)), C.sched(flip(dsh)))
          return C.oc(r)
        end
      end, { corner = "atk\\def" })
    end
  end
end
