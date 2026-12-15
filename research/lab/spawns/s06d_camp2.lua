-- s06d: improved bot camper, extra victim escapes, human fixed-timing recipes, P1 camper mirror.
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

  local function smart2(K, SD, c)
    c = c or 0
    return function(r, me, o, st)
      if o.dead then return nil end
      local dx = o.x - me.x
      local ad, d = math.abs(dx), sgn(dx)
      local vinv = E.inv(1 - c)
      local g = guard(o)
      local aim = "up"
      if o.state == 3 then aim = "down" elseif g == "high" then aim = "down" end
      if not o.sword and o.state ~= 3 then aim = "up" end
      local dy = math.abs(o.y - me.y)
      if vinv > K then
        if ad < SD then return dn(-d) end
        return nil
      end
      if o.state == 4 and ad > 44 then return nil end  -- victim winding up a throw: wait at mid guard
      if me.state ~= 1 and me.state ~= 0 then return aim end
      if ad >= 28 and ad <= 40 and dy < 8 then
        if not st.last or r - st.last >= 6 then st.last = r; return dn(d) .. "+attack+" .. aim end
        return aim
      end
      if ad > 40 then return dn(d) .. "+" .. aim end
      if ad < 28 then return dn(-d) .. "+" .. aim end
      return aim
    end
  end
  local function row(tag, setup, pol, opts)
    opts = opts or {}
    local cells, nk, nx = {}, 0, 0
    local det = {}
    for _, vb in ipairs(VO) do
      local list = {}
      for _, s in ipairs(setup.seeds) do
        list[#list + 1] = E.trial({ camper = setup.camper, lx = setup.lx, cface = setup.cface, seed = s, vsword = opts.vsword, csword = opts.csword,
          cpol = pol, vpol = V[vb], maxr = opts.maxr or 150 })
      end
      local c = E.code(list)
      if c == "K" then nk = nk + 1 end
      if c == "X" or c == "x" or c == "T" then nx = nx + 1 end
      cells[#cells + 1] = c
      local ts = {}
      for _, r in ipairs(list) do ts[#ts + 1] = r.kill and tostring(r.kill) or (r.cdead and ("X" .. r.cdead) or "-") end
      det[#det + 1] = vb .. "=" .. table.concat(ts, "/")
    end
    lab.note(("%s [%s] %s: %s  killed %d/%d camperhurt %d"):format(tag, ENVN, setup.tag, table.concat(cells, " "), nk, #VO, nx))
    if opts.detail then lab.note("   " .. table.concat(det, " ")) end
    return nk, nx
  end
  local AHEAD = { tag = "AHEAD752", lx = 752, cface = 1, seeds = { E.seeds_for(752, 824, 1)[1], E.seeds_for(752, 840, 1)[1] } }
  local GEN = { tag = "GEN760", lx = 760, cface = 1, seeds = { E.seeds_for(760, 824, 1)[1], E.seeds_for(760, 840, 1)[1], E.seeds_for(760, 856, 1)[1] } }
  local BEH = { tag = "BEHIND992", lx = 992, cface = 1, seeds = { 777 } }
  local BEHP1 = { tag = "P1-BEHIND576", camper = 1, lx = 576, cface = -1, seeds = { 777 } }
  local AHEADP1 = { tag = "P1-AHEAD832", camper = 1, lx = 832, cface = -1, seeds = { E.seeds_for(832, 760, 1, -1)[1], E.seeds_for(832, 744, 1, -1)[1] } }

  lab.section("A improved bot camper (K, SD) cols: " .. table.concat(VO, " "))
  for _, setup in ipairs({ AHEAD, GEN, BEH }) do
    for _, p in ipairs({ { 4, 48 }, { 8, 48 }, { 4, 56 }, { 8, 0 } }) do
      row(("A K=%d SD=%d"):format(p[1], p[2]), setup, smart2(p[1], p[2]), { detail = true })
    end
  end
  lab.section("A2 P1 as camper (mirror)")
  for _, setup in ipairs({ BEHP1, AHEADP1 }) do
    for _, p in ipairs({ { 4, 48 }, { 8, 48 } }) do
      row(("A2 K=%d SD=%d"):format(p[1], p[2]), setup, smart2(p[1], p[2], 1), { detail = true })
    end
  end
  lab.section("A3 unarmed victim")
  for _, setup in ipairs({ AHEAD, BEH }) do row("A3 K=8 SD=48 vU", setup, smart2(8, 48), { vsword = false, detail = true }) end

  -- human fixed-timing recipes (no reaction): BEHIND: hold away n ticks, then turn and stab with aim at k
  lab.section("H BEHIND992 human recipe: back off n ticks (hold right), then left+attack+aim at k; cols as A")
  local best = {}
  for _, aim in ipairs({ "up", "down" }) do
    for _, n in ipairs({ 0, 2, 4, 6, 8 }) do
      for _, k in ipairs(lab.range(8, 30, 2)) do
        local pol = function(r) if r < n then return "right" end if r == k then return "left+attack+" .. aim end if r > k then return aim end return aim end
        local nk, nx = row(("H aim=%s n=%d k=%d"):format(aim, n, k), BEH, pol, { maxr = 60 })
        best[#best + 1] = { nk = nk, nx = nx, s = ("aim=%s n=%d k=%d"):format(aim, n, k) }
      end
    end
  end
  table.sort(best, function(a, b) if a.nk - a.nx ~= b.nk - b.nx then return a.nk - a.nx > b.nk - b.nx end return a.nk > b.nk end)
  for i = 1, 8 do lab.note(("HBEST %s killed %d hurt %d"):format(best[i].s, best[i].nk, best[i].nx)) end
  -- AHEAD human: walk/run toward for n ticks, release, stab with aim at k
  lab.section("H2 AHEAD752 human recipe: hold right+aim for n ticks then stab at k")
  best = {}
  for _, aim in ipairs({ "up", "down" }) do
    for _, n in ipairs({ 4, 8, 10, 12, 14 }) do
      for _, k in ipairs(lab.range(14, 34, 2)) do
        local pol = function(r) if r < n then return "right+" .. aim end if r == k then return "attack+" .. aim end return aim end
        local nk, nx = row(("H2 aim=%s n=%d k=%d"):format(aim, n, k), AHEAD, pol, { maxr = 70 })
        best[#best + 1] = { nk = nk, nx = nx, s = ("aim=%s n=%d k=%d"):format(aim, n, k) }
      end
    end
  end
  table.sort(best, function(a, b) if a.nk - a.nx ~= b.nk - b.nx then return a.nk - a.nx > b.nk - b.nx end return a.nk > b.nk end)
  for i = 1, 8 do lab.note(("H2BEST %s killed %d hurt %d"):format(best[i].s, best[i].nk, best[i].nx)) end
end
