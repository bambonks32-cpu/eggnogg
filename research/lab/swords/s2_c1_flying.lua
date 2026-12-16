-- Block C: the sword against flying swords
local C
local function throwL(aim, s, extra)
  s = s or 2
  local l = { { 1, s + 15, "right" }, { s, s + 16, "attack" } }   -- thrower stops running at the release
  if aim == "U1" then l[#l + 1] = { s + 14, s + 14, "up" } end
  if aim == "D2" then l[#l + 1] = { s + 13, s + 14, "down" } end
  if extra then for _, e in ipairs(extra) do l[#l + 1] = e end end
  return l
end
local function cls(r, defl)
  if r.d0 and r.d1 then return "T" end
  if r.d1 then return defl and "y" or "x" end      -- defender died (y: after a deflection)
  if r.d0 then return defl and "R" or "K" end       -- thrower died (R after deflect)
  if defl then return "B" end
  return "."
end
return function(lab)
  C = lab.include("s2_common"); C.setup(lab)
  local function run(gap, l0, in1, n)
    C.duel2(gap, { x0 = 600 })
    local defl, lastvx, arr
    local r = C.trial(n or 160, C.sched(l0), in1, { tail = 2, each = function(t)
      for _, th in ipairs(lab.things()) do if th.type == 2 then
        if lastvx and lastvx > 0.5 and th.vx < -0.2 and not defl then defl = t end
        lastvx = th.vx
      end end
    end })
    return r, defl
  end
  lab.section("C0 baselines: run throw from t2 (release t17) vs p1 guards; arrival/outcome")
  for _, gap in ipairs({ 60, 80, 100, 120, 160, 200 }) do
    for _, aim in ipairs({ "N", "D2", "U1" }) do
      local row = {}
      for _, g in ipairs({ "", "up", "down" }) do
        local r, defl = run(gap, throwL(aim), g)
        row[#row + 1] = ((g == "" and "M") or (g == "up" and "H") or "L") .. "=" .. cls(r, defl) .. (r.d1 or r.d0 or defl or "")
      end
      C.duel2(gap, { x0 = 600, s1 = false })
      local r = C.trial(160, C.sched(throwL(aim)), nil)
      row[#row + 1] = "U=" .. C.oc(r)
      lab.note(("C0 gap %d %s: %s"):format(gap, aim, table.concat(row, " ")))
    end
  end
  lab.section("C1 defender stabs into the throw at tick k (height held from k-4). char per k=1..80: B block, R reflect kill, K thrower killed, x/y defender dead, T both, . nothing")
  for _, gap in ipairs({ 60, 80, 100, 120, 160, 200 }) do
    for _, aim in ipairs({ "N", "D2", "U1" }) do
      for _, h in ipairs({ "", "up", "down" }) do
        local s = {}
        for k = 1, 80 do
          local r, defl = run(gap, throwL(aim), C.sched({ { math.max(1, k - 4), 300, h }, { k, k, "attack" } }))
          s[#s + 1] = cls(r, defl)
        end
        lab.note(("C1 gap %3d %-2s stab %s: %s"):format(gap, aim, (h == "" and "M") or (h == "up" and "H") or "L", table.concat(s)))
      end
      -- slide toward the throw: run toward from k-6, slide at k
      local s = {}
      for k = 7, 80 do
        local r, defl = run(gap, throwL(aim), C.sched({ { k - 6, 300, "left" }, { k, 300, "down" }, { k, k, "jump" } }))
        s[#s + 1] = cls(r, defl)
      end
      lab.note(("C1 gap %3d %-2s slide(k7..80): %s"):format(gap, aim, table.concat(s)))
      -- fleche toward the thrower: run from k-8, tap at k
      s = {}
      for k = 9, 80 do
        local r, defl = run(gap, throwL(aim), C.sched({ { k - 8, 300, "left" }, { k, k, "attack" } }))
        s[#s + 1] = cls(r, defl)
      end
      lab.note(("C1 gap %3d %-2s fleche(k9..80): %s"):format(gap, aim, table.concat(s)))
    end
  end
  lab.section("C2 two throws: p1 throws flat at p0 with offset o (p1 press = 2+o); cell = outcome")
  for _, gap in ipairs({ 100, 160, 220 }) do
    local row = {}
    for o = -12, 12, 2 do
      local p1l = { { 1, 300, "left" }, { 2 + o, 18 + o, "attack" } }
      if 2 + o < 2 then p1l = { { 1, 300, "left" }, { 2, 18, "attack" } } end
      C.duel2(gap, { x0 = 600 })
      local l0 = throwL("N", 2 - math.min(o, 0))
      local r = C.trial(200, C.sched(l0), C.sched(o >= 0 and p1l or { { 1, 300, "left" }, { 2, 18, "attack" } }))
      row[#row + 1] = ("o%d=%s"):format(o, C.oc(r))
    end
    lab.note(("C2 gap %d (o<0: p1 first by |o|): %s"):format(gap, table.concat(row, " ")))
  end
  lab.section("C3 throws from inside stab range: forced run (t1 down+right+jump) then attack held t2-18; and jump air throw")
  for _, g in ipairs({ "", "up", "down" }) do
    local row, row2 = {}, {}
    for gap = 16, 60, 4 do
      C.duel2(gap, { pre1 = g })
      local r = C.trial(120, C.sched({ { 1, 1, "down+jump" }, { 1, 300, "right" }, { 2, 18, "attack" } }), g)
      row[#row + 1] = gap .. "=" .. C.oc(r)
      C.duel2(gap, { pre1 = g })
      r = C.trial(120, C.sched({ { 1, 300, "right" }, { 1, 1, "jump" }, { 2, 18, "attack" } }), g)
      row2[#row2 + 1] = gap .. "=" .. C.oc(r)
    end
    lab.note(("C3 forced-run throw vs %s: %s"):format(g == "" and "M" or g, table.concat(row, " ")))
    lab.note(("C3 jump air throw vs %s: %s"):format(g == "" and "M" or g, table.concat(row2, " ")))
  end
  lab.section("C4 throw then follow in: p0 throws N (press t2, release t17), keeps running; p1 holds the guard that blocks")
  for _, gap in ipairs({ 80, 100, 120, 160 }) do
    local gbest
    for _, g in ipairs({ "", "up", "down" }) do
      local r, defl = run(gap, throwL("N"), g)
      if defl and not r.d1 and not gbest then gbest = g end
    end
    if not gbest then lab.note(("C4 gap %d: no guard blocks a flat throw"):format(gap)) else
      local gn = gbest == "" and "M" or gbest
      -- p0 follow-ups after release: slide at m (pickup), attack at m, jump at m
      for _, f in ipairs({ "slide", "attack", "jump", "stop" }) do
        local cells = {}
        for m = 18, 70, 4 do
          local l = throwL("N", 2, { { 17, 300, "right" } })
          if f == "slide" then l[#l + 1] = { m, 300, "down" }; l[#l + 1] = { m, m, "jump" } end
          if f == "attack" then l[#l + 1] = { m, m, "attack" } end
          if f == "jump" then l[#l + 1] = { m, m, "jump" } end
          if f == "stop" then l = { { 1, m, "right" }, { 2, 18, "attack" } } end
          local r, defl = run(gap, l, gbest, 200)
          cells[#cells + 1] = ("m%d=%s%s"):format(m, C.oc(r), C.armed(0) and "+arm" or "")
        end
        lab.note(("C4 gap %d guard %s, thrower %s at m: %s"):format(gap, gn, f, table.concat(cells, " ")))
      end
      -- blocker counter: stab at n (keeps guard height), vs thrower who keeps running in / stops at release / runs away
      for _, tf in ipairs({ "runin", "stop", "away" }) do
        local cells = {}
        for n = 18, 80, 4 do
          local l = throwL("N", 2, { { 17, 300, "right" } })
          if tf == "stop" then l = { { 1, 17, "right" }, { 2, 18, "attack" } } end
          if tf == "away" then l = { { 1, 17, "right" }, { 2, 18, "attack" }, { 18, 300, "left" } } end
          local r, defl = run(gap, l, C.sched({ { 1, 300, gbest }, { n, n, "attack" } }), 200)
          cells[#cells + 1] = ("n%d=%s"):format(n, C.oc(r))
        end
        lab.note(("C4 gap %d guard %s, blocker stabs at n, thrower %s: %s"):format(gap, gn, tf, table.concat(cells, " ")))
      end
    end
  end
end
