-- t5: exact hit box (gravity off), duck/slide/throw/stab targets, speed threshold, air catch
local TX = 800
local function setup(lab, cfg)
  lab.reset()
  lab.place(0, { x = cfg.p0x or 560, facing = 1, sword = true })
  lab.place(1, { x = TX, facing = cfg.face or -1, sword = not cfg.unarmed })
  clear_swords(lab)
  lab.run(cfg.settle or 20, nil, cfg.pre, { log = false, each = function() god(lab, 0) end })
end
-- one shot; cfg.during = input source for p1 during the shot (function or string)
local function shoot(lab, cfg, dy, vx, vy, dist, nograv)
  local p = lab.p(1)
  local s = lab.spawn_sword(p.x - (dist or 7), p.y + dy, vx, vy or 0, 0)
  lab.poke(s, 0x89, "u8", 0)
  if nograv then lab.poke(s, 0x13, "u8", 1) end
  local res, info = "pass", ""
  for t = 1, 60 do
    lab.run(1, nil, cfg.during, { log = false, each = function() god(lab, 0) end })
    local q = lab.p(1)
    local sw = sread(lab, s)
    if q.dead then res = "KILL"; info = F("t=%d", t); break end
    if sw.active == 0 or sw.ty ~= 2 then res = q.sword and "CATCH" or "gone"; info = F("t=%d", t); break end
    if sw.vx < 0 then res = "BLOCK"; info = F("t=%d sv=(%.2f,%.2f) pvx=%.2f st=%d", t, sw.vx, sw.vy, q.vx, q.state); break end
    if sw.x > q.x + 14 then res = "pass"; break end
  end
  return res, info
end
local function sweep(lab, name, cfg, vx, lo, hi, nograv, dist)
  local runs, cur, from = {}, nil, nil
  local function flush(to) if cur then runs[#runs + 1] = F("%s[%d..%d]", cur, from, to) end end
  for dy = lo or -30, hi or 6 do
    setup(lab, cfg)
    local r = shoot(lab, cfg, dy, vx or 4, 0, dist, nograv)
    if r ~= cur then flush(dy - 1); cur, from = r, dy end
  end
  flush(hi or 6)
  lab.note(F("%s | %s", name, table.concat(runs, " ")))
end

return function(lab)
  -- D1: hit box with gravity off (dy relative to feet), several sword speeds
  for _, v in ipairs({ 4, 2, 1 }) do
    sweep(lab, F("D1 nograv v=%d armed facing mid", v), {}, v, -30, 6, true)
    sweep(lab, F("D1 nograv v=%d unarmed", v), { unarmed = true }, v, -30, 6, true)
  end
  -- D2: duck (down held, jump tap in settle)
  local duckpre = function(t) if t == 3 then return "down+jump" end return t > 1 and "down" or nil end
  sweep(lab, "D2 armed ducking (down held)", { pre = duckpre, during = "down" }, 4, -30, 6, true)
  sweep(lab, "D2 unarmed ducking", { unarmed = true, pre = duckpre, during = "down" }, 4, -30, 6, true)
  -- D3: target mid-throw (p1 running toward sword? p1 at 800 facing -1: run left 3 ticks then attack)
  local thr = function(t) if t >= 10 then return "left+attack" end return "left" end
  sweep(lab, "D3 armed in throw wind-up", { settle = 14, pre = thr, during = "left+attack" }, 4, -30, 6, true)
  -- D4: target stabbing (attack tap 3 ticks before shot)
  for _, k in ipairs({ 1, 3, 6, 10, 16 }) do
    local pre = function(t) if t == 20 - k then return "attack" end return nil end
    sweep(lab, F("D4 armed stab pressed %d ticks before", k), { pre = pre }, 4, -30, 6, true)
  end
  -- D5: unarmed punch / kick at the sword
  for _, k in ipairs({ 1, 4, 8 }) do
    local pre = function(t) if t == 20 - k then return "attack" end return nil end
    sweep(lab, F("D5 unarmed attack (kick, opponent far) pressed %d before", k), { unarmed = true, pre = pre }, 4, -30, 6, true)
  end
  -- D6: speed threshold, gravity off, unarmed target, dy=-4
  local th = {}
  for v = 0.50, 0.90, 0.02 do
    setup(lab, { unarmed = true })
    local r = shoot(lab, { unarmed = true }, -4, v, 0, 8, true)
    th[#th + 1] = F("%.2f:%s", v, r)
  end
  lab.note("D6 speed sweep " .. table.concat(th, " "))
  -- D7: air catch: p1 unarmed jumps straight up (jump at settle end), sword sent horizontally at various dy below feet
  for _, jt in ipairs({ 5, 15, 25 }) do
    local pre = function(t) if t == 20 then return "jump" end return nil end
    local runs, cur, from = {}, nil, nil
    for dy = -12, 14 do
      setup(lab, { unarmed = true, settle = 20 + jt, pre = pre })
      local r = shoot(lab, { unarmed = true }, dy, 4, 0, 14, true)
      if r ~= cur then if cur then runs[#runs + 1] = F("%s[%d..%d]", cur, from, dy - 1) end; cur, from = r, dy end
    end
    runs[#runs + 1] = F("%s[%d..14]", cur, from)
    lab.note(F("D7 air catch, unarmed, %d ticks after jump | %s", jt, table.concat(runs, " ")))
  end
  -- D7b: same, catcher armed? (no catch) and catcher moving toward / away
  for _, mv in ipairs({ "left", "right" }) do
    local pre = function(t) if t >= 10 and t < 20 then return mv end if t == 20 then return "jump+" .. mv end if t > 20 then return mv end return nil end
    local runs, cur, from = {}, nil, nil
    for dy = -12, 14 do
      setup(lab, { unarmed = true, settle = 30, pre = pre })
      local r = shoot(lab, { unarmed = true, during = mv }, dy, 4, 0, 16, true)
      if r ~= cur then if cur then runs[#runs + 1] = F("%s[%d..%d]", cur, from, dy - 1) end; cur, from = r, dy end
    end
    runs[#runs + 1] = F("%s[%d..14]", cur, from)
    lab.note(F("D7b air catch moving %s | %s", mv, table.concat(runs, " ")))
  end
end
