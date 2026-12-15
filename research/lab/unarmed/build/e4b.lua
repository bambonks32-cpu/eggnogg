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
local hl, lq, la, VERB
return function(L) lab = L
  -- reactive attacker policy (attacker 0 faces +1 toward victim 1)
  local function policy(aim, R, appr, Rrun)
    local pressed = false
    return function(t)
      local p0, p1 = lab.p(0), lab.p(1)
      local d = p1.x - p0.x
      local s = S(0)
      local b = aim
      local function add(x) b = (b ~= "" and (b .. "+") or "") .. x end
      local want = false
      if s == "stance" then
        if d <= R then want = true
        elseif appr == "walk" then add("right")
        elseif appr == "run" then add("right"); add("down"); if not pressed then add("jump") end
        end
      elseif s == "run" then add("right"); if d <= Rrun then want = true end
      end
      if want and not pressed then add("attack") end
      pressed = (b:find("attack") ~= nil) or (b:find("jump") ~= nil)
      return b
    end
  end
  local function killrun(g, vf, pol, x0)
    x0 = x0 or 760
    lab.reset(); put(0, x0, 1); put(1, x0+g, vf); lab.run(12, nil, nil, {log=false})
    local dead, nh, lasthp = nil, 0, HP(1)
    lab.run(500, pol, nil, {log=false, stop=function(t)
      if HP(1) ~= lasthp then nh = nh + 1; hl = (hl or "") .. fmt(" t%d:-%d:%s:d%.0f", t, lasthp-HP(1), S(0), lab.p(1).x-lab.p(0).x); lasthp = HP(1) end
      if VERB then local q = S(1); if q ~= lq then hl = (hl or "") .. fmt(" [v%s@%d]", q, t); lq = q end
        local a = S(0); if a ~= la then hl = (hl or "") .. fmt(" {a%s@%d}", a, t); la = a end end
      if lab.p(1).dead then dead = t; return true end end})
    local h = hl; hl = nil; lq=nil; la=nil; return dead or 9999, nh, h
  end
  VERB = true
  for _, c in ipairs({{12,-1,760,"",16,"run",28},{28,-1,760,"",16,"run",36},{12,1,760,"",12,"run",28},{12,-1,1020,"up",24,"run",28},{12,1,1020,"",16,"run",36}}) do
    local d, nh, h = killrun(c[1], c[2], policy(c[4], c[5], c[6], c[7]), c[3])
    N("DETAIL gap=%d vf=%d x0=%d dead@%d hits=%d %s", c[1], c[2], c[3], d, nh, h or "")
  end
end
