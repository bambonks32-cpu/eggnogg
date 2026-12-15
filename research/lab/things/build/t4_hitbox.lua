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
-- t4: what a flying sword does to a standing target (map open, floor y=160)
-- target p1 at x=800; sword spawned at x=800-dist moving right
local TX = 800
local function setup(lab, cfg)
  lab.reset()
  lab.place(0, { x = cfg.p0x or 560, facing = 1, sword = true })
  lab.place(1, { x = TX, facing = cfg.face or -1, sword = not cfg.unarmed })
  clear_swords(lab)
  lab.run(cfg.settle or 20, nil, cfg.hold, { log = false, each = function() god(lab, 0) end })
end
-- returns outcome string
local function shoot(lab, cfg, dy, vx, vy, dist)
  local p = lab.p(1)
  local s = lab.spawn_sword(TX - (dist or 6), p.y + dy, vx, vy or 0, 0)
  lab.poke(s, 0x89, "u8", 0)
  local res, info = "pass", ""
  for t = 1, 40 do
    lab.run(1, nil, cfg.hold, { log = false, each = function() god(lab, 0) end })
    local q = lab.p(1)
    local sw = sread(lab, s)
    if q.dead then res = "KILL"; info = F("t=%d svx=%.2f pvx=%.2f", t, sw.vx, q.vx); break end
    if sw.active == 0 or sw.ty ~= 2 then res = "gone"; break end
    if sw.vx < 0 then res = "BLOCK"; info = F("t=%d sv=(%.2f,%.2f) pvx=%.2f st=%d", t, sw.vx, sw.vy, q.vx, q.state); break end
    if sw.x > TX + 12 then res = "pass"; info = F("t=%d y=%.1f", t, sw.y - q.y); break end
  end
  return res, info
end
local function sweep(lab, name, cfg, vx)
  local runs = {}
  local cur, from = nil, nil
  local function flush(to) if cur then runs[#runs + 1] = F("%s[%d..%d]", cur, from, to) end end
  local blockinfo = ""
  for dy = -40, 12 do
    setup(lab, cfg)
    local r, info = shoot(lab, cfg, dy, vx or 4)
    if r == "BLOCK" and blockinfo == "" then blockinfo = F(" first block dy=%d %s", dy, info) end
    if r ~= cur then flush(dy - 1); cur, from = r, dy end
  end
  flush(12)
  lab.note(F("%s | %s%s", name, table.concat(runs, " "), blockinfo))
end

return function(lab)
  -- feet y reference: p1.y. dy = sword.y - feet.y at spawn
  sweep(lab, "C1 armed facing, guard mid", {})
  sweep(lab, "C1 armed facing, guard UP (hold up)", { hold = "up" })
  sweep(lab, "C1 armed facing, guard DOWN (hold down)", { hold = "down" })
  sweep(lab, "C2 armed facing AWAY (p0 at right)", { face = 1, p0x = 1030 })
  sweep(lab, "C3 unarmed facing", { unarmed = true })
  sweep(lab, "C4 armed ducking", { hold = { {1, 40, "down"}, {1, 1, "jump"} }, settle = 20 })
  sweep(lab, "C1s slow vx=1 armed facing mid", {}, 1.0)
  -- C5: danger threshold
  for _, dy in ipairs({ -8 }) do
    for v = 0.60, 0.80, 0.01 do
      setup(lab, { unarmed = true })
      local r, info = shoot(lab, { unarmed = true }, dy, v, 0, 7)
      lab.note(F("C5 speed vx=%.2f dy=%d -> %s %s", v, dy, r, info))
    end
  end
  -- C6: block details (speed after deflect) at mid guard dy=0 and speeds
  for _, v in ipairs({ 1, 2, 3, 4, 5, 6 }) do
    setup(lab, {})
    local p = lab.p(1)
    local s = lab.spawn_sword(TX - 7, p.y, v, 0, 0)
    lab.poke(s, 0x89, "u8", 0)
    local tr = { }
    local blk
    for t = 1, 200 do
      lab.run(1, nil, nil, { log = false, each = function() god(lab, 0) end })
      local sw = sread(lab, s)
      local q = lab.p(1)
      if q.dead then lab.note(F("C6 v=%d target died t=%d", v, t)); break end
      if not blk and sw.vx < 0 then blk = t; lab.note(F("C6 v=%d blocked t=%d -> sv=(%.3f,%.3f) |v|=%.3f p1 vx=%.3f st=%d", v, t, sw.vx, sw.vy, math.sqrt(sw.vx^2 + sw.vy^2), q.vx, q.state)) end
      if blk and t == blk + 1 then
        local q2 = lab.p(1)
        lab.note(F("   C6 next tick p1 vx=%.3f x=%.2f st=%d sv=(%.3f,%.3f)", q2.vx, q2.x, q2.state, sw.vx, sw.vy))
      end
      if blk and (sw.active == 0 or sw.lie ~= 0) then lab.note(F("   C6 deflected sword rests t=%d x=%.1f (dx from target %.1f)", t, sw.x, sw.x - q.x)); break end
    end
  end
end
