-- MAP=map_ifr. Environment depth for hits: walls, step (height difference), low ceiling; both update orders.
return function(lab)
  local C = lab.include("common"); C.init(lab)

  -- config: victim position (x, from_y), attacker side (+1 = attacker to the right of the victim)
  local CFG = {
    { "flat", 1350, 100, -1 },
    { "victim on step +16", 1490, 100, -1 },      -- step1 x>=1456 top y=128, attacker on floor to the left
    { "victim on step +32", 1550, 90, -1 },       -- step2 x>=1520 top y=112, attacker lower left
    { "attacker on step +16", 1430, 100, 1 },     -- victim on floor at 1430, attacker on step to the right
    { "victim back to wall", 1095, 120, 1 },      -- left wall face x=1088, attacker to the right
    { "attacker back to wall", nil, 120, -1 },    -- attacker at 1095, victim to its right
    { "low ceiling (32px)", 1190, 120, -1 },      -- ceiling underside y=112 over x 1120..1200
  }
  local ATT = {
    { "stab mid", true, lab.range(8, 44, 2), function(p) return { { 1, 1, "attack" } } end },
    { "stab high", true, lab.range(8, 44, 2), function(p) return { { 1, 40, "up" }, { 7, 7, "attack" } } end },
    { "stab low", true, lab.range(8, 44, 2), function(p) return { { 1, 40, "down" }, { 7, 7, "attack" } } end },
    { "jump stab", true, lab.range(1, 24, 1), function(p) return { { 1, 1, "jump" }, { 1, 40, "@" }, { p, p, "attack" } } end, 40 },
    { "fleche", true, lab.range(1, 30, 1), function(p) return { { 1, 60, "@" }, { p, p, "attack" } } end, 90 },
    { "walk in (held tip)", true, { 0 }, function(p) return "@" end, 50 },
  }
  local VIC = {
    { "stand U", false, nil },
    { "stand A", true, nil },
    { "duck U", false, { { 1, 60, "down" }, { 1, 1, "jump" } } },
  }
  local function dirname(d) return d > 0 and "right" or "left" end
  local function subst(inp, dir)
    if type(inp) == "string" then return (inp:gsub("@", dirname(dir))) end
    local out = {}
    for _, s in ipairs(inp) do out[#out + 1] = { s[1], s[2], (s[3]:gsub("@", dirname(dir))) } end
    return out
  end

  for _, role in ipairs({ 0, 1 }) do
    local a, v = role, 1 - role
    for _, vic in ipairs(VIC) do
      local rows, cols = {}, {}
      for _, at in ipairs(ATT) do rows[#rows + 1] = at[1] end
      for _, cf in ipairs(CFG) do cols[#cols + 1] = cf[1] end
      lab.table(("attacker p%d vs victim %s: K=victim deaths/trials R=attacker deaths"):format(a, vic[1]), rows, cols, function(r, c, ri, ci)
        local at, cf = ATT[ri], CFG[ci]
        local k, rr, n, kmin, kmax = 0, 0, 0
        for _, par in ipairs(at[3]) do
          lab.reset()
          local dist = at[5] or par
          local side = cf[4]
          local vx, ax
          if cf[2] then vx = cf[2]; ax = vx + side * dist else ax = 1095; vx = ax - side * dist end
          ax = math.max(1092, math.min(1578, ax))
          C.put(v, vx, side, vic[2], cf[3])          -- victim faces the attacker
          C.put(a, ax, -side, at[2], cf[3])
          -- park nobody else; settle
          lab.run(10, nil, nil, { log = false })
          local ain = subst(at[4](par), -side)
          local r = C.trial(60, a == 0 and ain or vic[3], a == 1 and ain or vic[3])
          n = n + 1
          if r.d[v] and not r.d[a] then k = k + 1; kmin = kmin or par; kmax = par end
          if r.d[a] then rr = rr + 1 end
        end
        lab.note(("ENV p%d %s vs %s | %s: K%d/%d R%d par(K) %s..%s"):format(a, at[1], vic[1], cf[1], k, n, rr, tostring(kmin), tostring(kmax)))
        return ("K%d/%d R%d"):format(k, n, rr)
      end)
    end
  end
end
