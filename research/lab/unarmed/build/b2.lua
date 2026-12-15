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
-- b2: guard heights and timing, strike height after press, counter after block, follow-ups after hit
local AIMS = { "mid", "up", "down" }
local function d(a) return a == "mid" and "" or a end
return function(L) lab = L
  -- aim dynamics for unarmed stance: 0xc0 and hand y 0x58 while holding up then down then nothing
  setup(760, 1, 900, -1)
  local s = ""
  lab.run(24, { { 1, 8, "up" }, { 9, 16, "down" } }, nil, { log = false, each = function(t)
    s = s .. fmt(" %d:%.0f/%.1f", t, F(0, 0xc0, "f32"), F(0, 0x58, "f32")) end })
  N("AIM unarmed up1-8 down9-16 none17-24 (0xc0/handY):%s", s)
  -- A: settled attacker aim a, victim v1 -> v2 at tick s relative to press (press at tick 12)
  lab.section("A guard switch timing")
  for _, kind in ipairs({ { "punch", 14 }, { "kick", 28 } }) do
    for _, a in ipairs(AIMS) do
      for _, v1 in ipairs(AIMS) do
        for _, v2 in ipairs(AIMS) do
          if v1 ~= v2 then
            local line = ""
            for sw = -6, 8 do
              setup(760, 1, 760 + kind[2], -1)
              local P = 12
              local in0 = { { P, P, "attack" } }
              if a ~= "mid" then in0[2] = { 1, 60, a } end
              local in1 = {}
              if v1 ~= "mid" then in1[#in1 + 1] = { 1, P + sw - 1, v1 } end
              if v2 ~= "mid" then in1[#in1 + 1] = { P + sw, 60, v2 } end
              local r = rec(60, in0, in1)
              line = line .. ((r.p[1].dmg > 0) and "H" or (r.p[0].dmg > 0 and "c" or "."))
            end
            N("GSW %s att=%s vic %s->%s switch -6..+8: %s", kind[1], a, v1, v2, line)
          end
        end
      end
    end
  end
  -- B: attacker changes aim after the press (victim settled at a1)
  lab.section("B attacker aim change after press")
  for _, kind in ipairs({ { "punch", 14 }, { "kick", 28 } }) do
    for _, a1 in ipairs(AIMS) do
      for _, a2 in ipairs(AIMS) do
        if a1 ~= a2 then
          local line = ""
          for sw = 0, 8 do
            setup(760, 1, 760 + kind[2], -1)
            local P = 12
            local in0 = { { P, P, "attack" } }
            if a1 ~= "mid" then in0[#in0 + 1] = { 1, P + sw - 1, a1 } end
            if a2 ~= "mid" then in0[#in0 + 1] = { P + sw, 60, a2 } end
            local in1 = (a1 ~= "mid") and a1 or nil
            local r = rec(60, in0, in1)
            line = line .. ((r.p[1].dmg > 0) and "H" or ".")
          end
          N("ASW %s victim=%s att %s->%s at press+0..8: %s", kind[1], a1, a1, a2, line)
        end
      end
    end
  end
  -- C: counter after a block: victim (P1) presses attack (with dir) at tick k after the attacker's press
  lab.section("C counter after block")
  for _, kind in ipairs({ { "punch", 14 }, { "kick", 28 } }) do
    for _, vd in ipairs({ "", "up", "down", "left" }) do
      local line = ""
      for k = 1, 26 do
        setup(760, 1, 760 + kind[2], -1)
        local in1 = { { k, k, cat(vd, "attack") } }
        if vd == "up" or vd == "down" then in1[2] = { k, 60, vd } end
        local r = rec(70, { { 1, 1, "attack" } }, in1)
        local c = "."
        if r.p[0].dmg > 0 and r.p[1].dmg > 0 then c = "T" elseif r.p[0].dmg > 0 then c = (r.p[0].dmg >= 24 and "B" or "A") elseif r.p[1].dmg > 0 then c = "v" end
        line = line .. c
      end
      N("CTR %s victim counter dir=%s k=1..26: %s  (A=attacker hit, B=attacker hit for >=24, v=victim hit, T=both)", kind[1], vd == "" and "none" or vd, line)
    end
  end
  -- D: after a hit (from the front, victim guard up so a mid strike lands), victim tries to escape the follow-up
  lab.section("D follow-up vs escape")
  local escapes = {
    none = function(t) return "up" end,
    guardmid = function(t) return nil end,         -- releases up -> mid guard during stun
    guarddown = function(t) return "down" end,
    jumpmash = function(t) return (t % 2 == 0) and "up+jump" or "up" end,
    atkmash = function(t) return (t % 2 == 0) and "up+attack" or "up" end,
    back = function(t) return "right" end,
    duck = function(t) return (t % 2 == 0) and "down+jump" or "down" end,
  }
  local order = { "none", "guardmid", "guarddown", "jumpmash", "atkmash", "back", "duck" }
  for _, kind in ipairs({ { "punch", 14 }, { "kick", 28 } }) do
    for _, fa in ipairs({ "", "down" }) do
      for _, en in ipairs(order) do
        setup(760, 1, 760 + kind[2], -1)
        -- victim holds up for the first 12 ticks so the first strike (mid or down) lands
        local esc = escapes[en]
        local in1 = function(t, lab) if t <= 14 then return "up" end return esc(t) end
        -- attacker: press attack at 12, then re-press every time it is back in stance
        local last = false
        local in0 = function(t, lab)
          local b = fa
          if t >= 12 and S(0) == "stance" and not last then b = cat(fa, "attack"); last = true else last = false end
          return b
        end
        local r = rec(200, { { 1, 200, fa ~= "" and fa or "" } } and in0, in1)
        N("FUP %s att=%s escape=%s -> vic hits[%s] dead=%s ; att hits[%s]", kind[1], fa == "" and "mid" or fa, en, hs(r.p[1]), tostring(r.p[1].dead), hs(r.p[0]))
      end
    end
  end
end
