-- helpers for the thrown-sword experiments (lab.include("tl"))
local T = {}
local F = string.format
T.F = F

function T.swords(lab)
  local l = {}
  for _, th in ipairs(lab.things()) do if th.type == 2 then l[#l + 1] = th end end
  return l
end
function T.sread(lab, ptr)
  return { x = lab.peek(ptr, 0x24, "f32"), y = lab.peek(ptr, 0x28, "f32"),
    vx = lab.peek(ptr, 0x34, "f32"), vy = lab.peek(ptr, 0x38, "f32"),
    cd = lab.peek(ptr, 0x89, "u8"), lie = lab.peek(ptr, 0x02, "i8"), active = lab.peek(ptr, 0, "u8"),
    ty = lab.peek(ptr, 1, "u8"), st = lab.peek(ptr, 0x78, "u8"), f88 = lab.peek(ptr, 0x88, "u8") }
end
function T.god(lab, i, n) lab.poke(i, 0x7C, "u8", n or 60) end
function T.clear_swords(lab)
  for _, s in ipairs(T.swords(lab)) do lab.poke(s.ptr, 0, "u8", 0) end
end
function T.chain(...)
  local fs = { ... }
  return function(t, lab) for _, f in ipairs(fs) do if f then f(t, lab) end end end
end
-- mirror an input spec for player 1 (swap left/right)
function T.mirror(spec)
  if spec == nil then return nil end
  if type(spec) == "string" then
    return (spec:gsub("left", "@L@"):gsub("right", "left"):gsub("@L@", "right"))
  end
  if type(spec) == "function" then
    return function(t, lab) return T.mirror(spec(t, lab)) end
  end
  local out = {}
  for k, s in ipairs(spec) do out[k] = { s[1], s[2], T.mirror(s[3]) } end
  return out
end

-- Watcher: state sequence of player `who`, release tick of the first new sword, sword trace, deaths.
function T.watch(lab, who)
  local w = { seen = {}, trace = {}, deaths = {}, seq = {}, last = nil, who = who or 0 }
  for _, s in ipairs(T.swords(lab)) do w.seen[s.ptr] = true end
  w.each = function(t, lab)
    local p = lab.p(w.who)
    if p.state ~= w.last then w.seq[#w.seq + 1] = F("%d@%d", p.state, t); w.last = p.state end
    if not w.ptr then
      for _, s in ipairs(T.swords(lab)) do
        if not w.seen[s.ptr] then
          w.ptr = s.ptr; w.t0 = t
          w.p = { x = p.x, y = p.y, vx = p.vx, vy = p.vy, st = p.state, f = p.facing, gnd = p.grounded }
          break
        end
      end
    end
    if w.ptr and not w.gone then
      local s = T.sread(lab, w.ptr)
      if s.active ~= 0 and s.ty == 2 then s.t = t; w.trace[#w.trace + 1] = s else w.gone = t end
    end
    for i = 0, 1 do
      local q = lab.p(i)
      if q.dead and not w.deaths[i] then w.deaths[i] = t end
    end
  end
  w.seqs = function() return table.concat(w.seq, " ") end
  -- flight summary relative to the release point
  w.summary = function(floor_y)
    local tc = w.trace
    if #tc == 0 then return "no sword" end
    local r = tc[1]
    local apex, apext = r.y, r.t
    local land, wall, safe, rest
    for k = 2, #tc do
      local a, b = tc[k - 1], tc[k]
      if b.y < apex then apex, apext = b.y, b.t end
      if not land and a.vy > 0 and b.vy <= 0 then land = b end
      if not wall and ((a.vx > 0 and b.vx < 0) or (a.vx < 0 and b.vx > 0)) then wall = b end
      if not safe and (b.vx * b.vx + b.vy * b.vy) < 0.5 then safe = b end
      if not rest and b.lie ~= 0 then rest = b end
    end
    local s = F("rel t=%d (%.2f,%.2f) v=(%.3f,%.3f) pl=(%.2f,%.2f v %.3f,%.3f) apex %.1f@%d",
      r.t, r.x, r.y, r.vx, r.vy, w.p.x, w.p.y, w.p.vx, w.p.vy, apex - w.p.y, apext - r.t)
    if land then s = s .. F(" | land +%d dx=%.1f", land.t - r.t, (land.x - w.p.x) * w.p.f) end
    if wall then s = s .. F(" | wall +%d x=%.1f", wall.t - r.t, wall.x) end
    if safe then s = s .. F(" | safe +%d dx=%.1f", safe.t - r.t, (safe.x - w.p.x) * w.p.f) end
    if rest then s = s .. F(" | rest +%d dx=%.1f", rest.t - r.t, (rest.x - w.p.x) * w.p.f) end
    if w.gone then s = s .. F(" | gone +%d", w.gone - r.t) end
    for i = 0, 1 do if w.deaths[i] then s = s .. F(" | p%d died t=%d", i, w.deaths[i]) end end
    return s
  end
  return w
end

-- standard setup: thrower `who` at x facing dir, other player far (or given)
function T.setup(lab, o)
  lab.reset()
  local who = o.who or 0
  local oth = 1 - who
  lab.place(who, { x = o.x or 600, facing = o.f or 1, sword = (o.sword ~= false) })
  lab.place(oth, { x = o.ox or 1000, facing = o.of or -1, sword = (o.osword ~= false) })
  T.clear_swords(lab)
  lab.run(o.settle or 10, nil, nil, { log = false, each = function()
    if o.godo ~= false then T.god(lab, oth) end
  end })
end
return T
