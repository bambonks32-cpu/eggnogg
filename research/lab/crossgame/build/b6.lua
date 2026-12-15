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
-- batch 6 (ENV=flat): passive blade (XG-SWD-3), L+R kick death trace, pit recovery with mashed jump
local function sq(i) return stn(i) == "duck" and L.peek(i, 0x88, "u8") == 2 end

sec("passive blade")
local function walkin(armed0, guard1, mode, d0)
  L.reset()
  L.place(1, { x = 820, facing = -1, sword = true })
  L.place(0, { x = 820 - d0, facing = 1, sword = armed0 })
  L.run(20, nil, guard1, { log = false })
  L.run(120, function(t)
    if mode == "run" then return "right" end
    if mode == "jump" then if t == 1 then return "right+jump" end return "right" end
    if mode == "slide" then if t == 12 then return "right+down+jump" end if t > 12 then return "right+down" end return "right" end
    if mode == "forcerun" then if t == 1 then return "right+down+jump" end return "right" end
  end, guard1, { log = false, events = "quiet" })
  local d0e, d1e = L.find_event("p0", "st", 8), L.find_event("p1", "st", 8)
  local sw0 = L.find_event("p0", "sw", 0)
  return (d0e and ("P0 dies t" .. d0e.t) or "P0 ok") .. " " .. (d1e and ("P1 dies t" .. d1e.t) or "P1 ok") .. (sw0 and " P0 disarmed" or "") ..
    (" x0=%.0f"):format(L.p(0).x)
end
for _, armed0 in ipairs({ false, true }) do
  for _, g in ipairs({ "mid", "up", "down" }) do
    for _, mode in ipairs({ "run", "jump", "slide", "forcerun" }) do
      for _, d0 in ipairs({ 40, 100 }) do
        note(("P0 armed=%s mode=%s from %d px into idle armed P1 guard %s: %s"):format(tostring(armed0), mode, d0, g, walkin(armed0, g ~= "mid" and g or nil, mode, d0)))
      end
    end
  end
end
-- detail one unarmed run-in with rows
sec("passive blade trace")
L.reset()
L.place(1, { x = 820, facing = -1, sword = true })
L.place(0, { x = 720, facing = 1, sword = false })
L.run(5, nil, nil, { log = false })
L.run(45, "right", nil, { events = true })

sec("L+R kick trace")
L.reset()
park1()
L.place(0, { x = 780, facing = 1, sword = false })
L.run(5, nil, nil, { log = false, each = function() L.poke(1, 0x0D, "i8", 120) end })
L.run(30, function(t) if t == 20 then return "left+right+attack" end return "left+right" end, nil, { events = true, each = function() L.poke(1, 0x0D, "i8", 120) end })
note(("hp0=%d"):format(L.peek(0, 0x9A, "i8")))

sec("pit recovery mash")
local function pit(w, speed, hold, mashfrom)
  L.reset()
  park1()
  box(0, 2, 32, 8, false)
  box(20, 9, 19 + w, 11, false)
  L.place(0, { x = tx(20) - 40, y = FLOOR, facing = 1, sword = false })
  local leave, wj
  L.run(200, function(t)
    local p = L.p(0)
    if not leave and not p.grounded and t > 2 then leave = t end
    local s = ""
    if not leave then
      if speed == "run" or (speed == "walk" and t % 4 == 0) then s = "right" end
    else
      s = hold or ""
      if t >= leave + mashfrom and (t - leave) % 2 == 0 then s = s .. (s ~= "" and "+" or "") .. "jump" end
    end
    return s ~= "" and s or nil end, nil, { log = false, events = "quiet", each = function() L.poke(1, 0x0D, "i8", 120) end })
  local maxwj = 0
  for _, e in ipairs(L.last_events) do if e.who == "p0" and e.what == "wj" and (e.to or 0) > maxwj then maxwj = e.to end end
  local p = L.p(0)
  local r = L.find_event("p0", "st", 8) and "D" or (p.x > tx(20 + w) and "R" or (p.x < tx(20) and "L" or "?"))
  return r .. maxwj
end
for _, w in ipairs({ 2, 3, 4 }) do
  for _, sp in ipairs({ "run", "walk" }) do
    lab.table(("pit %d wide, %s off the left edge, then hold X and mash jump from leave+m; result side + wall jumps used"):format(w, sp),
      { "none", "left", "right" }, lab.range(6, 30, 4), function(h, m) return pit(w, sp, h ~= "none" and h or nil, m) end, { corner = "hold / m" })
  end
end

end
