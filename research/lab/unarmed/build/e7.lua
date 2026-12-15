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
  local dirs = {"", "up", "down"}
  local function nm(d) return d == "" and "mid" or d end
  -- A: unarmed attacker 0 vs armed passive victim 1 holding an aim
  for _, g in ipairs({16, 28}) do
    for _, beh in ipairs({false, true}) do
      for _, ad in ipairs(dirs) do for _, vd in ipairs(dirs) do
        lab.reset(); put(0, 760, 1, false); put(1, 760+g, beh and 1 or -1, true); lab.run(12, nil, nil, {log=false})
        local r = measure(50, {{1,50,ad},{9,9,"attack"}}, (vd ~= "") and vd or nil)
        N("UvA gap=%d behind=%s att=%s vic=%s -> %s | victim sword=%d loose=%d", g, tostring(beh), nm(ad), nm(vd), rs(r),
          lab.p(1).sword and 1 or 0, #lab.things())
      end end
    end
  end
  -- B: armed attacker 1 stabs (aim held 8 ticks, attack at tick 9) at unarmed defender 0 doing a defense
  local defs = {
    stance = nil,
    duck = {{1,1,"down"},{2,40,"down"},{2,2,"down+jump"}},          -- duck entered at tick 2
    jumpE = {{3,3,"jump"}}, jumpM = {{6,6,"jump"}}, jumpL = {{9,9,"jump"}},
    up = "up", down = "down",
  }
  for _, g in ipairs({20, 30, 40}) do
    for _, ad in ipairs(dirs) do
      for _, dn in ipairs({"stance","duck","jumpE","jumpM","jumpL","up","down"}) do
        lab.reset(); put(0, 760, 1, false); put(1, 760+g, -1, true); lab.run(12, nil, nil, {log=false})
        local r = measure(60, defs[dn], {{1,60,ad},{9,9,"attack"}}, 1, 0)
        N("AvU gap=%d stab=%s def=%s -> %s | p0dead=%s", g, nm(ad), dn, rs(r), tostring(lab.p(0).dead))
      end
    end
  end
end
