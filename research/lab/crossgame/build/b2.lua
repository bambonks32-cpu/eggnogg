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
-- batch 2 (ENV=flat): slide cross-up (XG-UNA-3), real head-bounce kill combos (XG-UNA-1), squash duty cycle
local function hp(i) return L.peek(i, 0x9A, "i8") end
local function sq(i) return stn(i) == "duck" and L.peek(i, 0x88, "u8") == 2 end

------------------------------------------------------------ D. slide-through cross-up
sec("D slide crossup")
local function crossup(rel, d, armedP1, p1in)
  L.reset()
  L.place(0, { x = 745, facing = 1, sword = false })
  L.place(1, { x = 840, facing = -1, sword = armedP1 })
  L.run(5, nil, nil, { log = false })
  local passt
  local hp0 = hp(1)
  L.run(150, function(t)
    local p0, p1 = L.p(0), L.p(1)
    if not passt and p0.x > p1.x + 12 then passt = t end
    if t < 30 then return "right" end
    if not passt then return (t == 30) and "right+down+jump" or "right+down" end
    if t < passt + rel then return "down" end
    if t < passt + rel + d then return nil end
    if t == passt + rel + d then return "left+attack" end
    return nil
  end, p1in, { log = false, events = "quiet" })
  local dmg = hp0 - hp(1)
  local d1 = L.find_event("p1", "st", 8)
  local d0 = L.find_event("p0", "st", 8)
  return (passt and "" or "np") .. dmg .. (d1 and "K" or "") .. (d0 and "X" or "")
end
lab.table("slide through idle unarmed P1; release down at pass+rel; left+attack d ticks later -> P1 HP lost (K killed, X P0 died)",
  lab.range(0, 14, 2), lab.range(0, 12, 2), function(rel, d) return crossup(rel, d, false) end, { corner = "rel / d" })
lab.table("same, P1 holds left (keeps facing P0's old side)", lab.range(0, 14, 2), lab.range(0, 12, 2),
  function(rel, d) return crossup(rel, d, false, "left") end, { corner = "rel / d" })
lab.table("same, P1 turns: holds right from tick 1", lab.range(0, 14, 2), lab.range(0, 12, 2),
  function(rel, d) return crossup(rel, d, false, "right") end, { corner = "rel / d" })
lab.table("vs armed idle P1", lab.range(0, 14, 2), lab.range(0, 12, 4), function(rel, d) return crossup(rel, d, true) end, { corner = "rel / d" })
-- second hit: after the first kick, kick again
local function double(rel)
  L.reset()
  L.place(0, { x = 745, facing = 1, sword = false })
  L.place(1, { x = 840, facing = -1, sword = false })
  L.run(5, nil, nil, { log = false })
  local passt
  L.run(250, function(t)
    local p0, p1 = L.p(0), L.p(1)
    if not passt and p0.x > p1.x + 12 then passt = t end
    if t < 30 then return "right" end
    if not passt then return (t == 30) and "right+down+jump" or "right+down" end
    if t < passt + rel then return "down" end
    if (t - passt - rel) % 6 == 0 then return "left+attack" end
    return "left"
  end, nil, { log = false, events = "quiet" })
  local d1 = L.find_event("p1", "st", 8)
  local hps = {}
  for _, e in ipairs(L.last_events) do if e.who == "p1" and e.what == "hp" then hps[#hps+1] = e.t .. ":" .. e.to end end
  return (d1 and ("KILL@" .. d1.t) or "alive") .. " hp " .. table.concat(hps, ",") .. " pass@" .. tostring(passt)
end
for _, rel in ipairs({ 0, 4, 8 }) do note("mash left+attack every 6 ticks after slide-through, rel=" .. rel .. ": " .. double(rel)) end

------------------------------------------------------------ E. real head bounce then attack (armed)
sec("E bounce kill")
local function bounce(dx, guard, k, hold, face)
  L.reset()
  L.place(1, { x = 800, facing = -1, sword = true })
  L.run(15, guard, guard, { log = false })
  L.place(0, { x = 800 + dx, y = 100, facing = face, sword = true })
  local sqt
  L.run(80, function(t)
    if not sqt and sq(1) then sqt = t end
    local s = guard or ""
    if sqt and t >= sqt + k and t < sqt + k + hold then s = s .. (s ~= "" and "+" or "") .. "attack" end
    return s ~= "" and s or nil
  end, guard, { log = false, events = "quiet" })
  if not sqt then return "nosq" end
  local d1 = L.find_event("p1", "st", 8) local d0 = L.find_event("p0", "st", 8)
  return (d1 and "K" or "") .. (d0 and "X" or "") .. ((not d1 and not d0) and "." or "")
end
for _, hold in ipairs({ 1, 18 }) do
  for _, face in ipairs({ -1, 1 }) do
    lab.table(("P0 armed drops from y=100 onto armed P1 (guard both=mid), attack held %d ticks starting squash+k; P0 facing %d"):format(hold, face),
      lab.range(-8, 8, 2), lab.range(0, 14, 2), function(dx, k) return bounce(dx, nil, k, hold, face) end, { corner = "dx / k" })
  end
end
for _, guard in ipairs({ "up", "down" }) do
  lab.table("guard " .. guard .. ", tap attack, P0 facing -1", lab.range(-8, 8, 4), lab.range(0, 14, 2),
    function(dx, k) return bounce(dx, guard, k, 1, -1) end, { corner = "dx / k" })
end

------------------------------------------------------------ F. squash duty cycle (pogo)
sec("F pogo duty")
local function pogo(armed0, mode)
  L.reset()
  L.place(1, { x = 800, facing = -1, sword = true })
  L.run(5, nil, nil, { log = false })
  L.place(0, { x = 800, y = 100, facing = -1, sword = armed0 })
  local n, bounces, first, last = 0, 0, nil, nil
  local was = false
  local lastvy = 0
  L.run(300, function(t)
    if mode == "kick" and L.p(0).vy > 0 and L.p(0).vy < 0.2 then return "attack" end
    return nil end, nil, { log = false, each = function(t)
      local s = sq(1); if s then n = n + 1; first = first or t; last = t end
      if s and not was then bounces = bounces + 1 end
      was = s end })
  return ("squashed %d of %d ticks after first (%s..%s), %d squash starts, P0 still above: y0=%.1f"):format(n, (last or 0) - (first or 0) + 1, tostring(first), tostring(last), bounces, L.p(0).y)
end
note("pogo unarmed P0, no input: " .. pogo(false, ""))
note("pogo armed P0, no input: " .. pogo(true, ""))
note("pogo unarmed P0, attack at apex: " .. pogo(false, "kick"))

end
