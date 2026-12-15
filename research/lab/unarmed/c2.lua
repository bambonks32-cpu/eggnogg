-- c2: pushing details, push-and-stop into pit, victim escapes, hop chain into the pit from far (ENV=pits, edge 880)
local function line(a, v, beh, gap, ia, iv, d0, d1, step, n)
  local s, fp, lp = "", nil, nil
  for d = d0, d1, step do
    setup2(a, 880 - d - gap, 1, v, 880 - d, beh and 1 or -1)
    local r = trial(a, v, ia, iv, n or 200)
    local c = tcode(r); s = s .. c
    if c == "P" then fp = fp or d; lp = d end
  end
  return s, fp, lp
end
return function(L) lab = L
  lab.section("A push trace")
  setup2(0, 787, 1, 1, 800, -1)
  lab.run(30, "right", nil, { log = false, each = function(t) local p, q = lab.p(0), lab.p(1)
    N("PUSHTR walk t%d A x%.2f vx%.2f %s | V x%.2f vx%.2f %s gap%.2f", t, p.x, p.vx, S(0), q.x, q.vx, S(1), q.x - p.x) end })
  setup2(0, 720, 1, 1, 800, -1)
  lab.run(60, "right", nil, { log = false, each = function(t) local p, q = lab.p(0), lab.p(1)
    if q.x - p.x < 16 or t % 10 == 0 then N("PUSHTR run t%d A x%.2f vx%.2f %s | V x%.2f vx%.2f %s gap%.2f", t, p.x, p.vx, S(0), q.x, q.vx, S(1), q.x - p.x) end end })
  -- B push and stop: walk/run toward for k ticks then nothing
  lab.section("B push-and-stop")
  for _, st in ipairs({ { "walk", 13 }, { "run", 80 } }) do
    for _, k in ipairs({ 5, 10, 15, 20, 25, 30, 35, 40, 50, 60, 70, 80 }) do
      local s, fp, lp = line(0, 1, false, st[2], { { 1, k, "T" } }, nil, 0, 60, 2)
      N("PUSHSTOP %s gap%d hold T %2d ticks: d=0..60/2 %s | P d=%s..%s", st[1], st[2], k, s, tostring(fp), tostring(lp))
    end
  end
  -- push by jumping into / sliding / crawling / backing into
  for _, m in ipairs({ { "jumpT", 30, { { 1, 1, "T+jump" }, { 1, 30, "T" } } }, { "hopkickmiss", 13, { { 1, 1, "down+T+jump+attack" } } },
      { "backinto", 13, { { 1, 1, "A" } } }, { "crawlT", 13, { { 1, 1, "down+jump" }, { 1, 120, "down" }, { 20, 120, "down+T" } } } }) do
    local s, fp, lp = line(0, 1, false, m[2], m[3], nil, 0, 40, 2)
    N("PUSHOTHER %-12s gap%d d=0..40/2 %s | P d=%s..%s", m[1], m[2], s, tostring(fp), tostring(lp))
  end
  -- C victim resists / escapes (front), for each knock method
  lab.section("C victim escapes")
  local ESC = {
    passive = nil,
    holdT = "T",            -- victim holds toward the attacker (away from pit) all the time
    mashjumpT = function(t) return (t % 2 == 0) and "T+jump" or "T" end,
    mashjumpA = function(t) return (t % 2 == 0) and "A+jump" or "A" end, -- toward the pit / the edge wall side
    jumpE = { { 1, 1, "jump" } },
  }
  local KN = {
    { "punchU", 14, { { 1, 160, "up" }, { 4, 4, "up+attack" } } },
    { "kickU", 28, { { 1, 160, "up" }, { 4, 4, "up+attack" } } },
    { "hop", 28, { { 1, 1, "down+T+jump+attack" } } },
    { "walk10", 13, { { 1, 10, "T" } } },
    { "walk20", 13, { { 1, 20, "T" } } },
  }
  for _, kn in ipairs(KN) do
    for _, en in ipairs({ "passive", "holdT", "mashjumpT", "mashjumpA", "jumpE" }) do
      -- the victim faces the attacker (left); "T" for the victim resolved with ITS facing = left = toward attacker
      local s, fp, lp = line(0, 1, false, kn[2], kn[3], ESC[en], 0, 40, 2)
      N("ESC %-7s victim=%-9s d=0..40/2 %s | P d=%s..%s", kn[1], en, s, tostring(fp), tostring(lp))
    end
  end
  -- D hop chain into the pit from far: attacker chains while victim x < 880, then stops. Victim mid guard passive / guard up after 2 hits
  lab.section("D chain into pit")
  for _, vg in ipairs({ "passive", "down", "atkmash", "backrunT" }) do
    local s = ""
    for _, d in ipairs({ 10, 30, 50, 70, 90, 110, 130, 150, 170, 190 }) do
      setup2(0, 880 - d - 28, 1, 1, 880 - d, -1)
      local iv = nil
      if vg == "down" then iv = "down" elseif vg == "atkmash" then iv = function(t) return (t % 2 == 0) and "attack" or nil end
      elseif vg == "backrunT" then iv = function(t) if t > 10 then return "T" end end end
      local stop = false
      local r = trial(0, 1, function(t) if stop or lab.p(1).x >= 878 then stop = true; return nil end
        return (t % 2 == 1) and "down+T+jump+attack" or "down+T" end, iv, 400)
      s = s .. fmt(" d%d:%s@%s(%s)", d, tcode(r), tostring(r.vdead), table.concat(r.hits, ","))
    end
    N("CHAINPIT victim=%s:%s", vg, s)
  end
end
