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
-- t2: throw vs stab input rules (map open, floor y=160)
local function seqwatch(lab)
  local w = { s = {}, last = nil }
  w.each = function(t, lab)
    local p = lab.p(0)
    local k = p.state
    if k ~= w.last then w.s[#w.s + 1] = F("%d@%d", k, t); w.last = k end
  end
  w.str = function() return table.concat(w.s, " ") end
  return w
end
local function setup(lab)
  lab.reset()
  lab.place(0, { x = 600, facing = 1, sword = true })
  lab.place(1, { x = 560, facing = 1, sword = true })
  lab.run(10, nil, nil, { log = false, each = function() god(lab, 1) end })
end
local function exp(lab, label, n, in0)
  local tr, w = tracker(lab), seqwatch(lab)
  lab.run(n, in0, nil, { log = false, each = chain(tr.each, w.each, function() god(lab, 1) end) })
  lab.note(F("%s | states %s | %s", label, w.str(), tr.ptr and tr.summary() or "NO THROW"))
end

return function(lab)
  setup(lab)
  lab.note(F("facing check p0 f=%d x=%.1f", lab.p(0).facing, lab.p(0).x))
  -- A1: ground, run 20 then attack held L
  for L = 1, 18 do
    setup(lab)
    exp(lab, F("A1 ground run20 hold=%d", L), 70, { {1, 70, "right"}, {21, 20 + L, "attack"} })
  end
  -- A2: air, jump then attack at tick 6 held L
  for L = 1, 18 do
    setup(lab)
    exp(lab, F("A2 air standjump hold=%d", L), 70, { {1, 1, "jump"}, {6, 5 + L, "attack"} })
  end
  -- A3: from stance, direction pressed k ticks before attack (k=0 same tick), attack held 20
  for k = 0, 6 do
    setup(lab)
    exp(lab, F("A3 stance dir-lead=%d", k), 60, { {10 - k, 60, "right"}, {10, 30, "attack"} })
  end
  -- A3b: stance, attack held 20, no direction
  setup(lab)
  exp(lab, "A3b stance attack hold 20", 60, { {10, 30, "attack"} })
  -- A3c: stance, left (away) + attack
  for k = 0, 3 do
    setup(lab)
    exp(lab, F("A3c stance LEFT lead=%d", k), 60, { {10 - k, 60, "left"}, {10, 30, "attack"} })
  end
  -- A4: run 20, release direction, attack k ticks later (held 20)
  for k = 0, 8 do
    setup(lab)
    exp(lab, F("A4 run20 release dir, attack after %d", k), 70, { {1, 20, "right"}, {21 + k, 41 + k, "attack"} })
  end
  -- A5: attack pressed while airborne k ticks before landing of a standjump (jump lasts ~35 ticks), held 20
  for k = 26, 40, 2 do
    setup(lab)
    exp(lab, F("A5 standjump attack at %d", k), 80, { {1, 1, "jump"}, {k, k + 20, "attack"} })
  end
  -- A6: tap attack while running then hold direction: buffer use (press during run at tick 21 one tick)
  for L = 1, 6 do
    setup(lab)
    exp(lab, F("A6 run20 tap+rehold gap: tap 1 tick, re-hold after %d", L), 70, { {1, 70, "right"}, {21, 21, "attack"}, {21 + L, 45, "attack"} })
  end
  -- A7: backward: facing right, opponent ahead; hold left (run away) and throw
  setup(lab)
  lab.place(1, { x = 900, facing = -1, sword = true })
  lab.run(5, nil, nil, { log = false })
  exp(lab, "A7 run LEFT (away from opp at right) 20 then hold attack", 70, { {1, 70, "left"}, {21, 40, "attack"} })
  setup(lab)
  lab.place(1, { x = 900, facing = -1, sword = true })
  lab.run(5, nil, nil, { log = false })
  exp(lab, "A7b run LEFT 20, at attack switch to right", 70, { {1, 20, "left"}, {21, 70, "right"}, {21, 40, "attack"} })
  setup(lab)
  lab.place(1, { x = 900, facing = -1, sword = true })
  lab.run(5, nil, nil, { log = false })
  exp(lab, "A7c jump back-left then attack holding right", 70, { {1, 6, "left"}, {1, 1, "jump"}, {7, 70, "right"}, {7, 27, "attack"} })
end
