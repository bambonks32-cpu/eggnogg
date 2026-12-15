-- common helpers for the things experiments (prepended to each script)
local F = string.format
local function swords(lab)
  local l = {}
  for _, th in ipairs(lab.things()) do if th.type == 2 then l[#l+1] = th end end
  return l
end
local function sread(lab, ptr)
  return { x = lab.peek(ptr, 0x24, "f32"), y = lab.peek(ptr, 0x28, "f32"), px = lab.peek(ptr, 0x2C, "f32"),
    py = lab.peek(ptr, 0x30, "f32"), vx = lab.peek(ptr, 0x34, "f32"), vy = lab.peek(ptr, 0x38, "f32"),
    cd = lab.peek(ptr, 0x89, "u8"), lie = lab.peek(ptr, 0x02, "i8"), active = lab.peek(ptr, 0, "u8"),
    ty = lab.peek(ptr, 1, "u8"), st = lab.peek(ptr, 0x78, "u8"), f88 = lab.peek(ptr, 0x88, "u8") }
end
local function god(lab, i) lab.poke(i, 0x7C, "u8", 60) end
local function clear_swords(lab)
  for _, s in ipairs(swords(lab)) do lab.poke(s.ptr, 0, "u8", 0) end
end
-- tracker: follows the first new sword that appears after creation
local function tracker(lab)
  local tr = { seen = {}, trace = {}, deaths = {} }
  for _, s in ipairs(swords(lab)) do tr.seen[s.ptr] = true end
  tr.each = function(t, lab)
    if not tr.ptr then
      for _, s in ipairs(swords(lab)) do
        if not tr.seen[s.ptr] then
          tr.ptr = s.ptr; tr.t0 = t
          local p = lab.p(0)
          tr.p = { x = p.x, y = p.y, vx = p.vx, vy = p.vy, st = p.state, f = p.facing }
          break
        end
      end
    end
    if tr.ptr then
      local s = sread(lab, tr.ptr)
      if s.active ~= 0 and s.ty == 2 then
        s.t = t; tr.trace[#tr.trace + 1] = s
      elseif not tr.gone then tr.gone = t end
    end
    for i = 0, 1 do
      local p = lab.p(i)
      if p.dead and not tr.deaths[i] then tr.deaths[i] = t end
    end
  end
  -- summary of a flight: first floor contact, apex, etc. floorY = y of floor surface
  tr.summary = function()
    local tc = tr.trace
    if #tc == 0 then return "no sword" end
    local r = tc[1]
    local apex, apext = r.y, r.t
    local land, wall, rest, safe
    for k = 2, #tc do
      local a, b = tc[k - 1], tc[k]
      if b.y < apex then apex, apext = b.y, b.t end
      if not land and a.vy > 0 and b.vy <= 0 then land = b end
      if not wall and ((a.vx > 0 and b.vx < 0) or (a.vx < 0 and b.vx > 0)) then wall = b end
      if not safe and (b.vx * b.vx + b.vy * b.vy) < 0.5 then safe = b end
      if not rest and b.lie ~= 0 then rest = b end
    end
    local s = F("rel t=%d at (%.2f,%.2f) v=(%.3f,%.3f) p=(%.2f,%.2f v %.3f,%.3f f%d) | apex y=%.2f t=%d",
      r.t, r.x, r.y, r.vx, r.vy, tr.p.x, tr.p.y, tr.p.vx, tr.p.vy, tr.p.f, apex, apext)
    if land then s = s .. F(" | land t=%d x=%.2f y=%.2f dx=%.2f", land.t, land.x, land.y, land.x - tr.p.x) end
    if wall then s = s .. F(" | wall t=%d x=%.2f y=%.2f", wall.t, wall.x, wall.y) end
    if safe then s = s .. F(" | safe t=%d x=%.2f", safe.t, safe.x) end
    if rest then s = s .. F(" | lying t=%d x=%.2f y=%.2f", rest.t, rest.x, rest.y) end
    if tr.gone then s = s .. F(" | gone t=%d", tr.gone) end
    for i = 0, 1 do if tr.deaths[i] then s = s .. F(" | p%d died t=%d", i, tr.deaths[i]) end end
    return s
  end
  return tr
end
local function chain(...)
  local fs = { ... }
  return function(t, lab) for _, f in ipairs(fs) do f(t, lab) end end
end
