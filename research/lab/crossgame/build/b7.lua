-- common helpers (prepended to every experiment by go.sh)
local STN = { [0x428550]="stance", [0x428ab0]="run", [0x428f80]="jump", [0x4262b0]="duck",
  [0x41e4a0]="punch", [0x424680]="kick", [0x4272f0]="stab", [0x427000]="throw", [0x427ca0]="stun",
  [0x41f5f0]="dead", [0x421d50]="eggnogg", [0x41dea0]="nothing" }
local L  -- lab
local function stn(i) local p = L.peek(i, 0x158, "u32"); return STN[p] or ("%x"):format(p) end
local function P(i)
  local p = L.p(i)
  p.st = stn(i); p.c88 = L.peek(i, 0x88, "u8"); p.c89 = L.peek(i, 0x89, "u8"); p.wj = L.peek(i, 0x90, "u8")
  p.c99 = L.peek(i, 0x99, "i8"); p.c12 = L.peek(i, 0x12, "u8"); p.c91 = L.peek(i, 0x91, "u8")
  return p
end
local FLOOR = 143.85
local ffi = require("ffi")
local set_tile_fn = ffi.cast("void (__cdecl *)(int, int, int)", 0x434B00)
local SOLID, EMPTY = 1, 0x14
local RX = 33   -- first tile column of the centre room (world x 528)
-- world tile column c, row r
local function settile(c, r, id) set_tile_fn(c, r, id) end
-- rectangle in CENTRE-ROOM tile coords (col 0..32, row 0..11), inclusive
local function box(c1, r1, c2, r2, solid)
  for c = math.min(c1,c2), math.max(c1,c2) do for r = math.min(r1,r2), math.max(r1,r2) do
    settile(RX + c, r, solid == false and EMPTY or SOLID) end end
end
local function tx(c) return 528 + 16 * c end   -- left edge x of centre col c
local function ty(r) return 16 * r end         -- top edge y of row r
local function fy(r) return 16 * r - 0.15 end  -- feet y standing on a tile whose top row is r
-- empty centre room: rows 0-1 solid ceiling, rows 2..(floor-1) empty, floor rows floorrow..11
local function blank(floorrow)
  floorrow = floorrow or 9
  box(0, 0, 32, 1, true); box(0, 2, 32, floorrow - 1, false)
  if floorrow <= 11 then box(0, floorrow, 32, 11, true) end
end
local function park1() L.place(1, { x = 60, y = 143.85, facing = 1 }); L.poke(1, 0x0D, "i8", 120) end
-- reset, park p1, put p0 at x (feet y), sword flag, settle n ticks
local BUILD = nil   -- function() that edits tiles after each reset
local function setup(x, sword, y, facing, settle)
  L.reset()
  if BUILD then BUILD() end
  park1()
  L.place(0, { x = x, y = y or FLOOR, facing = facing or 1, sword = sword })
  L.run(settle or 20, nil, nil, { log = false, each = function() L.poke(1, 0x0D, "i8", 120) end })
end
local function f2(v) return ("%.2f"):format(v) end
local function f3(v) return ("%.3f"):format(v) end
-- run n ticks with input in0, collect per-tick table of P(0); stop(t,p) optional
local function trace(n, in0, stop, in1)
  local rows = {}
  L.run(n, in0, in1, { log = false, each = function(t) rows[t] = P(0); L.poke(1, 0x0D, "i8", 120) end,
    stop = stop and function(t) return stop(t, rows[t]) end or nil })
  return rows
end
local function rowstr(r, t)
  return ("%d:%s x%.2f y%.2f vx%.3f vy%.3f sp%d c%02x b%d w%d c88=%d"):format(t, r.st, r.x, r.y, r.vx, r.vy, r.sprite, r.col, r.jump_buf, r.wj, r.c88)
end
local function dump(rows, a, b, label)
  for t = a or 1, math.min(b or #rows, #rows) do L.note((label or "") .. rowstr(rows[t], t)) end
end
local function sec(name) L.section(name) end
local note = function(s) L.note(s) end
local DISTS = {16, 32, 48, 64, 100, 128, 160, 200, 300, 400, 500}
-- run strategy input for up to n ticks from current state; returns table dist->first tick reached, and rows
local function reach(n, in0, stopx)
  local x0 = P(0).x
  local got, rows = {}, {}
  L.run(n, in0, nil, { log = false, each = function(t)
      local p = P(0); rows[t] = p; L.poke(1, 0x0D, "i8", 120)
      for _, d in ipairs(DISTS) do if not got[d] and p.x - x0 >= d then got[d] = t end end
    end, stop = function(t) return got[500] ~= nil or (stopx and rows[t].x >= stopx) end })
  local s = {}
  for _, d in ipairs(DISTS) do s[#s+1] = d .. ":" .. tostring(got[d] or "-") end
  return got, rows, table.concat(s, " ")
end

return function(lab) L = lab
-- batch 7 (ENV=flat): L+R self-kill, passive-blade 3x3 matrix, pit recovery single-jump window
sec("LR selfkill")
local function lrk(armed, face, p1x, p1frozen, inp, stand, p1armed)
  L.reset()
  L.place(1, { x = p1x, facing = -1, sword = p1armed })
  L.place(0, { x = 700, facing = face, sword = armed })
  local fr = function() if p1frozen then L.poke(1, 0x0D, "i8", 120) end end
  L.run(5, nil, nil, { log = false, each = fr })
  L.run(40, function(t)
    if t == 20 then return inp end
    if stand then return nil end
    return "right" end, nil, { log = false, events = "quiet", each = fr })
  local d = L.find_event("p0", "st", 8)
  local h = L.find_event("p0", "hp")
  local d1 = L.find_event("p1", "st", 8)
  return (d and ("P0 DIES t" .. d.t) or "P0 ok") .. (h and (" hp->" .. h.to) or "") .. (d1 and " P1 dies" or "") .. " st=" .. stn(0) .. " f=" .. L.p(0).facing
end
for _, armed in ipairs({ false, true }) do
  for _, inp in ipairs({ "left+right+attack", "left+attack", "right+attack", "attack", "left+right+up+attack", "left+right+down+attack" }) do
    for _, stand in ipairs({ false, true }) do
      for _, cfg in ipairs({ { 60, true }, { 1000, false }, { 790, false } }) do
        note(("armed=%s %s %s P1 at %d%s: %s"):format(tostring(armed), stand and "standing" or "running right", inp, cfg[1], cfg[2] and " frozen" or "",
          lrk(armed, 1, cfg[1], cfg[2], inp, stand, false)))
      end
    end
  end
end
-- facing left start, L+R
note("unarmed facing -1 standing L+R+attack, P1 at 1000: " .. lrk(false, -1, 1000, false, "left+right+attack", true, false))
note("unarmed facing 1 running, P1 at 1000 ARMED: " .. lrk(false, 1, 1000, false, "left+right+attack", false, true))
-- P1 does it (port check)
sec("LR selfkill P1")
L.reset()
L.place(0, { x = 600, facing = 1, sword = false })
L.place(1, { x = 900, facing = -1, sword = false })
L.run(5, nil, nil, { log = false })
L.run(40, nil, function(t) if t == 20 then return "left+right+attack" end return "left" end, { events = true })

sec("passive blade matrix")
-- both armed; P0 runs from 100 px holding guard g0; P1 idle holding guard g1
local G = { mid = nil, up = "up", down = "down" }
local function pb(g0, g1, d)
  L.reset()
  L.place(1, { x = 820, facing = -1, sword = true })
  L.place(0, { x = 820 - d, facing = 1, sword = true })
  L.run(20, G[g0], G[g1], { log = false })
  L.run(100, function() return "right" .. (G[g0] and ("+" .. G[g0]) or "") end, G[g1], { log = false, events = "quiet" })
  local d0, d1 = L.find_event("p0", "st", 8), L.find_event("p1", "st", 8)
  local s0, s1 = L.find_event("p0", "sw", 0), L.find_event("p1", "sw", 0)
  return (d0 and "0dies " or "") .. (d1 and "1dies " or "") .. (s0 and not d0 and "0disarm " or "") .. (s1 and not d1 and "1disarm " or "") .. ((not d0 and not d1 and not s0 and not s1) and "none" or "")
end
for _, d in ipairs({ 70, 100, 160 }) do
  lab.table(("runner P0 guard (rows) vs idle P1 guard (cols), start %d px"):format(d), { "mid", "up", "down" }, { "mid", "up", "down" },
    function(a, b) return pb(a, b, d) end, { corner = "P0 / P1" })
end
-- unarmed runner vs armed idle, sweep start distance
local function ub(g1, d, inp)
  L.reset()
  L.place(1, { x = 820, facing = -1, sword = true })
  L.place(0, { x = 820 - d, facing = 1, sword = false })
  L.run(20, nil, G[g1], { log = false })
  L.run(100, inp, G[g1], { log = false, events = "quiet" })
  local d0, d1 = L.find_event("p0", "st", 8), L.find_event("p1", "st", 8)
  return (d0 and ("D" .. d0.t) or (L.p(0).x > 830 and "past" or "ok"))
end
lab.table("unarmed P0 holds right from distance d (rows) into idle armed P1 guard (cols): D<t> died, past = got behind P1", lab.range(30, 160, 10), { "mid", "up", "down" },
  function(d, g) return ub(g, d, "right") end, { corner = "d / guard" })

sec("pit single jump window")
local function pit1(w, k, speed, hold)
  L.reset()
  park1()
  box(0, 2, 32, 8, false)
  box(20, 9, 19 + w, 11, false)
  L.place(0, { x = tx(20) - 40, y = FLOOR, facing = 1, sword = false })
  local leave
  L.run(200, function(t)
    local p = L.p(0)
    if not leave and not p.grounded and t > 2 then leave = t end
    local s = ""
    if not leave then
      if speed == "run" or (speed == "walk" and t % 4 == 0) then s = "right" end
    else
      s = hold or ""
      if t == leave + k then s = s .. (s ~= "" and "+" or "") .. "jump" end
    end
    return s ~= "" and s or nil end, nil, { log = false, events = "quiet", each = function() L.poke(1, 0x0D, "i8", 120) end })
  local p = L.p(0)
  return L.find_event("p0", "st", 8) and "D" or (p.x > tx(20 + w) and "R" or (p.x < tx(20) and "L" or "?"))
end
for _, sp in ipairs({ "run", "walk" }) do
  lab.table(sp .. " off into a 3-wide pit, hold left after leaving, ONE jump at leave+k", { "k" }, lab.range(0, 30, 1),
    function(_, k) return pit1(3, k, sp, "left") end)
end

end
