return function(L) lab = L
  local function killrun(name, g, vf, pol, n)
    lab.reset(); put(0, 760, 1); put(1, 760+g, vf); lab.run(12, nil, nil, {log=false})
    local hits, free, lastS, stunEnd, dead = {}, {}, nil, nil, nil
    local lasthp = HP(1)
    lab.run(n or 400, pol, nil, {log=false, stop=function(t)
      local h = HP(1)
      if h ~= lasthp then hits[#hits+1] = fmt("%d(-%d,%s)", t, lasthp-h, S(0)); lasthp = h
        if stunEnd then free[#free+1] = t - stunEnd; stunEnd = nil end end
      local s = S(1)
      if lastS == "stun" and s ~= "stun" then stunEnd = t end
      lastS = s
      if lab.p(1).dead then dead = t; return true end
    end})
    N("KILL %s gap=%d vf=%d dead@%s hp=%d hits=%s victimFreeTicksBetweenHits=%s", name, g, vf, tostring(dead), HP(1),
      table.concat(hits, " "), table.concat(free, ","))
  end
  local function mash(dir, period, ph) period = period or 2; ph = ph or 1
    return function(t) local b = dir; if t % period == ph % period then b = (b ~= "" and b .. "+" or "") .. "attack" end; return b end end
  for _, g in ipairs({12, 20, 28}) do
    for _, d in ipairs({"up", "up+right", "down", "down+right", "right"}) do
      killrun("mash " .. d, g, -1, mash(d))
    end
    killrun("mash up behind", g, 1, mash("up"))
    killrun("mash up+right behind", g, 1, mash("up+right"))
    killrun("mash none behind", g, 1, mash(""))
    killrun("mash right behind", g, 1, mash("right"))
  end
end
