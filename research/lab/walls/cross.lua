-- crossings with other systems. Map blankarmed. Wall cols 14-15 rows 3-21 (right face x 784). p0 hangs on it (x ~784.0).
return function(lab)
  local C = lab.include("common")
  local FL = C.FLOOR - 0.15
  local function W() C.box(14, 15, 3, 21) end
  local function S(i) return C.S(lab, i) end
  local function hang(armed, p1)
    lab.reset(); W()
    lab.place(0, { x = 786, facing = -1, sword = armed })
    if p1 then lab.place(1, p1) else lab.place(1, { x = 1000, y = 12, sword = false }) end
    if not p1 then lab.poke(1, 0x0D, "u8", 250) end
    lab.run(40, { {1, 1, "jump"}, {1, 40, "left"} }, p1 and p1.hold or nil, { log = false })
  end
  local function outcome(n, in0, in1)
    local d0, d1
    local x0max = -1e9
    lab.run(n, in0, in1, { log = false, each = function(t)
      local a, b = S(0), S(1)
      if not d0 and a.st == "dead" then d0 = t end
      if not d1 and b.st == "dead" then d1 = t end
    end })
    return d0, d1
  end

  lab.section("A throw right after a wall jump (armed, from a hang): attack held 20 from tick k, direction held")
  lab.table("throw after wj: sword vx,vy at release / p0 dead", { 1, 3, 6, 10 }, { "none", "right", "left", "up", "down" }, function(k, d)
    hang(true)
    local rel
    local before = #lab.things()
    lab.run(60, function(t) local b = {}
      if t == 1 then b[#b + 1] = "jump" end
      if t >= 1 + k and t < 21 + k then b[#b + 1] = "attack" end
      if d ~= "none" then b[#b + 1] = d end
      return table.concat(b, "+") end, nil, { log = false, each = function(t)
        if not rel then for _, th in ipairs(lab.things()) do if th.type == 2 then rel = ("t%d %.2f,%.2f"):format(t, th.vx, th.vy) end end end
      end })
    return (rel or "none") .. (S(0).st == "dead" and " DEAD" or "")
  end, { corner = "k" })

  lab.section("B flying sword vs a hanging player (sword from 80 px right, vx -4, y = hang feet + dy; owner p1)")
  local dys = {}; for dy = -33, 6, 3 do dys[#dys + 1] = dy end
  lab.table("hang vs sword: X = p0 killed, B = blocked/deflected, . = missed", dys, { "hang-unarmed", "hang-armed", "floor-unarmed", "floor-armed" }, function(dy, kind)
    local armed = kind:find("armed") and not kind:find("unarmed")
    if kind:sub(1, 4) == "hang" then hang(armed) else
      lab.reset(); W(); lab.place(0, { x = 786, facing = 1, sword = armed }); lab.place(1, { x = 1000, y = 12, sword = false }); lab.poke(1, 0x0D, "u8", 250)
      lab.run(8, nil, nil, { log = false })
    end
    local p = lab.p(0)
    lab.spawn_sword(p.x + 80, p.y + dy, -4, 0, 1)
    local hold = kind:sub(1, 4) == "hang" and "left" or ""
    local d0 = outcome(40, hold, nil)
    if d0 then return "X" end
    for _, th in ipairs(lab.things()) do if th.type == 2 and th.vx > 0 then return "B" end end
    return "."
  end, { corner = "dy" })

  lab.section("C armed opponent stabs from below at a hanging player (p1 at x 784+dx, aim held, attack at t1)")
  lab.table("stab from below: X = p0 killed, x = p1 killed, . = none", { 8, 16, 24, 32, 40, 48 }, { "up", "none", "down", "jump+attack@10 up", "jump+attack@10 none" }, function(dx, aim)
    hang(false, { x = 784 + dx, facing = -1, sword = true })
    local in1
    if aim:find("jump") then local a = aim:match("(%a+)$"); in1 = function(t) local b = {}; if a ~= "none" then b[#b + 1] = a end
        if t == 1 then b[#b + 1] = "jump" end; if t == 10 then b[#b + 1] = "attack" end; return table.concat(b, "+") end
    else in1 = function(t) local b = {}; if aim ~= "none" then b[#b + 1] = aim end; if t == 3 then b[#b + 1] = "attack" end; return table.concat(b, "+") end end
    local d0, d1 = outcome(50, "left", in1)
    return (d0 and "X" or "") .. (d1 and "x" or "") .. ((not d0 and not d1) and "." or "")
  end, { corner = "dx" })

  lab.section("D getting past an armed guard from a hang: p1 armed at x 784+D facing the wall, guard held; p0 action from the hang")
  local acts = {
    { "wj+toward", function(t) return t == 1 and "jump+right" or "right" end },
    { "wj", function(t) return t == 1 and "jump" or "" end },
    { "flatkick", function(t) return t == 1 and "jump+down" or "" end },
    { "clingatk", function(t) return t == 1 and "attack" or "" end },
    { "wj+atk3", function(t) return (t == 1 and "jump+right") or (t == 4 and "attack+right") or "right" end },
    { "wj+atk8", function(t) return (t == 1 and "jump+right") or (t == 9 and "attack+right") or "right" end },
    { "wj+atk12d", function(t) return (t == 1 and "jump+right") or (t == 13 and "attack+right+down") or "right" end },
  }
  for _, armed in ipairs({ false, true }) do
    local names = {}; for _, a in ipairs(acts) do names[#names + 1] = a[1] end
    lab.table(("past the guard, p0 armed=%s: cell = high/mid/low guard; K p1 died, D p0 died, P passed unharmed, - nothing"):format(tostring(armed)),
      { 24, 32, 40, 48, 56, 64, 80 }, names, function(D, an)
      local f; for _, a in ipairs(acts) do if a[1] == an then f = a[2] end end
      local s = ""
      for _, g in ipairs({ "up", "", "down" }) do
        hang(armed, { x = 784 + D, facing = -1, sword = true, hold = g })
        local p1x = lab.p(1).x
        local d0, d1 = outcome(90, f, g)
        local c
        if d0 and d1 then c = "B" elseif d0 then c = "D" elseif d1 then c = "K" elseif lab.p(0).x > lab.p(1).x then c = "P" else c = "-" end
        s = s .. c
      end
      return s
    end, { corner = "D" })
  end

  lab.section("E invulnerability during a hang / wall jump; F player 1 performs")
  hang(false); lab.poke(0, 0x7C, "u8", 60)
  local r = C.trace(lab, 3, { {1, 1, "jump"} })
  lab.note(("E inv 60 then wj: vx %.2f vy %.2f wj %d"):format(r[1].vx, r[1].vy, r[1].wj))
  -- player 1 hangs and climbs on a wall (mirror: wall cols 24-25, left face 912)
  lab.reset(); C.box(24, 25, 3, 21)
  lab.place(1, { x = 910, facing = 1, sword = false }); lab.place(0, { x = 600, y = 12, sword = false }); lab.poke(0, 0x0D, "u8", 250)
  lab.run(8, nil, nil, { log = false })
  local cnt, last, wjt = 0, 1, {}
  local ys, rec1 = {}, {}
  local ks = { 18, 18, 14 }
  lab.run(160, nil, function(t, lab)
    local wj = lab.peek(1, 0x90, "u8")
    if wj > cnt then cnt = wj; last = t - 1; wjt[#wjt + 1] = t - 1 end
    local b = { "right" }
    if t == 1 or (ks[cnt + 1] and t == last + ks[cnt + 1]) then b[2] = "jump" end
    return table.concat(b, "+")
  end, { log = false, each = function(t) ys[t] = lab.p(1).y; rec1[t] = S(1) end })
  local m = 1e9; for t = 1, 160 do m = math.min(m, ys[t]) end
  local sl = (rec1[140].y - rec1[130].y) / 10
  lab.note(("F p1 climb 18,18,14: max feet height %.2f (p0 72.28), wj ticks %s, slide at t130..140 %.3f px/t, cnt %d"):format(FL - m, table.concat(wjt, ","), sl, rec1[140].wj))

  lab.section("G wall tech (XG-WAL-3): p0 hangs, unarmed p1 at 784+D jumps and kicks at k; p0 presses jump every 2nd tick once stunned")
  lab.table("hit from a hang: cell = p0 states seen / wall jump tick after stun end", { 12, 20, 28 }, { 1, 3, 5, 7, 9, 11 }, function(D, k)
    hang(false, { x = 784 + D, facing = -1, sword = false })
    local seen, stunend, wjt, prev = {}, nil, nil, nil
    local cnt0 = 0
    lab.run(90, function(t, lab)
      local p = S(0)
      if p.st == "stun" then return (t % 2 == 0) and "jump+left" or "left" end
      return "left"
    end, function(t) local b = {}; if t == 1 then b[#b + 1] = "jump" end; if t == k then b[#b + 1] = "attack" end; b[#b + 1] = "left"; return table.concat(b, "+") end,
    { log = false, each = function(t)
      local p = S(0)
      if p.st ~= prev then seen[#seen + 1] = p.st .. "@" .. t; prev = p.st end
      if p.wj > cnt0 and not wjt then wjt = t end; cnt0 = p.wj
    end })
    return table.concat(seen, ","):sub(1, 60) .. (wjt and (" wj@" .. wjt) or "")
  end, { corner = "D\\k" })
end
