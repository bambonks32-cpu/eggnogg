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
-- c3: knockback influence (DI) and stun exits (karate arena, flat)
local KN = {
  { "punchU", 14, false, { { 1, 200, "up" }, { 4, 4, "up+attack" } } },
  { "kickU", 28, false, { { 1, 200, "up" }, { 4, 4, "up+attack" } } },
  { "kickB", 28, true, { { 1, 1, "attack" } } },
  { "hop", 28, false, { { 1, 1, "down+T+jump+attack" } } },
  { "airkick", 50, false, { { 1, 1, "T+jump" }, { 1, 14, "T" }, { 15, 15, "attack" } } },
}
return function(L) lab = L
  lab.section("A knockback vs victim input")
  for _, kn in ipairs(KN) do
    -- reference hit tick
    setup2(0, 760, 1, 1, 760 + kn[2], kn[3] and 1 or -1)
    local r0 = trial(0, 1, kn[4], nil, 100)
    local h = tonumber((r0.hits[1] or "0/0"):match("(%d+)/"))
    local out = {}
    for _, vi in ipairs({ "none", "T", "A", "up", "down", "jump", "T+jump", "down+jump" }) do
      for _, when in ipairs({ "pre", "post" }) do
        setup2(0, 760, 1, 1, 760 + kn[2], kn[3] and 1 or -1)
        local vx0 = lab.p(1).x
        local stun, vxh, xh = 0, nil, nil
        local inp = nil
        if vi ~= "none" then
          inp = function(t) if when == "pre" or t > h then return vi end end
        end
        local r = trial(0, 1, kn[4], inp, 100, { vdirf = -1, each = function(t) if S(1) == "stun" then stun = stun + 1 end
          if t == h then vxh = lab.p(1).vx; xh = lab.p(1).x end end })
        -- victim "T" means toward the attacker = left (victim facing -1 front). For behind victims (facing 1) T resolves as left too (vdirf=-1)
        out[#out + 1] = fmt("%s/%s:dx%.1f(st%d)%s", vi, when, r.vfx - (xh or vx0), stun, r.vlost > 0 and "" or "!nohit")
      end
    end
    N("KNOCK %-7s hit t%d | %s", kn[1], h, table.concat(out, " "))
  end
  lab.section("B stun exit")
  for _, kn in ipairs(KN) do
    setup2(0, 760, 1, 1, 760 + kn[2], kn[3] and 1 or -1)
    local stend
    local r0 = trial(0, 1, kn[4], nil, 100, { each = function(t) if S(1) == "stun" then stend = t end end })
    local h = tonumber((r0.hits[1] or "0/0"):match("(%d+)/"))
    N("STUN %s: hit t%d, last stun tick %s (victim states %s)", kn[1], h, tostring(stend), "")
    for _, act in ipairs({ "jump", "attack", "T", "down+jump", "A" }) do
      local s = ""
      for k = -4, 32 do
        setup2(0, 760, 1, 1, 760 + kn[2], kn[3] and 1 or -1)
        local first
        local base = nil
        trial(0, 1, kn[4], { { h + k, h + k, act } }, 80, { vdirf = -1, each = function(t)
          if t >= h + k and not first then
            local st = S(1)
            if st ~= "stun" and st ~= "stance" then first = t end
            if act == "T" or act == "A" then if st == "run" or (st == "stance" and math.abs(lab.p(1).vx) > 0.15 and t > h + 1) then first = first or t end end
          end end })
        if first then
          local dly = first - h
          s = s .. (dly < 10 and tostring(dly) or string.char(87 + math.min(dly, 35)))
        else s = s .. "." end
      end
      N("EXIT %-7s action=%-9s press at hit%+d..+32 -> action starts at hit+N (digit/letter a=10..): %s", kn[1], act, -4, s)
    end
  end
end
