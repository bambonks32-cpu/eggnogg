local hl, lq, la, VERB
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
      if HP(1) ~= lasthp then nh = nh + 1; hl = (hl or "") .. fmt(" t%d:-%d:%s:d%.0f", t, lasthp-HP(1), S(0), lab.p(1).x-lab.p(0).x); lasthp = HP(1) end
      if VERB then local q = S(1); if q ~= lq then hl = (hl or "") .. fmt(" [v%s@%d]", q, t); lq = q end
        local a = S(0); if a ~= la then hl = (hl or "") .. fmt(" {a%s@%d}", a, t); la = a end end
      if lab.p(1).dead then dead = t; return true end end})
    local h = hl; hl = nil; lq=nil; la=nil; return dead or 9999, nh, h
  end
  VERB = true
  for _, c in ipairs({{12,-1,760,"",16,"run",28},{28,-1,760,"",16,"run",36},{12,1,760,"",12,"run",28},{12,-1,1020,"up",24,"run",28},{12,1,1020,"",16,"run",36}}) do
    local d, nh, h = killrun(c[1], c[2], policy(c[4], c[5], c[6], c[7]), c[3])
    N("DETAIL gap=%d vf=%d x0=%d dead@%d hits=%d %s", c[1], c[2], c[3], d, nh, h or "")
  end
end
