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
  N("flag 0x55a2fc=%d  0x55a310=%d", lab.peek(0x55a2fc,0,"i32"), lab.peek(0x55a310,0,"i32"))
  -- HP regen: kick from behind (-50), wait 1200 ticks
  lab.reset(); put(0, 760, 1); put(1, 788, 1); lab.run(12, nil, nil, {log=false})
  lab.run(30, {{1,1,"attack"}}, nil, {log=false})
  local h1 = HP(1); lab.run(1200, nil, nil, {log=false})
  N("REGEN hp after hit %d, after 1200 idle ticks %d", h1, HP(1))
  -- respawn: damage P0 then kill P1 by kicks; check HP of killed P1 after respawn and P0 HP; then P0 walks to next room
  lab.reset(); put(0, 760, 1); put(1, 788, 1); lab.run(12, nil, nil, {log=false})
  lab.run(30, {{1,1,"attack"}}, nil, {log=false})            -- P1 -50
  put(0, 760, -1); put(1, 788, -1); lab.run(12, nil, nil, {log=false})
  lab.run(30, nil, {{1,1,"attack"}}, {log=false})            -- P1 kicks P0 from behind? (P1 faces -1, P0 faces -1 -> P1 behind P0)
  N("before kill: P0 hp %d P1 hp %d leader %s", HP(0), HP(1), tostring(lab.leader()))
  put(0, 760, 1); put(1, 788, 1); lab.run(12, nil, nil, {log=false})
  local dt
  lab.run(60, {{1,1,"attack"}}, nil, {log=false, stop=function(t) if lab.p(1).dead then dt = t; return true end end})
  N("P1 dead at %s, P0 hp %d, leader %s, goal dir P0 %d", tostring(dt), HP(0), tostring(lab.leader()), F(0,0x9c,"i8"))
  local lastr, s = nil, ""
  local dir = F(0,0x9c,"i8") > 0 and "right" or "left"
  lab.run(600, dir, nil, {log=false, each=function(t)
    local p0, p1 = lab.p(0), lab.p(1)
    local k = fmt("rm%d/%d d1=%d hp0=%d hp1=%d inv1=%d", p0.room, lab.active_room(), p1.respawn, HP(0), HP(1), F(1,0x7c,"i32"))
    if k ~= lastr then s = s .. fmt(" | t%d x0=%.0f %s %s", t, p0.x, k, S(1)); lastr = k end end})
  N("ROOMRUN%s", s)
end
