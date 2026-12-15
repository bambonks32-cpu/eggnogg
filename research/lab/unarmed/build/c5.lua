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
-- H3: generic attacker/victim trials (appended after H.lua, H2.lua by go3.sh)
-- dir words: T = toward the victim, A = away (resolved from the attacker's facing)
local function DIR(s, f)
  if s == nil then return nil end
  local tw, aw = (f > 0) and "right" or "left", (f > 0) and "left" or "right"
  s = s:gsub("T", tw):gsub("A", aw)
  return s
end
local function DIRIN(src, f)
  if src == nil then return nil end
  if type(src) == "string" then return DIR(src, f) end
  if type(src) == "function" then return function(t, L) return DIR(src(t, L), f) end end
  local o = {}
  for k, seg in ipairs(src) do o[k] = { seg[1], seg[2], DIR(seg[3], f) } end
  return o
end
-- place attacker a at xa facing fa and victim v at xv facing fv, both unarmed unless sa/sv given; settle until grounded stance
local function setup2(a, xa, fa, v, xv, fv, sa, sv)
  lab.reset()
  if sa == nil then sa = false end
  if sv == nil then sv = false end
  local P = {}
  P[a] = { xa, fa, sa }; P[v] = { xv, fv, sv }
  for i = 0, 1 do put(i, P[i][1], P[i][2], P[i][3]) end
  lab.run(14, nil, nil, { log = false })
  for i = 0, 1 do put(i, P[i][1], P[i][2], P[i][3]) end
  lab.run(12, nil, nil, { log = false, stop = function() return (S(0) == "stance" or S(0) == "dead") and (S(1) == "stance") and lab.p(0).grounded and lab.p(1).grounded end })
end
-- run a trial: inputs for attacker ia / victim iv (direction words resolved per player facing at setup)
-- returns o: vdead (tick), adead, vy/vx at death, vhp lost, amaxdx, vmaxdx, cause
local function trial(a, v, ia, iv, n, o)
  o = o or {}
  local fa, fv = lab.p(a).facing, lab.p(v).facing
  local inp = {}
  inp[a] = DIRIN(ia, fa); inp[v] = DIRIN(iv, o.vdirf or fv)
  local r = { vhp0 = HP(v), ahp0 = HP(a), vx0 = lab.p(v).x, ax0 = lab.p(a).x, vmin = 1e9, vmax = -1e9, fuse = false, hits = {} }
  local lhp = HP(v)
  r.n = lab.run(n, inp[0], inp[1], { log = o.log or false, stop = o.stop, each = function(t)
    local p = lab.p(v)
    if p.x < r.vmin then r.vmin = p.x end
    if p.x > r.vmax then r.vmax = p.x end
    local h = HP(v)
    if h ~= lhp and h < lhp then r.hits[#r.hits + 1] = t .. "/" .. (lhp - h) end
    lhp = h
    for _, th in ipairs(lab.things()) do if th.type == 4 then r.fuse = r.fuse or t end end
    if p.dead and not r.vdead then r.vdead = t; r.vdx = p.x; r.vdy = p.y end
    if lab.p(a).dead and not r.adead then r.adead = t end
    if o.each then o.each(t, r) end
  end })
  r.vlost = r.vhp0 - HP(v)
  r.vfx = lab.p(v).x; r.afx = lab.p(a).x
  return r
end
-- one-char code: P victim died low (pit/water: y>150), D victim died elsewhere, X attacker died, B both, h victim hurt, . nothing
local function tcode(r)
  if r.vdead and r.adead then return "B" end
  if r.vdead then
    if r.vdy and r.vdy > 160 then return "P" end
    if r.fuse then return "M" end
    return "D"
  end
  if r.adead then return "X" end
  if r.vlost > 0 then return (r.vlost >= 50) and "H" or "h" end
  return "."
end
-- c5: unarmed attacker (p0) vs armed defender (p1) holding a guard; ENV=flat
local function acode(r, v)
  local dis = not lab.p(v).sword
  if r.vdead and r.adead then return "T" end
  if r.vdead then return "K" end
  if r.adead then return dis and "x" or "X" end
  if dis then return r.vlost > 0 and "E" or "D" end
  if r.vlost > 0 then return "h" end
  return "."
end
local METH = {
  { "punch/kick aimU", { { 1, 100, "up" }, { 4, 4, "up+attack" } } },
  { "punch/kick aimM", { { 4, 4, "attack" } } },
  { "punch/kick aimD", { { 1, 100, "down" }, { 4, 4, "down+attack" } } },
  { "hop stance", { { 1, 1, "down+T+jump+attack" } } },
  { "hop run4 N", { { 1, 4, "T" }, { 5, 5, "T+attack" } } },
  { "hop run4 U", { { 1, 4, "T+up" }, { 5, 5, "up+T+attack" }, { 6, 100, "up" } } },
  { "hop run4 D", { { 1, 4, "T+down" }, { 5, 5, "down+T+attack" }, { 6, 100, "down" } } },
  { "runkick4 U", { { 1, 4, "T+up" }, { 5, 5, "up+attack" }, { 6, 100, "up" } } },
  { "runkick4 N", { { 1, 4, "T" }, { 5, 5, "attack" } } },
  { "runkick4 D", { { 1, 4, "T+down" }, { 5, 5, "down+attack" }, { 6, 100, "down" } } },
  { "airkick k10", { { 1, 1, "T+jump" }, { 1, 30, "T" }, { 10, 10, "attack" } } },
  { "airkick k15", { { 1, 1, "T+jump" }, { 1, 30, "T" }, { 15, 15, "attack" } } },
  { "airkick k20", { { 1, 1, "T+jump" }, { 1, 30, "T" }, { 20, 20, "attack" } } },
  { "airkick k25", { { 1, 1, "T+jump" }, { 1, 30, "T" }, { 25, 25, "attack" } } },
  { "jumpU k15", { { 1, 1, "T+jump" }, { 1, 30, "T+up" }, { 15, 15, "up+attack" } } },
  { "jumpD k15", { { 1, 1, "T+jump" }, { 1, 30, "T+down" }, { 15, 15, "down+attack" } } },
  { "slide", { { 1, 100, "T" }, { 0, 0, "SLIDE" } } },
  { "walk in", "T" },
}
return function(L) lab = L
  lab.section("A unarmed vs armed guard (p0 unarmed attacks p1 armed); cols gap 6..80 step 2")
  N("codes: K armed died, X unarmed died (x = and the sword was knocked loose), D disarmed no damage, E disarmed + damage, h damage only, . nothing, T both died")
  for _, g in ipairs({ { "up", "up" }, { "mid", nil }, { "down", "down" } }) do
    for _, m in ipairs(METH) do
      local s = ""
      for gap = 6, 80, 2 do
        setup2(0, 700, 1, 1, 700 + gap, -1, false, true)
        local ia = m[2]
        if type(ia) == "table" and ia[2] and ia[2][3] == "SLIDE" then
          ia = function(t) if lab.p(1).x - lab.p(0).x < gap - 0 and false then end
            if t <= 25 then return "T" end
            if t == 26 then return "down+jump" end
            return "down" end
          -- slide: run from 80 px further back
          put(0, 700 - 60, 1, false); lab.run(2, nil, nil, { log = false })
        end
        local r = trial(0, 1, ia, g[2], 120)
        s = s .. acode(r, 1)
      end
      N("UVA guard=%-4s %-16s %s", g[1], m[1], s)
    end
  end
  -- B punish a whiffed stab: armed p1 stabs at t1 from gap G (miss), unarmed p0 acts at tick k
  lab.section("B punish a whiffed stab")
  for _, G in ipairs({ 50, 60 }) do
    for _, act in ipairs({ { "hop", "down+T+jump+attack" }, { "kickU", "up+attack" }, { "airkick", "JUMPK" }, { "walkkick", "WALKK" } }) do
      local s = ""
      for k = 1, 40 do
        setup2(0, 700, 1, 1, 700 + G, -1, false, true)
        local ia
        if act[2] == "JUMPK" then ia = { { k, k, "T+jump" }, { k, k + 30, "T" }, { k + 14, k + 14, "attack" } }
        elseif act[2] == "WALKK" then ia = { { k, k + 6, "T+up" }, { k + 7, k + 7, "up+attack" }, { k + 8, k + 30, "up" } }
        elseif act[2] == "up+attack" then ia = { { k - 3, k + 40, "up" }, { k, k, "up+attack" } }
        else ia = { { k, k, act[2] } } end
        local r = trial(0, 1, ia, { { 1, 1, "attack" } }, 120)
        s = s .. acode(r, 1)
      end
      N("PUNISH stab-whiff gap%d %-8s action tick k=1..40: %s", G, act[1], s)
    end
  end
end
