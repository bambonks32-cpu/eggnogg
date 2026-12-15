local C
return function(lab)
  C = lab.include("common"); C.setup(lab)
  local function line(t) local tx, ty = C.tip(0); local hx, hy = C.hand(0); local p = lab.p(0)
    return ("t%d %s tm=%d c89=%d g=%.1f hand=(%.1f,%.1f) tip=(%.1f,%.1f) x=%.2f vx=%.2f vy=%.2f fl=%x sp=%d"):format(t, C.st(0), C.timer(0), C.cnt(0), C.guard(0), hx, hy, tx, ty, p.x, p.vx, p.vy, C.flags(0), p.sprite) end
  lab.section("A guard: hold up 1-15, nothing 16-30, down 31-45, nothing 46-60, up tap 61, down tap 70 (p1 far)")
  C.duel(200)
  lab.run(80, { {1,15,"up"}, {31,45,"down"}, {61,61,"up"}, {70,70,"down"} }, nil, { log=false, each=function(t) lab.note(line(t)) end })
  lab.section("A2 guard while opponent close (gap 40): same inputs")
  C.duel(40)
  lab.run(60, { {1,15,"up"}, {31,45,"down"} }, nil, { log=false, each=function(t) lab.note(line(t)) end })
  for _, g in ipairs({"", "up", "down"}) do
    for _, d in ipairs({"", "right", "left"}) do
      lab.section(("B stab trace guard=%s dir=%s (p1 far, gap 200)"):format(g, d))
      C.duel(200, { pre0 = g })
      local h = g .. (d ~= "" and ("+" .. d) or "")
      lab.run(40, function(t) return h .. (t == 1 and "+attack" or "") end, nil, { log=false, each=function(t) lab.note(line(t)) end })
    end
  end
  lab.section("C repeat: hold attack 120 ticks / mash every 2 ticks / every k: stab start ticks")
  for _, k in ipairs({0, 2, 3, 4, 6, 8, 10, 20, 25, 30, 31, 32, 33, 34, 35}) do
    C.duel(200)
    local starts = {}
    local prev
    lab.run(120, function(t)
      if k == 0 then return "attack" end
      return ((t - 1) % k == 0) and "attack" or ""
    end, nil, { log=false, each=function(t) local s = C.st(0); if s == "stab" and prev ~= "stab" then starts[#starts+1] = t end; prev = s end })
    lab.note(("press every %d: stab starts %s"):format(k, table.concat(starts, ",")))
  end
  lab.section("C2 buffer: one stab at t1, second press at t=k: second stab start")
  for k = 2, 40 do
    C.duel(200)
    local starts, prev = {}, nil
    lab.run(80, { {1,1,"attack"}, {k,k,"attack"} }, nil, { log=false, each=function(t) local s = C.st(0); if s == "stab" and prev ~= "stab" then starts[#starts+1] = t end; prev = s end })
    lab.note(("k=%d: starts %s"):format(k, table.concat(starts, ",")))
  end
  lab.section("D run then attack held r ticks: run 40 ticks right (p1 at +400) then attack from tick 41 held r ticks")
  for _, r in ipairs({1,2,3,4,5,6,7,8,10,12,14,15,16,17,20,30,40}) do
    C.duel(400, { x0 = 560 })
    local x0 = lab.p(0).x
    local rr = C.go(110, function(t)
      local s = "right"
      if t >= 41 and t < 41 + r then s = s .. "+attack" end
      return s
    end, nil)
    local th = #C.loose_swords()
    lab.note(("hold %2d: seq %s thrown=%d armed=%s x=%.1f"):format(r, C.seq(rr, 0), th, tostring(C.armed(0)), lab.p(0).x - x0))
  end
  for _, r in ipairs({1, 8, 20}) do
    lab.section("D2 trace run+attack hold " .. r)
    C.duel(400, { x0 = 560 })
    lab.run(80, function(t)
      local s = "right"
      if t >= 31 and t < 31 + r then s = s .. "+attack" end
      return s
    end, nil, { log=false, each=function(t) if t >= 28 then lab.note(line(t)) end end })
  end
  lab.section("D3 release attack, direction released at same time (stop running)")
  for _, r in ipairs({4, 8, 12}) do
    C.duel(400, { x0 = 560 })
    local rr = C.go(110, function(t)
      if t < 31 then return "right" end
      if t < 31 + r then return "right+attack" end
      return ""
    end, nil)
    lab.note(("hold %d then nothing: %s thrown=%d"):format(r, C.seq(rr, 0), #C.loose_swords()))
  end
end
