-- a12: head bounce physics: (A) which drop heights miss, (B) bounce + jump press (bounce jump?),
-- (C) bounce on a corpse / on a loose sword / on a mid-air jumper, (D) air kick physics in a long fall,
-- (E) bounce next to a wall + wall jumps (height reached), (F) does a bounce reset the wall-jump count
-- map: maps/blank24
return function(lab)
  local G, C, A = lab.include("common3").setup(lab)
  local FY = G.FY
  local function drop(vx0, dx, hh, armed1, in0)
    lab.reset()
    lab.place(1, { x = 800, facing = -1, sword = armed1 })
    lab.place(0, { x = 900, facing = 1, sword = false })
    G.run(20)
    lab.place(0, { x = 800 - dx, y = FY - hh, vx = vx0 or 0, vy = 0, facing = 1, sword = false })
  end
  ------------------------------------------------------------------ A: miss map
  lab.section("A miss map")
  for _, dx in ipairs({ 0, 2, 4, 6, 7, 8, 9 }) do
    local s = {}
    local first_miss
    for hh = 12, 200 do
      drop(0, dx, hh, false)
      local b, yb, land, xl = nil, nil, nil, nil
      local prevy, prevvy = lab.p(0).y, 0
      G.run(80, nil, nil, { each = function(t)
        local p = lab.p(0)
        if not b and prevvy > 0 and p.vy < 0 then b = t; yb = prevy end
        if not land and p.grounded then land = t; xl = p.x end
        prevy, prevvy = p.y, p.vy
      end, stop = function() return b or land end })
      s[#s + 1] = b and "b" or "."
      if b then lab.note(("A dx=%d h=%d bounce t%d feet_before=%.2f (vfeet-%.2f)"):format(dx, hh, b, yb, FY - yb)) end
    end
    lab.note(("A dx=%d heights 12..200: %s"):format(dx, table.concat(s)))
  end
  ------------------------------------------------------------------ B: bounce + jump / attack press
  lab.section("B bounce jump")
  for _, btn in ipairs({ "jump", "up+jump", "attack", "down" }) do
    for off = -12, 4 do
      drop(0, 0, 40, false)
      -- find bounce tick first by dry run
      local base = lab.save()
      local bt
      G.run(60, nil, nil, { each = function(t) local p = lab.p(0); if not bt and p.vy < 0 then bt = t end end, stop = function() return bt end })
      lab.load(base)
      local top, vy1, st
      G.run(60, function(t) if t == bt + off then return btn end return "" end, nil, { each = function(t)
        local p = lab.p(0)
        if t == bt then vy1 = p.vy end
        if t >= bt then top = math.min(top or 1e9, p.y) end
        if t == bt + 1 then st = C.st(0) end
      end })
      lab.note(("B %s at bounce%+d: vy@bounce=%.3f top_above_floor=%.2f st=%s"):format(btn, off, vy1 or 0, FY - (top or FY), tostring(st)))
    end
  end
  ------------------------------------------------------------------ C: other things to bounce on
  lab.section("C corpse sword jumper")
  -- corpse: kill p1 then drop p0 on the corpse
  for _, hh in ipairs({ 16, 24, 32, 48 }) do
    for _, dx in ipairs({ 0, 4, 8 }) do
      lab.reset()
      lab.place(1, { x = 800, facing = -1, sword = false })
      lab.place(0, { x = 600, facing = 1, sword = false })
      G.run(10)
      lab.kill(1)
      G.run(12)
      local cx, cy
      for _, th in ipairs(lab.things()) do if th.type == 1 and math.abs(th.x - 800) < 30 then cx, cy = th.x, th.y end end
      lab.place(0, { x = (cx or 800) - dx, y = FY - hh, vx = 0, vy = 0 })
      local b
      local pv = 0
      G.run(60, nil, nil, { each = function(t) local p = lab.p(0); if not b and pv > 0 and p.vy < 0 then b = ("t%d vy%.2f y%.1f"):format(t, p.vy, p.y) end; pv = p.vy end })
      lab.note(("C corpse at %s,%s h=%d dx=%d: bounce=%s"):format(tostring(cx), tostring(cy), hh, dx, tostring(b)))
    end
  end
  -- loose sword on the floor
  for _, dx in ipairs({ 0, 4, 8 }) do
    lab.reset()
    lab.place(1, { x = 1000, facing = -1, sword = false })
    lab.place(0, { x = 600, facing = 1, sword = false })
    G.run(10)
    lab.spawn_sword(800, FY - 4, 0, 0, 1)
    G.run(40)
    local sx, sy
    for _, th in ipairs(lab.things()) do if th.type == 2 then sx, sy = th.x, th.y end end
    lab.place(0, { x = (sx or 800) - dx, y = FY - 40, vx = 0, vy = 0 })
    local b
    local pv = 0
    G.run(60, nil, nil, { each = function(t) local p = lab.p(0); if not b and pv > 0 and p.vy < 0 then b = ("t%d vy%.2f"):format(t, p.vy) end; pv = p.vy end })
    lab.note(("C sword at %s,%s dx=%d: bounce=%s p0 armed=%s"):format(tostring(sx), tostring(sy), dx, tostring(b), tostring(C.armed(0))))
  end
  -- mid-air: p1 jumps under a falling p0; sweep p1's jump tick
  for _, armed1 in ipairs({ false, true }) do
    local s = {}
    for j = 1, 40, 1 do
      drop(0, 0, 80, armed1)
      local b, res
      local pv = 0
      local c, info = G.trial(80, nil, { { j, j, "jump" } }, { each = function(t)
        local p = lab.p(0)
        if not b and pv > 0 and p.vy < 0 then b = t; res = ("t%d p1air=%s p1y=%.1f"):format(t, tostring(not lab.p(1).grounded), lab.p(1).y) end
        pv = p.vy
      end })
      s[#s + 1] = b and "b" or c:sub(1, 1)
      if b then lab.note(("C midair armed1=%s p1 jump t%d: bounce %s code %s"):format(tostring(armed1), j, res, c)) end
    end
    lab.note(("C midair armed1=%s jumps 1..40: %s"):format(tostring(armed1), table.concat(s)))
  end
  ------------------------------------------------------------------ D: air kick physics in a long fall
  lab.section("D kick physics")
  for _, k in ipairs({ 1, 10, 20, 30 }) do
    for _, hold in ipairs({ "", "right", "left" }) do
      lab.reset()
      lab.place(1, { x = 1000, facing = -1, sword = false })
      lab.place(0, { x = 700, y = FY - 160, vx = 0, vy = 0, facing = 1, sword = false })
      local row = {}
      local hitf, hitl
      G.run(70, function(t) local s = hold; if t == k then s = s .. "+attack" end; return s end, nil, { each = function(t)
        local fl = C.flags(0)
        if bit.band(fl, 0x20) ~= 0 then hitf = hitf or t; hitl = t end
        if t % 5 == 0 or t == k + 1 then row[#row + 1] = ("t%d:%s vx%.2f vy%.2f"):format(t, C.sh(0), lab.p(0).vx, lab.p(0).vy) end
      end, stop = function() return lab.p(0).grounded end })
      lab.note(("D kick@%d hold=%s hit flag %s-%s; x end %.1f | %s"):format(k, hold, tostring(hitf), tostring(hitl), lab.p(0).x, table.concat(row, " ")))
    end
  end
  ------------------------------------------------------------------ E/F: bounce next to a wall
  lab.section("E bounce wall")
  -- tall wall cols 10..11 (right face x 720); victim stands at x = 730; p0 dropped on its head, then wall jumps
  for _, vdx in ipairs({ 4, 8, 12 }) do
    for _, plan in ipairs({ "bounce-first" }) do
      local best, bestinfo = 1e9, ""
      for k1 = 1, 30 do
        lab.reset()
        G.wall(10, 11, 12)
        lab.place(1, { x = 720 + vdx, facing = 1, sword = false })
        lab.place(0, { x = 760, facing = -1, sword = false })
        G.run(10)
        local top = 1e9
        local wjs = {}
        local bt
        local pv = 0
        if plan == "bounce-first" then lab.place(0, { x = 720 + vdx, y = FY - 30, vx = 0, vy = 0 }) end
        G.run(160, function(t)
          local p = lab.p(0)
          local s = "left"
          if plan == "jump-first" and t == 1 then return "left+jump" end
          if bt and t == bt + k1 then s = s .. "+jump" end
          if bt and t > bt + k1 and (t - bt - k1) % 2 == 0 then s = s .. "+jump" end
          return s
        end, nil, { each = function(t)
          local p = lab.p(0)
          if not bt and pv > 0 and p.vy < 0 then bt = t end
          pv = p.vy
          top = math.min(top, p.y)
          local w = C.b(0, 0x90)
          if w > #wjs then wjs[#wjs + 1] = t end
        end })
        if top < best then best = top; bestinfo = ("k1=%d bounce t%s wj ticks %s"):format(k1, tostring(bt), table.concat(wjs, ",")) end
      end
      lab.note(("E victim %d px from wall, %s: best top %.2f above floor (%s)"):format(vdx, plan, FY - best, bestinfo))
    end
  end
  -- reference: jump + mashed wall jumps on the same wall without a victim
  do
    lab.reset()
    G.wall(10, 11, 12)
    lab.place(1, { x = 1000, facing = 1, sword = false })
    lab.place(0, { x = 724, facing = -1, sword = false })
    G.run(10)
    local top = 1e9
    G.run(160, function(t) if t == 1 or (t > 5 and t % 2 == 0) then return "left+jump" end return "left" end, nil, { each = function() top = math.min(top, lab.p(0).y) end })
    lab.note(("E reference no victim, mashing: top %.2f"):format(FY - top))
  end
  -- F: wall-jump count after a bounce
  lab.section("F count after bounce")
  lab.reset()
  lab.place(1, { x = 800, facing = -1, sword = false })
  lab.place(0, { x = 800, y = FY - 30, vx = 0, vy = 0, sword = false })
  lab.poke(0, 0x90, "u8", 3)
  local log = {}
  local pv = 0
  G.run(30, nil, nil, { each = function(t) local p = lab.p(0); if pv > 0 and p.vy < 0 then log[#log + 1] = ("bounce t%d wj=%d"):format(t, C.b(0, 0x90)) end; pv = p.vy end })
  lab.note("F count poked 3, then: " .. table.concat(log, " ") .. (" end wj=%d"):format(C.b(0, 0x90)))
end
