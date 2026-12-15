-- s06f: funnel camping (ENV=pits): leader before the 6-wide pit -> spawn always at x=984. Throw / fleche over the pit.
return function(lab)
  local E = lab.include("camp")(lab)
  local ENVN = lab.env and lab.env.name or "arena"
  local function sgn(x) return x >= 0 and 1 or -1 end
  local function dn(d) return d > 0 and "right" or "left" end
  local function guard(p)
    local up, dw = bit.band(p.cmd, 0x20) ~= 0, bit.band(p.cmd, 0x10) ~= 0
    if up and not dw then return "high" elseif dw and not up then return "low" end
    return "mid"
  end
  local function tw(me, o) return o.x > me.x and "right" or "left" end
  local function aw(me, o) return o.x > me.x and "left" or "right" end
  -- extra victim behaviours
  local V = {}
  for k, f in pairs(E.V) do V[k] = f end
  V.hopaway = function(r, me, o) if r == 0 then return "up" end return aw(me, o) end
  V.hopover = function(r, me, o) if r == 0 then return "up" end return tw(me, o) end
  V.tjump7 = function(r, me, o) if r >= 1 then return tw(me, o) .. ((r == 7 or r == 8) and "+jump" or "") end end
  V.awthrow = function(r, me, o) if r <= 8 then return aw(me, o) .. "+attack" end return aw(me, o) end
  V.mirror = function(r, me, o)   -- copy the camper's guard height (blocks need the same height)
    if r < 1 then return nil end
    local g = guard(o)
    return g == "high" and "up" or (g == "low" and "down" or nil)
  end
  V.mirroratk = function(r, me, o)
    if r < 1 then return nil end
    local g = guard(o)
    local s = g == "high" and "up" or (g == "low" and "down" or "")
    if r >= 7 and math.abs(o.x - me.x) <= 42 and r % 6 == 1 then s = s .. "+attack" end
    return s
  end
  V.waitstab = function(r, me, o)  -- stab when the camper comes within 42 after landing, aim up
    if r >= 7 and math.abs(o.x - me.x) <= 42 and r % 5 == 2 then return "up+attack" end
    return "up"
  end
  local VO = { "none", "up", "tw", "aw", "atk", "jump", "gup", "gdown", "duck", "atk7", "mash", "thr", "runat", "runaway",
    "jumpaway", "upatk", "dnatk", "hopaway", "hopover", "tjump7", "awthrow", "mirror", "mirroratk", "waitstab" }


  lab.section("F funnel throw: camper at L, hold right(+aim) from r=0? no: stand, then hold right+attack(+aim) from r=a for 18 ticks. cols " .. table.concat(VO, " "))
  local summary = {}
  for _, L in ipairs({ 816, 832, 848, 864 }) do
    for _, aim in ipairs({ "", "up", "down" }) do
      for a = 0, 24, 2 do
        local cells, nk, nx, spot, kt = {}, 0, 0, nil, nil
        for _, vb in ipairs(VO) do
          local pol = function(r) local s = aim ~= "" and ("+" .. aim) or ""; if r >= a and r < a + 18 then return "right+attack" .. s end if r >= a + 18 then return nil end return aim ~= "" and aim or nil end
          local res = E.trial({ lx = L, cface = 1, seed = 4242, cpol = pol, vpol = V[vb], maxr = 90 })
          spot = spot or res.spot
          local c = E.code({ res })
          if vb == "none" then kt = res.kill end
          if c == "K" then nk = nk + 1 end
          if c == "X" then nx = nx + 1 end
          cells[#cells + 1] = c
        end
        lab.note(("F [%s] L=%d aim=%s a=%2d spot=%s: %s killed %d/%d camperdied %d none-kill-r=%s"):format(ENVN, L, aim == "" and "mid" or aim, a, tostring(spot), table.concat(cells, " "), nk, #VO, nx, tostring(kt)))
        summary[#summary + 1] = { nk = nk, nx = nx, s = ("L=%d aim=%s a=%d"):format(L, aim == "" and "mid" or aim, a) }
      end
    end
  end
  table.sort(summary, function(p, q) if p.nk - p.nx ~= q.nk - q.nx then return p.nk - p.nx > q.nk - q.nx end return p.nk > q.nk end)
  for i = 1, 10 do lab.note(("FBEST %s killed %d died %d"):format(summary[i].s, summary[i].nk, summary[i].nx)) end
  lab.section("G seed check: spot over 100 seeds at each L")
  for _, L in ipairs({ 816, 832, 848, 864 }) do
    local h = {}
    for s = 1, 100 do
      local res = E.trial({ lx = L, cface = 1, seed = s * 97 + 5, cpol = function() return nil end, maxr = 1 })
      local k = tostring(res.spot)
      h[k] = (h[k] or 0) + 1
    end
    local parts = {}
    for k, n in pairs(h) do parts[#parts + 1] = k .. ":" .. n end
    lab.note(("G L=%d spots %s"):format(L, table.concat(parts, " ")))
  end
end
