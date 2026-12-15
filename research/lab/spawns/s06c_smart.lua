-- s06c: reactive ("frame-perfect bot") campers vs victim behaviours, long window; plus victim counter-strategies.
-- Camper P0 unless noted. Outcome per victim behaviour over the spots: K all killed, k some, X camper died all, x some, T mixed, . none
return function(lab)
  local E = lab.include("camp")(lab)
  local VO = E.VORDER
  local ENVN = lab.env and lab.env.name or "arena"
  local function sgn(x) return x >= 0 and 1 or -1 end
  local function dirname(d) return d > 0 and "right" or "left" end
  local function guard(p)
    local up, dn = bit.band(p.cmd, 0x20) ~= 0, bit.band(p.cmd, 0x10) ~= 0
    if up and not dn then return "high" elseif dn and not up then return "low" end
    return "mid"
  end
  -- armed smart camper
  local function smart(K, SD, opts)
    opts = opts or {}
    return function(r, me, o, st)
      if o.dead then return nil end
      local dx = o.x - me.x
      local ad, d = math.abs(dx), sgn(dx)
      local vinv = E.inv(1 - (opts.c or 0))
      local g = guard(o)
      local aim = (g == "high") and "down" or "up"
      if opts.aim then aim = opts.aim end
      local dy = math.abs(o.y - me.y)
      if vinv > K then
        if ad < SD then return dirname(-d) end   -- back off, mid guard
        return nil
      end
      if me.state ~= 1 and me.state ~= 0 then return aim end
      if ad >= 28 and ad <= 40 and dy < 8 then
        if not st.last or r - st.last >= 6 then st.last = r; return dirname(d) .. "+attack+" .. aim end
        return aim
      end
      if ad > 40 then return dirname(d) .. "+" .. aim end
      if ad < 28 then return dirname(-d) .. "+" .. aim end
      return aim
    end
  end
  -- unarmed smart camper: strike when vulnerable and in kick/punch range; otherwise approach / keep distance
  local function smartU(K, SD)
    return function(r, me, o, st)
      if o.dead then return nil end
      local dx = o.x - me.x
      local ad, d = math.abs(dx), sgn(dx)
      local vinv = E.inv(1)
      local g = guard(o)
      local aim = (g == "high") and "down" or ((g == "low") and "up" or "up")
      if vinv > K then
        if ad < SD then return dirname(-d) end
        return nil
      end
      if ad <= 30 then
        if not st.last or r - st.last >= 4 then st.last = r; return "attack+" .. aim end
        return aim
      end
      return dirname(d)
    end
  end
  local SETUPS = {
    { tag = "AHEAD752", lx = 752, cface = 1, seeds = { E.seeds_for(752, 824, 1)[1], E.seeds_for(752, 840, 1)[1] } },
    { tag = "GEN760", lx = 760, cface = 1, seeds = { E.seeds_for(760, 824, 1)[1], E.seeds_for(760, 840, 1)[1], E.seeds_for(760, 856, 1)[1] } },
    { tag = "BEHIND992", lx = 992, cface = 1, seeds = { 777 } },
    { tag = "BEHIND1000", lx = 1000, cface = 1, seeds = { 1, 2, 3, 4 } },
  }
  local function row(tag, setup, pol, vsword, csword, maxr)
    local cells, times = {}, {}
    local nk = 0
    for _, vb in ipairs(VO) do
      local list = {}
      for _, s in ipairs(setup.seeds) do
        list[#list + 1] = E.trial({ lx = setup.lx, cface = setup.cface, seed = s, vsword = vsword, csword = csword, cpol = pol, vpol = E.V[vb], maxr = maxr })
      end
      local c = E.code(list)
      if c == "K" then nk = nk + 1 end
      cells[#cells + 1] = c
      local ts = {}
      for _, r in ipairs(list) do ts[#ts + 1] = r.kill and tostring(r.kill) or (r.cdead and ("X" .. r.cdead) or "-") end
      times[#times + 1] = vb .. "=" .. table.concat(ts, "/")
    end
    lab.note(("%s [%s] %s: %s  killed %d/%d"):format(tag, ENVN, setup.tag, table.concat(cells, " "), nk, #VO))
    lab.note(("   times %s"):format(table.concat(times, " ")))
  end
  lab.section("A armed smart camper vs armed victim. cols: " .. table.concat(VO, " "))
  for _, setup in ipairs(SETUPS) do
    for _, K in ipairs({ 0, 4, 8 }) do
      for _, SD in ipairs({ 0, 48, 60 }) do
        row(("A K=%d SD=%d"):format(K, SD), setup, smart(K, SD), nil, nil, 150)
      end
    end
  end
  lab.section("B armed smart camper vs UNARMED victim")
  for _, setup in ipairs(SETUPS) do
    for _, K in ipairs({ 4, 8 }) do
      row(("B K=%d SD=48"):format(K), setup, smart(K, 48), false, nil, 150)
    end
  end
  lab.section("C UNARMED smart camper vs armed / unarmed victim")
  for _, setup in ipairs(SETUPS) do
    for _, K in ipairs({ 0, 6 }) do
      row(("C vArmed K=%d SD=60"):format(K), setup, smartU(K, 60), nil, false, 240)
      row(("C vUnarmed K=%d SD=48"):format(K), setup, smartU(K, 48), false, false, 240)
    end
  end
end
