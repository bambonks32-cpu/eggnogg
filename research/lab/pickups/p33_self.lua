-- throwing and catching your own sword; catch -> throw volley
return function(lab)
  local C = lab.include("common")
  local F = C.F
  C.reset(lab)
  lab.place(0, { x = 700, sword = true, facing = 1 }); C.park(lab, 1, 1040, true)
  C.q(lab, 12)
  local S = lab.save()
  local AIM = { neutral = nil, up = "up", down = "down" }
  -- throw spec: right 1..runT, attack 2..20, aim held 1..20; then after-release inputs
  local function trial(aim, dir, k, runT, extra)
    lab.load(S)
    runT = runT or 17
    local spec = { { 1, runT, "right" }, { 2, 20, "attack" } }
    if AIM[aim] then spec[#spec + 1] = { 1, 17, AIM[aim] } end
    if dir then spec[#spec + 1] = { 18, 300, dir } end
    if k then spec[#spec + 1] = { k, k, "jump" } end
    if extra then for _, e in ipairs(extra) do spec[#spec + 1] = e end end
    local thrown, caught, dead, how
    lab.run(220, spec, nil, { log = false, stop = function(t, lab)
      local p = lab.p(0)
      if p.dead then dead = t; return true end
      if not p.sword and not thrown then thrown = t end
      if thrown and p.sword then caught = t; how = C.sname(lab, 0); return true end
    end })
    return thrown, caught, dead, how
  end
  -- recon of own throws
  for _, aim in ipairs({ "neutral", "up", "down" }) do
    for _, runT in ipairs({ 1, 17 }) do
      local th, ca, de = trial(aim, nil, nil, runT)
      lab.note(F("aim %s run %d: released %s, auto-caught %s, died %s", aim, runT, tostring(th), tostring(ca), tostring(de)))
    end
  end
  -- grid: dir after release x jump tick
  for _, aim in ipairs({ "up", "down", "neutral" }) do
    for _, runT in ipairs({ 1, 17 }) do
      lab.section(F("self catch aim %s run %d", aim, runT))
      for _, dir in ipairs({ "none", "right", "left" }) do
        local s, wins = {}, {}
        for k = 17, 136 do
          local th, ca, de = trial(aim, dir ~= "none" and dir or nil, k, runT)
          local c = ca and "C" or (de and "D" or ".")
          s[#s + 1] = c
          if ca then wins[#wins + 1] = F("%d(+%d,c@%d)", k, k - th, ca) end
        end
        lab.note(F("%-5s jump k=17..136: %s", dir, table.concat(s)))
        if #wins > 0 then lab.note("   catches (jump tick, after release, catch tick): " .. table.concat(wins, " ")) end
      end
      -- slide/duck pickup after it lands
      local s = {}
      for k = 18, 130, 2 do
        local th, ca, de = trial(aim, nil, nil, runT, { { k, 300, "down" }, { k, k, "jump" } })
        s[#s + 1] = ca and "C" or (de and "D" or ".")
      end
      lab.note("stand, duck at k=18..130 step 2: " .. table.concat(s))
    end
  end

  -- volley: catch an incoming sword in the air and throw at once
  lab.section("volley")
  C.reset(lab)
  lab.place(0, { x = 600, sword = false, facing = 1 }); lab.place(1, { x = 750, sword = true, facing = -1 })
  C.q(lab, 12)
  local V = lab.save()
  -- from p32: D150 neutral, jump_toward k 6..11 catches. Use jump at k=8 + right, then attack at various ticks
  for _, at in ipairs({ -99, 30, 35, 38, 39, 40, 41, 42, 43, 45, 50 }) do
    lab.load(V)
    local caught, wind, rel, p1dead
    local seen = {}
    for _, s in ipairs(C.swords(lab)) do seen[s.ptr] = true end
    local spec = { { 8, 8, "jump" }, { 8, 60, "right" } }
    if at > 0 then spec[#spec + 1] = { at, at + 20, "attack" } end
    lab.run(160, spec, { { 1, 17, "left" }, { 2, 25, "attack" } }, { log = false, each = function(t, lab)
      local p = lab.p(0)
      if p.sword and not caught then caught = t end
      if caught and C.sname(lab, 0) == "throw" and not wind then wind = t end
      if wind and not p.sword and not rel then rel = t end
      if lab.p(1).dead and not p1dead then p1dead = t end
    end })
    lab.note(F("attack held from %d: caught %s, throw wind-up %s, release %s, p1 dead %s, p0 grounded at end %s", at, tostring(caught), tostring(wind), tostring(rel), tostring(p1dead), tostring(lab.p(0).grounded)))
  end
end
