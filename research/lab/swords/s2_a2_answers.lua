-- Block A part 2: the defender's simple answers to each opener (p1 passive mid until tick n, then the answer).
local C
local function op(gap, name, sign, list) return { gap = gap, name = name, sign = sign, list = list } end
local OPS = {
  op(40, "STH2 stand stab, up from t1, attack t2", 2, { { 1, 99, "up" }, { 2, 2, "attack" } }),
  op(40, "STL2 stand stab, down from t1, attack t2", 2, { { 1, 99, "down" }, { 2, 2, "attack" } }),
  op(40, "STH5 stand stab, up from t1, attack t5", 5, { { 1, 99, "up" }, { 5, 5, "attack" } }),
  op(40, "FFH2 forced run (t1 right+down+jump) high fleche tap t2", 2, { { 1, 1, "down+jump" }, { 1, 99, "right+up" }, { 2, 2, "attack" } }),
  op(40, "JIL jump toward t1 holding down, attack t10", 1, { { 1, 99, "right+down" }, { 1, 1, "jump" }, { 10, 10, "attack" } }),
  op(60, "WSH6 high fleche (right+up, tap t6)", 6, { { 1, 99, "right+up" }, { 6, 6, "attack" } }),
  op(60, "WSL6 low fleche (right+down, tap t6)", 6, { { 1, 99, "right+down" }, { 6, 6, "attack" } }),
  op(60, "GLH15 high glide stab (run, t15 up+attack)", 15, { { 1, 14, "right" }, { 1, 99, "up" }, { 15, 15, "attack" } }),
  op(60, "GLL15 low glide stab", 15, { { 1, 14, "right" }, { 1, 99, "down" }, { 15, 15, "attack" } }),
  op(60, "THN2 run throw flat (attack held t2-18)", 2, { { 1, 99, "right" }, { 2, 18, "attack" } }),
  op(80, "WSH16 high fleche tap t16", 16, { { 1, 99, "right+up" }, { 16, 16, "attack" } }),
  op(80, "GLH26 high glide stab t26", 26, { { 1, 25, "right" }, { 1, 99, "up" }, { 26, 26, "attack" } }),
  op(80, "THN2 run throw flat", 2, { { 1, 99, "right" }, { 2, 18, "attack" } }),
  op(100, "THN2 run throw flat", 2, { { 1, 99, "right" }, { 2, 18, "attack" } }),
  op(100, "WSH25 high fleche tap t25", 25, { { 1, 99, "right+up" }, { 25, 25, "attack" } }),
  op(100, "GLH36 high glide stab t36", 36, { { 1, 35, "right" }, { 1, 99, "up" }, { 36, 36, "attack" } }),
  op(120, "THN9 run throw flat from t9", 9, { { 1, 99, "right" }, { 9, 25, "attack" } }),
  op(120, "WSH36 high fleche tap t36", 36, { { 1, 99, "right+up" }, { 36, 36, "attack" } }),
  op(120, "GLH45 high glide stab t45", 45, { { 1, 44, "right" }, { 1, 99, "up" }, { 45, 45, "attack" } }),
  op(160, "THN3 run throw flat from t3", 3, { { 1, 99, "right" }, { 3, 19, "attack" } }),
  op(160, "WSH54 high fleche tap t54", 54, { { 1, 99, "right+up" }, { 54, 54, "attack" } }),
  op(200, "THN3 run throw flat from t3", 3, { { 1, 99, "right" }, { 3, 19, "attack" } }),
  op(200, "THD2s21 run throw, down on wind-up ticks 14-15, from t21", 21, { { 1, 99, "right" }, { 21, 37, "attack" }, { 34, 35, "down" } }),
  op(240, "THU1s5 run throw, up on the last wind-up tick, from t5", 5, { { 1, 99, "right" }, { 5, 21, "attack" }, { 19, 19, "up" } }),
  op(240, "THN12 run throw flat from t12", 12, { { 1, 99, "right" }, { 12, 28, "attack" } }),
}
local ANS = { "gH", "gL", "bk", "sM", "sH", "sL", "jN", "jF", "jB", "du", "fw" }
local function ans(a, n)
  local h = ({ gH = "up", gL = "down" })[a]
  if h then return C.sched({ { n, 300, h } }) end
  if a == "bk" then return C.sched({ { n, 300, "right" } }) end
  local sh = ({ sM = "", sH = "up", sL = "down" })[a]
  if sh then return C.sched({ { math.max(1, n - 4), 300, sh }, { n, n, "attack" } }) end
  if a == "jN" then return C.sched({ { n, n, "jump" } }) end
  if a == "jF" then return C.sched({ { n, 300, "left" }, { n, n, "jump" } }) end
  if a == "jB" then return C.sched({ { n, 300, "right" }, { n, n, "jump" } }) end
  if a == "du" then return C.sched({ { n, 300, "down" }, { n, n, "jump" } }) end
  if a == "fw" then return C.sched({ { n, 300, "left" } }) end
end
local function ranges(list)
  local out, i = {}, 1
  while i <= #list do
    local j = i
    while j < #list and list[j + 1] == list[j] + 1 do j = j + 1 end
    out[#out + 1] = (i == j) and tostring(list[i]) or (list[i] .. "-" .. list[j])
    i = j + 1
  end
  return #out > 0 and table.concat(out, ",") or "none"
end
return function(lab)
  C = lab.include("s2_common"); C.setup(lab)
  -- long fleche / glide search at 200 / 240 (the opener search stopped at s=60)
  lab.section("A2a long run-ins vs passive mid at 200/240")
  for _, gap in ipairs({ 200, 240 }) do
    for _, fam in ipairs({ "WSH", "GLH" }) do
      local best
      for s = 40, 120 do
        C.duel2(gap)
        local l = fam == "WSH" and { { 1, 200, "right+up" }, { s, s, "attack" } } or { { 1, s - 1, "right" }, { 1, 200, "up" }, { s, s, "attack" } }
        local r = C.trial(200, C.sched(l), nil)
        if r.d1 and not r.d0 and (not best or r.d1 < best.t) then best = { t = r.d1, s = s } end
      end
      lab.note(("A2a gap %d %s best: %s"):format(gap, fam, best and ("s" .. best.s .. " K" .. best.t) or "none"))
    end
  end
  lab.section("A2b defender answers: p1 mid until tick n, then the answer. s = defender survives, W = defender kills the attacker")
  for _, o in ipairs(OPS) do
    C.duel2(o.gap)
    local r0 = C.trial(220, C.sched(o.list), nil)
    local K = r0.d1 or 0
    lab.note(("OPENER gap %d %s: vs passive mid -> %s (visible sign t%d)"):format(o.gap, o.name, C.oc(r0), o.sign))
    local maxn = math.max(K + 2, 20)
    for _, a in ipairs(ANS) do
      local surv, win = {}, {}
      for n = 1, maxn do
        C.duel2(o.gap)
        local r = C.trial(220, C.sched(o.list), ans(a, n))
        if not r.d1 then surv[#surv + 1] = n end
        if r.d0 and not r.d1 then win[#win + 1] = n end
      end
      lab.note(("  ANS %s: survive n=%s | wins n=%s"):format(a, ranges(surv), ranges(win)))
    end
  end
end
