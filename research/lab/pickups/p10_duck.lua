-- duck pickup: radius map, timing to armed / to attack, button orders
return function(lab)
  local C = lab.include("common")
  local F = C.F
  local X0 = 760
  local function base(facing)
    C.reset(lab)
    lab.place(0, { x = X0, sword = false, facing = facing or 1 }); C.park(lab, 1, 1000, true)
    C.q(lab, 12)
    return lab.save()
  end
  local S = base(1)

  -- 1. radius map with floating swords
  local function try(dx, dy, mk)
    lab.load(S)
    local p = lab.p(0)
    local a = (mk or C.float)(lab, p.x + dx, p.y + dy)
    local got = C.until_armed(lab, 0, 3, { { 1, 3, "down" }, { 1, 1, "jump" } }, nil)
    return got
  end
  local cols = lab.range(-14, 14, 1)
  lab.table("duck pickup, floating sword, rows dy (sword y - feet y), cols dx; tick armed", lab.range(-1, 15, 1), cols,
    function(dy, dx) local g = try(dx, dy); return g and tostring(g) or "." end, { corner = "dy\\dx" })
  -- fine boundary along dx at several dy
  lab.section("fine boundary")
  for _, dy in ipairs({ 0.01, 1, 3, 5, 6.08, 8, 10, 12, 12.9, 13, 13.1 }) do
    local lo, hi
    for dx10 = -140, 140 do
      local g = try(dx10 / 10, dy)
      if g then lo = lo or dx10 / 10; hi = dx10 / 10 end
    end
    lab.note(F("dy %.2f: picks up for dx in [%s, %s] -> reach %.2f (sqrt(169-dy^2)=%.2f)", dy, tostring(lo), tostring(hi),
      hi or -1, math.sqrt(math.max(0, 169 - dy * dy))))
  end
  -- dy exactly 0 and tiny negative
  for _, dy in ipairs({ 0, -0.001, 0.0001 }) do
    lab.note(F("dy %.4f dx 0: %s", dy, tostring(try(0, dy))))
  end
  -- real lying sword
  lab.section("lying sword dx sweep")
  local lo, hi
  for dx10 = -140, 140 do
    local g = try(dx10 / 10, 6.08, function(lab, x, y) return C.lying(lab, x) end)
    if g then lo = lo or dx10 / 10; hi = dx10 / 10 end
  end
  lab.note(F("lying sword (y=feet+6.08): picked up for dx in [%s, %s]", tostring(lo), tostring(hi)))

  -- facing left: symmetric?
  local SL = base(-1)
  lo, hi = nil, nil
  for dx10 = -140, 140 do
    lab.load(SL)
    local p = lab.p(0)
    C.lying(lab, p.x + dx10 / 10)
    local g = C.until_armed(lab, 0, 3, { { 1, 3, "down" }, { 1, 1, "jump" } }, nil)
    if g then lo = lo or dx10 / 10; hi = dx10 / 10 end
  end
  lab.note(F("facing left, lying: picked up for dx in [%s, %s]", tostring(lo), tostring(hi)))

  -- 2. after-entry: sword arriving while already ducked
  lab.section("sword arrives during duck")
  for _, late in ipairs({ 1, 2, 5, 10, 14, 15, 16, 20 }) do
    lab.load(S)
    local p = lab.p(0)
    local armed
    lab.run(40, { { 1, 40, "down" }, { 1, 1, "jump" } }, nil, { log = false, each = function(t, lab)
      if t == late then C.lying(lab, p.x + 5) end
      if lab.p(0).sword and not armed then armed = t end
    end })
    lab.note(F("sword placed at tick %d while ducking (down held): armed at %s, state %s", late, tostring(armed), C.sname(lab, 0)))
  end

  -- 3. time to attack after duck pickup
  lab.section("time to attack")
  local function first_attack(spec, n)
    lab.load(S)
    local p = lab.p(0)
    C.lying(lab, p.x + 5)
    local armed, att, st
    lab.run(n or 60, spec, nil, { log = false, stop = function(t, lab)
      if lab.p(0).sword and not armed then armed = t end
      local s = C.sname(lab, 0)
      if (s == "stab" or s == "throw" or s == "punch" or s == "kick") and not att then att = t; st = s; return true end
    end })
    return armed, att, st
  end
  for k = 1, 22 do
    local a, t, s = first_attack({ { 1, 60, "down" }, { 1, 1, "jump" }, { k, k, "attack" } })
    local a2, t2, s2 = first_attack({ { 1, 1, "down" }, { 1, 1, "jump" }, { k, k, "attack" } })
    local a3, t3, s3 = first_attack({ { 1, 60, "down" }, { 1, 1, "jump" }, { k, k + 30, "attack" } })
    lab.note(F("attack press tick %2d: down held -> armed %s attack %s (%s) | down tapped -> %s (%s) | down held+attack held -> %s (%s)",
      k, tostring(a), tostring(t), tostring(s), tostring(t2), tostring(s2), tostring(t3), tostring(s3)))
  end
  -- throw after duck pickup: tap down, then right + attack held
  for k = 1, 22 do
    local a, t, s = first_attack({ { 1, 1, "down" }, { 1, 1, "jump" }, { k, 60, "right" }, { k, k + 20, "attack" } })
    lab.note(F("right+attack(held) from tick %2d after duck pickup (down tapped): first attack state %s at %s", k, tostring(s), tostring(t)))
  end
  -- leave duck by jump press after lock
  for k = 14, 18 do
    lab.load(S)
    local p = lab.p(0)
    C.lying(lab, p.x + 5)
    local trace = {}
    lab.run(24, { { 1, 24, "down" }, { 1, 1, "jump" }, { k, k, "jump" } }, nil, { log = false, each = function(t, lab)
      trace[#trace + 1] = C.sname(lab, 0):sub(1, 2)
    end })
    lab.note(F("down held, jump again at %d: %s", k, table.concat(trace, " ")))
  end

  -- 4. button order: down from tick d (held to 40 or tapped), jump at tick j
  local function order(d, j, held)
    lab.load(S)
    local p = lab.p(0)
    C.lying(lab, p.x + 5)
    local spec = { { d, held and 40 or d, "down" }, { j, j, "jump" } }
    local armed, firstst
    lab.run(40, spec, nil, { log = false, each = function(t, lab)
      if lab.p(0).sword and not armed then armed = t end
      local s = C.sname(lab, 0)
      if s ~= "stance" and not firstst then firstst = s .. "@" .. t end
    end })
    return armed and (F("A%d", armed) .. (firstst and firstst:sub(1, 1) or "")) or ("-" .. (firstst and firstst:sub(1, 2) or ""))
  end
  lab.table("button order, down HELD from row tick, jump tapped at col tick; A<tick armed><first state letter>", lab.range(1, 12), lab.range(1, 12),
    function(d, j) return order(d, j, true) end, { corner = "down\\jump" })
  lab.table("button order, down TAPPED (1 tick) at row tick, jump tapped at col tick", lab.range(1, 12), lab.range(1, 12),
    function(d, j) return order(d, j, false) end, { corner = "down\\jump" })
end
