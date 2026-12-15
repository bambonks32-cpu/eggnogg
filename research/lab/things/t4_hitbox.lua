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
