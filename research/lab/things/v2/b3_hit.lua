-- b3: what a flying sword does to each target state (ENV=flat, floor 143.85)
local T, F
local TX = 800

-- target preparation inputs (p1, facing left toward a sword coming from the left)
local function holdfor(btn, n) return function(t) if t > 30 - n then return btn end end end
local TGT = {
  { "mid", {}, nil },
  { "up5", {}, holdfor("up", 8) },
  { "up1", {}, holdfor("up", 1) }, { "up2", {}, holdfor("up", 2) }, { "up3", {}, holdfor("up", 3) }, { "up4", {}, holdfor("up", 4) },
  { "down5", {}, holdfor("down", 8) },
  { "down1", {}, holdfor("down", 1) }, { "down2", {}, holdfor("down", 2) }, { "down3", {}, holdfor("down", 3) }, { "down4", {}, holdfor("down", 4) },
  { "away", { face = 1 }, nil },
  { "unarmed", { unarmed = true }, nil },
  { "duck", {}, function(t) if t == 12 then return "down+jump" elseif t > 5 then return "down" end end },
  { "duck-unarmed", { unarmed = true }, function(t) if t == 12 then return "down+jump" elseif t > 5 then return "down" end end },
  { "stab1", {}, function(t) if t == 30 then return "attack" end end },
  { "stab4", {}, function(t) if t == 27 then return "attack" end end },
  { "stab10", {}, function(t) if t == 21 then return "attack" end end },
  { "stab18", {}, function(t) if t == 13 then return "attack" end end },
  { "windup", { face = -1 }, function(t) if t >= 20 and t < 26 then return "left" elseif t >= 26 then return "left+attack" end end },
  { "kick", { unarmed = true }, function(t) if t == 27 then return "attack" end end },
  { "jump-rise", {}, function(t) if t == 26 then return "jump" end end },
  { "jump-top", {}, function(t) if t == 13 then return "jump" end end },
  { "respawn-inv", {}, function(t, lab) if t == 30 then T.god(lab, 1, 10) end end },
}

local function prep(lab, tg)
  local o = tg[2]
  lab.reset()
  lab.place(0, { x = 560, facing = 1, sword = true })
  lab.place(1, { x = TX, facing = o.face or -1, sword = not o.unarmed })
  T.clear_swords(lab)
  lab.run(30, nil, tg[3], { log = false, each = function() T.god(lab, 0) end })
end

-- spawn a sword (gravity off) relative to the target feet; run until outcome
local function shoot(lab, tg, ox, dy, vx, vy, during)
  local p = lab.p(1)
  local s = lab.spawn_sword(p.x + ox, p.y + dy, vx, vy, 0)
  lab.poke(s, 0x89, "u8", 0); lab.poke(s, 0x13, "u8", 1)
  for t = 1, 30 do
    lab.run(1, nil, during, { log = false, each = function() T.god(lab, 0) end })
    local q = lab.p(1)
    local sw = T.sread(lab, s)
    if q.dead then return "K" end
    if sw.active == 0 or sw.ty ~= 2 then return q.sword and "C" or "g" end
    if (vx ~= 0 and sw.vx * vx < 0) or (vy ~= 0 and sw.vy * vy < 0) then return "B" end
  end
  return "."
end

local function runs(list, lo)
  local out, cur, from = {}, nil, lo
  for k, r in ipairs(list) do
    local v = lo + k - 1
    if r ~= cur then if cur then out[#out + 1] = F("%s[%d..%d]", cur, from, v - 1) end; cur, from = r, v end
  end
  out[#out + 1] = F("%s[%d..%d]", cur, from, lo + #list - 1)
  return table.concat(out, " ")
end

return function(lab)
  T = lab.include("tl"); F = T.F
  -- H1: horizontal sword (vx 2, gravity off) from 10 px left of the target, sweep dy -26..+8
  for _, tg in ipairs(TGT) do
    local res = {}
    local during = tg[3] and function(t, lab) return tg[3](t + 30, lab) end or nil
    for dy = -26, 8 do
      prep(lab, tg)
      res[#res + 1] = shoot(lab, tg, -12, dy, 2, 0, during)
    end
    local p = (prep(lab, tg)) or lab.p(1)
    lab.note(F("H1 %-12s st%d gnd%s | dy %s", tg[1], p.state, tostring(p.grounded), runs(res, -26)))
  end
  -- H1r: same from the right side (sword moving left), for mid / away
  for _, k in ipairs({ 1, 12 }) do
    local tg = TGT[k]
    local res = {}
    for dy = -26, 8 do prep(lab, tg); res[#res + 1] = shoot(lab, tg, 12, dy, -2, 0) end
    lab.note(F("H1r from the right, %s | dy %s", tg[1], runs(res, -26)))
  end
  -- H1v: speed dependence of the block window and kill box (mid guard)
  for _, v in ipairs({ 0.8, 1, 3, 5, 7 }) do
    local res = {}
    for dy = -26, 8 do prep(lab, TGT[1]); res[#res + 1] = shoot(lab, TGT[1], -6 - v, dy, v, 0) end
    lab.note(F("H1v speed %.1f mid | dy %s", v, runs(res, -26)))
  end
  -- H2: vertical drop (vy 2, gravity off) at x offset ox from feet-30: horizontal kill extent
  for _, k in ipairs({ 1, 12, 13, 14 }) do
    local tg = TGT[k]
    local res = {}
    for ox = -16, 16 do prep(lab, tg); res[#res + 1] = shoot(lab, tg, ox, -30, 0, 2) end
    lab.note(F("H2 drop %s | ox %s", tg[1], runs(res, -16)))
  end
  -- H3: diagonal swords at mid guard: vy -2 / +2 with vx 2 (does the block care about direction?)
  for _, vy in ipairs({ -2, 2 }) do
    local res = {}
    for dy = -30, 12 do prep(lab, TGT[1]); res[#res + 1] = shoot(lab, TGT[1], -12, dy, 2, vy) end
    lab.note(F("H3 diagonal vx2 vy%d mid (dy at spawn, 12 px out) | dy %s", vy, runs(res, -30)))
  end
  -- H4: corpse: kill the target, then shoot through the corpse
  do
    local res = {}
    for dy = -20, 6, 2 do
      prep(lab, TGT[1]); lab.kill(1); lab.run(2, nil, nil, { log = false })
      local p = lab.p(1)
      local s = lab.spawn_sword(p.x - 12, p.y + dy, 2, 0, 0)
      lab.poke(s, 0x89, "u8", 0); lab.poke(s, 0x13, "u8", 1)
      local r = "."
      for t = 1, 20 do
        lab.run(1, nil, nil, { log = false })
        local sw = T.sread(lab, s)
        if sw.vx < 0 then r = "B" break end
        if sw.active == 0 then r = "g" break end
      end
      res[#res + 1] = r
    end
    lab.note("H4 corpse (dy -20..6 step 2): " .. table.concat(res, ""))
  end
end
