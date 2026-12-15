-- MAP=maps/hzD. Mine col 20 (cx 856). S1 runner vs push band trace; S2 slide through the band; S3 postures in band;
-- S4 standing jump policies (incl. dx 0..6 fixed: placed after the trigger).
return function(lab)
  local C = lab.include("common")
  local CX, FL = 856, 143.85
  local function frz() lab.poke(1, 0x0D, "i8", 120) end
  local function setup(x, sword)
    lab.reset() C.park(lab, 1)
    C.set(22, 9, C.SOLID) C.set(24, 9, C.SOLID)
    lab.place(0, { x = x, facing = 1, sword = sword or false })
    lab.run(20, nil, nil, { log = false, each = frz })
  end
  lab.section("S1 runner trace")
  for _, B in ipairs({ 144, 145, 146, 147 }) do
    setup(540)
    local s, fin = {}, nil
    lab.run(300, "right", nil, { log = false, each = function(t)
      frz()
      if t == B - 45 then C.trigger(CX, 150) end
      local p = lab.p(0)
      if t >= B - 1 and t <= B + 12 then s[#s + 1] = ("%d:x%.0f vx%.2f vy%.2f %s g%s"):format(t - B, p.x - CX, p.vx, p.vy, C.sn(lab, 0), tostring(p.grounded)) end
      if not fin and p.x >= 1000 then fin = t end
    end, stop = function() return fin ~= nil or lab.p(0).dead end })
    lab.note(("B=%d fin=%s dead=%s :: %s"):format(B, tostring(fin), tostring(lab.p(0).dead), table.concat(s, " | ")))
  end
  -- S2 slide through: run from 540, slide (down held + jump) at tick S, blast at B; finish at 1000 (keep holding right+down? release down after the slide to run)
  lab.section("S2 blast slide")
  local function slide(B, S, release)
    setup(540)
    local fin, dead, maxvx, vxs = nil, nil, 0, nil
    lab.run(320, function(t)
      if t < S then return "right" end
      if t == S then return "right+down+jump" end
      if release and t >= S + release then return "right" end
      return "right+down"
    end, nil, { log = false, each = function(t)
      frz()
      if t == B - 45 then C.trigger(CX, 150) end
      local p = lab.p(0)
      if t == B then vxs = ("x%.0f vx%.2f vy%.2f %s"):format(p.x - CX, p.vx, p.vy, C.sn(lab, 0)) end
      if t >= B and p.vx > maxvx then maxvx = p.vx end
      if not dead and p.dead then dead = t end
      if not fin and p.x >= 1000 then fin = t end
    end, stop = function() return fin ~= nil or dead ~= nil end })
    return fin, dead, vxs
  end
  local f0 = select(1, slide(9999, 120, 16))
  lab.note("slide at 120 released at +16, no blast: fin " .. tostring(f0))
  for _, S in ipairs({ 110, 120, 130, 140 }) do
    local cells = {}
    for B = S - 4, S + 40, 2 do
      local fin, dead, vxs = slide(B, S, 16)
      cells[#cells + 1] = ("B%d:%s"):format(B, dead and "D" or tostring(fin))
    end
    lab.note(("slide S=%d release+16: %s"):format(S, table.concat(cells, " ")))
  end
  for _, S in ipairs({ 120, 130 }) do
    local cells = {}
    for B = S - 4, S + 40, 2 do
      local fin, dead, vxs = slide(B, S, nil)
      cells[#cells + 1] = ("B%d:%s(%s)"):format(B, dead and "D" or tostring(fin), vxs or "")
    end
    lab.note(("slide S=%d hold down: %s"):format(S, table.concat(cells, " ")))
  end
  -- S3 postures in band
  lab.section("S3 postures")
  local function posture(dx, kind, sword)
    setup(CX + dx, sword)
    local inp
    if kind == "duck" then inp = function(t) if t == 1 then return "down+jump" end return "down" end
    else inp = nil end
    lab.run(5, inp, nil, { log = false, each = frz })
    local st = C.sn(lab, 0)
    C.trigger(CX, 150)
    local vx, vy, dead, x0
    x0 = lab.p(0).x
    lab.run(45, kind == "duck" and "down" or nil, nil, { log = false, each = function(t) frz() if t == 45 then local p = lab.p(0) vx, vy, dead = p.vx, p.vy, p.dead end end })
    lab.run(40, kind == "duck" and "down" or nil, nil, { log = false, each = frz })
    return ("%s:%s v%.2f,%.2f slid%.0f"):format(st, dead and "DEAD" or "ok", vx, vy, lab.p(0).x - x0)
  end
  for _, kind in ipairs({ "stand", "duck" }) do
    for _, sword in ipairs({ false, true }) do
      local s = {}
      for dx = 18, 34, 2 do s[#s + 1] = ("dx%d %s"):format(dx, posture(dx, kind, sword)) end
      lab.note(("%s armed=%s: %s"):format(kind, tostring(sword), table.concat(s, " | ")))
    end
  end
  -- S4 standing jump policies; player placed after the trigger
  lab.section("S4 policies")
  local function trial(dx, k, pol)
    setup(700)
    C.trigger(CX, 150)
    lab.place(0, { x = CX + dx, y = FL, vx = 0, vy = 0, facing = 1 })
    local J = 45 - k
    local r = { miny = 999 }
    lab.run(45 + 120, function(t)
      local s = (t == J) and "jump" or ""
      local d
      if pol == "R" and t >= J then d = "right" end
      if pol == "after" and t >= 45 then d = "right" end
      if pol == "LR" then if t >= J and t < 45 then d = "left" elseif t >= 45 then d = "right" end end
      if r.land then d = nil end
      if d then s = s .. "+" .. d end
      return s
    end, nil, { log = false, each = function(t)
      frz()
      local p = lab.p(0)
      if not r.dead and p.dead then r.dead = t end
      if t >= 45 and not r.dead and p.y < r.miny then r.miny = p.y end
      if t > 45 and t > J + 1 and not r.land and p.grounded and not r.dead then r.land = t r.lx = p.x end
    end, stop = function(t) return (r.land and t > r.land) or (r.dead and t > 46) end })
    if r.dead then return r.dead <= 46 and "K" or "k" end
    return ("%.0f/%+.0f/%d"):format(FL - r.miny, (r.lx or 0) - CX, (r.land or 0) - 45)
  end
  for _, pol in ipairs({ "none", "R", "after", "LR" }) do
    local dxs = lab.range(0, 30, 2)
    local ks = lab.range(0, 16, 1)
    lab.table("S4 policy " .. pol .. ": apex / landing x - centre / landing tick after blast", dxs, ks, function(dx, k) return trial(dx, k, pol) end, { corner = "dx\\k" })
  end
end
