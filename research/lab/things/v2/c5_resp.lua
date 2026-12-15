-- c5 (map box: walls x<544 / x>=1040, ceiling 112 px above the floor): responses of an armed P0 to a real P1 throw,
-- throw exchanges, what a blocked sword does next, stab-recovery throw, re-arm loops (throw twice), clinging target.
local T, F
local function ranges(list)
  local out, cur = {}, nil
  for _, e in ipairs(list) do
    if cur and cur.tag == e[2] and e[1] == cur.b + 1 then cur.b = e[1]
    else if cur then out[#out + 1] = cur end; cur = { a = e[1], b = e[1], tag = e[2] } end
  end
  if cur then out[#out + 1] = cur end
  local s = {}
  for _, c in ipairs(out) do s[#s + 1] = c.tag .. (c.a == c.b and tostring(c.a) or (c.a .. "-" .. c.b)) end
  return table.concat(s, " ")
end
local function aimseg(P, a, dirword)
  if a == "N" then return nil end
  local d = a:sub(1, 1) == "U" and "up" or "down"
  local n = tonumber(a:sub(2)) or 5
  return { P + 15 - n, P + 14, d }
end
-- P1 runs left 1 tick before the press (press tick 2), aim a; release on tick 17
local function p1throw(a)
  local s = { {1, 16, "left"}, {2, 21, "attack"} }
  local g = aimseg(2, a); if g then s[#s + 1] = g end
  return s
end
local function p0throw(a, P)
  P = P or 2
  local s = { {P - 1, P + 14, "right"}, {P, P + 19, "attack"} }
  local g = aimseg(P, a); if g then s[#s + 1] = g end
  return s
end
local function segfn(s)
  return function(t)
    local m = {}
    for _, g in ipairs(s) do if t >= g[1] and t <= g[2] then m[#m + 1] = g[3] end end
    return table.concat(m, "+")
  end
end

return function(lab)
  T = lab.include("tl"); F = T.F
  local function setup(x0, x1, a0, a1)
    lab.reset()
    lab.place(0, { x = x0, facing = 1, sword = a0 ~= false })
    lab.place(1, { x = x1, facing = -1, sword = a1 ~= false })
    T.clear_swords(lab)
    lab.run(10, nil, nil, { log = false })
  end
  local function outcome(n, in0, in1, who)
    local w = T.watch(lab, who or 1)
    local blocked
    lab.run(n, in0, in1, { log = false, each = function(t, lab)
      w.each(t, lab)
      local k = #w.trace
      if k >= 2 and not blocked then
        local a, b = w.trace[k - 1], w.trace[k]
        if a.vx * b.vx < 0 and not (w.deaths[0] or w.deaths[1]) then blocked = t end
      end
    end, stop = function(t) return (w.deaths[0] or w.deaths[1]) and t > math.max(w.deaths[0] or 0, w.deaths[1] or 0) + 2 end })
    return w, blocked
  end

  ------------------------------------------------------------ R1 armed P0 responses to a P1 throw, response tick k
  lab.section("R1 armed P0 (x 600) vs P1 throw from D; response starts on tick k (P1 presses on tick 2, release 17)")
  local RESP = {
    { "stab mid", function(k) return { {k, k, "attack"} } end },
    { "stab up", function(k) return { {1, 120, "up"}, {k, k, "attack"} } end },
    { "stab down", function(k) return { {1, 120, "down"}, {k, k, "attack"} } end },
    { "guard up", function(k) return { {k, 120, "up"} } end },
    { "guard down", function(k) return { {k, 120, "down"} } end },
    { "jump", function(k) return { {k, k, "jump"} } end },
    { "jump fwd", function(k) return { {k, k, "jump+right"}, {k, 140, "right"} } end },
    { "duck", function(k) return { {k, 120, "down"}, {k, k, "jump"} } end },
    { "back off", function(k) return { {k, 140, "left"} } end },
  }
  for _, D in ipairs({ 80, 120, 160, 220 }) do
    for _, a in ipairs({ "N", "D2", "U1" }) do
      -- baseline: idle mid guard
      setup(600, 600 + D)
      local w0 = outcome(160, nil, p1throw(a))
      local base = w0.deaths[0] and ("P0 dies t" .. w0.deaths[0]) or "P0 lives"
      for _, r in ipairs(RESP) do
        local l = {}
        for k = 1, 70 do
          setup(600, 600 + D)
          local w, bl = outcome(170, r[2](k), p1throw(a))
          local tag
          if w.deaths[0] and w.deaths[1] then tag = "T"
          elseif w.deaths[1] then tag = bl and "R" or "K"
          elseif w.deaths[0] then tag = "x"
          elseif bl then tag = "B" else tag = "." end
          l[#l + 1] = { k, tag }
        end
        lab.note(F("R1 D%d %s [idle: %s] %s: %s", D, a, base, r[1], ranges(l)))
      end
    end
  end

  ------------------------------------------------------------ X throw exchange: both press attack on the same tick
  lab.section("X throw exchange: both press on tick 2 (P0 right, P1 left); P1 offset o = P1 presses o ticks later")
  local combos = { { "N", "N" }, { "N", "U1" }, { "U1", "U1" }, { "D2", "N" }, { "D2", "D2" }, { "N", "D" } }
  for _, c in ipairs(combos) do
    local cells = {}
    for _, D in ipairs({ 80, 100, 120, 160, 200, 260, 320 }) do
      setup(600, 600 + D)
      local w = T.watch(lab, 0)
      lab.run(200, p0throw(c[1]), p1throw(c[2]), { log = false, each = w.each,
        stop = function(t) return (w.deaths[0] or w.deaths[1]) and t > math.max(w.deaths[0] or 0, w.deaths[1] or 0) + 2 end })
      local s = (w.deaths[0] and ("x" .. w.deaths[0]) or "") .. (w.deaths[1] and ("k" .. w.deaths[1]) or "")
      cells[#cells + 1] = F("D%d:%s", D, s == "" and "both live" or s)
    end
    lab.note(F("X P0 %s vs P1 %s: %s", c[1], c[2], table.concat(cells, " ")))
  end
  -- timing offsets at D 160 N vs N
  local l = {}
  for o = -12, 12 do
    setup(600, 760)
    local s1 = { {1 + math.max(o, 0) + 0, 16 + math.max(o, 0), "left"}, {2 + o, 21 + o, "attack"} }
    local s0 = { {1 + math.max(-o, 0), 16, "right"}, {2, 21, "attack"} }
    if o < 0 then s1 = { {1, 16, "left"}, {2 - o, 21 - o, "attack"} }; s0 = { {1, 16, "right"}, {2, 21, "attack"} } end
    local w = T.watch(lab, 0)
    lab.run(200, s0, s1, { log = false, each = w.each })
    local tag = (w.deaths[0] and "x" or "") .. (w.deaths[1] and "k" or "")
    l[#l + 1] = F("%+d:%s", o, tag == "" and "." or tag)
  end
  lab.note("X2 D160 N vs N, P1 later by o ticks (o<0: P1 earlier): " .. table.concat(l, " "))

  ------------------------------------------------------------ B blocked sword: where it goes, can the thrower catch it
  lab.section("B after a block: P0 throws, idle mid-guard P1 blocks; the unarmed thrower jumps at k after the press")
  for _, c in ipairs({ { "N", 120 }, { "N", 160 }, { "D2", 80 }, { "D2", 100 } }) do
    setup(600, 600 + c[2])
    local w, bl = outcome(240, p0throw(c[1]), nil, 0)
    local tr = w.trace[#w.trace]
    lab.note(F("B0 P0 %s at D%d: blocked t%s, P0 dead %s, sword ends x-%.0f from P0 (%.0f), lethal after block until t%s",
      c[1], c[2], tostring(bl), tostring(w.deaths[0]), 600 - (tr and tr.x or 0), tr and tr.x or 0, "?"))
    for _, hold in ipairs({ "", "right", "left" }) do
      local ll = {}
      for k = 16, 110 do
        setup(600, 600 + c[2])
        local base = segfn(p0throw(c[1]))
        local w2 = outcome(240, function(t)
          if t == k then return "jump" .. (hold ~= "" and "+" .. hold or "") end
          if t > k and hold ~= "" then return hold end
          if t > 17 then return "" end
          return base(t) end, nil, 0)
        local tag = w2.deaths[0] and "X" or (lab.p(0).sword and "C" or ".")
        ll[#ll + 1] = { k, tag }
      end
      lab.note(F("B1 %s D%d jump at k holding '%s': %s", c[1], c[2], hold, ranges(ll)))
    end
  end

  ------------------------------------------------------------ S throw out of a stab (recovery), out of a walk
  lab.section("S earliest throw after a stab tap on tick 1: right held from tick 2, attack pressed on tick j and held")
  do
    local ll = {}
    for j = 2, 40 do
      setup(600, 1000)
      local seen
      lab.run(80, { {1, 1, "attack"}, {2, 80, "right"}, {j, 80, "attack"} }, nil, { log = false, each = function(t)
        if not seen and lab.p(0).state == 4 then seen = t end
        if lab.p(0).sword == false and not ll.rel then end
      end })
      ll[#ll + 1] = F("j%d:%s", j, seen and ("w" .. seen) or "-")
    end
    lab.note("S1 wind-up start tick: " .. table.concat(ll, " "))
  end

  ------------------------------------------------------------ L re-arm loops: second release tick
  lab.section("L throw twice: second release tick (first press tick 2, first release 17)")
  local function loop(name, sx, mode)
    setup(600, 1020)
    lab.place(1, { x = 1020, facing = -1, sword = false }); lab.run(2, nil, nil, { log = false })
    if sx then local p = lab.spawn_sword(sx, 149.9, 0, 0, 0); lab.run(3, nil, nil, { log = false }) end
    local rel, n, armed2 = {}, 0, nil
    local seenptr = {}
    for _, s in ipairs(T.swords(lab)) do seenptr[s.ptr] = true end
    local slid, pressed = false, 0
    local in0 = function(t, lab)
      local p = lab.p(0)
      if t <= 21 then return segfn(p0throw("N"))(t) end
      if not p.sword then
        -- go to the nearest lying (harmless) sword ahead
        local best
        for _, s in ipairs(T.swords(lab)) do
          local q = T.sread(lab, s.ptr)
          local harmless = (q.vx * q.vx + q.vy * q.vy) < 0.5
          if q.x > p.x - 10 and harmless and (not best or q.x < best.x) then best = q end
        end
        if not best then return "" end
        local dx = best.x - p.x
        if mode == "slide" then
          if dx < 22 and p.vx > 1.0 and p.state == 0 then return "right+down+jump" end
          if p.state == 3 then return "right+down" end
          return "right"
        else -- walk then duck
          if dx <= 9 and dx >= -9 then if p.state == 2 or p.state == 1 then return (t % 2 == 0) and "down+jump" or "down" end; return "" end
          return "right"
        end
      else
        armed2 = armed2 or t
        -- throw again: right held, attack pressed (toggle until the wind-up starts), then held
        if p.state == 4 then return "right+attack" end
        return (t % 2 == 0) and "right+attack" or "right"
      end
    end
    lab.run(400, in0, nil, { log = false, each = function(t, lab)
      for _, s in ipairs(T.swords(lab)) do
        if not seenptr[s.ptr] then seenptr[s.ptr] = true
          local q = T.sread(lab, s.ptr)
          if (q.vx * q.vx + q.vy * q.vy) > 4 then rel[#rel + 1] = t end
        end
      end
    end, stop = function() return #rel >= 2 end })
    lab.note(F("L %s: releases at %s; re-armed at t%s; P0 dead %s", name, table.concat(rel, ","), tostring(armed2), tostring(lab.p(0).dead)))
  end
  loop("own sword, slide pickup after it lies", nil, "slide")
  loop("own sword, walk + duck pickup", nil, "duck")
  for _, sx in ipairs({ 640, 680, 720 }) do
    loop("spare sword at " .. sx .. ", slide", sx, "slide")
    loop("spare sword at " .. sx .. ", walk + duck", sx, "duck")
  end
  -- wall-return catch then air throw: d 70 from the right wall, jump at press+k, attack after the catch
  for _, k in ipairs({ 32, 34, 36, 38 }) do
    lab.reset()
    lab.place(0, { x = 1040 - 70, facing = 1, sword = true }); lab.place(1, { x = 560, facing = 1, sword = true })
    T.clear_swords(lab); lab.run(10, nil, nil, { log = false })
    local P = 2
    local base = segfn(p0throw("N", P))
    local caught, rel2
    local nsw = 0
    lab.run(200, function(t, lab)
      if t == P + k then return "jump" end
      if caught then return (t - caught == 1 or t > caught + 1) and "left+attack" or "" end
      if t > P + 15 then return "" end
      return base(t)
    end, nil, { log = false, each = function(t, lab)
      if not caught and t > P + 16 and lab.p(0).sword then caught = t end
      if caught and not rel2 and not lab.p(0).sword then rel2 = t end
    end })
    lab.note(F("L wall-return d70 jump +%d: caught t%s (press+%s), second release t%s (press+%s), P0 dead %s, P1 dead %s",
      k, tostring(caught), caught and (caught - P) or "-", tostring(rel2), rel2 and (rel2 - P) or "-", tostring(lab.p(0).dead), tostring(lab.p(1).dead)))
  end

  ------------------------------------------------------------ C throw at a clinging target
  lab.section("C P1 clings to the right wall; P0 throws from D px")
  local function cling1()
    lab.place(1, { x = 1030, facing = 1, sword = true }); lab.run(3, nil, nil, { log = false })
    lab.run(60, { }, { {1, 1, "jump"}, {1, 60, "right"} }, { log = false, stop = function(t, lab)
      return lab.peek(1, 0x88, "u8") ~= 0 and t > 8 end })
  end
  for _, D in ipairs({ 100, 160, 220 }) do
    local cells = {}
    for _, a in ipairs({ "N", "U1", "U2", "U3", "D2", "D" }) do
      lab.reset(); lab.place(0, { x = 1030 - D, facing = 1, sword = true }); T.clear_swords(lab); lab.run(5, nil, nil, { log = false })
      cling1()
      local p1 = lab.p(1)
      local h = 143.85 - p1.y
      local w = T.watch(lab, 0)
      lab.run(200, p0throw(a), "right", { log = false, each = w.each,
        stop = function(t) return w.deaths[1] or w.deaths[0] end })
      cells[#cells + 1] = F("%s:%s", a, w.deaths[1] and ("K" .. w.deaths[1] - 2) or (w.deaths[0] and "X" or "."))
      if a == "N" then cells[#cells] = cells[#cells] .. F("(cling h%.0f)", h) end
    end
    lab.note(F("C D%d: %s", D, table.concat(cells, " ")))
  end
end
