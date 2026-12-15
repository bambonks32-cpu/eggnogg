return function(L) lab = L
  -- reactive attacker policy (attacker 0 faces +1 toward victim 1)
  local function policy(aim, R, appr, Rrun)
    local pressed = false
    return function(t)
      local p0, p1 = lab.p(0), lab.p(1)
      local d = p1.x - p0.x
      local s = S(0)
      local b = aim
      local function add(x) b = (b ~= "" and (b .. "+") or "") .. x end
      local want = false
      if s == "stance" then
        if d <= R then want = true
        elseif appr == "walk" then add("right")
        elseif appr == "run" then add("right"); add("down"); if not pressed then add("jump") end
        end
      elseif s == "run" then add("right"); if d <= Rrun then want = true end
      end
      if want and not pressed then add("attack") end
      pressed = (b:find("attack") ~= nil) or (b:find("jump") ~= nil)
      return b
    end
  end
  local function killrun(g, vf, pol, x0)
    x0 = x0 or 760
    lab.reset(); put(0, x0, 1); put(1, x0+g, vf); lab.run(12, nil, nil, {log=false})
    local dead, nh, lasthp = nil, 0, HP(1)
    lab.run(500, pol, nil, {log=false, stop=function(t)
      if HP(1) ~= lasthp then nh = nh + 1; lasthp = HP(1) end
      if lab.p(1).dead then dead = t; return true end end})
    return dead or 9999, nh
  end
  for _, case in ipairs({{12,-1,760,"front"},{28,-1,760,"front"},{12,1,760,"behind"},{12,-1,1020,"front-wall"},{12,1,1020,"behind-wall"}}) do
    local best = {}
    for _, aim in ipairs({"up", ""}) do
     for R = 12, 30, 2 do
      for _, appr in ipairs({"walk", "run"}) do
       for _, Rrun in ipairs({12, 20, 28, 36, 44}) do
        if appr == "walk" and Rrun > 12 then break end
        local d, nh = killrun(case[1], case[2], policy(aim, R, appr, Rrun), case[3])
        best[#best+1] = {d=d, s=fmt("aim=%s R=%d appr=%s Rrun=%d hits=%d", aim, R, appr, Rrun, nh)}
       end
      end
     end
    end
    table.sort(best, function(a, b) return a.d < b.d end)
    for i = 1, 6 do N("BEST %s gap=%d #%d dead@%d %s", case[4], case[1], i, best[i].d, best[i].s) end
  end
end
