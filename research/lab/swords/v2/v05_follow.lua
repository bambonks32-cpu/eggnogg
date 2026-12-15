local C
local H = { none = "", up = "up", down = "down" }
return function(lab)
  C = lab.include("common"); C.setup(lab)
  -- attacker p0 does a fresh press up at t1 and attacks at t3 (disarm) or t10 (offbalance only)
  local FOLLOW = {
    none = function(t) return "up" end,
    chain = function(t) return (t == 20) and "up+attack" or "up" end,         -- press during stab -> chained stab
    late = function(t) return (t == 31) and "attack" or "" end,                -- stab right after stab ends
    walk = function(t) if t >= 30 and t < 36 then return "right" end; return (t == 36) and "attack" or "" end,
    walk2 = function(t) if t >= 30 and t < 40 then return "right" end; return (t == 40) and "attack" or "" end,
    fleche = function(t) if t >= 30 then return (t == 33) and "right+attack" or "right" end; return "" end,
  }
  local ESC = {
    none = function(t) return "" end,
    jumpback = function(t) return (t >= 25 and t <= 40) and ("right" .. ((t == 30) and "+jump" or "")) or "" end,
    runback = function(t) return (t >= 20) and "right" or "" end,
    duck = function(t) return (t >= 25) and ("down" .. ((t == 30 or t == 34 or t == 38) and "+jump" or "")) or "" end,
    jumpfwd = function(t) return (t >= 25 and t <= 45) and ("left" .. ((t == 30) and "+jump" or "")) or "" end,
    attack = function(t) return (t == 30 or t == 34 or t == 38) and "attack" or "" end,
    upguard = function(t) return "up" end,
    downguard = function(t) return "down" end,
  }
  local FN = { "none", "chain", "late", "walk", "walk2", "fleche" }
  local EN = { "none", "jumpback", "runback", "duck", "jumpfwd", "attack", "upguard", "downguard" }
  for _, at in ipairs({ 3, 10 }) do
    lab.section("A press-attack at t" .. at .. " (gap 20) then follow-up (rows) vs victim escape (cols); cell = outcome within 100 ticks")
    lab.table("press attack t" .. at, FN, EN, function(f, e)
      C.duel(20)
      local in0 = function(t) if t <= at then return (t == at) and "up+attack" or "up" end; return FOLLOW[f](t) end
      local r = C.go(100, in0, ESC[e])
      return C.oc(r)
    end, { corner = "follow\\esc" })
  end
  lab.section("B up vs down side test: guards old, only one side attacks at t3; gap 20")
  for _, sw in ipairs({ false, true }) do
    for _, who in ipairs({ 0, 1 }) do
      for _, gg in ipairs({ { "up", "down" }, { "down", "up" } }) do
        lab.reset()
        local L, R = sw and 1 or 0, sw and 0 or 1
        lab.place(L, { x = 760, facing = 1, sword = true }); lab.place(R, { x = 780, facing = -1, sword = true })
        local gL, gR = gg[1], gg[2]
        local g = { [L] = gL, [R] = gR }
        lab.run(20, g[0], g[1], { log=false })
        local in0 = (who == 0) and C.taps(g[0], {3}) or g[0]
        local in1 = (who == 1) and C.taps(g[1], {3}) or g[1]
        local r = C.go(60, in0, in1)
        lab.note(("left=p%d(%s) right=p%d(%s) attacker p%d -> %s (stunned: %s)"):format(L, gL, R, gR, who, C.oc(r),
          r.fs0 and "p0" or (r.fs1 and "p1" or "-")))
      end
    end
  end
  lab.section("C walk: p0 in stance holds right/left from gap g (p1 idle facing p0 or away); speed after 30 ticks and state")
  for _, f1 in ipairs({ -1, 1 }) do
    for _, dir in ipairs({ "right", "left" }) do
      local row = {}
      for _, gap in ipairs({ 30, 40, 50, 55, 56, 57, 58, 59, 60, 70, 100 }) do
        C.duel(gap, { f1 = f1 })
        local r = C.go(30, dir, nil, { stop = function() return C.st(0) ~= "stance" end })
        row[#row+1] = ("%d:%s%.2f"):format(gap, C.sh(0), lab.p(0).vx)
      end
      lab.note(("p1 facing %d, p0 holds %s: %s"):format(f1, dir, table.concat(row, " ")))
    end
  end
  lab.section("C2 walk speed over time, gap 40, hold right 40 ticks then left 40")
  C.duel(40)
  local v = {}
  lab.run(80, { {1,40,"right"}, {41,80,"left"} }, nil, { log=false, each=function(t) if t % 4 == 0 then v[#v+1] = ("%d:%.2f/%.0f"):format(t, lab.p(0).vx, lab.p(1).x - lab.p(0).x) end end })
  lab.note(table.concat(v, " "))
  lab.section("C3 forced run: from stance at gap 40, down+right then jump press; or jump while holding right")
  for _, m in ipairs({ "down+right+jump", "right+jump", "down+right" }) do
    C.duel(40)
    local r = C.go(20, function(t) if t == 1 then return m end; return "right" end, nil)
    lab.note(("%s then right: %s x gap now %.1f"):format(m, C.seq(r, 0), lab.p(1).x - lab.p(0).x))
  end
  lab.section("D hitstop: kill at gap 20, freeze global and per-player 0x0d per tick")
  C.duel(20, { s1 = false })
  local fz = {}
  lab.run(20, C.taps("", {1}), nil, { log=false, each=function(t) fz[#fz+1] = ("t%d:g%d/%d/%d %s %s x0=%.1f"):format(t, C.freeze(), C.b(0,0x0d), C.b(1,0x0d), C.sh(0), C.sh(1), lab.p(0).x) end })
  lab.note(table.concat(fz, " | "))
  lab.section("D2 block freeze: same guard stab at gap 30")
  C.duel(30)
  fz = {}
  lab.run(20, C.taps("", {1}), nil, { log=false, each=function(t) fz[#fz+1] = ("t%d:g%d/%d/%d tm%d x0=%.1f x1=%.1f vx1=%.2f"):format(t, C.freeze(), C.b(0,0x0d), C.b(1,0x0d), C.timer(0), lab.p(0).x, lab.p(1).x, lab.p(1).vx) end })
  lab.note(table.concat(fz, " | "))
end
