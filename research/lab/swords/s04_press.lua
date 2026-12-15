local L = dofile("Z:/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/swords/lib.lua")
-- input builder: segments {from,to,"buttons"}
local function seg(t) return t end
local function summary(r, n)
  return r
end
-- run with a recorder: stun ticks, sword lost tick, deaths
local function trial(n, in0, in1, extra)
  local rec = { stun0 = 0, stun1 = 0, firststun0 = nil, firststun1 = nil, lost0 = nil, lost1 = nil }
  local r = L.go(n, in0, in1, { trace = extra and extra.trace, each = function(t, lab)
    if L.st(0) == "stun" then rec.stun0 = rec.stun0 + 1; rec.firststun0 = rec.firststun0 or t end
    if L.st(1) == "stun" then rec.stun1 = rec.stun1 + 1; rec.firststun1 = rec.firststun1 or t end
    if not rec.lost0 and L.b(0, 0x11) ~= 0 then rec.lost0 = t end
    if not rec.lost1 and L.b(1, 0x11) ~= 0 then rec.lost1 = t end
  end })
  rec.d0, rec.d1, rec.log = r.d0, r.d1, r.log
  rec.s = ("d0=%s d1=%s stun0=%d@%s stun1=%d@%s lost0=%s lost1=%s"):format(tostring(r.d0), tostring(r.d1),
    rec.stun0, tostring(rec.firststun0), rec.stun1, tostring(rec.firststun1), tostring(rec.lost0), tostring(rec.lost1))
  return rec
end
return function(lab)
  L.setup(lab)
  lab.section("bind detection: both idle neutral, events after 3 ticks")
  for gap = 10, 32, 2 do
    L.duel(gap)
    lab.run(3, nil, nil, { log = false })
    lab.note(("gap %d: ev0=%x ev1=%x"):format(gap, L.u(0, 0x70), L.u(1, 0x70)))
  end
  lab.section("press trace: gap 20, p1 holds up 30 ticks (p0 neutral)")
  L.duel(20)
  local r = trial(30, nil, "up", { trace = true }); L.dump(r)
  lab.section("press + forward trace: gap 20, p1 holds up+left 40 ticks")
  L.duel(20)
  r = trial(40, nil, "up+left", { trace = true }); L.dump(r)
  lab.section("press attack: gap G, p1 holds H from t1, taps attack at tick k; p0 neutral idle")
  for _, gap in ipairs({ 14, 18, 20, 22, 24, 26 }) do
    for _, h in ipairs({ "up", "down" }) do
      local line = {}
      for _, k in ipairs({ 1, 2, 3, 4, 6, 10, 20 }) do
        L.duel(gap)
        local rr = trial(70, nil, { { 1, 70, h }, { k, k, "attack" } })
        line[#line + 1] = ("k%d[%s]"):format(k, rr.s)
      end
      lab.note(("gap %d press %s: %s"):format(gap, h, table.concat(line, " ")))
    end
  end
  lab.section("pressed attacks: gap 20, p1 holds up from t1, p0 taps attack at k")
  for _, k in ipairs({ 1, 2, 3, 4, 6, 10, 20 }) do
    L.duel(20)
    local rr = trial(70, { { k, k, "attack" } }, "up")
    lab.note(("k%d: %s"):format(k, rr.s))
  end
  lab.section("reversal: gap 20, p1 holds up from t1; p0 holds DIR from t=r, attacks at t=a")
  for _, dir in ipairs({ "down", "up" }) do
    for _, rt in ipairs({ 1, 3, 6, 10 }) do
      for _, a in ipairs({ rt, rt + 1, rt + 2, rt + 4, rt + 8 }) do
        L.duel(20)
        local rr = trial(70, { { rt, 70, dir }, { a, a, "attack" } }, "up")
        lab.note(("p0 %s from %d, attack %d: %s"):format(dir, rt, a, rr.s))
      end
    end
  end
  lab.section("trace: press attack gap 20, p1 up from 1, attack at 3")
  L.duel(20)
  r = trial(40, nil, { { 1, 70, "up" }, { 3, 3, "attack" } }, { trace = true }); L.dump(r)
  lab.section("trace: reversal p1 up from 1; p0 down from 3, attack 5")
  L.duel(20)
  r = trial(40, { { 3, 70, "down" }, { 5, 5, "attack" } }, "up", { trace = true }); L.dump(r)
end
