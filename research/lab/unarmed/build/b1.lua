-- helpers, concatenated in front of each experiment by go.sh
local bit = require("bit")
local lab
local ST = {[0x428550]="stance",[0x428ab0]="run",[0x428f80]="jump",[0x4262b0]="duck",[0x41e4a0]="punch",
  [0x424680]="kick",[0x4272f0]="stab",[0x427000]="throw",[0x427ca0]="stun",[0x41f5f0]="dead",
  [0x421d50]="eggnogg",[0x41dea0]="nothing"}
local FLOOR = 143.85
local function S(i) local v = lab.peek(i, 0x158, "u32"); return ST[v] or string.format("%x", v) end
local function HP(i) return lab.peek(i, 0x9A, "i8") end
local function F(i, o, k) return lab.peek(i, o, k or "u8") end
local function put(i, x, f, armed, y)
  local t = { x = x, y = y, facing = f }
  if armed ~= nil then t.sword = armed end
  lab.place(i, t)
end
local fmt = string.format
local function N(...) lab.note(fmt(...)) end
-- one-line state of player i
local function ps(i)
  local p = lab.p(i)
  return fmt("%s x%.2f y%.2f vx%.2f vy%.2f f%d hp%d c89=%d f80=%x r99=%d sp%d d=%d inv%d frz%d sw%d",
    S(i), p.x, p.y, p.vx, p.vy, p.facing, HP(i), F(i,0x89,"i8"), F(i,0x80,"u32"), F(i,0x99,"i8"), p.sprite,
    p.respawn, F(i,0x7c,"i32"), F(i,0x0d,"i8"), p.sword and 1 or 0)
end
local function trace(t) N("t%d | %s || %s", t, ps(0), ps(1)) end
-- generic measurement of one exchange: returns table of events
-- attacker a, victim v; runs n ticks with inputs; records first hit tick, damage, states
local function measure(n, in0, in1, a, v)
  a = a or 0; v = v or 1
  local r = { hp0 = HP(v), hits = {}, vstates = {}, astates = {} }
  local lastS_a, lastS_v, lasthp = nil, nil, HP(v)
  local x0a, x0v = lab.p(a).x, lab.p(v).x
  lab.run(n, in0, in1, { log = false, each = function(t)
    local sa, sv = S(a), S(v)
    if sa ~= lastS_a then r.astates[#r.astates + 1] = t .. ":" .. sa; lastS_a = sa end
    if sv ~= lastS_v then r.vstates[#r.vstates + 1] = t .. ":" .. sv; lastS_v = sv end
    local h = HP(v)
    if h ~= lasthp then r.hits[#r.hits + 1] = fmt("t%d:%d", t, lasthp - h); lasthp = h end
    if lab.p(v).dead and not r.dead then r.dead = t end
    if bit.band(F(a, 0x80, "u32"), 0x20) ~= 0 then
      r.act1 = r.act1 or t; r.act2 = t
    end
  end })
  r.dxa = lab.p(a).x - x0a; r.dxv = lab.p(v).x - x0v
  return r
end
local function rs(r)
  return fmt("A[%s] V[%s] hits[%s] dead=%s active=%s..%s dxA=%.2f dxV=%.2f",
    table.concat(r.astates, " "), table.concat(r.vstates, " "), table.concat(r.hits, " "),
    tostring(r.dead), tostring(r.act1), tostring(r.act2), r.dxa, r.dxv)
end
-- H2: symmetric exchange recorder (appended after H.lua by go2.sh)
-- rec(n, in0, in1, opts) -> r with per-player: hits (list of {t, dmg}), states (seq), dead tick, frz ticks
local function ACT(i) return bit.band(F(i, 0x80, "u32"), 0x20) ~= 0 end
local function rec(n, in0, in1, o)
  o = o or {}
  local r = { p = { [0] = { hits = {}, st = {}, frz = 0, minvx = 0, maxvx = 0, act = {} }, [1] = { hits = {}, st = {}, frz = 0, minvx = 0, maxvx = 0, act = {} } } }
  local lhp, ls = { [0] = HP(0), [1] = HP(1) }, {}
  local x0 = { [0] = lab.p(0).x, [1] = lab.p(1).x }
  r.n = lab.run(n, in0, in1, { log = o.log or false, stop = o.stop, each = function(t)
    for i = 0, 1 do
      local q = r.p[i]
      local s = S(i)
      if s ~= ls[i] then q.st[#q.st + 1] = t .. ":" .. s; ls[i] = s end
      local h = HP(i)
      if h ~= lhp[i] then q.hits[#q.hits + 1] = { t = t, d = lhp[i] - h }; lhp[i] = h end
      local p = lab.p(i)
      if p.dead and not q.dead then q.dead = t end
      if F(i, 0x0d, "i8") > 0 then q.frz = q.frz + 1 end
      if p.vx < q.minvx then q.minvx = p.vx end
      if p.vx > q.maxvx then q.maxvx = p.vx end
      if ACT(i) then q.act[#q.act + 1] = t end
    end
    if o.each then o.each(t) end
  end })
  for i = 0, 1 do
    local q, p = r.p[i], lab.p(i)
    q.dx = p.x - x0[i]; q.x = p.x; q.hp = HP(i); q.fs = S(i)
    q.firsthit = q.hits[1] and q.hits[1].t or nil
    local d = 0; for _, h in ipairs(q.hits) do d = d + h.d end; q.dmg = d
  end
  return r
end
local function hs(q) local t = {}; for _, h in ipairs(q.hits) do t[#t + 1] = h.t .. "/" .. h.d end; return table.concat(t, ",") end
local function stseq(q) return table.concat(q.st, " ") end
local function actr(q) if #q.act == 0 then return "-" end return q.act[1] .. ".." .. q.act[#q.act] end
-- short summary
local function rsum(r)
  local a, b = r.p[0], r.p[1]
  return fmt("P0{hit[%s] dead=%s dx=%.1f st=%s} P1{hit[%s] dead=%s dx=%.1f st=%s}",
    hs(a), tostring(a.dead), a.dx, stseq(a), hs(b), tostring(b.dead), b.dx, stseq(b))
end
-- duration of state named s for player q starting at first occurrence: returns start, end(tick it left)
local function span(q, s)
  local st, en
  for k, e in ipairs(q.st) do
    local t, nm = e:match("(%d+):(%a+)")
    t = tonumber(t)
    if nm == s and not st then st = t
    elseif st and not en and nm ~= s then en = t end
  end
  return st, en
end
-- stand both players: p0 at x0 facing f0, p1 at x1 facing f1, settle 12 ticks
local function setup(x0, f0, x1, f1, s0, s1, settle)
  lab.reset()
  put(0, x0, f0, s0); put(1, x1, f1, s1)
  lab.run(settle or 14, nil, nil, { log = false })
  put(0, x0, f0, s0); put(1, x1, f1, s1)
  lab.run(10, nil, nil, { log = false, stop = function() return S(0) == "stance" and S(1) == "stance" and lab.p(0).grounded and lab.p(1).grounded end })
end
local function cat(...) local t = {}; for _, v in ipairs({ ... }) do if v and v ~= "" then t[#t + 1] = v end end; return table.concat(t, "+") end
-- b1: strike selection, reach, active window (teleport probe), traces, held direction at press
return function(L) lab = L
  lab.section("A selection/reach")
  for _, beh in ipairs({ true, false }) do
    local rows = {}
    for g = 6, 40 do
      setup(760, 1, 760 + g, beh and 1 or -1)
      local r = rec(60, { { 1, 1, "attack" } }, (not beh) and "up" or nil)
      local a, v = r.p[0], r.p[1]
      local ss, se = span(v, "stun")
      N("SEL behind=%s gap=%d A=%s hit=%s vstun=%s..%s vdx=%.1f afrz=%d vfrz=%d act=%s", tostring(beh), g, stseq(a), hs(v),
        tostring(ss), tostring(se), v.dx, a.frz, v.frz, actr(a))
    end
  end
  -- B: active window by teleport probe
  lab.section("B active window")
  for _, kind in ipairs({ { "punch", 16 }, { "kick", 28 } }) do
    for _, beh in ipairs({ true }) do
      local line = {}
      for _, g in ipairs({ 8, 12, 16, 20, 22, 24, 26, 28, 30, 32, 34 }) do
        local s = ""
        for k = 1, 30 do
          setup(760, 1, 760 + kind[2], 1)
          lab.run(1, "attack", nil, { log = false })
          local st = S(0)
          put(1, 1000, 1)
          if k > 1 then lab.run(k - 1, nil, nil, { log = false }) end
          put(1, lab.p(0).x + g, 1)
          local h0 = HP(1)
          lab.run(1, nil, nil, { log = false })
          local c = (HP(1) < h0) and "X" or "."
          if S(0) ~= st then c = "_" end
          s = s .. c
        end
        N("ACT %s gap=%2d ticks1-30 %s", kind[1], g, s)
      end
    end
  end
  -- C: traces
  lab.section("C traces")
  for _, c in ipairs({ { 16, 1, "punch hit behind" }, { 28, 1, "kick hit behind" }, { 16, -1, "punch blocked" }, { 28, -1, "kick blocked" }, { 80, -1, "kick whiff" }, { 16, -1, "punch hit front(vic up)", "up" } }) do
    setup(760, 1, 760 + c[1], c[2])
    N("TRACE %s", c[3])
    lab.run(36, { { 1, 1, "attack" } }, c[4], { log = false, each = function(t)
      local p0, p1 = lab.p(0), lab.p(1)
      N("  t%02d A %s x%.2f vx%.2f sp%d fr%d tm%d c89=%d act%d | V %s x%.2f vx%.2f sp%d fr%d hp%d r99=%d", t, S(0), p0.x, p0.vx, p0.sprite,
        F(0, 0x0d, "i8"), p0.timer, F(0, 0x89, "i8"), ACT(0) and 1 or 0, S(1), p1.x, p1.vx, p1.sprite, F(1, 0x0d, "i8"), HP(1), F(1, 0x99, "i8"))
    end })
  end
  -- D: held direction at the press (and pre-held 8 ticks), gaps
  lab.section("D held dir at press")
  for _, g in ipairs({ 14, 20, 24, 28, 36, 50 }) do
    for _, d in ipairs({ "", "right", "left", "up", "down", "down+right", "up+right", "left+right" }) do
      for _, pre in ipairs({ 0, 8 }) do
        setup(760, 1, 760 + g, 1)
        local in0 = { { pre + 1, pre + 1, "attack" } }
        if d ~= "" then in0[2] = { 1, pre + 40, d } end
        local r = rec(pre + 40, in0, nil)
        N("DIR gap=%d dir=%s pre=%d A=%s hit=%s adx=%.1f vdx=%.1f", g, d == "" and "none" or d, pre, stseq(r.p[0]), hs(r.p[1]), r.p[0].dx, r.p[1].dx)
      end
    end
  end
end
