-- air catch basics
return function(lab)
  local C = lab.include("common")
  local F = C.F
  C.reset(lab)
  lab.place(0, { x = 760, sword = false, facing = 1 }); C.park(lab, 1, 1040, true)
  C.q(lab, 12)
  local S = lab.save()

  -- jump trace
  lab.load(S)
  local tr = {}
  lab.run(40, { { 1, 1, "jump" } }, nil, { log = false, each = function(t, lab)
    local p = lab.p(0); tr[#tr + 1] = F("%d:%s%.2f/%.2f", t, C.sname(lab, 0):sub(1, 1), p.y, p.vy)
  end })
  lab.note("unarmed jump: " .. table.concat(tr, " "))

  -- A. radius map at the apex (sword floating, not lying, speed 0); offsets measured at check time
  local function air(dx, dy, tick, cd)
    lab.load(S)
    local got
    lab.run(tick - 1, { { 1, 1, "jump" } }, nil, { log = false })
    -- predict position after next movement: x unchanged (vx 0), y += vy
    local p = lab.p(0)
    local ny = p.y + p.vy
    C.float(lab, p.x + dx, ny + dy, 0, 0, cd or 0)
    lab.run(1, nil, nil, { log = false })
    return lab.p(0).sword
  end
  lab.table("air catch at apex (tick 17), floating still sword at (dx, dy) from feet at check time; X = caught",
    lab.range(-2, 11, 1), lab.range(-10, 10, 1), function(dy, dx) return air(dx, dy, 17) and "X" or "." end, { corner = "dy\\dx" })
  lab.section("air fine boundary")
  for _, dy in ipairs({ 0.01, 3, 4.5, 6, 8, 8.9, 9.0, 9.1 }) do
    local lo, hi
    for dx10 = -100, 100 do
      if air(dx10 / 10, dy, 17) then lo = lo or dx10 / 10; hi = dx10 / 10 end
    end
    lab.note(F("air dy %.2f: catch for dx [%s, %s] (sqrt(81-dy^2)=%.2f)", dy, tostring(lo), tostring(hi), math.sqrt(math.max(0, 81 - dy * dy))))
  end
  -- does the catch work during each phase of the jump? (rising tick 2..30, sword at dx 0 dy 4)
  local ph = {}
  for tk = 1, 34 do ph[#ph + 1] = F("%d:%s", tk, air(0, 4, tk) and "X" or ".") end
  lab.note("catch by jump tick (dx0 dy4): " .. table.concat(ph, " "))

  -- B. lying vs non-lying at floor height when jumping over
  lab.section("jump over swords on the floor")
  for _, kind in ipairs({ "lying", "float_floor", "lie_flag0_on_floor" }) do
    for _, dx in ipairs({ 0, 6, 12, 20, 30 }) do
      lab.load(S)
      local p = lab.p(0)
      if kind == "lying" then C.lying(lab, p.x + dx)
      elseif kind == "float_floor" then C.float(lab, p.x + dx, p.y + 6.08)
      else local a = C.spawn(lab, p.x + dx, p.y + 6.08, 0, 0, 0) end
      local got
      lab.run(60, { { 1, 60, "right" }, { 1, 1, "jump" } }, nil, { log = false, stop = function(t, lab)
        if lab.p(0).sword then got = t; return true end
      end })
      lab.note(F("%s sword %d px ahead, running jump right over it: armed %s (state %s)", kind, dx, tostring(got), C.sname(lab, 0)))
    end
  end

  -- C. falling dropped sword (harmless 120) and a lethal falling sword: stand still under it, jump into it, duck
  lab.section("falling swords")
  for _, cd in ipairs({ 120, 0 }) do
    for _, mode in ipairs({ "stand", "jump", "duck", "jumplate" }) do
      for _, dx in ipairs({ 0, 6, 10 }) do
        lab.load(S)
        local p = lab.p(0)
        local a = C.spawn(lab, p.x + dx, p.y - 60, 0, 0, cd)
        local got, dead
        local spec = nil
        if mode == "jump" then spec = { { 10, 10, "jump" } } elseif mode == "jumplate" then spec = { { 20, 20, "jump" } }
        elseif mode == "duck" then spec = { { 1, 60, "down" }, { 26, 26, "jump" } } end
        lab.run(80, spec, nil, { log = false, stop = function(t, lab)
          if lab.p(0).sword and not got then got = t end
          if lab.p(0).dead and not dead then dead = t end
          return got or dead
        end })
        lab.note(F("sword falls from 60 px above, dx %d, cd %d, %s: armed %s dead %s | sword %s", dx, cd, mode, tostring(got), tostring(dead), C.dump(lab, a)))
      end
    end
  end
end
