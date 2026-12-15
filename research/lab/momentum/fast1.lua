return function(lab)
  local C = lab.include("common")
  local DS = { 20, 50, 100, 200, 300, 480 }
  -- strategy factories: return function(t, lab, ctx) -> input
  local S = {}
  local order = {}
  local function add(name, armed_only, unarmed_only, f) S[name] = { f = f, a = armed_only, u = unarmed_only }; order[#order + 1] = name end
  add("run", false, false, function() return function() return "right" end end)
  for _, j in ipairs({ 1, 5, 10, 20, 30, 40 }) do
    add("fleche_chain_j" .. j, true, false, function() return function(t, lab, ctx)
      local st = C.sn(lab, 0)
      local p = lab.p(0)
      if st == "run" and p.timer >= j and not ctx.pressed then ctx.pressed = true; return "right+attack" end
      if st ~= "run" then ctx.pressed = false end
      return "right"
    end end)
  end
  for _, k in ipairs({ 1, 2, 3, 5, 8, 12 }) do
    add("fleche_once_k" .. k, true, false, function() return function(t) return t == k and "right+attack" or "right" end end)
  end
  for _, k in ipairs({ 1, 5, 10, 20, 40 }) do
    add("istab_k" .. k, true, false, function() return function(t) if t == k then return "attack" end return "right" end end)
  end
  for _, k in ipairs({ 1, 10, 30 }) do
    add("throw_k" .. k, true, false, function() return function(t) if t >= k and t < k + 17 then return "right+attack" end return "right" end end)
  end
  for _, j in ipairs({ 5, 10, 20, 40 }) do
    add("kick_chain_j" .. j, false, true, function() return function(t, lab, ctx)
      local st = C.sn(lab, 0) local p = lab.p(0)
      if st == "run" and p.timer >= j and not ctx.pressed then ctx.pressed = true; return "right+attack" end
      if st ~= "run" then ctx.pressed = false end
      return "right"
    end end)
  end
  for _, j in ipairs({ 5, 20, 60 }) do
    for _, rel in ipairs({ 1.3, 1.8, 2.2 }) do
      add(("slide_chain_j%d_rel%.1f"):format(j, rel), false, false, function() return function(t, lab, ctx)
        local st = C.sn(lab, 0) local p = lab.p(0)
        if st == "run" and p.timer >= j then return "right+down+jump" end
        if st == "duck" then if math.abs(p.vx) < rel then return "right" end return "right+down" end
        return "right"
      end end)
    end
  end
  for _, j in ipairs({ 1, 20 }) do
    add("jump_chain_j" .. j, false, false, function() return function(t, lab, ctx)
      local st = C.sn(lab, 0) local p = lab.p(0)
      if st == "run" and p.timer >= j then
        if not ctx.pr then ctx.pr = true return "right+jump" end
      else ctx.pr = false end
      return "right"
    end end)
  end
  add("bhop", false, false, function() return function(t, lab, ctx)
    ctx.n = (ctx.n or 0) + 1
    return (ctx.n % 2 == 0) and "right+jump" or "right"
  end end)
  local function measure(armed, name, flying)
    C.setup(lab, 545, 1, armed, 536)
    if flying then lab.run(90, "right", nil, { log = false }) end
    -- flying start: place back to 560 keeping velocity
    local sx = lab.p(0).x
    local f = S[name].f()
    local ctx = {}
    local times = {}
    local maxdx, px = 0, sx
    lab.run(400, function(t, lab) return f(t, lab, ctx) end, nil, { log = false, each = function(t, lab)
      local p = lab.p(0)
      local d = p.x - sx
      maxdx = math.max(maxdx, p.x - px); px = p.x
      for _, D in ipairs(DS) do if not times[D] and d >= D then times[D] = t end end
    end, stop = function(t, lab) return times[DS[#DS]] ~= nil or lab.p(0).x > 1040 end })
    local cells = {}
    for _, D in ipairs(DS) do cells[#cells + 1] = times[D] and tostring(times[D]) or "-" end
    return cells, maxdx
  end
  for _, flying in ipairs({ false, true }) do
    for _, armed in ipairs({ true, false }) do
      lab.section(("fastest flat armed=%s start=%s (ticks to reach D = %s)"):format(tostring(armed), flying and "full-run (flying)" or "standstill", table.concat(DS, ",")))
      for _, name in ipairs(order) do
        local s = S[name]
        if not (s.a and not armed) and not (s.u and armed) then
          if not (flying and false) then
            local cells, mx = measure(armed, name, flying)
            lab.note(("%-28s %s   maxdx=%.2f"):format(name, table.concat(cells, " "), mx))
          end
        end
      end
    end
  end
end
