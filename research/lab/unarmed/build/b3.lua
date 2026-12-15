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
-- b3: aim mixups vs reacting defender; victim postures; simultaneous strikes / trades
local AIMS = { "mid", "up", "down" }
local function d(a) return a == "mid" and "" or a end
local function code(r)
  local a, v = r.p[0].dmg, r.p[1].dmg
  if a > 0 and v > 0 then return "T" end
  if v > 0 then return v >= 24 and "B" or "H" end
  if a > 0 then return "c" end
  return "."
end
return function(L) lab = L
  -- A1: attacker (settled mid) starts holding UP j ticks before the press; victim static at mid
  lab.section("A aim mixup")
  for _, kind in ipairs({ { "punch", 14 }, { "kick", 28 } }) do
    local line = ""
    for j = 0, 8 do
      setup(760, 1, 760 + kind[2], -1)
      local P = 20
      local r = rec(60, { { P, P, "attack" }, { P - j, 60, "up" } }, nil)
      line = line .. code(r)
    end
    N("MIX %s attacker holds up from press-j (j=0..8), victim static mid: %s", kind[1], line)
    -- A2: reacting victim: copies attacker's held direction with delay r
    for _, j in ipairs({ 1, 2, 3, 4, 6, 10 }) do
      local line2 = ""
      for rd = 0, 12 do
        setup(760, 1, 760 + kind[2], -1)
        local P = 20
        local in0 = { { P, P, "attack" }, { P - j, 60, "up" } }
        local in1 = function(t) if t - rd >= P - j then return "up" end return nil end
        local r = rec(60, in0, in1)
        line2 = line2 .. code(r)
      end
      N("REACT %s attacker up from press-%d; victim copies after delay 0..12: %s", kind[1], j, line2)
    end
  end
  -- B: victim postures (front and behind) vs punch/kick at each attacker aim
  lab.section("B postures")
  local P = 20
  local post = {
    stance = function(t) return nil end,
    duck = function(t) if t == 2 then return "down+jump" end return "down" end,
    crawl_in = function(t) if t == 2 then return "down+jump" end if t < 18 then return "down" end return "down+left" end,
    walk_in = function(t) if t >= P - 6 then return "left" end return nil end,
    walk_away = function(t) if t >= P - 6 then return "right" end return nil end,
    guard_up = function(t) return "up" end,
    guard_down = function(t) return "down" end,
  }
  for k = -14, 4, 2 do post["jump" .. k] = function(t) if t == P + k then return "jump" end return nil end end
  local names = { "stance", "guard_up", "guard_down", "duck", "crawl_in", "walk_in", "walk_away" }
  for k = -14, 4, 2 do names[#names + 1] = "jump" .. k end
  for _, kind in ipairs({ { "punch", 14 }, { "punch", 20 }, { "kick", 26 }, { "kick", 30 } }) do
    for _, beh in ipairs({ false, true }) do
      local cells = {}
      for _, nm in ipairs(names) do
        local line = ""
        for _, a in ipairs(AIMS) do
          setup(760, 1, 760 + kind[2], beh and 1 or -1)
          local in0 = { { P, P, "attack" } }
          if a ~= "mid" then in0[2] = { 1, 60, a } end
          local pf = post[nm]
          local in1 = function(t)
            local b = pf(t)
            -- attacker is always on the left: left = toward it
            return b
          end
          local r = rec(70, in0, in1)
          line = line .. code(r)
          if a == "mid" then
            cells[#cells + 1] = fmt("%s:%s/%s", nm, stseq(r.p[0]):gsub("%d+:", ""):sub(1, 30), r.p[1].st[#r.p[1].st] or "")
          end
        end
        N("POST %s gap=%d %s victim=%-10s aims(mid,up,down): %s", kind[1], kind[2], beh and "behind" or "front", nm, line)
      end
    end
  end
  -- C: simultaneous strikes / offsets, both update orders (P0 on the left, then P1 on the left)
  lab.section("C trades")
  for _, g in ipairs({ 14, 20, 24, 28, 31 }) do
    for _, order in ipairs({ "p0left", "p1left" }) do
      for _, aims in ipairs({ { "mid", "mid" }, { "up", "mid" }, { "up", "down" }, { "up", "up" } }) do
        local line = ""
        for off = -4, 4 do
          if order == "p0left" then setup(760, 1, 760 + g, -1) else setup(760 + g, -1, 760, 1) end
          local la, ra = aims[1], aims[2]   -- left player's aim, right player's aim
          local inL = { { P, P, "attack" } }
          if la ~= "mid" then inL[2] = { 1, 70, la } end
          local inR = { { P + off, P + off, "attack" } }
          if ra ~= "mid" then inR[2] = { 1, 70, ra } end
          local r
          if order == "p0left" then r = rec(70, inL, inR) else r = rec(70, inR, inL) end
          local L_, R_ = order == "p0left" and r.p[0] or r.p[1], order == "p0left" and r.p[1] or r.p[0]
          local c
          if L_.dmg > 0 and R_.dmg > 0 then c = "T" elseif R_.dmg > 0 then c = "L" elseif L_.dmg > 0 then c = "R" else c = "." end
          line = line .. c
        end
        N("TRADE gap=%d %s aims L=%s R=%s, R presses at offset -4..+4: %s (L=left player wins, R=right wins, T=both hit)", g, order, aims[1], aims[2], line)
      end
    end
  end
end
