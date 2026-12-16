-- misc traces: (1) why a stab pressed after 2 ticks of up kills a mid guard; (2) auto-turn after a cross-up
return function(lab)
  local C = lab.include("s2_common"); C.setup(lab)
  lab.section("M1 up held from t1, attack at t=s, gap 40 vs mid: guard angle at the press and outcome")
  for s = 1, 6 do
    C.duel2(40)
    local gp
    local r = C.trial(40, C.sched({ { 1, 99, "up" }, { s, s, "attack" } }), nil, { each = function(t) if t == s then gp = C.guard(0) end end })
    lab.note(("M1 s%d angle at press %.1f -> %s"):format(s, gp or 0, C.oc(r)))
  end
  for s = 1, 6 do
    C.duel2(40)
    local gp
    local r = C.trial(40, C.sched({ { 1, s, "up" }, { s, s, "attack" } }), nil, { each = function(t) if t == s then gp = C.guard(0) end end })
    lab.note(("M1b up released on the press tick s%d angle %.1f -> %s"):format(s, gp or 0, C.oc(r)))
  end
  lab.section("M1c trace: up from t1, attack t2, gap 40 vs mid")
  C.duel2(40)
  lab.run(9, C.sched({ { 1, 99, "up" }, { 2, 2, "attack" } }), nil, { log = false, each = function(t)
    local tx, ty = C.tip(0); local x1, y1 = C.tip(1)
    lab.note(("t%d st=%s g0=%.1f tip0=(%.1f,%.2f) g1=%.1f tip1=(%.1f,%.2f) dead1=%s"):format(t, C.sh(0), C.guard(0), tx, ty, C.guard(1), x1, y1, tostring(C.dead(1)))) end })
  lab.section("M2 cross-up facing: p0 jumps over idle p1 from gap 24; facing of p1 each tick after p0 lands behind")
  C.duel2(24)
  local s = {}
  lab.run(60, C.sched({ { 1, 36, "right" }, { 1, 1, "jump" } }), nil, { log = false, each = function(t) if t >= 25 then s[#s + 1] = ("%d:%s%d"):format(t, (lab.p(0).x > lab.p(1).x) and ">" or "<", lab.p(1).facing) end end })
  lab.note("M2 t:side(p0 right of p1 = >) p1facing: " .. table.concat(s, " "))
end
