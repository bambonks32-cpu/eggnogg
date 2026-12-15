-- c1: knock / push an unarmed victim into a pit (ENV=pits, pit6 left edge x=880). Victim between attacker and pit.
local METH = {
  { "punchU", 14, false, { { 1, 160, "up" }, { 4, 4, "up+attack" } } },
  { "kickU", 28, false, { { 1, 160, "up" }, { 4, 4, "up+attack" } } },
  { "punchB", 14, true, { { 1, 1, "attack" } } },
  { "kickB", 28, true, { { 1, 1, "attack" } } },
  { "hop", 28, false, { { 1, 1, "down+T+jump+attack" } } },
  { "hopB", 28, true, { { 1, 1, "down+T+jump+attack" } } },
  { "hopchain", 28, false, function(t) if t > 150 then return nil end return (t % 2 == 1) and "down+T+jump+attack" or "down+T" end },
  { "runkickU", 60, false, { { 1, 8, "T+up" }, { 9, 9, "up+attack" }, { 10, 160, "up" } } },
  { "airkick", 50, false, { { 1, 1, "T+jump" }, { 1, 14, "T" }, { 15, 15, "attack" } } },
  { "airkickB", 50, true, { { 1, 1, "T+jump" }, { 1, 14, "T" }, { 15, 15, "attack" } } },
  { "pushwalk", 13, false, "T" },
  { "pushwalkB", 13, true, "T" },
  { "pushrun", 80, false, "T" },
  { "slide", 80, false, { { 1, 22, "T" }, { 23, 23, "down+jump" }, { 23, 60, "down" } } },
}
return function(L) lab = L
  lab.section("A edge geometry")
  local line = ""
  for x = 870, 892, 1 do
    lab.reset(); put(0, 700, 1, false); put(1, x, -1, false)
    lab.run(40, nil, nil, { log = false })
    line = line .. fmt(" %d:%s", x, lab.p(1).dead and "dead" or fmt("%.0f", lab.p(1).y))
  end
  N("EDGE standing at x (victim) -> y after 40 ticks:%s", line)
  for _, pa in ipairs({ { 0, 1 }, { 1, 0 } }) do
    local a, v = pa[1], pa[2]
    lab.section("B pit sweep attacker p" .. a)
    for _, m in ipairs(METH) do
      local nm, gap, beh, ia = m[1], m[2], m[3], m[4]
      -- flat reference
      setup2(a, 700 - gap, 1, v, 700, beh and 1 or -1)
      local r = trial(a, v, ia, nil, 160)
      local ref = fmt("flat: vic dx=%.1f lost=%d hits[%s]", r.vfx - r.vx0, r.vlost, table.concat(r.hits, ","))
      local s, firstP, lastP = "", nil, nil
      for d = 0, 70, 2 do
        setup2(a, 880 - d - gap, 1, v, 880 - d, beh and 1 or -1)
        local rr = trial(a, v, ia, nil, 200)
        local c = tcode(rr)
        s = s .. c
        if c == "P" then firstP = firstP or d; lastP = d end
      end
      N("PIT p%d %-9s gap%2d %s d=0..70/2: %s | P d=%s..%s | %s", a, nm, gap, beh and "behind" or "front ", s, tostring(firstP), tostring(lastP), ref)
    end
  end
end
