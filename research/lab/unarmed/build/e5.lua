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
  local t = { x = x, y = y or FLOOR, facing = f }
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
return function(L) lab = L
  local function killrun(name, g, vf, pol, x0, n)
    x0 = x0 or 760
    lab.reset(); put(0, x0, 1); put(1, x0+g, vf); lab.run(12, nil, nil, {log=false})
    local hl, lq, la, lasthp, dead, free, se = "", nil, nil, HP(1), nil, {}, nil
    lab.run(n or 400, pol, nil, {log=false, stop=function(t)
      if HP(1) ~= lasthp then hl = hl .. fmt(" t%d:-%d:%s:d%.0f", t, lasthp-HP(1), S(0), lab.p(1).x-lab.p(0).x); lasthp = HP(1)
        if se then free[#free+1] = t - se; se = nil end end
      local q = S(1); if q ~= lq then hl = hl .. fmt(" [v%s@%d]", q, t); if lq == "stun" then se = t end; lq = q end
      local a = S(0); if a ~= la then hl = hl .. fmt(" {a%s@%d}", a, t); la = a end
      if lab.p(1).dead then dead = t; return true end end})
    N("LOOP %s gap=%d vf=%d dead@%s hp=%d free=%s :: %s", name, g, vf, tostring(dead), HP(1), table.concat(free, ","), hl)
  end
  local pats = {
    A = function(t) return (t % 2 == 1) and "down+right+jump+attack" or "down+right" end,
    B = function(t) return (t % 2 == 1) and "down+right+jump" or "down+right+attack" end,
    C = function(t) local m = t % 4; if m == 1 then return "down+right+jump" elseif m == 3 then return "down+right+attack" end return "down+right" end,
    D = function(t) return (t % 2 == 1) and "down+jump+attack" or "down" end,
    E = function(t) return (t % 2 == 1) and "up+right+jump+attack" or "up+right" end,
  }
  for _, k in ipairs({"A","B","C","D","E"}) do
    for _, g in ipairs({12, 28}) do killrun(k, g, -1, pats[k]) end
    killrun(k, 12, 1, pats[k])
    killrun(k .. "-wall", 12, -1, pats[k], 1020)
  end
  -- run-kick frame data: from stance press down+right+jump at t1, attack at t=k
  for g = 12, 60, 4 do
    for _, k in ipairs({2, 3, 5}) do
      lab.reset(); put(0, 760, 1); put(1, 760+g, -1); lab.run(12, nil, nil, {log=false})
      local r = measure(50, {{1, 50, "down+right"}, {1,1,"jump"}, {k,k,"attack"}}, nil)
      N("RUNKICK gap=%d attack@%d %s", g, k, rs(r))
    end
  end
end
