local L = dofile("Z:/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/swords/lib.lua")
local function trial(n, in0, in1)
  local rec = { stun0 = 0, stun1 = 0, st1 = {}, st0 = {} }
  local r = L.go(n, in0, in1, { each = function(t, lab)
    if L.st(0) == "stun" then rec.stun0 = rec.stun0 + 1; rec.fs0 = rec.fs0 or t; rec.ls0 = t end
    if L.st(1) == "stun" then rec.stun1 = rec.stun1 + 1; rec.fs1 = rec.fs1 or t; rec.ls1 = t end
    if not rec.lost0 and L.b(0, 0x11) ~= 0 then rec.lost0 = t end
    if not rec.lost1 and L.b(1, 0x11) ~= 0 then rec.lost1 = t end
    if L.st(1) ~= rec.cur1 then rec.cur1 = L.st(1); rec.st1[#rec.st1 + 1] = t .. rec.cur1 end
    if L.st(0) ~= rec.cur0 then rec.cur0 = L.st(0); rec.st0[#rec.st0 + 1] = t .. rec.cur0 end
  end })
  rec.d0, rec.d1 = r.d0, r.d1
  rec.s = ("d0=%s d1=%s stun0=%s..%s stun1=%s..%s lost0=%s lost1=%s"):format(tostring(r.d0), tostring(r.d1),
    tostring(rec.fs0), tostring(rec.ls0), tostring(rec.fs1), tostring(rec.ls1), tostring(rec.lost0), tostring(rec.lost1))
  return rec
end
return function(lab)
  L.setup(lab)
  lab.section("state timelines: press attack k=3 and k=10 (p1 presses up, attacks)")
  for _, k in ipairs({ 3, 10 }) do
    L.duel(20)
    local r = trial(80, nil, { { 1, 80, "up" }, { k, k, "attack" } })
    lab.note(("k=%d %s | p0 %s | p1 %s"):format(k, r.s, table.concat(r.st0, ","), table.concat(r.st1, ",")))
  end
  lab.section("press attack disarm window: p1 holds up from 1, attack at k (gap 20, 14, 26)")
  for _, gap in ipairs({ 14, 20, 26 }) do
    local line = {}
    for k = 2, 16 do
      L.duel(gap)
      local r = trial(60, nil, { { 1, 60, "up" }, { k, k, "attack" } })
      line[#line + 1] = ("k%d:%s%s"):format(k, r.fs0 and "S" or "-", r.lost0 and "D" or "")
    end
    lab.note(("gap %d: %s"):format(gap, table.concat(line, " ")))
  end
  lab.section("self-offbalance punish: p1 presses up; p0 attacks at 3 (gets stunned); p1 switches to guard G at 4 and stabs at 4+d")
  for _, g in ipairs({ "up", "", "down" }) do
    local line = {}
    for d = 0, 30, 2 do
      L.duel(20)
      local in1 = function(t)
        local s = (t <= 3) and "up" or g
        if t == 4 + d then s = s .. "+attack" end
        return s
      end
      local r = trial(90, { { 3, 3, "attack" } }, in1)
      line[#line + 1] = ("d%d:%s"):format(d, r.d0 and ("K" .. r.d0) or (r.d1 and ("X" .. r.d1) or "-"))
    end
    lab.note(("guard '%s': %s"):format(g, table.concat(line, " ")))
  end
  lab.section("press attack k=10 (stun, no disarm): presser follow-up stab at tick 10+d, guard G")
  for _, g in ipairs({ "up", "", "down" }) do
    local line = {}
    for d = 1, 40, 3 do
      L.duel(20)
      local in1 = function(t)
        local s = (t <= 10) and "up" or g
        if t == 10 or t == 10 + d then s = s .. "+attack" end
        return s
      end
      local r = trial(100, nil, in1)
      line[#line + 1] = ("d%d:%s"):format(d, r.d0 and ("K" .. r.d0) or (r.d1 and ("X" .. r.d1) or "-"))
    end
    lab.note(("guard '%s': %s"):format(g, table.concat(line, " ")))
  end
  lab.section("where the disarmed sword goes: press attack k=3 gap 20, things every 5 ticks")
  L.duel(20)
  lab.run(120, nil, { { 1, 120, "up" }, { 3, 3, "attack" } }, { log = false, each = function(t)
    if t % 5 == 0 or t < 8 then
      local s = {}
      for _, th in ipairs(lab.things()) do if th.type == 2 then s[#s + 1] = ("sword x=%.1f y=%.1f vx=%.2f vy=%.2f"):format(th.x, th.y, th.vx, th.vy) end end
      lab.note(("t%d p0 %s x=%.1f sw=%d | p1 %s x=%.1f | %s"):format(t, L.st(0), lab.p(0).x, lab.p(0).sword and 1 or 0, L.st(1), lab.p(1).x, table.concat(s, "; ")))
    end
  end })
end
