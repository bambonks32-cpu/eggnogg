-- Map 4: replay the greedy 7-point route found vs the idle opponent (m22_score_idle), with seeds.
return { map = 4, settle_ticks = 0, run = function(lab)
  local SR = lab.include("score_replay")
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
  for _, mode in ipairs({ "idle", "parked", "cpu" }) do
    for _, sl in ipairs({ false, true }) do
      local pts, tend, d0 = SR(lab, mode, segs, nil, sl)
      lab.note(("SCORECHECK %s saveload %s seedR points %s end %s p0deaths %s"):format(mode, tostring(sl), table.concat(pts, ","), tostring(tend), table.concat(d0, ",")))
    end
  end
  local ok, list = 0, {}
  for seed = 1, 20 do
    local pts, tend = SR(lab, "idle", segs, seed * 7919)
    list[#list + 1] = tend and tostring(tend) or ("p" .. #pts)
    if tend then ok = ok + 1 end
  end
  lab.note(("SCORESEEDS idle ok %d/20 | %s"):format(ok, table.concat(list, " ")))
end }
