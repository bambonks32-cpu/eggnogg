-- slide pickup
return function(lab)
  local C = lab.include("common")
  local F = C.F
  C.reset(lab)
  lab.place(0, { x = 600, sword = false, facing = 1 }); C.park(lab, 1, 1040, true)
  C.q(lab, 12)
  local S = lab.save()

  -- 0. how speed builds while running unarmed: vx after R ticks of right
  lab.section("run-up speeds")
  local speeds = {}
  lab.load(S)
  local line = {}
  lab.run(40, "right", nil, { log = false, each = function(t, lab) speeds[t] = lab.p(0).vx; line[#line + 1] = F("%d:%.3f", t, lab.p(0).vx) end })
  lab.note("unarmed run vx by tick: " .. table.concat(line, " "))

  -- 1. what does down+jump do after R ticks of running (R = 1..30); input variants
  local function entry(R, variant)
    lab.load(S)
    local spec
    if variant == "same" then spec = { { 1, 80, "right" }, { R + 1, 80, "down" }, { R + 1, R + 1, "jump" } }
    elseif variant == "down1st" then spec = { { 1, 80, "right" }, { R - 2, 80, "down" }, { R + 1, R + 1, "jump" } }
    elseif variant == "jump1st" then spec = { { 1, 80, "right" }, { R + 2, 80, "down" }, { R + 1, R + 1, "jump" } }
    elseif variant == "noright" then spec = { { 1, R, "right" }, { R + 1, 80, "down" }, { R + 1, R + 1, "jump" } }
    end
    local res
    lab.run(R + 6, spec, nil, { log = false, each = function(t, lab)
      if t == R + 1 or (variant == "jump1st" and t == R + 2) then
        local s = C.sname(lab, 0)
        if s == "duck" or s == "jump" then
          if not res then res = s .. (lab.peek(0, 0x88, "u8") == 1 and "S" or "") .. F("%.2f", math.abs(lab.p(0).vx)) end
        end
      end
    end })
    return res or ("-" .. C.sname(lab, 0):sub(1, 2))
  end
  lab.table("entry after R ticks running right: duckS=slide, duck=stand duck, number = |vx| at entry", lab.range(1, 16), { "same", "down1st", "jump1st", "noright" },
    function(R, v) return entry(R, v) end, { corner = "R\\input" })

  -- 2. slide speed trace with and without a sword in the path, at several run-ups
  lab.section("slide traces")
  for _, R in ipairs({ 6, 8, 10, 14, 20, 30 }) do
    for _, withs in ipairs({ false, true }) do
      lab.load(S)
      local armedt, trace = nil, {}
      lab.run(R + 70, { { 1, 200, "right" }, { R + 1, 200, "down" }, { R + 1, R + 1, "jump" } }, nil, { log = false, each = function(t, lab)
        if t == R and withs then C.lying(lab, lab.p(0).x + 30) end
        local p = lab.p(0)
        if t >= R and t <= R + 60 then trace[#trace + 1] = F("%.3f", p.vx) end
        if p.sword and not armedt then armedt = t - R; trace[#trace] = trace[#trace] .. "*" end
      end })
      lab.note(F("R=%d sword=%s armed at slide tick %s | vx from tick R: %s", R, tostring(withs), tostring(armedt), table.concat(trace, " ")))
    end
  end

  -- 3. pickup reach ahead during a slide: sword lying at distance D ahead of the slide start
  lab.section("slide reach")
  for _, R in ipairs({ 6, 10, 30 }) do
    local rows = {}
    for D = 0, 120, 4 do
      lab.load(S)
      local x0, armedt, ax, sx
      local sw
      lab.run(R + 400, { { 1, 900, "right" }, { R + 1, 900, "down" }, { R + 1, R + 1, "jump" } }, nil, { log = false, each = function(t, lab)
        if t == R then x0 = lab.p(0).x; sw = C.lying(lab, x0 + D) ; sx = x0 + D end
        if lab.p(0).sword and not armedt then armedt = t - R; ax = lab.p(0).x end
      end, stop = function(t, lab) return armedt ~= nil end })
      rows[#rows + 1] = F("D%d:t%s(gap %.1f)", D, tostring(armedt), ax and (sx - ax) or -99)
    end
    lab.note(F("R=%d: %s", R, table.concat(rows, " ")))
  end
  -- slide reach behind the player (sword behind start)
  for _, D in ipairs({ -4, -8, -11, -12, -14 }) do
    lab.load(S)
    local armedt, x0
    lab.run(40, { { 1, 900, "right" }, { 21, 900, "down" }, { 21, 21, "jump" } }, nil, { log = false, each = function(t, lab)
      if t == 20 then x0 = lab.p(0).x; C.lying(lab, x0 + D) end
      if lab.p(0).sword and not armedt then armedt = t - 20 end
    end })
    lab.note(F("sword %d px behind slide start (R=20): armed at slide tick %s", D, tostring(armedt)))
  end

  -- 4. vertical reach during slide (floating swords at height dy above floor-level offsets), sword 40 px ahead
  local function slide_dy(dy, R)
    lab.load(S)
    local armedt
    lab.run(R + 40, { { 1, 900, "right" }, { R + 1, 900, "down" }, { R + 1, R + 1, "jump" } }, nil, { log = false, each = function(t, lab)
      if t == R then local p = lab.p(0); C.float(lab, p.x + 40, p.y + dy) end
      if lab.p(0).sword and not armedt then armedt = t - R end
    end })
    return armedt and tostring(armedt) or "."
  end
  lab.table("slide (R=20) through a floating sword 40px ahead at height dy (sword y - feet y): tick armed", { -2, -0.5, 0.2, 2, 4, 6, 8, 10, 12, 12.9, 13.1, 14 }, { 20 },
    function(dy, R) return slide_dy(dy, R) end, { corner = "dy" })

  -- 5. attack after slide pickup: sword right at the start so pickup on tick 1
  lab.section("slide attack timing")
  local function slide_att(k, downrel, extra)
    lab.load(S)
    local armedt, att, st
    local spec = { { 1, 900, "right" }, { 21, downrel or 900, "down" }, { 21, 21, "jump" }, { 20 + k, 20 + k, "attack" } }
    if extra then for _, e in ipairs(extra) do spec[#spec + 1] = e end end
    lab.run(80, spec, nil, { log = false, each = function(t, lab)
      if t == 20 then C.lying(lab, lab.p(0).x + 6) end
    end, stop = function(t, lab)
      if lab.p(0).sword and not armedt then armedt = t - 20 end
      local s = C.sname(lab, 0)
      if t > 20 and (s == "stab" or s == "throw" or s == "punch" or s == "kick") then att = t - 20; st = s .. F("(vx %.2f)", lab.p(0).vx); return true end
    end })
    return F("armed %s att %s %s", tostring(armedt), tostring(att), tostring(st))
  end
  for _, k in ipairs({ 1, 5, 6, 7, 10, 15, 16, 17, 20 }) do
    lab.note(F("attack at slide tick %2d: down held: %s | down released tick 1: %s | down released at 16: %s", k,
      slide_att(k), slide_att(k, 21), slide_att(k, 35)))
  end
  -- throw after slide: keep right, release down at 16, attack held from k
  for _, k in ipairs({ 10, 14, 16, 17, 18, 19, 20, 22 }) do
    lab.load(S)
    local att, st
    lab.run(90, { { 1, 900, "right" }, { 21, 35, "down" }, { 21, 21, "jump" }, { 20 + k, 20 + k + 20, "attack" } }, nil, { log = false, each = function(t, lab)
      if t == 20 then C.lying(lab, lab.p(0).x + 6) end
    end, stop = function(t, lab)
      local s = C.sname(lab, 0)
      if t > 20 and (s == "stab" or s == "throw" or s == "punch" or s == "kick") and not att then att = t - 20; st = s; return true end
    end })
    lab.note(F("slide pickup, down released at slide tick 15, right held, attack held from %d: %s at %s", k, tostring(st), tostring(att)))
  end
  -- state trace after releasing down at various slide ticks
  for _, r in ipairs({ 1, 10, 15, 16, 20 }) do
    lab.load(S)
    local tr = {}
    lab.run(45, { { 1, 900, "right" }, { 21, 20 + r, "down" }, { 21, 21, "jump" } }, nil, { log = false, each = function(t, lab)
      if t == 20 then C.lying(lab, lab.p(0).x + 6) end
      if t > 20 then tr[#tr + 1] = C.sname(lab, 0):sub(1, 2) .. (lab.peek(0, 0x88, "u8") == 1 and "S" or "") end
    end })
    lab.note(F("down held slide ticks 1..%d then released (right held): %s", r, table.concat(tr, " ")))
  end

  -- 6. two swords on the path
  lab.section("two swords")
  for _, gap in ipairs({ 0, 4, 10, 20 }) do
    lab.load(S)
    local armedt
    lab.run(80, { { 1, 900, "right" }, { 21, 900, "down" }, { 21, 21, "jump" } }, nil, { log = false, each = function(t, lab)
      if t == 20 then local x = lab.p(0).x; C.lying(lab, x + 30); C.lying(lab, x + 30 + gap) end
      if lab.p(0).sword and not armedt then armedt = t - 20 end
    end })
    local left = #C.swords(lab)
    lab.note(F("two swords %d px apart: armed slide tick %s, swords left on floor %d", gap, tostring(armedt), left))
  end
end
