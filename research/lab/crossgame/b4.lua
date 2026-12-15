-- batch 4 (ENV=hazards): blast jump timing table, pogo escapes, real thrown-sword catch
local S = L.spots
local MX = S.mine.on.x
local function fuse() for _, t in ipairs(L.things()) do if t.type == 4 then return t end end end
local function sq(i) return stn(i) == "duck" and L.peek(i, 0x88, "u8") == 2 end

sec("blast jump")
local function bj(d, j, armed, hold)
  L.reset()
  L.place(1, { x = MX, facing = 1, sword = false })
  L.place(0, { x = MX + d, facing = 1, sword = armed })
  local ft, dead, ymin = nil, false, 999
  local y0
  L.run(110, function(t)
    if ft and t == ft + 45 - j then return "jump" .. (hold and ("+" .. hold) or "") end
    if ft and hold and t > ft + 45 - j and t < ft + 45 - j + 30 then return hold end
    return nil end, nil, { log = false, each = function(t)
      L.poke(1, 0x7C, "u8", 100)
      if not ft and fuse() then ft = t; y0 = L.p(0).y end
      local p = L.p(0)
      if p.dead then dead = true end
      if ft and p.y < ymin then ymin = p.y end
    end })
  if dead then return "D" end
  return ("%.0f"):format(y0 - ymin)
end
for _, armed in ipairs({ false, true }) do
  lab.table(("blast jump height (px, plain jump = 24; D = died), armed=%s; rows d = P0 x - mine x, cols j = jump pressed j ticks before the blast"):format(tostring(armed)),
    lab.range(0, 28, 2), lab.range(0, 20, 2), function(d, j) return bj(d, j, armed) end, { corner = "d / j" })
end
lab.table("blast jump unarmed, hold LEFT (toward the mine) 30 ticks", lab.range(0, 28, 4), lab.range(0, 20, 2), function(d, j) return bj(d, j, false, "left") end, { corner = "d / j" })

------------------------------------------------------------ pogo escapes
sec("pogo escape")
local function pogo(p1in, armed1, armed0)
  L.reset()
  L.place(1, { x = 790, facing = -1, sword = armed1 })
  L.run(5, nil, nil, { log = false })
  L.place(0, { x = 790, y = 100, facing = -1, sword = armed0 })
  local n, starts, was, grounded0 = 0, 0, false, nil
  L.run(300, nil, p1in, { log = false, events = "quiet", each = function(t)
      local s = sq(1); if s then n = n + 1 end
      if s and not was then starts = starts + 1 end
      was = s
      if not grounded0 and t > 30 and L.p(0).grounded then grounded0 = t end
    end })
  local d0, d1 = L.find_event("p0", "st", 8), L.find_event("p1", "st", 8)
  return ("squashed %d/300, %d squashes, P0 back on floor at %s, P0 died %s, P1 died %s, x0-x1=%.1f"):format(n, starts, tostring(grounded0),
    d0 and d0.t or "-", d1 and d1.t or "-", L.p(0).x - L.p(1).x)
end
local function mash(b) return function(t) if t % 2 == 0 then return b end return nil end end
local opts = {
  { "none", nil }, { "hold left", "left" }, { "hold right", "right" }, { "mash attack", mash("attack") },
  { "mash up+attack", function(t) return t % 2 == 0 and "up+attack" or "up" end }, { "mash jump", mash("jump") },
  { "down+mash jump", function(t) return t % 2 == 0 and "down+jump" or "down" end },
  { "left+mash jump", function(t) return t % 2 == 0 and "left+jump" or "left" end },
  { "right+down+mash jump", function(t) return t % 2 == 0 and "right+down+jump" or "right+down" end },
}
for _, a in ipairs({ { true, true }, { false, false }, { true, false }, { false, true } }) do
  for _, o in ipairs(opts) do
    note(("P1 armed=%s P0 armed=%s P1 %s: %s"):format(tostring(a[1]), tostring(a[2]), o[1], pogo(o[2], a[1], a[2])))
  end
end

------------------------------------------------------------ real throw caught
sec("real throw catch")
local function throwcatch(k, mode, aim, dist)
  L.reset()
  L.place(0, { x = 760, facing = 1, sword = false })
  L.place(1, { x = 760 + dist, facing = -1, sword = true })
  L.run(5, nil, nil, { log = false })
  L.run(70, function(t)
    local b = ""
    if t == k then b = "jump" end
    if t >= k and mode ~= "" then b = b .. (b ~= "" and "+" or "") .. mode end
    return b ~= "" and b or nil end,
    function(t) if t <= 2 then return "left" .. aim end; if t <= 20 then return "left+attack" .. aim end; return nil end,
    { log = false, events = "quiet" })
  local d = L.find_event("p0", "st", 8)
  local c = L.find_event("p0", "sw", 1)
  local thr = L.find_event("p1", "sw", 0)
  if not thr then return "nothrow" end
  if c and (not d or c.t < d.t) then return "C" .. (c.t - thr.t) end
  if d then return "D" end
  return "."
end
for _, aim in ipairs({ "", "+up" }) do
  for _, mode in ipairs({ "", "right" }) do
    lab.table(("P1 runs left and throws (aim %s) from 80/110 px; P0 unarmed jumps at tick k (mode %s); C<n> = caught n ticks after release"):format(aim, mode == "" and "still" or mode),
      { 80, 110, 140 }, lab.range(4, 40, 2), function(dist, k) return throwcatch(k, mode, aim, dist) end, { corner = "dist / k" })
  end
end
