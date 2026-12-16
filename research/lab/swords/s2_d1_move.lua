-- Block D: the duel and movement
local C
local function ranges(list)
  local out, i = {}, 1
  while i <= #list do local j = i; while j < #list and list[j + 1] == list[j] + 1 do j = j + 1 end
    out[#out + 1] = (i == j) and tostring(list[i]) or (list[i] .. "-" .. list[j]); i = j + 1 end
  return #out > 0 and table.concat(out, ",") or "none"
end
return function(lab)
  C = lab.include("s2_common"); C.setup(lab)
  -- D1: stab reach while walking forward / backward. p0 walks w ticks (forward or back) then stabs; target p1 high guard
  -- (other height -> kill). Record gap at the press and kill/miss; find the farthest press gap that kills.
  lab.section("D1 stab reach while walking: p0 walks dir for w ticks then mid stab (direction kept / released); p1 high guard, standing")
  for _, dir in ipairs({ "fwd", "back" }) do
    for _, keep in ipairs({ true, false }) do
      for _, w in ipairs({ 0, 4, 8, 16 }) do
        local far, near
        for gap = 30, 64 do
          C.duel2(gap, { pre1 = "up" })
          local d = dir == "fwd" and "right" or "left"
          local l = { { 1, w, d }, { w + 1, w + 1, "attack" } }
          if keep then l[#l + 1] = { w + 1, 99, d } end
          local gp
          local r = C.trial(60, C.sched(l), "up", { each = function(t) if t == w + 1 then gp = C.gapnow() end end })
          if r.d1 and not r.d0 then far = math.max(far or 0, gp) end
          if not r.d1 and gp and not near then near = gp end
        end
        lab.note(("D1 %s w%d keepdir=%s: farthest killing press gap %.1f"):format(dir, w, tostring(keep), far or -1))
      end
    end
  end
  -- D2: does walking back outrun each attack? p1 starts holding away at tick b relative to p0's press (press at t10)
  lab.section("D2 back-walk escape: p0 attack pressed t10 (stand stab / glide stab from a run / fleche); p1 holds away from 10+b. s=survives")
  for _, atk in ipairs({ "stab", "glide", "fleche" }) do
    for _, gap in ipairs(atk == "stab" and { 30, 36, 40 } or { 60, 80, 100, 120 }) do
      local surv = {}
      local base
      for b = -12, 12 do
        C.duel2(gap, { pre1 = "up" })
        local l
        if atk == "stab" then l = { { 10, 10, "attack" } } end
        if atk == "glide" then l = { { 1, 9, "right" }, { 10, 10, "attack" } } end
        if atk == "fleche" then l = { { 1, 99, "right" }, { 10, 10, "attack" } } end
        local r = C.trial(90, C.sched(l), C.sched({ { 1, 99, "up" }, { math.max(1, 10 + b), 99, "right" } }))
        if not r.d1 then surv[#surv + 1] = b end
      end
      C.duel2(gap, { pre1 = "up" })
      local lb = atk == "stab" and { { 10, 10, "attack" } } or (atk == "glide" and { { 1, 9, "right" }, { 10, 10, "attack" } } or { { 1, 99, "right" }, { 10, 10, "attack" } })
      local r0 = C.trial(90, C.sched(lb), "up")
      lab.note(("D2 %s gap %d (vs still high guard: %s): back-walk start b (rel. press) that survives: %s"):format(atk, gap, C.oc(r0), ranges(surv)))
    end
  end
  -- D3: jump over an armed opponent (cross-up). p0 jumps toward from gap g at t1; p1 turns (holds toward the new side) at
  -- tick n and stabs at n+1; p0 after landing holds back (toward p1) and stabs at landing+m (L found per gap).
  lab.section("D3 cross-up: p0 jumps over p1 (toward+jump t1, keep toward until landing); then p0 turns+stabs at tick a; p1 turns+stabs at n")
  for _, g in ipairs({ 16, 24, 32, 40 }) do
    -- landing tick and side
    C.duel2(g)
    local land, side
    local wasair = false
    lab.run(80, C.sched({ { 1, 99, "right" }, { 1, 1, "jump" } }), nil, { log = false, stop = function(t)
      local p = lab.p(0); if not p.grounded then wasair = true end
      if wasair and p.grounded and not land then land = t; side = (lab.p(0).x > lab.p(1).x) and "behind" or "front"; return true end end })
    lab.note(("D3 gap %d: jump lands t%s, %s (x0-x1 = %.1f), p0 dead=%s"):format(g, tostring(land), tostring(side), lab.p(0).x - lab.p(1).x, tostring(C.dead(0))))
    if land and side == "behind" then
      for _, pv in ipairs({ "idle", "turn" }) do
        local cells = {}
        for a = land - 6, land + 8, 2 do
          local wins = {}
          for n = 2, 40, 2 do
            C.duel2(g)
            local in0 = C.sched({ { 1, land - 1, "right" }, { 1, 1, "jump" }, { a, a, "left+attack" } })
            local in1 = pv == "idle" and nil or C.sched({ { n, 99, "right" }, { n + 1, n + 1, "attack" } })
            local r = C.trial(90, in0, in1)
            if pv == "idle" then wins[1] = C.oc(r); break end
            wins[#wins + 1] = (r.d1 and not r.d0) and "K" or ((r.d0 and not r.d1) and "X" or (r.d0 and "T" or "."))
          end
          cells[#cells + 1] = ("a%d:%s"):format(a, table.concat(wins))
        end
        lab.note(("D3 gap %d p1 %s (row = p0 stab tick a; chars = p1 turn tick n=2..40 step 2): %s"):format(g, pv, table.concat(cells, " ")))
      end
    end
  end
  -- D4: slide under each guard at each timing. p0 runs from gap 120, slides at s, keeps right+down; then attacks at s+a.
  lab.section("D4 slide vs guards: p0 run from 120, slide at s (down+jump, keep right+down), attack at s+a (0 = none)")
  for _, g in ipairs({ "", "up", "down" }) do
    for _, a in ipairs({ 0, 16, 20, 24 }) do
      local cells = {}
      for s = 6, 50, 4 do
        C.duel2(120, { pre1 = g })
        local l = { { 1, 99, "right" }, { s, 99, "down" }, { s, s, "jump" } }
        if a > 0 then l[#l + 1] = { s + a, s + a, "attack" } end
        local r = C.trial(120, C.sched(l), g)
        cells[#cells + 1] = ("s%d=%s%s"):format(s, C.oc(r), (lab.p(0).x > lab.p(1).x) and "<" or "")
      end
      lab.note(("D4 vs %s, attack a=%d: %s"):format(g == "" and "M" or g, a, table.concat(cells, " ")))
    end
  end
  -- D4b: what punishes a slide: p1 low stab at tick n against a slide pressed at s=30 from 120
  lab.section("D4b punishing a slide (p0 slides at t30 from 120, keeps right+down): p1 action at n")
  for _, act in ipairs({ "stabL", "stabM", "guardL", "jump", "duck" }) do
    local k = {}
    for n = 20, 60, 2 do
      C.duel2(120)
      local in1
      if act == "stabL" then in1 = C.sched({ { n - 4, 99, "down" }, { n, n, "attack" } }) end
      if act == "stabM" then in1 = C.sched({ { n, n, "attack" } }) end
      if act == "guardL" then in1 = C.sched({ { n, 99, "down" } }) end
      if act == "jump" then in1 = C.sched({ { n, n, "jump" } }) end
      if act == "duck" then in1 = C.sched({ { n, 99, "down" }, { n, n, "jump" } }) end
      local r = C.trial(120, C.sched({ { 1, 99, "right" }, { 30, 99, "down" }, { 30, 30, "jump" } }), in1)
      k[#k + 1] = ("%d=%s"):format(n, C.oc(r))
    end
    lab.note(("D4b p1 %s: %s"):format(act, table.concat(k, " ")))
  end
  -- D5: ways to leave fencing range (gap 40 -> 58+): ticks needed
  lab.section("D5 leaving fencing range from gap 40: ticks until gap >= 58 and until the player can run/throw")
  local ways = {
    { "walk back", { { 1, 99, "left" } } },
    { "jump back", { { 1, 99, "left" }, { 1, 1, "jump" } } },
    { "forced run back (down+left+jump)", { { 1, 1, "down+jump" }, { 1, 99, "left" } } },
    { "forced run fwd then", { { 1, 1, "down+jump" }, { 1, 99, "right" } } },
  }
  for _, w in ipairs(ways) do
    C.duel2(40)
    local t58, st5
    lab.run(80, C.sched(w[2]), nil, { log = false, each = function(t) if not t58 and math.abs(C.gapnow()) >= 58 then t58 = t end
      if t == 5 then st5 = C.sh(0) end end })
    lab.note(("D5 %s: gap>=58 at t%s, state at t5 %s, final gap %.1f"):format(w[1], tostring(t58), tostring(st5), C.gapnow()))
  end
  -- D6: a runner (holding guard height h) against a still guard d, from gap 120
  lab.section("D6 runner with guard h runs into a still guard d (gap 120); and runner glide-stab on contact distance")
  for _, h in ipairs({ "", "up", "down" }) do
    local row = {}
    for _, d in ipairs({ "", "up", "down" }) do
      C.duel2(120, { pre1 = d })
      local r = C.trial(120, C.sched({ { 1, 99, "right" }, { 1, 99, h } }), d)
      row[#row + 1] = (d == "" and "M" or d) .. "=" .. C.oc(r)
    end
    lab.note(("D6 runner %s: %s"):format(h == "" and "M" or h, table.concat(row, " ")))
  end
  -- D7: back turned: p1 faces away (f1 = 1) and turns (holds left) at tick n; p0 stabs at t5 from gap g
  lab.section("D7 back turned: p1 faces away, turns at n (holds toward p0); p0 mid stab at t5")
  for _, g in ipairs({ 20, 30, 40 }) do
    local cells = {}
    for n = 1, 12 do
      C.duel2(g, { f1 = 1 })
      local r = C.trial(60, C.sched({ { 5, 5, "attack" } }), C.sched({ { n, 99, "left" } }))
      cells[#cells + 1] = ("n%d=%s"):format(n, C.oc(r))
    end
    C.duel2(g, { f1 = 1 })
    local r = C.trial(60, C.sched({ { 5, 5, "attack" } }), nil)
    lab.note(("D7 gap %d (no turn: %s): %s"):format(g, C.oc(r), table.concat(cells, " ")))
  end
end
