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
-- c6: duck attack, slide attack, slide cross-up, jump-over cross-up, air kick vs unarmed, head bounce + kick (karate arena)
local function seqstr(r) return table.concat(r.hits, ",") end
return function(L) lab = L
  lab.section("A duck attack")
  for _, v in ipairs({ { "mid", nil }, { "up", "up" }, { "down", "down" }, { "behind", nil, true } }) do
    for _, inp in ipairs({ { "down+attack", { { 1, 1, "down+jump" }, { 1, 60, "down" }, { 20, 20, "down+attack" } } },
                           { "attack(release down)", { { 1, 1, "down+jump" }, { 1, 19, "down" }, { 20, 20, "attack" } } },
                           { "down+attack@8 buffered", { { 1, 1, "down+jump" }, { 1, 60, "down" }, { 8, 8, "down+attack" } } } }) do
      local s, st = "", nil
      for gap = 8, 40, 2 do
        setup2(0, 760, 1, 1, 760 + gap, v[3] and 1 or -1)
        local states = {}
        local r = trial(0, 1, inp[2], v[2], 70, { each = function(t) local x = S(0); if states[#states] ~= x then states[#states + 1] = x end end })
        if gap == 20 then st = table.concat(states, ">") .. " sp" end
        s = s .. tcode(r)
      end
      N("DUCKATK victim=%-6s %-24s gap 8..40/2: %s   (p0 states at gap20: %s)", v[1], inp[1], s, st)
    end
  end
  lab.section("B slide attack (run 25 ticks from 120 px back, slide on t26, attack at t26+j)")
  for _, v in ipairs({ { "mid", nil }, { "up", "up" }, { "down", "down" }, { "behind", nil, true } }) do
    for _, j in ipairs({ 6, 10, 15, 16, 20, 25, 30 }) do
      local s = ""
      for st0 = 20, 100, 4 do  -- distance from the slide start point to the victim
        setup2(0, 600, 1, 1, 600 + 50 + st0, v[3] and 1 or -1)
        -- p0 runs 25 ticks: from 600 reaches about 600+40; victim placed so that the slide starts st0 px before it
        local r = trial(0, 1, { { 1, 25, "T" }, { 26, 26, "down+jump" }, { 26, 200, "down" }, { 26 + j, 26 + j, "down+attack" } }, v[2], 120)
        s = s .. tcode(r)
      end
      N("SLIDEATK victim=%-6s attack at slide+%2d, victim at +20..100/4 from ~slide start: %s", v[1], j, s)
    end
  end
  -- C slide cross-up then attack back (victim passive mid guard / or perfect copy guard)
  lab.section("C cross-ups")
  for _, gv in ipairs({ "passive", "copyguard" }) do
    local function vin(t, L) if gv == "passive" then return nil end
      local c = lab.p(0).cmd; local o = {}
      if bit.band(c, 0x20) ~= 0 then o[#o + 1] = "up" end
      if bit.band(c, 0x10) ~= 0 then o[#o + 1] = "down" end
      return #o > 0 and table.concat(o, "+") or nil end
    -- slide-through then back+attack every 4 ticks once past
    for _, act in ipairs({ "A+attack", "A+up+attack", "down+A+jump+attack" }) do
      setup2(0, 640, 1, 1, 760, -1)
      local passed = false
      local r = trial(0, 1, function(t) local x0, x1 = lab.p(0).x, lab.p(1).x
          if t <= 25 then return "T" end
          if t == 26 then return "down+jump" end
          if x0 > x1 then passed = true end
          if passed and t > 41 then return (t % 4 == 0) and act or (act:find("down") and "down+A" or "A") end
          return "down" end, vin, 400, { vdirf = 1 })
      N("XUP slide %-10s then %-20s vs %-9s: kill t%s hits[%s]", "", act, gv, tostring(r.vdead), seqstr(r))
    end
    -- jump over then attack back on/after landing
    for _, gap in ipairs({ 20, 30, 40 }) do
      for _, act in ipairs({ "A+attack", "down+A+jump+attack" }) do
        setup2(0, 760, 1, 1, 760 + gap, -1)
        local r = trial(0, 1, function(t) if t == 1 then return "T+jump" end
            if t < 37 then return "T" end
            return (t % 3 == 0) and act or nil end, vin, 400, { vdirf = 1 })
        N("XUP jumpover gap%d then %-20s vs %-9s: kill t%s hits[%s]", gap, act, gv, tostring(r.vdead), seqstr(r))
      end
    end
  end
  lab.section("D air kick vs unarmed")
  for _, v in ipairs({ { "mid", nil }, { "up", "up" }, { "down", "down" }, { "behind", nil, true }, { "duck", "DUCK" } }) do
    for _, k in ipairs({ 5, 10, 15, 20, 25, 30 }) do
      local s = ""
      for gap = 10, 70, 4 do
        setup2(0, 760, 1, 1, 760 + gap, v[3] and 1 or -1)
        local iv = v[2]
        if iv == "DUCK" then iv = { { 1, 1, "down+jump" }, { 1, 100, "down" } } end
        local r = trial(0, 1, { { 1, 1, "T+jump" }, { 1, 40, "T" }, { k, k, "attack" } }, iv, 80)
        local c = tcode(r)
        if c == "h" or c == "H" then c = tostring(math.floor(r.vlost / 12.5 + 0.5)) end
        s = s .. c
      end
      N("AIRK victim=%-6s kick at jump+%2d gap 10..70/4: %s", v[1], k, s)
    end
  end
  lab.section("E head bounce then kick")
  for _, gap in ipairs({ 16, 20, 24 }) do
    for _, k in ipairs({ 20, 24, 28, 30, 32, 34, 36 }) do
      setup2(0, 760, 1, 1, 760 + gap, -1)
      local sq
      local r = trial(0, 1, { { 1, 1, "T+jump" }, { 1, 14, "T" }, { k, k, "attack" } }, nil, 90, { each = function(t) if not sq and S(1) == "duck" then sq = t end end })
      N("BOUNCE gap%d kick@%d: squash t%s %s", gap, k, tostring(sq), rsum and "" or "", "")
      N("   -> victim hits[%s] code %s", seqstr(r), tcode(r))
    end
  end
end
