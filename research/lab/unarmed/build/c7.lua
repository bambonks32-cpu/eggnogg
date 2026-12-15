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
-- c7: corpses, overlapping bodies, hop-lock escapes and relaunch variants, mode differences
return function(L) lab = L
  lab.section("A corpses")
  -- A1 natural kill by kick from behind (victim at 50 HP): corpse slide vs normal knock
  for _, hp in ipairs({ 50, 100 }) do
    setup2(0, 760, 1, 1, 788, 1)
    lab.poke(1, 0x9A, "i8", hp)
    local x0 = lab.p(1).x
    local r = trial(0, 1, { { 1, 1, "attack" } }, nil, 100)
    N("CORPSE kick-behind on victim hp%d: dead t%s, victim dx after 100 ticks %.1f, y %.2f, state %s", hp, tostring(r.vdead), lab.p(1).x - x0, lab.p(1).y, S(1))
  end
  -- A2 walk into a corpse / kick a corpse / hop through
  for _, act in ipairs({ { "walk", "T" }, { "run", "T" }, { "kick", { { 1, 1, "attack" } } }, { "hop", { { 1, 1, "down+T+jump+attack" } } }, { "slide", { { 1, 20, "T" }, { 21, 21, "down+jump" }, { 21, 60, "down" } } } }) do
    setup2(0, 740, 1, 1, 790, -1)
    lab.kill(1)
    lab.run(8, nil, nil, { log = false })
    local cx0 = lab.p(1).x
    if act[1] == "kick" then put(0, lab.p(1).x - 26, 1, false); lab.run(2, nil, nil, { log = false }) end
    if act[1] == "hop" then put(0, lab.p(1).x - 28, 1, false); lab.run(2, nil, nil, { log = false }) end
    local minx, maxx = 1e9, -1e9
    trial(0, 1, act[2], nil, 70, { each = function(t) local x = lab.p(0).x; if x > maxx then maxx = x end end })
    N("CORPSE %-5s: corpse x %.1f -> %.1f (moved %.1f); attacker max x %.1f (passes corpse: %s); attacker state %s", act[1], cx0, lab.p(1).x, lab.p(1).x - cx0, maxx, tostring(maxx > cx0 + 2), S(0))
  end
  lab.section("B overlapping / same-tick")
  for _, ff in ipairs({ { 1, -1, "facing each other" }, { 1, 1, "both face right" }, { -1, 1, "back to back" } }) do
    local s = {}
    for _, gap in ipairs({ -6, -2, 0, 2, 4, 8, 12, 16, 24, 28 }) do
      for _, who in ipairs({ "both", "p0", "p1" }) do
        lab.reset(); put(0, 760, ff[1], false); put(1, 760 + gap, ff[2], false)
        lab.run(1, nil, nil, { log = false })
        local x0, x1 = lab.p(0).x, lab.p(1).x
        local i0 = (who == "both" or who == "p0") and { { 1, 1, "attack" } } or nil
        local i1 = (who == "both" or who == "p1") and { { 1, 1, "attack" } } or nil
        local r = rec(40, i0, i1)
        s[#s + 1] = fmt("g%d/%s:%s|%s(%.0f)", gap, who, hs(r.p[0]), hs(r.p[1]), x1 - x0)
      end
    end
    N("OVERLAP %s: %s", ff[3], table.concat(s, " "))
  end
  lab.section("C hop lock: escapes and relaunch variants")
  local REL = { "down+T+jump+attack", "up+T+jump+attack", "T+jump+attack", "down+T+attack", "up+T+attack", "T+attack" }
  local ESC = { passive = nil, up = "up", down = "down", upjump = "UPJ", backrun = "A", towardup = "T+up", duckmash = "DM" }
  for _, en in ipairs({ "passive", "up", "down", "upjump", "backrun", "towardup", "duckmash" }) do
    local out = {}
    for _, rel in ipairs(REL) do
      setup2(0, 700, 1, 1, 728, -1)
      local e = ESC[en]
      local iv = nil
      if e == "UPJ" then iv = function(t) if t > 10 then return (t % 2 == 0) and "up+jump" or "up" end end
      elseif e == "DM" then iv = function(t) if t > 10 then return (t % 2 == 0) and "down+jump" or "down" end end
      elseif e then iv = function(t) if t > 10 then return e end end end
      local r = trial(0, 1, function(t) if t == 1 then return "down+T+jump+attack" end return (t % 2 == 1) and rel or rel:gsub("%+?attack", ""):gsub("%+?jump", "") end, iv, 240, { vdirf = -1 })
      out[#out + 1] = fmt("%s:[%s]%s%s", rel, table.concat(r.hits, ","), r.vdead and ("K" .. r.vdead) or "", r.adead and "X" or "")
    end
    N("LOCK victim=%-8s %s", en, table.concat(out, "  "))
  end
  lab.section("D respawn / mode")
  setup2(0, 700, 1, 1, 800, -1)
  lab.kill(1)
  local rt
  lab.run(300, nil, nil, { log = false, stop = function(t) if not lab.p(1).dead and not rt then rt = t end return rt and t > rt + 20 end })
  N("MODE after kill: p1 respawned t%s hp%d sword=%s x%.1f; p0 sword=%s", tostring(rt), HP(1), tostring(lab.p(1).sword), lab.p(1).x, tostring(lab.p(0).sword))
  setup2(0, 760, 1, 1, 788, 1)
  local r = trial(0, 1, { { 1, 1, "attack" } }, nil, 60)
  N("MODE kick behind gap28: hits[%s]", table.concat(r.hits, ","))
  setup2(0, 760, 1, 1, 774, -1)
  r = trial(0, 1, { { 1, 60, "up" }, { 4, 4, "up+attack" } }, nil, 60)
  N("MODE punch up gap14: hits[%s]", table.concat(r.hits, ","))
end
