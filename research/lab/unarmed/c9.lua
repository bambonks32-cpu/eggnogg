-- c9: drill measurements. Run on ENV=pits (edge 880, victim pushed right) and map uhzA (spike pit edge 672, victim pushed left)
return function(L) lab = L
  local env = lab.env and lab.env.name or "?"
  local E, s
  if env:find("uhz") then E, s = 672, -1 else E, s = 880, 1 end
  local function setD(dv, da) -- victim dv from the edge, attacker da further away; victim faces the attacker
    local xv = E - s * dv
    setup2(0, xv - s * da, s, 1, xv, -s)
  end
  local function ok(r) return r.vdead and not r.adead end
  lab.section("D1 ring-out from far: dummy 20 px from the edge, player 100 px from the dummy")
  for _, dv in ipairs({ 10, 20, 30 }) do
    local res = {}
    for _, meth in ipairs({ "hoprun", "runkickU", "runstopkickU", "standhop", "runpush" }) do
      local best, bn, cnt = nil, nil, 0
      for n = 1, 60 do
        setD(dv, 100)
        local ia
        if meth == "hoprun" then ia = { { 1, n, "T" }, { n + 1, n + 1, "T+attack" } }
        elseif meth == "runkickU" then ia = { { 1, n, "T+up" }, { n + 1, n + 1, "up+attack" }, { n + 2, 200, "up" } }
        elseif meth == "runstopkickU" then ia = { { 1, n, "T" }, { n + 1, 200, "up" }, { n + 20, n + 20, "up+attack" } }
        elseif meth == "standhop" then ia = { { 1, n, "T" }, { n + 1, n + 12, nil }, { n + 13, n + 13, "down+T+jump+attack" } }
        else ia = function(t) local q = lab.p(1); if not q.grounded or q.dead then return nil end if t <= n + 60 then return "T" end end end
        local r = trial(0, 1, ia, nil, 220)
        if ok(r) then cnt = cnt + 1; if not best or r.vdead < best then best, bn = r.vdead, n end end
      end
      res[#res + 1] = fmt("%s:best t%s (n=%s, %d of 60 n work)", meth, tostring(best), tostring(bn), cnt)
    end
    N("D1 %s dummy %dpx from edge: %s", env, dv, table.concat(res, " | "))
  end
  lab.section("D7 survive the kick: player at d from the edge, dummy kicks (up aim) from 28 px; player presses T+jump once at hit+k then holds T")
  for _, dv in ipairs({ 14, 18, 20, 22, 24, 26 }) do
    local str = ""
    for k = 1, 34 do
      setD(dv, 28)
      local h
      local r = trial(0, 1, { { 1, 100, "up" }, { 4, 4, "up+attack" } }, function(t) if not h and HP(1) < 100 then h = t end
        if h and t == h + k then return "T+jump" end
        if h and t > h + k then return "T" end end, 160, { vdirf = -s })
      str = str .. (r.vdead and "D" or "s")
    end
    N("D7 %s d=%d press k=1..34: %s", env, dv, str)
  end
end
