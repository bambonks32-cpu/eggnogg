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
-- t3: aim and launch vectors, trajectories (map open, floor y=160)
local function setup(lab, x)
  lab.reset()
  lab.place(0, { x = x or 560, facing = 1, sword = true })
  lab.place(1, { x = 1030, facing = -1, sword = true })
  lab.run(10, nil, nil, { log = false, each = function() god(lab, 1) end })
end
local function exp(lab, label, n, in0, extra)
  local tr = tracker(lab)
  local aseq = {}
  local relA
  lab.run(n, in0, nil, { log = false, each = chain(tr.each, function(t, lab)
    god(lab, 1)
    if not tr.ptr then aseq[#aseq + 1] = F("%.1f", lab.peek(0, 0xB8, "f32")) end
    if tr.ptr and not relA then relA = lab.peek(tr.ptr, 0xB8, "f32") end
  end) })
  lab.note(F("%s | swordangle=%s | %s", label, tostring(relA and F("%.2f", relA)), tr.ptr and tr.summary() or "NO THROW"))
  if extra then lab.note("   a-seq " .. table.concat(aseq, ",", math.max(1, #aseq - 16))) end
  return tr
end

return function(lab)
  -- B1 partial aim: running throw, run 20, press attack at 21 (k=0), release on k=15
  for _, dir in ipairs({ "up", "down" }) do
    for s = 0, 15 do
      setup(lab)
      exp(lab, F("B1 %s held k=%d..14", dir, s), 60, { {1, 60, "right"}, {21, 40, "attack"}, {21 + s, 35, dir} }, true)
    end
    for e = 0, 14 do
      setup(lab)
      exp(lab, F("B1 %s held k=0..%d", dir, e), 60, { {1, 60, "right"}, {21, 40, "attack"}, {21, 21 + e, dir} }, true)
    end
    setup(lab)
    exp(lab, F("B1 %s pre-held during run ticks 1..20 only", dir), 60, { {1, 60, "right"}, {21, 40, "attack"}, {1, 20, dir} }, true)
    setup(lab)
    exp(lab, F("B1 %s held after release k=15..30", dir), 60, { {1, 60, "right"}, {21, 40, "attack"}, {36, 51, dir} }, true)
  end
  -- B1c: stance guard high/low before the throw (hold up in stance 20 ticks, then right 1 tick then attack)
  for _, dir in ipairs({ "up", "down" }) do
    setup(lab)
    exp(lab, F("B1c stance %s 20 ticks then right+attack (aim released)", dir), 60, { {1, 20, dir}, {20, 60, "right"}, {21, 40, "attack"} }, true)
  end
  -- B2 trajectories
  local aims = {
    { "neutral", nil }, { "up", "up" }, { "down", "down" },
    { "up1", { 14, 14 } }, { "up2", { 13, 14 } }, { "up3", { 12, 14 } }, { "down1", { 14, 14 } }, { "down2", { 13, 14 } },
  }
  local function aimseg(press, aim)
    local nm, a = aim[1], aim[2]
    if not a then return nil end
    local d = nm:find("up") and "up" or "down"
    if type(a) == "string" then return { press, press + 14, d } end
    return { press + a[1], press + a[2], d }
  end
  local sits = {
    -- name, start x, inputs builder(press) returns segments, press tick
    { "stand", 560, function(p) return { {p - 1, p + 40, "right"} } end, 12 },
    { "run60", 560, function(p) return { {1, p + 40, "right"} } end, 61 },
    { "standjump-top", 560, function(p) return { {1, 1, "jump"}, {p - 1, p + 40, "right"} } end, 3 },
    { "runjump", 560, function(p) return { {1, p + 40, "right"}, {40, 40, "jump"} } end, 42 },
    { "back-run40", 760, function(p) return { {1, p - 1, "left"}, {p, p + 40, "right"} } end, 41 },
  }
  for _, sit in ipairs(sits) do
    for _, aim in ipairs(aims) do
      setup(lab, sit[2])
      if sit[1]:find("back") then lab.place(1, { x = 1030, facing = -1 }) end
      local p = sit[4]
      local segs = sit[3](p)
      segs[#segs + 1] = { p, p + 20, "attack" }
      local as = aimseg(p, aim)
      if as then segs[#segs + 1] = as end
      local tr = exp(lab, F("B2 %s aim=%s press=%d", sit[1], aim[1], p), 260, segs)
    end
  end
  -- jump timing sweep: standing jump, attack at tick p (release at p+15), neutral and up
  for _, aim in ipairs({ "neutral", "up" }) do
    for p = 2, 22, 2 do
      setup(lab)
      local segs = { {1, 1, "jump"}, {p, p + 20, "attack"} }
      if aim == "up" then segs[#segs + 1] = { p, p + 14, "up" } end
      exp(lab, F("B3 standjump %s press=%d", aim, p), 260, segs)
    end
  end
end
