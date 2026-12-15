-- ENV=flat. Input buffers across hitstop, respawn, countdown, stun; double-KO hitstop.
return function(lab)
  local C = lab.include("common"); C.init(lab)
  local ffi = require("ffi")
  local function stfn(i) return lab.peek(i, 0x158, "u32") end
  local NAMES = { [0x428550] = "stance", [0x428ab0] = "run", [0x428f80] = "jump", [0x4262b0] = "duck", [0x41e4a0] = "punch",
    [0x424680] = "kick", [0x4272f0] = "stab", [0x427000] = "throw", [0x427ca0] = "stun", [0x41f5f0] = "dead" }
  local function sname(i) return NAMES[stfn(i)] or ("%x"):format(stfn(i)) end

  local function lethal(x, y, vx, vy, owner)
    local s = lab.spawn_sword(x, y, vx, vy, owner or 0)
    lab.poke(s, 0x89, "u8", 0)
    return s
  end

  -- A: hitstop buffering. p1 killed by a loose sword; p0 (free, idle armed) presses jump or attack at k.
  lab.section("A hitstop buffer")
  local function setupA(kill)
    lab.reset()
    C.put(0, 700, 1, true)
    C.put(1, 900, -1, false)
    lab.run(10, nil, nil, { log = false })
    if kill then lethal(890, 139.85, 1.0, -0.075, 0) end
  end
  for _, btn in ipairs({ "jump", "attack" }) do
    for _, kill in ipairs({ true, false }) do
      local line = {}
      for k = 1, 26 do
        setupA(kill)
        local D, fz0, fz1, first
        lab.run(40, { { k, k, btn } }, nil, { log = false, each = function(t)
          if not D and lab.p(1).dead then D = t end
          local f = C.freeze()
          if f > 0 then fz0 = fz0 or t; fz1 = t end
          if not first then
            if btn == "jump" and lab.p(0).vy < -1 then first = t end
            if btn == "attack" and sname(0) == "stab" then first = t end
          end
        end })
        line[#line + 1] = ("%d>%s"):format(k, tostring(first))
        if k == 1 then lab.note(("A %s kill=%s: victim dead tick %s, freeze counter >0 on ticks %s..%s"):format(btn, tostring(kill), tostring(D), tostring(fz0), tostring(fz1))) end
      end
      lab.note(("A %s kill=%s press>action: %s"):format(btn, tostring(kill), table.concat(line, " ")))
    end
  end
  -- A2: held through (press at k and keep holding)
  for _, btn in ipairs({ "jump", "attack" }) do
    local line = {}
    for k = 1, 20 do
      setupA(true)
      local first
      lab.run(40, { { k, 40, btn } }, nil, { log = false, each = function(t)
        if not first then
          if btn == "jump" and lab.p(0).vy < -1 then first = t end
          if btn == "attack" and sname(0) == "stab" then first = t end
        end end })
      line[#line + 1] = ("%d>%s"):format(k, tostring(first))
    end
    lab.note(("A2 held %s from k: %s"):format(btn, table.concat(line, " ")))
  end

  -- B: double KO hitstop, and two kills one tick apart
  lab.section("B double KO hitstop")
  for _, lag in ipairs({ 0, 1, 2, 3, 6 }) do
    lab.reset()
    C.put(0, 700, 1, false)
    C.put(1, 900, -1, false)
    lab.run(10, nil, nil, { log = false })
    lethal(690, 139.85, 1.0, -0.075, 1)
    lethal(890 - lag, 139.85, 1.0, -0.075, 0)
    local fz = {}
    local d0, d1
    lab.run(30, nil, nil, { log = false, each = function(t)
      if not d0 and lab.p(0).dead then d0 = t end
      if not d1 and lab.p(1).dead then d1 = t end
      fz[#fz + 1] = C.freeze()
    end })
    lab.note(("B lag %d: dead p0 t%s p1 t%s; freeze per tick: %s; leader %s"):format(lag, tostring(d0), tostring(d1), table.concat(fz, ","), tostring(lab.leader())))
  end

  -- C: respawn. p1 killed at t0 (lab.kill: no hitstop), respawns at t120.
  lab.section("C respawn buffers")
  local cases = {
    { "tap jump", function(k) return { { k, k, "jump" } } end },
    { "hold jump", function(k) return { { k, 200, "jump" } } end },
    { "tap attack", function(k) return { { k, k, "attack" } } end },
    { "hold attack", function(k) return { { k, 200, "attack" } } end },
    { "hold up", function(k) return { { k, 200, "up" } } end },
    { "hold down", function(k) return { { k, 200, "down" } } end },
  }
  for _, cs in ipairs(cases) do
    local line = {}
    for _, k in ipairs({ 100, 110, 115, 118, 119, 120, 121, 122, 125, 127, 128, 130 }) do
      lab.reset()
      C.put(0, 700, 1, true)
      C.put(1, 900, -1, true)
      lab.run(10, nil, nil, { log = false })
      lab.kill(1)
      local R, first, vyR, st
      lab.run(170, nil, cs[2](k), { log = false, each = function(t)
        local p = lab.p(1)
        if not R and t > 2 and not p.dead then R = t; vyR = p.vy end
        if R and not first then
          local s = sname(1)
          if (s == "stab" or s == "throw" or (p.vy < -1 and t > R)) then first = t; st = s end
        end
      end })
      line[#line + 1] = ("k%d:R%s vy%.2f act%s(%s)"):format(k, tostring(R), vyR or 0, tostring(first), tostring(st))
    end
    lab.note(("C %s: %s"):format(cs[1], table.concat(line, " | ")))
  end

  -- D: countdown (poke 90 into the start countdown)
  lab.section("D countdown")
  for _, cs in ipairs({ { "tap jump", function(k) return { { k, k, "jump" } } end }, { "hold jump", function(k) return { { k, 200, "jump" } } end },
                        { "tap attack", function(k) return { { k, k, "attack" } } end }, { "hold right", function(k) return { { k, 200, "right" } } end } }) do
    local line = {}
    for _, k in ipairs({ 1, 70, 80, 85, 88, 89, 90, 91, 92, 95, 99, 100 }) do
      lab.reset()
      C.put(0, 700, 1, true)
      C.put(1, 900, -1, true)
      lab.run(10, nil, nil, { log = false })
      lab.poke(0x542048, 0, "i32", 90)
      local live, first
      lab.run(130, cs[2](k), nil, { log = false, each = function(t)
        if not live and lab.peek(0x542048, 0, "i32") == 0 then live = t end
        local p = lab.p(0)
        if not first and (p.vy < -1 or sname(0) == "stab" or math.abs(p.vx) > 0.1) then first = t end
      end })
      line[#line + 1] = ("k%d:live%s act%s"):format(k, tostring(live), tostring(first))
    end
    lab.note(("D %s: %s"):format(cs[1], table.concat(line, " | ")))
  end

  -- E: stun. p0 unarmed punches p1 unarmed (gap 14). p1 presses at k.
  lab.section("E stun buffers")
  local function setupE()
    lab.reset()
    C.put(0, 800, 1, false)
    C.put(1, 814, -1, false)
    lab.run(10, nil, nil, { log = false })
  end
  setupE()
  lab.run(30, { { 1, 1, "attack" } }, nil, { log = false, each = function(t)
    lab.note(("E trace t%d p0 %s frz%d | p1 %s hp%d frz%d 99=%d jb%d ab%d"):format(t, sname(0), C.frz(0), sname(1), C.hp(1), C.frz(1), lab.peek(1, 0x99, "i8"), lab.p(1).jump_buf, lab.p(1).attack_buf))
  end })
  for _, btn in ipairs({ "jump", "attack" }) do
    local line = {}
    for k = 1, 20 do
      setupE()
      local first
      lab.run(40, { { 1, 1, "attack" } }, { { k, k, btn } }, { log = false, each = function(t)
        local s = sname(1)
        if not first and t > 1 and ((btn == "jump" and lab.p(1).vy < -1) or (btn == "attack" and (s == "punch" or s == "kick"))) then first = t end
      end })
      line[#line + 1] = ("%d>%s"):format(k, tostring(first))
    end
    lab.note(("E stunned victim %s press>action: %s"):format(btn, table.concat(line, " ")))
  end
  -- attacker's own 0x0D freeze after its punch hits: p0 presses jump at k
  local line = {}
  for k = 1, 20 do
    setupE()
    local first
    lab.run(40, { { 1, 1, "attack" }, { k, k, "jump" } }, nil, { log = false, each = function(t)
      if not first and lab.p(0).vy < -1 then first = t end end })
    line[#line + 1] = ("%d>%s"):format(k, tostring(first))
  end
  lab.note(("E puncher jump press>takeoff: %s"):format(table.concat(line, " ")))
end
