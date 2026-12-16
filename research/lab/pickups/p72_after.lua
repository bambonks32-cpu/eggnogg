-- session 2, part B1: what you can do right after each kind of pickup, and the fastest input orders
return function(lab)
  local C = lab.include("common")
  local F = C.F
  C.reset(lab)
  lab.place(0, { x = 640, sword = false, facing = 1 }); lab.place(1, { x = 545, sword = true, facing = 1 })
  C.q(lab, 12)
  local S = lab.save()

  -- generic trial: inputs given by fn(t) for P0, setup(t) called each tick before; returns events
  local function trial(n, inputs, each)
    lab.load(S)
    local r = { }
    local prev = lab.p(0).sword
    lab.run(n, inputs, nil, { log = false, each = function(t, lab)
      if each then each(t, lab) end
      local p = lab.p(0)
      local s = C.sname(lab, 0)
      if p.sword and not prev and not r.pick then r.pick = t; r.pickstate = s end
      if r.pick and not p.sword and prev and not r.rel then r.rel = t end
      if r.pick and s == "throw" and not r.wind then r.wind = t end
      if r.pick and s == "stab" and not r.stab then r.stab = t end
      if r.pick and s == "jump" and not r.jump then r.jump = t end
      if r.pick and s == "run" and not r.run then r.run = t end
      if r.pick and s == "stance" and not r.stance then r.stance = t end
      prev = p.sword
    end })
    return r
  end
  local function fmt(r) return F("pick%s wind%s rel%s stab%s run%s jump%s", tostring(r.pick), tostring(r.wind), tostring(r.rel), tostring(r.stab), tostring(r.run), tostring(r.jump)) end

  -- 1. SLIDE pickup: run 20, slide on 21, sword spawned 20 px ahead at t20 (taken about slide tick 2-4)
  lab.section("after slide pickup")
  local function slide_in(t, lab) if t == 20 then C.lying(lab, lab.p(0).x + 20) end end
  -- 1a. down released at r, attack tapped (held 20) at a; right held throughout
  local best = {}
  for _, r in ipairs({ 21, 22, 25, 28, 30, 33, 35, 36, 37, 38, 40, 45 }) do
    local row = {}
    local bestrel
    for a = 22, 60 do
      local res = trial(110, function(t)
        local b = "right"
        if t >= 21 and t <= r then b = b .. "+down" end
        if t == 21 then b = b .. "+jump" end
        if t >= a and t < a + 20 then b = b .. "+attack" end
        return b
      end, slide_in)
      if res.rel and (not bestrel or res.rel < bestrel.rel) then bestrel = { a = a, rel = res.rel, wind = res.wind, pick = res.pick } end
      row[#row + 1] = res.rel and tostring(res.rel - 21) or (res.stab and "s" or ".")
    end
    lab.note(F("slide@21, down held to %d, attack held 20 from a=22..60 -> release tick-21 (s=stab): %s", r, table.concat(row, " ")))
    if bestrel then lab.note(F("   best: down to %d, attack at %d (slide tick %d): picked %d, wind-up %d, release %d = slide tick %d", r, bestrel.a, bestrel.a - 20, bestrel.pick, bestrel.wind, bestrel.rel, bestrel.rel - 20)) end
  end
  -- 1b. attack held continuously from before the pickup (no new press)
  for _, from in ipairs({ 15, 21, 23, 30 }) do
    local res = trial(110, function(t)
      local b = "right"
      if t >= 21 and t <= 36 then b = b .. "+down" end
      if t == 21 then b = b .. "+jump" end
      if t >= from then b = b .. "+attack" end
      return b
    end, slide_in)
    lab.note(F("slide, attack HELD from tick %d to the end: %s", from, fmt(res)))
  end
  -- 1c. jump out of the slide then air throw: release down at r, jump at j, attack at j+1 (held 20)
  for _, r in ipairs({ 21, 25, 30, 35, 36 }) do
    local row = {}
    for j = r + 1, r + 14 do
      local res = trial(110, function(t)
        local b = "right"
        if t >= 21 and t <= r then b = b .. "+down" end
        if t == 21 or t == j then b = b .. "+jump" end
        if t >= j + 1 and t < j + 21 then b = b .. "+attack" end
        return b
      end, slide_in)
      row[#row + 1] = F("j%d:%s/%s", j, res.jump and tostring(res.jump) or "-", res.rel and tostring(res.rel - 20) or ".")
    end
    lab.note(F("slide, down to %d, jump at j, attack from j+1: jumpstate/release slide-tick: %s", r, table.concat(row, " ")))
  end
  -- 1d. no pickup control: same slide without a sword, when can you run / jump? (does the pickup change the lock?)
  for _, withs in ipairs({ false, true }) do
    local row = {}
    for r = 22, 40, 2 do
      local res = trial(80, function(t)
        local b = "right"
        if t >= 21 and t <= r then b = b .. "+down" end
        if t == 21 then b = b .. "+jump" end
        return b
      end, withs and slide_in or function(t, lab) if t == 20 then C.lying(lab, lab.p(0).x + 20) end; if t == 20 then end end)
      -- without the sword we cannot detect 'pick'; measure run start directly
      lab.load(S)
      local runt, picked
      lab.run(80, function(t)
        local b = "right"
        if t >= 21 and t <= r then b = b .. "+down" end
        if t == 21 then b = b .. "+jump" end
        return b
      end, nil, { log = false, each = function(t, lab)
        if withs and t == 20 then C.lying(lab, lab.p(0).x + 20) end
        if t > 21 and not runt and C.sname(lab, 0) == "run" then runt = t end
        if lab.p(0).sword then picked = true end
      end })
      row[#row + 1] = F("r%d:run@%s%s", r, tostring(runt), picked and "*" or "")
    end
    lab.note(F("slide %s sword: down held to r, right held; first run tick: %s", withs and "WITH" or "without", table.concat(row, " ")))
  end

  -- 2. DUCK pickup (standing, sword 4 px ahead), then: right from d, attack from a
  lab.section("after duck pickup")
  local function duck_in(t, lab) if t == 1 then end end
  local function duck_trial(r, d, a, jumpat)
    lab.load(S)
    C.lying(lab, lab.p(0).x + 4)
    local res = {}
    local prev = false
    lab.run(80, function(t)
      local b = ""
      if t <= r then b = b .. "+down" end
      if t == 1 or t == jumpat then b = b .. "+jump" end
      if d and t >= d then b = b .. "+right" end
      if a and t >= a and t < a + 20 then b = b .. "+attack" end
      return b
    end, nil, { log = false, each = function(t, lab)
      local p = lab.p(0); local s = C.sname(lab, 0)
      if p.sword and not prev and not res.pick then res.pick = t end
      if res.pick and not p.sword and not res.rel then res.rel = t end
      if s == "throw" and not res.wind then res.wind = t end
      if s == "stab" and not res.stab then res.stab = t end
      if s == "jump" and not res.jump then res.jump = t end
      if s == "run" and not res.run then res.run = t end
      prev = p.sword
    end })
    return res
  end
  local bestd
  for _, r in ipairs({ 1, 5, 10, 15, 16, 17 }) do
    for _, d in ipairs({ 2, 10, 15, 16, 17, 18 }) do
      local row, b = {}, nil
      for a = 2, 30 do
        local res = duck_trial(r, d, a)
        row[#row + 1] = res.rel and tostring(res.rel) or (res.stab and "s" or ".")
        if res.rel and (not b or res.rel < b.rel) then b = { a = a, rel = res.rel, wind = res.wind } end
      end
      lab.note(F("duck@1 down to %d right from %d, attack a=2..30 -> release tick: %s", r, d, table.concat(row, " ")))
      if b and (not bestd or b.rel < bestd.rel) then bestd = { r = r, d = d, a = b.a, rel = b.rel, wind = b.wind } end
    end
  end
  if bestd then lab.note(F("BEST duck->throw: down to %d, right from %d, attack at %d: wind-up %d release %d", bestd.r, bestd.d, bestd.a, bestd.wind, bestd.rel)) end
  -- duck pickup -> jump -> air throw
  local row = {}
  for j = 2, 20 do
    local res = duck_trial(1, nil, j + 1, j)
    row[#row + 1] = F("j%d:%s/%s", j, tostring(res.jump), tostring(res.rel))
  end
  lab.note("duck@1 (down 1 tick), jump at j, attack from j+1: jump state tick / release: " .. table.concat(row, " "))
  local row2 = {}
  for r = 1, 17 do
    local res = duck_trial(r, nil, nil, r + 1)
    row2[#row2 + 1] = F("r%d:%s", r, tostring(res.jump))
  end
  lab.note("duck@1, down to r, jump at r+1: first jump-state tick: " .. table.concat(row2, " "))
  -- fleche after duck: right + attack tap
  local row3 = {}
  for a = 14, 22 do
    local res = duck_trial(15, 16, a)
    row3[#row3 + 1] = F("a%d:wind%s stab%s rel%s", a, tostring(res.wind), tostring(res.stab), tostring(res.rel))
  end
  lab.note("duck@1 down to 15, right from 16, attack held 20 from a: " .. table.concat(row3, " "))

  -- 3. AIR catch of a falling harmless sword, then attack at catch+k: release tick
  lab.section("after air catch")
  for _, k in ipairs({ -2, -1, 0, 1, 2, 3, 5 }) do
    lab.load(S)
    local res, prev = {}, false
    lab.run(80, function(t)
      local b = ""
      if t == 1 then b = "jump" end
      if res.pick and t >= res.pick + k and t < res.pick + k + 20 then b = b .. "+attack" end
      if not res.pick and k <= 0 and t >= 24 + k and t < 44 then b = b .. "+attack" end
      return b
    end, nil, { log = false, each = function(t, lab)
      if t == 10 then C.spawn(lab, lab.p(0).x + 2, lab.p(0).y - 20, 0, 1.0, 120) end
      local p = lab.p(0); local s = C.sname(lab, 0)
      if p.sword and not prev and not res.pick then res.pick = t end
      if res.pick and not p.sword and not res.rel then res.rel = t end
      if res.pick and s == "throw" and not res.wind then res.wind = t end
      prev = p.sword
    end })
    lab.note(F("air catch, attack from catch%+d: catch %s wind-up %s release %s", k, tostring(res.pick), tostring(res.wind), tostring(res.rel)))
  end
end
