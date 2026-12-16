-- Session 2, Q1-Q4: every attack x victim posture x gap in one geometry (GEO set by the wrapper run_geo.sh).
-- Output lines: G <geo> | <cfg> | p<attacker> | <victim> | <attack> | <first par>:<step> | <one char per par> | kill ticks
-- chars: X both die, K victim dies, R attacker dies, D victim disarmed, H victim damaged, S victim stunned,
-- h attacker damaged, d attacker disarmed, s attacker stunned, B blocked (victim recoil), . nothing, ' ' placement invalid
local GEO = GEO or "flat"
local ONLY = ONLY_ATTACKS   -- optional filter set by the wrapper
return function(lab)
  local C = lab.include("c2"); C.init(lab)
  local E, WF = 1392, 1472

  local CFG = {
    flat = {
      { "L", function(g) return 1440 - g, 1440, 1 end },
      { "R", function(g) return 1360 + g, 1360, -1 end },
    },
    up1 = {
      { "vic up e8", function(g) return 1400 - g, 1400, 1 end, function(ax, vx) return ax <= 1385 end },
      { "vic up e24", function(g) return 1416 - g, 1416, 1 end, function(ax, vx) return ax <= 1385 end },
      { "att up e8", function(g) return 1400, 1400 - g, -1 end, function(ax, vx) return vx <= 1385 end },
      { "att up e24", function(g) return 1416, 1416 - g, -1 end, function(ax, vx) return vx <= 1385 end },
    },
    wall = {
      { "vic wall w0", function(g) return WF - 7 - g, WF - 7, 1 end },
      { "vic wall w8", function(g) return WF - 15 - g, WF - 15, 1 end },
      { "att wall w0", function(g) return WF - 7, WF - 7 - g, -1 end },
    },
    t = {
      { "both in", function(g) return 1540 - g, 1540, 1 end, function(ax, vx) return ax >= 1384 end },
      { "vic in e8", function(g) return 1400 - g, 1400, 1 end, function(ax, vx) return ax <= 1370 end },
      { "att in e8", function(g) return 1400, 1400 - g, -1 end, function(ax, vx) return vx <= 1370 end },
    },
  }
  CFG.up2 = CFG.up1; CFG.t1 = CFG.t; CFG.t2 = CFG.t; CFG.t3 = CFG.t
  local cfgs = CFG[GEO]

  local VIC = {
    { "sA mid", true, nil, nil },
    { "sA high", true, "up", "up" },
    { "sA low", true, "down", "down" },
    { "sU", false, nil, nil },
    { "sU up", false, "up", "up" },
    { "dA", true, { { 10, 10, "down+jump" }, { 10, 99, "down" } }, "down" },
    { "dU", false, { { 10, 10, "down+jump" }, { 10, 99, "down" } }, "down" },
  }

  local function G(a, b, s) return lab.range(a, b, s) end
  local function runner(aim)   -- hold toward (and aim) and tap attack once the gap is <= par
    return function(par)
      local fired = false
      return function(t, l)
        local s = "@" .. (aim and ("+" .. aim) or "")
        if not fired and math.abs(l.p(0).x - l.p(1).x) <= par then fired = true; return s .. "+attack" end
        return s
      end
    end
  end
  local ATT = {
    -- name, armed, params, preroll input, trial input(par), ticks, runup px
    { "stab M", true, G(8, 60, 2), nil, function(p) return { { 1, 1, "attack" } } end, 40 },
    { "stab H", true, G(8, 60, 2), "up", function(p) return { { 1, 40, "up" }, { 1, 1, "attack" } } end, 40 },
    { "stab L", true, G(8, 60, 2), "down", function(p) return { { 1, 40, "down" }, { 1, 1, "attack" } } end, 40 },
    { "fleche M", true, G(16, 80, 4), nil, runner(nil), 150, 150 },
    { "fleche H", true, G(16, 80, 4), nil, runner("up"), 150, 150 },
    { "fleche L", true, G(16, 80, 4), nil, runner("down"), 150, 150 },
    { "jstab k6", true, G(20, 80, 4), nil, function(p) return { { 1, 1, "jump" }, { 1, 60, "@" }, { 7, 7, "attack" } } end, 70 },
    { "jstab k12", true, G(20, 80, 4), nil, function(p) return { { 1, 1, "jump" }, { 1, 60, "@" }, { 13, 13, "attack" } } end, 70 },
    { "jstab k18", true, G(20, 80, 4), nil, function(p) return { { 1, 1, "jump" }, { 1, 60, "@" }, { 19, 19, "attack" } } end, 70 },
    { "jstabL k12", true, G(20, 80, 4), nil, function(p) return { { 1, 1, "jump" }, { 1, 60, "@" }, { 2, 60, "down" }, { 13, 13, "attack" } } end, 70 },
    { "walk M", true, G(14, 62, 4), nil, function(p) return "@" end, 60 },
    { "walk H", true, G(14, 62, 4), "up", function(p) return "@+up" end, 60 },
    { "walk L", true, G(14, 62, 4), "down", function(p) return "@+down" end, 60 },
    { "fist M", false, G(6, 40, 2), nil, function(p) return { { 1, 1, "attack" } } end, 45 },
    { "fist U", false, G(6, 40, 2), "up", function(p) return { { 1, 45, "up" }, { 1, 1, "attack" } } end, 45 },
    { "fist D", false, G(6, 40, 2), "down", function(p) return { { 1, 45, "down" }, { 1, 1, "attack" } } end, 45 },
    { "hop", false, G(16, 64, 4), nil, runner(nil), 150, 150 },
    { "akick k8", false, G(20, 72, 4), nil, function(p) return { { 1, 1, "jump" }, { 1, 60, "@" }, { 9, 9, "attack" } } end, 70 },
    { "akick k14", false, G(20, 72, 4), nil, function(p) return { { 1, 1, "jump" }, { 1, 60, "@" }, { 15, 15, "attack" } } end, 70 },
  }

  local roles = ROLES or { 0, 1 }
  for ci, cf in ipairs(cfgs) do
    for _, a in ipairs(roles) do
      if a == 0 or ci == 1 or ALLROLES then
        local v = 1 - a
        for _, vic in ipairs(VIC) do
          for _, at in ipairs(ATT) do
            if not ONLY or ONLY[at[1]] then
              local chars, kt, warn = {}, {}, nil
              for _, par in ipairs(at[3]) do
                local ax, vx, af = cf[2](par)
                local ok = (not cf[3]) or cf[3](ax, vx)
                local sx = ax
                if at[7] then sx = ax - af * at[7]; ok = ok and sx > 1064 and sx < 1576 end
                if not ok then chars[#chars + 1] = " " else
                  lab.reset()
                  C.put(v, vx, -af, vic[2])
                  C.put(a, sx, af, at[2])
                  -- preroll 22 ticks: victim prepares its posture, attacker its aim
                  local pa = C.subst(at[4], af)
                  local pv = C.subst(vic[3], -af)
                  lab.run(22, a == 0 and pa or pv, a == 1 and pa or pv, { log = false })
                  local want = (vic[3] and type(vic[3]) == "table") and "duck" or "stance"
                  if C.stname(v) ~= want and not warn then warn = ("victim %s at par %d"):format(C.stname(v), par) end
                  local ina = C.subst(at[5](par), af)
                  local ch, r = C.trial(at[6], a, v, ina, C.subst(vic[4], -af))
                  chars[#chars + 1] = ch
                  if r.kd and not r.ad then kt[#kt + 1] = r.kd end
                end
              end
              lab.note(("G %s | %s | p%d | %s | %s | %d:%d | %s | K %s%s"):format(GEO, cf[1], a, vic[1], at[1],
                at[3][1], at[3][2] - at[3][1], table.concat(chars), C.rng(kt), warn and (" | WARN " .. warn) or ""))
            end
          end
        end
      end
    end
  end
end
