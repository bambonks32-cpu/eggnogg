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
-- b4: fastest kill search (beam search over strike macros) vs a passive victim; trace of predecessor's pattern A
return function(L) lab = L
  -- trace pattern A (gap 28 front) to understand the fast kick chain
  -- beam search
  local function free(i) local s = S(i); return s == "stance" or s == "run" end
  local AIM = "up"
  -- a macro: pre-input string for n ticks, then the strike input on one tick; run until attacker is free again (max 60)
  local function macros()
    local m = {}
    for _, n in ipairs({ 0, 1, 2, 3, 4, 5, 6, 8, 10, 12, 15, 18, 22 }) do
      for _, pre in ipairs({ { "w", "" }, { "tw", "right" }, { "bk", "left" } }) do
        if not (n == 0 and pre[1] ~= "w") then
          m[#m + 1] = { pre[1] .. n .. ".std", n, AIM .. (pre[2] ~= "" and "+" .. pre[2] or ""), AIM .. "+attack" }
          m[#m + 1] = { pre[1] .. n .. ".hop", n, AIM .. (pre[2] ~= "" and "+" .. pre[2] or ""), "down+right+jump+attack" }
        end
      end
    end
    return m
  end
  local M = macros()
  local function search(label, x0, f0, x1, f1, depth, B)
    setup(x0, f0, x1, f1)
    local beam = { { blob = lab.save(), t = 0, hp = HP(1), path = "" } }
    local best
    for dlev = 1, depth do
      local nxt = {}
      for _, st in ipairs(beam) do
        for _, mc in ipairs(M) do
          lab.load(st.blob)
          local t = st.t
          local hp0 = HP(1)
          if mc[2] > 0 then lab.run(mc[2], mc[3] ~= "" and mc[3] or nil, nil, { log = false }) end
          lab.run(1, mc[4], nil, { log = false })
          local dead
          -- run until attacker free again (or victim dead)
          local n = lab.run(70, AIM, nil, { log = false, stop = function(tt) if lab.p(1).dead then dead = tt; return true end
            return tt > 2 and free(0) end })
          local tot = t + mc[2] + 1 + n
          if dead then
            local kt = t + mc[2] + 1 + dead
            if not best or kt < best.t then best = { t = kt, path = st.path .. " " .. mc[1] } end
          elseif HP(1) < hp0 then
            nxt[#nxt + 1] = { blob = lab.save(), t = tot, hp = HP(1), path = st.path .. " " .. mc[1] .. "@" .. (t + mc[2] + 1) }
          end
        end
      end
      table.sort(nxt, function(a, b) if a.hp ~= b.hp then return a.hp < b.hp end return a.t < b.t end)
      -- keep diversity: prune to B but prefer lower t at each hp
      beam = {}
      for i = 1, math.min(B, #nxt) do beam[i] = nxt[i] end
      if #beam == 0 then break end
    end
    if best then N("BEST %s kill at tick %d via%s", label, best.t, best.path) else N("BEST %s no kill within depth", label) end
  end
  lab.section("B kill search")
  search("front gap12 (victim mid guard, attacker aims up)", 760, 1, 772, -1, 5, 15)
  search("front gap28", 760, 1, 788, -1, 5, 15)
  search("behind gap12", 760, 1, 772, 1, 4, 15)
  search("behind gap28", 760, 1, 788, 1, 4, 15)
  search("round start 760/824 front", 760, 1, 824, -1, 5, 15)
  search("front gap12 wall (victim cornered right)", 1020, 1, 1032, -1, 5, 15)
  search("behind gap12 wall", 1020, 1, 1032, 1, 4, 15)
end
