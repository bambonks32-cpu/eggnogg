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
-- b5: dissect the hop kick (sprite 60) seen in pattern A
local function code(r)
  local a, v = r.p[0].dmg, r.p[1].dmg
  if a > 0 and v > 0 then return "T" end
  if v > 0 then return v >= 50 and "B" or (v >= 25 and "K" or "h") end
  if a > 0 then return "c" end
  return "."
end
return function(L) lab = L
  -- A: entry inputs from stance / walk / run (victim far away)
  lab.section("A entry")
  local combos = { "attack", "right+attack", "jump+attack", "right+jump+attack", "down+jump+attack", "down+right+jump+attack",
    "down+right+attack", "down+attack", "up+attack", "up+right+jump+attack" }
  local starts = { stance = 0, walk3 = 3, run10 = 10, run30 = 30 }
  for _, sn in ipairs({ "stance", "walk3", "run10", "run30" }) do
    for _, c in ipairs(combos) do
      setup(600, 1, 1000, -1)
      local pre = starts[sn]
      if pre > 0 then lab.run(pre, "right", nil, { log = false }) end
      local p = lab.p(0)
      local x0, s0 = p.x, S(0)
      local seq, miny, dur = {}, p.y, nil
      local first
      lab.run(60, { { 1, 1, c } }, nil, { log = false, each = function(t)
        local q = lab.p(0)
        if t == 1 then first = fmt("%s sp%d c89=%d vx%.2f", S(0), q.sprite, F(0, 0x89, "i8"), q.vx) end
        if q.y < miny then miny = q.y end
        local s = S(0)
        if seq[#seq] == nil or seq[#seq]:match(":(%a+)") ~= s then seq[#seq + 1] = t .. ":" .. s end
      end })
      N("ENTRY from=%s(%s, vx%.2f) input=%s first=[%s] seq=%s rise=%.1f dx60=%.1f", sn, s0, p.vx, c, first or "", table.concat(seq, " "), p.y - miny, lab.p(0).x - x0)
    end
  end
  -- B: chain timing: start a hop kick (down+right+jump+attack from stance), then press the same combo once at tick k
  lab.section("B chain timing")
  setup(600, 1, 1000, -1)
  local land
  lab.run(40, { { 1, 1, "down+right+jump+attack" } }, nil, { log = false, each = function(t) local q = lab.p(0); if not land and t > 2 and q.grounded then land = t end end })
  N("hop kick from stance lands at tick %s", tostring(land))
  for _, c in ipairs({ "down+right+jump+attack", "attack", "jump", "jump+attack", "right+attack", "down+jump" }) do
    local line = ""
    for k = 8, 30 do
      setup(600, 1, 1000, -1)
      local second
      lab.run(50, { { 1, 1, "down+right+jump+attack" }, { k, k, c } }, nil, { log = false, each = function(t)
        if t > 3 and not second and F(0, 0x89, "i8") >= 37 and S(0) == "kick" then second = t end end })
      line = line .. (second and string.char(48 + (second % 10)) or ".")
    end
    N("CHAIN press %-24s at k=8..30 (digit = tick%%10 when a new hop kick starts): %s", c, line)
  end
  -- C: hop kick vs victim guard / posture, front/behind, gap sweep
  lab.section("C hop kick vs postures")
  local post = { mid = nil, up = "up", down = "down" }
  for _, beh in ipairs({ false, true }) do
    for _, vp in ipairs({ "mid", "up", "down", "duck", "jumpE", "jumpL" }) do
      local line = ""
      for g = 10, 60, 2 do
        setup(760, 1, 760 + g, beh and 1 or -1)
        local in1
        if vp == "up" or vp == "down" then in1 = vp
        elseif vp == "duck" then in1 = { { 1, 70, "down" }, { 1, 1, "down+jump" } }
        elseif vp == "jumpE" then in1 = { { 1, 1, "jump" } }
        elseif vp == "jumpL" then in1 = { { 6, 6, "jump" } } end
        -- duck needs time: delay attacker by 0 (duck entered on tick 1; strike pressed at tick 1 too)
        local r = rec(60, { { 1, 1, "down+right+jump+attack" } }, in1)
        line = line .. code(r)
      end
      N("HOPVS %s victim=%-5s gap 10..60 step2: %s", beh and "behind" or "front", vp, line)
    end
  end
  -- D: chain vs escapes (victim held guard during stun, jump mash, duck)
  lab.section("D chain escapes")
  local esc = {
    passive = function(t) return nil end,
    guard_up = function(t) return "up" end,
    guard_down = function(t) return "down" end,
    jumpmash = function(t) return (t % 2 == 0) and "jump" or nil end,
    upjumpmash = function(t) return (t % 2 == 0) and "up+jump" or "up" end,
    backrun = function(t) return "right" end,
    duckmash = function(t) return (t % 2 == 0) and "down+jump" or "down" end,
    atkmash = function(t) return (t % 2 == 0) and "attack" or nil end,
    towardatk = function(t) return (t % 2 == 0) and "left+attack" or "left" end,
  }
  for _, g in ipairs({ 28, 40 }) do
    for _, en in ipairs({ "passive", "guard_up", "guard_down", "jumpmash", "upjumpmash", "backrun", "duckmash", "atkmash", "towardatk" }) do
      setup(760, 1, 760 + g, -1)
      local e = esc[en]
      local r = rec(240, function(t) return (t % 2 == 1) and "down+right+jump+attack" or "down+right" end, function(t) if t < 10 then return nil end return e(t) end)
      N("CHAINESC gap=%d escape=%-10s vic hits[%s] dead=%s | att hits[%s]", g, en, hs(r.p[1]), tostring(r.p[1].dead), hs(r.p[0]))
    end
  end
end
