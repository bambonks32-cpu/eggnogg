-- Block F: height games
local C
local HH = { M = "", H = "up", L = "down" }
local function code(r)
  if r.d0 and r.d1 then return "T" end
  if r.d1 then return "K" .. r.d1 end
  if r.d0 then return "X" .. r.d0 end
  if r.l1 then return "D1" elseif r.l0 then return "D0" end
  if r.fs1 then return "u1" elseif r.fs0 then return "u0" end
  if r.b0 or r.b1 then return "b" end
  return "."
end
return function(lab)
  C = lab.include("s2_common"); C.setup(lab)
  -- F1: change the height AFTER pressing the stab. p0 starts at height s, presses attack at t1, holds e from t1+k on.
  lab.section("F1 stab height after the press: p0 guard s (pre-held), stab t1, hold e from tick 1+k; p1 holds d")
  for _, gap in ipairs({ 30, 36, 40 }) do
    for _, s in ipairs({ "M", "H", "L" }) do
      for _, e in ipairs({ "M", "H", "L" }) do if e ~= s then
        for _, d in ipairs({ "M", "H", "L" }) do
          local row = {}
          for k = 0, 10 do
            C.duel2(gap, { pre0 = HH[s], pre1 = HH[d] })
            local r = C.trial(60, C.sched({ { 1, 1, "attack" }, { 1, k, HH[s] }, { 1 + k, 99, HH[e] } }), HH[d])
            row[#row + 1] = code(r)
          end
          lab.note(("F1 gap%d %s->%s vs %s: k0..10 %s"):format(gap, s, e, d, table.concat(row, " ")))
        end
      end end
    end
  end
  -- F1b: the same with p1 attacking (mirror) for one case
  lab.section("F1b mirror: p1 stabs mid at t1, holds up from 1+k; p0 holds mid")
  for _, gap in ipairs({ 30, 40 }) do
    local row = {}
    for k = 0, 10 do
      C.duel2(gap)
      local r = C.trial(60, nil, C.sched({ { 1, 1, "attack" }, { 1 + k, 99, "up" } }))
      row[#row + 1] = code(r)
    end
    lab.note(("F1b gap%d M->H vs M (p1 attacks): %s"):format(gap, table.concat(row, " ")))
  end
  -- F1c: the guard angle and the tip y during a stab whose height is changed (trace)
  lab.section("F1c trace: p0 mid stab t1, hold up from t3, p1 mid, gap 40")
  C.duel2(40)
  lab.run(12, C.sched({ { 1, 1, "attack" }, { 3, 99, "up" } }), nil, { log = false, each = function(t)
    local tx, ty = C.tip(0); local x1, y1 = C.tip(1)
    lab.note(("t%d st=%s g0=%.1f tip0=(%.1f,%.1f) g1=%.1f tip1=(%.1f,%.1f) dead1=%s"):format(t, C.sh(0), C.guard(0), tx, ty, C.guard(1), x1, y1, tostring(C.dead(1)))) end })
  -- F2: parry table: p1 stabs at height hs (pre-held) at t10. p0 starts at g0 and switches to g1 at t10+k.
  lab.section("F2 parry: p1 stabs hs at t10; p0 guard g0 switches to g1 at 10+k (k -8..+8)")
  for _, gap in ipairs({ 30, 40 }) do
    for _, hs in ipairs({ "M", "H", "L" }) do
      for _, g0 in ipairs({ "M", "H", "L" }) do
        for _, g1 in ipairs({ "M", "H", "L" }) do if g1 ~= g0 then
          local row = {}
          for k = -8, 8 do
            C.duel2(gap, { pre0 = HH[g0], pre1 = HH[hs] })
            local r = C.trial(60, C.sched({ { 1, 9 + k, HH[g0] }, { 10 + k, 99, HH[g1] } }), C.sched({ { 1, 99, HH[hs] }, { 10, 10, "attack" } }))
            row[#row + 1] = code(r)
          end
          lab.note(("F2 gap%d stab %s, guard %s->%s: k-8..8 %s"):format(gap, hs, g0, g1, table.concat(row, " ")))
        end end
      end
    end
  end
  -- F3: fake-outs against a copying defender. Defender p1 copies p0's guard sign with delay N.
  lab.section("F3 fake vs copy-delay defender: p0 holds h1 for m ticks then h2, stabs at tick m+d; p1 copies p0's height N ticks late")
  local function copier(N)
    local hist = {}
    return function(t)
      hist[t] = C.guard(0)
      local g = hist[t - N]
      if g and g < -10 then return "up" elseif g and g > 10 then return "down" end
      return ""
    end
  end
  for _, gap in ipairs({ 30, 40 }) do
    for _, N in ipairs({ 0, 2, 4, 6, 8 }) do
      local wins = {}
      local total = 0
      for _, h1 in ipairs({ "M", "H", "L" }) do for _, h2 in ipairs({ "M", "H", "L" }) do
        for m = 0, 12, 2 do for d = 0, 6 do
          C.duel2(gap)
          local r = C.trial(70, C.sched({ { 1, m, HH[h1] }, { m + 1, 99, HH[h2] }, { m + d + 1, m + d + 1, "attack" } }), copier(N))
          total = total + 1
          if r.d1 and not r.d0 then wins[#wins + 1] = ("%s%d%s+%d=K%d"):format(h1, m, h2, d, r.d1) end
        end end
      end end
      lab.note(("F3 gap%d copy-delay %d: %d of %d kill: %s"):format(gap, N, #wins, total, table.concat(wins, " ", 1, math.min(#wins, 40))))
    end
  end
  -- F3b: post-press switch vs copy defender
  lab.section("F3b post-press switch vs copier: p0 stabs at t1 from h1, switches to h2 at 1+k")
  for _, gap in ipairs({ 30, 36, 40 }) do
    for _, N in ipairs({ 0, 2, 4, 6 }) do
      local wins = {}
      for _, h1 in ipairs({ "M", "H", "L" }) do for _, h2 in ipairs({ "M", "H", "L" }) do if h1 ~= h2 then
        for k = 0, 8 do
          C.duel2(gap, { pre0 = HH[h1], pre1 = HH[h1] })
          local r = C.trial(70, C.sched({ { 1, 1, "attack" }, { 1, k, HH[h1] }, { k + 1, 99, HH[h2] } }), copier(N))
          if r.d1 and not r.d0 then wins[#wins + 1] = ("%s>%s@%d=K%d"):format(h1, h2, k, r.d1) end
        end
      end end end
      lab.note(("F3b gap%d copy-delay %d: %s"):format(gap, N, table.concat(wins, " ")))
    end
  end
  -- F5: changing the held height during the fleche wind-up / hop, and during a jump-in after the attack press
  lab.section("F5 fleche: run from gap 120 (mid), tap at s=16, switch to h2 at wind-up tick w (press = w0); p1 holds d")
  for _, h2 in ipairs({ "H", "L" }) do
    for _, d in ipairs({ "M", "H", "L" }) do
      local row = {}
      for w = 0, 20, 2 do
        C.duel2(120, { pre1 = HH[d] })
        local r = C.trial(90, C.sched({ { 1, 99, "right" }, { 16, 16, "attack" }, { 16 + w, 99, HH[h2] } }), HH[d])
        row[#row + 1] = "w" .. w .. "=" .. code(r)
      end
      lab.note(("F5 fleche M->%s vs %s: %s"):format(h2, d, table.concat(row, " ")))
    end
  end
  lab.section("F5b jump-in: gap 50, jump toward t1 (mid), attack at t1+a, hold h2 from t1+a+w; p1 holds d")
  for _, h2 in ipairs({ "H", "L" }) do
    for _, d in ipairs({ "M", "H", "L" }) do
      local cells = {}
      for _, a in ipairs({ 4, 8, 12, 16 }) do
        for w = 0, 10, 2 do
          C.duel2(50, { pre1 = HH[d] })
          local r = C.trial(90, C.sched({ { 1, 99, "right" }, { 2, 2, "jump" }, { 2 + a, 2 + a, "attack" }, { 2 + a + w, 99, HH[h2] } }), HH[d])
          cells[#cells + 1] = ("a%dw%d=%s"):format(a, w, code(r))
        end
      end
      lab.note(("F5b jump M->%s vs %s: %s"):format(h2, d, table.concat(cells, " ")))
    end
  end
  -- F6: bind side rule vs x position in this arena (middle room 528..1056)
  lab.section("F6 bind side vs x: high(left) vs low(right) at gap 20; who stabs; cell S = stabber offbalanced the other, B = blocked")
  for _, cfg in ipairs({ { "p0L_high", 0 }, { "p0L_low", 0 } }) do
    local rowA, rowB = {}, {}
    for x = 560, 1000, 40 do
      local hl, hr = (cfg[1] == "p0L_high") and "up" or "down", (cfg[1] == "p0L_high") and "down" or "up"
      C.duel2(20, { x0 = x, pre0 = hl, pre1 = hr })
      local r = C.trial(50, C.sched({ { 1, 99, hl }, { 1, 1, "attack" } }), hr)
      rowA[#rowA + 1] = x .. ":" .. (r.fs1 and "S" or (r.fs0 and "s0" or "B"))
      C.duel2(20, { x0 = x, pre0 = hl, pre1 = hr })
      r = C.trial(50, hl, C.sched({ { 1, 99, hr }, { 1, 1, "attack" } }))
      rowB[#rowB + 1] = x .. ":" .. (r.fs0 and "S" or (r.fs1 and "s1" or "B"))
    end
    lab.note(("F6 %s, p0 (left) stabs: %s"):format(cfg[1], table.concat(rowA, " ")))
    lab.note(("F6 %s, p1 (right) stabs: %s"):format(cfg[1], table.concat(rowB, " ")))
  end
  -- F6b: swapped sides (p1 on the left)
  for _, cfg in ipairs({ "high", "low" }) do
    local rowA, rowB = {}, {}
    for x = 560, 1000, 40 do
      local hl = cfg == "high" and "up" or "down"; local hr = cfg == "high" and "down" or "up"
      lab.reset()
      lab.place(1, { x = x, facing = 1, sword = true }); lab.place(0, { x = x + 20, facing = -1, sword = true })
      lab.run(20, hr, hl, { log = false })
      local r = C.trial(50, hr, C.sched({ { 1, 99, hl }, { 1, 1, "attack" } }))
      rowA[#rowA + 1] = x .. ":" .. (r.fs0 and "S" or (r.fs1 and "s1" or "B"))
      lab.reset()
      lab.place(1, { x = x, facing = 1, sword = true }); lab.place(0, { x = x + 20, facing = -1, sword = true })
      lab.run(20, hr, hl, { log = false })
      r = C.trial(50, C.sched({ { 1, 99, hr }, { 1, 1, "attack" } }), hl)
      rowB[#rowB + 1] = x .. ":" .. (r.fs1 and "S" or (r.fs0 and "s0" or "B"))
    end
    lab.note(("F6b p1 left %s, p1 (left) stabs: %s"):format(cfg, table.concat(rowA, " ")))
    lab.note(("F6b p1 left %s, p0 (right) stabs: %s"):format(cfg, table.concat(rowB, " ")))
  end
end
