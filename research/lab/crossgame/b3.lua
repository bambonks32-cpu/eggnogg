-- batch 3 (ENV=hazards): mine boost (XG-MOM-3), invulnerable mine launch (XG-HAZ-2), mine DI (XG-MOM-6), water immunity (XG-HAZ-3)
local S = L.spots
local MX = S.mine.on.x
local function fuse() for _, t in ipairs(L.things()) do if t.type == 4 then return t end end end

-- P1 (invulnerable) triggers the mine; P0 at MX+d does `mode`; returns outcome string
local function blast(d, mode, inv0, hold)
  L.reset()
  L.place(1, { x = MX, facing = 1, sword = false })
  L.place(0, { x = MX + d, facing = d >= 0 and 1 or -1, sword = false })
  local keep = function() L.poke(1, 0x7C, "u8", 100); if inv0 then L.poke(0, 0x7C, "u8", 100) end end
  -- find fuse start
  local ft
  L.run(10, nil, nil, { log = false, each = function(t) keep(); if not ft and fuse() then ft = t end end })
  if not ft then return "nofuse" end
  local boom = ft + 45     -- expected explosion tick (relative to the first run)
  local tb = boom - 10     -- run until 10 ticks before the blast
  local t0 = 10
  local maxv, dead, x0, maxh = 0, false, nil, 0
  local bt
  local yb = L.p(0).y
  L.run(120, function(t)
    local tt = t0 + t
    local s = hold or ""
    if mode == "jump" and tt == boom - 8 then s = s .. "+jump" end          -- airborne (rising) at the blast
    if mode == "late" and tt == boom - 2 then s = s .. "+jump" end
    if mode == "slide" then if tt >= boom - 40 then s = s .. "+right+down" end; if tt == boom - 20 then s = s .. "+jump" end end
    if mode == "kick" then if tt == boom - 12 then s = s .. "+jump" end; if tt == boom - 6 then s = s .. "+attack" end end
    s = s:gsub("^%+", "")
    return s ~= "" and s or nil end, nil, { log = false, each = function(t)
      keep()
      local p = L.p(0)
      if p.dead then dead = true end
      local v = math.abs(p.vx)
      if v > maxv then maxv = v; bt = bt or t end
      if yb - p.y > maxh then maxh = yb - p.y end
    end })
  local p = L.p(0)
  return ("%s maxvx=%.2f dx=%.0f maxh=%.0f"):format(dead and "DEAD" or "ok", maxv, p.x - (MX + d), maxh)
end

sec("mine boost: P0 standing at MX+d, no input")
for d = 8, 40, 2 do note(("d=%d stand: %s | jump(rising): %s | jump late: %s"):format(d, blast(d, "stand"), blast(d, "jump"), blast(d, "late"))) end
for d = -40, -8, 4 do note(("d=%d stand: %s"):format(d, blast(d, "stand"))) end
sec("mine boost: air kick / DI")
for d = 16, 40, 4 do
  note(("d=%d kick: %s | jump+hold right: %s | jump+hold left: %s"):format(d, blast(d, "kick"), blast(d, "jump", false, "right"), blast(d, "jump", false, "left")))
end
sec("invulnerable P0 at the mine")
for d = 0, 24, 2 do
  note(("d=%d INV stand: %s | INV jump: %s | INV hold right: %s"):format(d, blast(d, "stand", true), blast(d, "jump", true), blast(d, "stand", true, "right")))
end

-- slide from far: P0 slides toward/past the mine as it blows (slide keeps speed > 3?)
sec("slide through a blast")
local function slideblast(start, slt)
  L.reset()
  L.place(1, { x = MX, facing = 1, sword = false })
  L.place(0, { x = start, facing = 1, sword = false })
  local ft
  local maxv, dead = 0, false
  local vs = {}
  L.run(160, function(t)
    if ft and t >= ft + 45 - slt - 25 then
      if t == ft + 45 - slt then return "right+down+jump" end
      if t > ft + 45 - slt then return "right+down" end
      return "right"
    end
    return nil end, nil, { log = false, each = function(t)
      L.poke(1, 0x7C, "u8", 100)
      if not ft and fuse() then ft = t end
      local p = L.p(0); if p.dead then dead = true end
      if math.abs(p.vx) > maxv then maxv = math.abs(p.vx) end
      if ft and t >= ft + 44 and t <= ft + 56 then vs[#vs+1] = ("%.2f"):format(p.vx) end
    end })
  return ("%s maxvx=%.2f vx around blast: %s  st=%s"):format(dead and "DEAD" or "ok", maxv, table.concat(vs, " "), stn(0))
end
for _, start in ipairs({ 480 + 0, 500 }) do end
for slt = 0, 12, 3 do note(("P0 from x=640 running left?"):format()) break end
-- P0 starts right of the mine and runs LEFT into the blast region? keep simple: start left of mine in left outer area is another room.
-- Use P0 starting right at 700, run left, slide at various ticks before the blast.
local function slideblast2(slt, start)
  L.reset()
  L.place(1, { x = MX, facing = 1, sword = false })
  L.place(0, { x = start, facing = -1, sword = false })
  local ft
  local maxv, dead = 0, false
  local vs = {}
  L.run(160, function(t)
    if ft then
      local b = ft + 45
      if t == b - slt then return "left+down+jump" end
      if t > b - slt then return "left+down" end
      if t >= b - slt - 40 then return "left" end
    end
    return nil end, nil, { log = false, each = function(t)
      L.poke(1, 0x7C, "u8", 100)
      if not ft and fuse() then ft = t end
      local p = L.p(0); if p.dead then dead = true end
      if math.abs(p.vx) > maxv then maxv = math.abs(p.vx) end
      if ft and t >= ft + 44 and t <= ft + 60 then vs[#vs+1] = ("%.2f@%.0f"):format(p.vx, p.x) end
    end })
  return ("%s maxvx=%.2f : %s st=%s"):format(dead and "DEAD" or "ok", maxv, table.concat(vs, " "), stn(0))
end
for slt = 0, 24, 4 do note(("slide toward mine from 720, slide pressed %d before blast: %s"):format(slt, slideblast2(slt, 720))) end

------------------------------------------------------------ water immunity
sec("water: unarmed stance glide")
local WX0 = S.water.x0
local function glide(rel, armed)
  L.reset()
  L.place(1, { x = 60, y = 143.85, facing = 1 }); L.poke(1, 0x0D, "i8", 120)
  L.place(0, { x = WX0 - 90, facing = 1, sword = armed })
  local died, enterx, stx
  L.run(150, function(t, lab)
    local p = L.p(0)
    if p.x < WX0 - rel then return "right" end
    return nil end, nil, { log = false, each = function(t)
      L.poke(1, 0x0D, "i8", 120)
      local p = L.p(0)
      if p.dead and not died then died = t; stx = p.x end
    end })
  local p = L.p(0)
  return ("%s final x=%.1f st=%s"):format(died and ("DIED x=" .. f2(stx)) or "alive", p.x, stn(0))
end
for rel = 2, 18, 2 do note(("release %d px before water edge (x0=%d): unarmed %s | armed %s"):format(rel, WX0, glide(rel, false), glide(rel, true))) end
-- place unarmed standing directly in the water
sec("water: placed inside")
for _, armed in ipairs({ false, true }) do
  L.reset()
  L.place(1, { x = 60, y = 143.85, facing = 1 }); L.poke(1, 0x0D, "i8", 120)
  L.place(0, { x = WX0 + 24, y = 143.85, facing = 1, sword = armed })
  L.run(30, nil, nil, { log = false, events = "quiet", each = function() L.poke(1, 0x0D, "i8", 120) end })
  local d = L.find_event("p0", "st", 8)
  note(("placed in water armed=%s: %s, st=%s"):format(tostring(armed), d and ("died t" .. d.t) or "alive 30 ticks", stn(0)))
  if not d then
    L.run(40, { { 1, 1, "jump" } }, nil, { log = false, events = "quiet", each = function() L.poke(1, 0x0D, "i8", 120) end })
    local d2 = L.find_event("p0", "st", 8)
    note("  then jump: " .. (d2 and ("died t" .. d2.t) or "alive"))
  end
end
