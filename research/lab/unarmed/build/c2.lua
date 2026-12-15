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
-- c2: pushing details, push-and-stop into pit, victim escapes, hop chain into the pit from far (ENV=pits, edge 880)
local function line(a, v, beh, gap, ia, iv, d0, d1, step, n)
  local s, fp, lp = "", nil, nil
  for d = d0, d1, step do
    setup2(a, 880 - d - gap, 1, v, 880 - d, beh and 1 or -1)
    local r = trial(a, v, ia, iv, n or 200)
    local c = tcode(r); s = s .. c
    if c == "P" then fp = fp or d; lp = d end
  end
  return s, fp, lp
end
return function(L) lab = L
  lab.section("A push trace")
  setup2(0, 787, 1, 1, 800, -1)
  lab.run(30, "right", nil, { log = false, each = function(t) local p, q = lab.p(0), lab.p(1)
    N("PUSHTR walk t%d A x%.2f vx%.2f %s | V x%.2f vx%.2f %s gap%.2f", t, p.x, p.vx, S(0), q.x, q.vx, S(1), q.x - p.x) end })
  setup2(0, 720, 1, 1, 800, -1)
  lab.run(60, "right", nil, { log = false, each = function(t) local p, q = lab.p(0), lab.p(1)
    if q.x - p.x < 16 or t % 10 == 0 then N("PUSHTR run t%d A x%.2f vx%.2f %s | V x%.2f vx%.2f %s gap%.2f", t, p.x, p.vx, S(0), q.x, q.vx, S(1), q.x - p.x) end end })
  -- B push and stop: walk/run toward for k ticks then nothing
  lab.section("B push-and-stop")
  for _, st in ipairs({ { "walk", 13 }, { "run", 80 } }) do
    for _, k in ipairs({ 5, 10, 15, 20, 25, 30, 35, 40, 50, 60, 70, 80 }) do
      local s, fp, lp = line(0, 1, false, st[2], { { 1, k, "T" } }, nil, 0, 60, 2)
      N("PUSHSTOP %s gap%d hold T %2d ticks: d=0..60/2 %s | P d=%s..%s", st[1], st[2], k, s, tostring(fp), tostring(lp))
    end
  end
  -- push by jumping into / sliding / crawling / backing into
  for _, m in ipairs({ { "jumpT", 30, { { 1, 1, "T+jump" }, { 1, 30, "T" } } }, { "hopkickmiss", 13, { { 1, 1, "down+T+jump+attack" } } },
      { "backinto", 13, { { 1, 1, "A" } } }, { "crawlT", 13, { { 1, 1, "down+jump" }, { 1, 120, "down" }, { 20, 120, "down+T" } } } }) do
    local s, fp, lp = line(0, 1, false, m[2], m[3], nil, 0, 40, 2)
    N("PUSHOTHER %-12s gap%d d=0..40/2 %s | P d=%s..%s", m[1], m[2], s, tostring(fp), tostring(lp))
  end
  -- C victim resists / escapes (front), for each knock method
  lab.section("C victim escapes")
  local ESC = {
    passive = nil,
    holdT = "T",            -- victim holds toward the attacker (away from pit) all the time
    mashjumpT = function(t) return (t % 2 == 0) and "T+jump" or "T" end,
    mashjumpA = function(t) return (t % 2 == 0) and "A+jump" or "A" end, -- toward the pit / the edge wall side
    jumpE = { { 1, 1, "jump" } },
  }
  local KN = {
    { "punchU", 14, { { 1, 160, "up" }, { 4, 4, "up+attack" } } },
    { "kickU", 28, { { 1, 160, "up" }, { 4, 4, "up+attack" } } },
    { "hop", 28, { { 1, 1, "down+T+jump+attack" } } },
    { "walk10", 13, { { 1, 10, "T" } } },
    { "walk20", 13, { { 1, 20, "T" } } },
  }
  for _, kn in ipairs(KN) do
    for _, en in ipairs({ "passive", "holdT", "mashjumpT", "mashjumpA", "jumpE" }) do
      -- the victim faces the attacker (left); "T" for the victim resolved with ITS facing = left = toward attacker
      local s, fp, lp = line(0, 1, false, kn[2], kn[3], ESC[en], 0, 40, 2)
      N("ESC %-7s victim=%-9s d=0..40/2 %s | P d=%s..%s", kn[1], en, s, tostring(fp), tostring(lp))
    end
  end
  -- D hop chain into the pit from far: attacker chains while victim x < 880, then stops. Victim mid guard passive / guard up after 2 hits
  lab.section("D chain into pit")
  for _, vg in ipairs({ "passive", "down", "atkmash", "backrunT" }) do
    local s = ""
    for _, d in ipairs({ 10, 30, 50, 70, 90, 110, 130, 150, 170, 190 }) do
      setup2(0, 880 - d - 28, 1, 1, 880 - d, -1)
      local iv = nil
      if vg == "down" then iv = "down" elseif vg == "atkmash" then iv = function(t) return (t % 2 == 0) and "attack" or nil end
      elseif vg == "backrunT" then iv = function(t) if t > 10 then return "T" end end end
      local stop = false
      local r = trial(0, 1, function(t) if stop or lab.p(1).x >= 878 then stop = true; return nil end
        return (t % 2 == 1) and "down+T+jump+attack" or "down+T" end, iv, 400)
      s = s .. fmt(" d%d:%s@%s(%s)", d, tcode(r), tostring(r.vdead), table.concat(r.hits, ","))
    end
    N("CHAINPIT victim=%s:%s", vg, s)
  end
end
