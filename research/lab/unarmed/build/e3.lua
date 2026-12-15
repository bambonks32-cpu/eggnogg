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
  local function killrun(name, g, vf, pol, n)
    lab.reset(); put(0, 760, 1); put(1, 760+g, vf); lab.run(12, nil, nil, {log=false})
    local hits, free, lastS, stunEnd, dead = {}, {}, nil, nil, nil
    local lasthp = HP(1)
    lab.run(n or 400, pol, nil, {log=false, stop=function(t)
      local h = HP(1)
      if h ~= lasthp then hits[#hits+1] = fmt("%d(-%d,%s)", t, lasthp-h, S(0)); lasthp = h
        if stunEnd then free[#free+1] = t - stunEnd; stunEnd = nil end end
      local s = S(1)
      if lastS == "stun" and s ~= "stun" then stunEnd = t end
      lastS = s
      if lab.p(1).dead then dead = t; return true end
    end})
    N("KILL %s gap=%d vf=%d dead@%s hp=%d hits=%s victimFreeTicksBetweenHits=%s", name, g, vf, tostring(dead), HP(1),
      table.concat(hits, " "), table.concat(free, ","))
  end
  local function mash(dir, period, ph) period = period or 2; ph = ph or 1
    return function(t) local b = dir; if t % period == ph % period then b = (b ~= "" and b .. "+" or "") .. "attack" end; return b end end
  for _, g in ipairs({12, 20, 28}) do
    for _, d in ipairs({"up", "up+right", "down", "down+right", "right"}) do
      killrun("mash " .. d, g, -1, mash(d))
    end
    killrun("mash up behind", g, 1, mash("up"))
    killrun("mash up+right behind", g, 1, mash("up+right"))
    killrun("mash none behind", g, 1, mash(""))
    killrun("mash right behind", g, 1, mash("right"))
  end
end
