-- Map 4 (SWORDSKETBRAWL) vs idle, seed R: 7 points (jump-throws U1/U2 from the start platform, re-arm by dying in
-- the floor mines), end countdown starts on tick 2006. Fragile: other seeds give 1 point.
return { map = 4, settle_ticks = 0, run = function(lab)
  local D = lab.include("demo"); local SR = lab.include("score_replay")
  local segs = {
    { kind = "throw", dir = "right", j1 = 6, e = 4, aim = "+up", a = 2, upto = 96 },
    { kind = "rearm", dir = "right", j1 = 36, act = "slide", s = 60, upto = 301 },
    { kind = "throw", dir = "right", j1 = 36, dd = 10, e = 16, aim = "+up", a = 2, upto = 433 },
    { kind = "rearm", dir = "right", j1 = 16, dd = 20, act = "duck", s = 42, upto = 619 },
    { kind = "throw", dir = "right", j1 = 27, e = 4, aim = "+up", a = 2, upto = 736 },
    { kind = "rearm", dir = "right", j1 = 0, act = "none", s = 0, upto = 952 },
    { kind = "throw", dir = "right", j1 = 6, dd = 10, e = 16, aim = "+up", a = 2, upto = 1055 },
    { kind = "rearm", dir = "right", j1 = 40, dd = 10, act = "slide", s = 54, upto = 1264 },
    { kind = "throw", dir = "right", j1 = 12, e = 8, aim = "+up", a = 2, upto = 1365 },
    { kind = "rearm", dir = "right", j1 = 0, act = "none", s = 0, upto = 1581 },
    { kind = "throw", dir = "right", j1 = 3, dd = 10, e = 16, aim = "+up", a = 1, upto = 1676 },
    { kind = "rearm", dir = "right", j1 = 0, act = "none", s = 0, upto = 1910 },
    { kind = "throw", dir = "right", j1 = 3, dd = 10, e = 16, aim = "+up", a = 1, upto = 2005 },
  }
  local pts, tend = SR(lab, "idle", segs)
  D.result(lab, "m4_score7_vs_idle", tend == 2006, tend, ("points %d end %s"):format(#pts, tostring(tend)))
end }
