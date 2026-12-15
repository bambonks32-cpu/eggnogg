local C
local G = { up = "up", mid = "", down = "down" }
local GN = { "up", "mid", "down" }
return function(lab)
  C = lab.include("common"); C.setup(lab)
  -- target postures for p1 (armed or unarmed), set up by inputs before p0 stabs
  local POST = {
    duck = { pre = function(t) return (t == 6) and "down+jump" or "down" end, n = 12 },
    jump = { pre = function(t) return (t == 1) and "jump" or "" end, n = 0 },
    slide = nil,
  }
  lab.section("A stab height vs ducking target (p1 ducks: down + jump press; unarmed and armed); cols gap")
  for _, s1 in ipairs({ true, false }) do
    lab.table("vs duck, p1 armed=" .. tostring(s1), GN, lab.range(10, 44, 4), function(g0, gap)
      C.duel(gap, { pre0 = G[g0], s1 = s1 })
      lab.run(10, G[g0], function(t) return (t == 6) and "down+jump" or "down" end, { log=false })
      local st = C.sh(1)
      local r = C.go(40, C.taps(G[g0], {1}), "down")
      return st .. ":" .. C.oc(r)
    end, { corner = "atk\\gap" })
  end
  lab.section("B stab vs jumping target: p1 jumps at tick j relative to p0's stab at tick 10, gap 30; height of p1 at hit")
  for _, s1 in ipairs({ true, false }) do
    lab.table("vs jump p1 armed=" .. tostring(s1), GN, lab.range(-12, 8, 2), function(g0, j)
      C.duel(30, { pre0 = G[g0], s1 = s1 })
      local r = C.go(60, C.taps(G[g0], {10}), function(t) return (t == 10 + j) and "jump" or "" end)
      return C.oc(r)
    end, { corner = "atk\\j" })
  end
  lab.section("C stab vs slider: p1 runs left from x=900 toward p0, slides (down+jump) when gap <= S; p0 stabs when gap <= 40")
  for _, g0 in ipairs(GN) do
    local row = {}
    for _, S in ipairs({ 30, 40, 50, 60, 70, 80, 999 }) do
      lab.reset()
      lab.place(0, { x = 700, facing = 1, sword = true }); lab.place(1, { x = 900, facing = -1, sword = true })
      lab.run(10, G[g0], nil, { log=false })
      local slid, stabbed = false, false
      local r = C.go(120, function(t, lab) local gap = lab.p(1).x - lab.p(0).x; local s = G[g0]
          if not stabbed and gap <= 40 then stabbed = true; s = s .. "+attack" end; return s end,
        function(t, lab) local gap = lab.p(1).x - lab.p(0).x; if S < 999 and not slid and gap <= S and t > 8 then slid = true; return "left+down+jump" end; return slid and "left+down" or "left" end)
      row[#row+1] = (S == 999 and "noslide" or S) .. "=" .. C.oc(r) .. "/" .. C.seq(r, 1)
    end
    lab.note(g0 .. ": " .. table.concat(row, " "))
  end
  lab.section("D armed vs unarmed close: p0 armed stance (guard g), p1 unarmed attacks (punch/kick) at gap; who dies")
  lab.table("unarmed p1 attacks at t1", GN, lab.range(8, 40, 4), function(g0, gap)
    C.duel(gap, { pre0 = G[g0], s1 = false })
    return C.oc(C.go(50, G[g0], C.taps("", {1})))
  end, { corner = "g0\\gap" })
  lab.table("both attack t1 (p0 stab, p1 punch/kick)", GN, lab.range(8, 40, 4), function(g0, gap)
    C.duel(gap, { pre0 = G[g0], s1 = false })
    return C.oc(C.go(50, C.taps(G[g0], {1}), C.taps("", {1})))
  end, { corner = "g0\\gap" })
  lab.table("unarmed p1 walks into armed idle p0 (holds left), armed guard g", GN, { 30 }, function(g0, gap)
    C.duel(gap, { pre0 = G[g0], s1 = false })
    local r = C.go(80, G[g0], "left")
    return C.oc(r) .. "/" .. C.seq(r, 1)
  end)
  lab.section("E static blade: p1 armed idle (guard g1); p0 approaches by WALK / RUN-IN / THROW WINDUP / JUMP-IN / DUCK-WALK; who dies")
  local AP = {
    walk = function(t) return "right" end,
    forcedrun = function(t) return (t == 1) and "down+right+jump" or "right" end,
    windup = function(t) return (t == 1) and "down+right+jump" or ((t == 4) and "right+attack" or (t > 4 and t < 40 and "right+attack" or "right")) end,
    jumpin = function(t) return (t == 1) and "right+jump" or "right" end,
    duckwalk = function(t) return (t == 6) and "down+jump" or "down+right" end,
  }
  for _, ap in ipairs({ "walk", "forcedrun", "windup", "jumpin", "duckwalk" }) do
    lab.table("approach " .. ap, { "unarmed0", "up", "mid", "down" }, { 30, 45, 60 }, function(g1, gap)
      C.duel(gap, { pre1 = G[g1] or "", s0 = g1 ~= "unarmed0" })
      local r = C.go(80, AP[ap], G[g1] or "")
      return C.oc(r)
    end, { corner = "p1guard\\gap" })
  end
end
