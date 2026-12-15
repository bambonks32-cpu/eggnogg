return function(L) lab = L
  local function killrun(name, g, vf, pol, x0, n)
    x0 = x0 or 760
    lab.reset(); put(0, x0, 1); put(1, x0+g, vf); lab.run(12, nil, nil, {log=false})
    local hl, lq, la, lasthp, dead, free, se = "", nil, nil, HP(1), nil, {}, nil
    lab.run(n or 400, pol, nil, {log=false, stop=function(t)
      if HP(1) ~= lasthp then hl = hl .. fmt(" t%d:-%d:%s:d%.0f", t, lasthp-HP(1), S(0), lab.p(1).x-lab.p(0).x); lasthp = HP(1)
        if se then free[#free+1] = t - se; se = nil end end
      local q = S(1); if q ~= lq then hl = hl .. fmt(" [v%s@%d]", q, t); if lq == "stun" then se = t end; lq = q end
      local a = S(0); if a ~= la then hl = hl .. fmt(" {a%s@%d}", a, t); la = a end
      if lab.p(1).dead then dead = t; return true end end})
    N("LOOP %s gap=%d vf=%d dead@%s hp=%d free=%s :: %s", name, g, vf, tostring(dead), HP(1), table.concat(free, ","), hl)
  end
  local pats = {
    A = function(t) return (t % 2 == 1) and "down+right+jump+attack" or "down+right" end,
    B = function(t) return (t % 2 == 1) and "down+right+jump" or "down+right+attack" end,
    C = function(t) local m = t % 4; if m == 1 then return "down+right+jump" elseif m == 3 then return "down+right+attack" end return "down+right" end,
    D = function(t) return (t % 2 == 1) and "down+jump+attack" or "down" end,
    E = function(t) return (t % 2 == 1) and "up+right+jump+attack" or "up+right" end,
  }
  for _, k in ipairs({"A","B","C","D","E"}) do
    for _, g in ipairs({12, 28}) do killrun(k, g, -1, pats[k]) end
    killrun(k, 12, 1, pats[k])
    killrun(k .. "-wall", 12, -1, pats[k], 1020)
  end
  -- run-kick frame data: from stance press down+right+jump at t1, attack at t=k
  for g = 12, 60, 4 do
    for _, k in ipairs({2, 3, 5}) do
      lab.reset(); put(0, 760, 1); put(1, 760+g, -1); lab.run(12, nil, nil, {log=false})
      local r = measure(50, {{1, 50, "down+right"}, {1,1,"jump"}, {k,k,"attack"}}, nil)
      N("RUNKICK gap=%d attack@%d %s", g, k, rs(r))
    end
  end
end
