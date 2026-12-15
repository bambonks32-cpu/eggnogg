-- c7: corpses, overlapping bodies, hop-lock escapes and relaunch variants, mode differences
return function(L) lab = L
  lab.section("A corpses")
  -- A1 natural kill by kick from behind (victim at 50 HP): corpse slide vs normal knock
  for _, hp in ipairs({ 50, 100 }) do
    setup2(0, 760, 1, 1, 788, 1)
    lab.poke(1, 0x9A, "i8", hp)
    local x0 = lab.p(1).x
    local r = trial(0, 1, { { 1, 1, "attack" } }, nil, 100)
    N("CORPSE kick-behind on victim hp%d: dead t%s, victim dx after 100 ticks %.1f, y %.2f, state %s", hp, tostring(r.vdead), lab.p(1).x - x0, lab.p(1).y, S(1))
  end
  -- A2 walk into a corpse / kick a corpse / hop through
  for _, act in ipairs({ { "walk", "T" }, { "run", "T" }, { "kick", { { 1, 1, "attack" } } }, { "hop", { { 1, 1, "down+T+jump+attack" } } }, { "slide", { { 1, 20, "T" }, { 21, 21, "down+jump" }, { 21, 60, "down" } } } }) do
    setup2(0, 740, 1, 1, 790, -1)
    lab.kill(1)
    lab.run(8, nil, nil, { log = false })
    local cx0 = lab.p(1).x
    if act[1] == "kick" then put(0, lab.p(1).x - 26, 1, false); lab.run(2, nil, nil, { log = false }) end
    if act[1] == "hop" then put(0, lab.p(1).x - 28, 1, false); lab.run(2, nil, nil, { log = false }) end
    local minx, maxx = 1e9, -1e9
    trial(0, 1, act[2], nil, 70, { each = function(t) local x = lab.p(0).x; if x > maxx then maxx = x end end })
    N("CORPSE %-5s: corpse x %.1f -> %.1f (moved %.1f); attacker max x %.1f (passes corpse: %s); attacker state %s", act[1], cx0, lab.p(1).x, lab.p(1).x - cx0, maxx, tostring(maxx > cx0 + 2), S(0))
  end
  lab.section("B overlapping / same-tick")
  for _, ff in ipairs({ { 1, -1, "facing each other" }, { 1, 1, "both face right" }, { -1, 1, "back to back" } }) do
    local s = {}
    for _, gap in ipairs({ -6, -2, 0, 2, 4, 8, 12, 16, 24, 28 }) do
      for _, who in ipairs({ "both", "p0", "p1" }) do
        lab.reset(); put(0, 760, ff[1], false); put(1, 760 + gap, ff[2], false)
        lab.run(1, nil, nil, { log = false })
        local x0, x1 = lab.p(0).x, lab.p(1).x
        local i0 = (who == "both" or who == "p0") and { { 1, 1, "attack" } } or nil
        local i1 = (who == "both" or who == "p1") and { { 1, 1, "attack" } } or nil
        local r = rec(40, i0, i1)
        s[#s + 1] = fmt("g%d/%s:%s|%s(%.0f)", gap, who, hs(r.p[0]), hs(r.p[1]), x1 - x0)
      end
    end
    N("OVERLAP %s: %s", ff[3], table.concat(s, " "))
  end
  lab.section("C hop lock: escapes and relaunch variants")
  local REL = { "down+T+jump+attack", "up+T+jump+attack", "T+jump+attack", "down+T+attack", "up+T+attack", "T+attack" }
  local ESC = { passive = nil, up = "up", down = "down", upjump = "UPJ", backrun = "A", towardup = "T+up", duckmash = "DM" }
  for _, en in ipairs({ "passive", "up", "down", "upjump", "backrun", "towardup", "duckmash" }) do
    local out = {}
    for _, rel in ipairs(REL) do
      setup2(0, 700, 1, 1, 728, -1)
      local e = ESC[en]
      local iv = nil
      if e == "UPJ" then iv = function(t) if t > 10 then return (t % 2 == 0) and "up+jump" or "up" end end
      elseif e == "DM" then iv = function(t) if t > 10 then return (t % 2 == 0) and "down+jump" or "down" end end
      elseif e then iv = function(t) if t > 10 then return e end end end
      local r = trial(0, 1, function(t) if t == 1 then return "down+T+jump+attack" end return (t % 2 == 1) and rel or rel:gsub("%+?attack", ""):gsub("%+?jump", "") end, iv, 240, { vdirf = -1 })
      out[#out + 1] = fmt("%s:[%s]%s%s", rel, table.concat(r.hits, ","), r.vdead and ("K" .. r.vdead) or "", r.adead and "X" or "")
    end
    N("LOCK victim=%-8s %s", en, table.concat(out, "  "))
  end
  lab.section("D respawn / mode")
  setup2(0, 700, 1, 1, 800, -1)
  lab.kill(1)
  local rt
  lab.run(300, nil, nil, { log = false, stop = function(t) if not lab.p(1).dead and not rt then rt = t end return rt and t > rt + 20 end })
  N("MODE after kill: p1 respawned t%s hp%d sword=%s x%.1f; p0 sword=%s", tostring(rt), HP(1), tostring(lab.p(1).sword), lab.p(1).x, tostring(lab.p(0).sword))
  setup2(0, 760, 1, 1, 788, 1)
  local r = trial(0, 1, { { 1, 1, "attack" } }, nil, 60)
  N("MODE kick behind gap28: hits[%s]", table.concat(r.hits, ","))
  setup2(0, 760, 1, 1, 774, -1)
  r = trial(0, 1, { { 1, 60, "up" }, { 4, 4, "up+attack" } }, nil, 60)
  N("MODE punch up gap14: hits[%s]", table.concat(r.hits, ","))
end
