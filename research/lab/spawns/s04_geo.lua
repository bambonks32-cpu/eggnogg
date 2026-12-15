-- s04: spawn placement vs room geometry. Run once per ENV.
-- For each leader x across the middle room, 48 seeds: spawn x/y histogram, deaths within 90 ticks, inside-solid count.
return function(lab)
  local C = lab.include("common")(lab)
  local R0 = 528
  local function trial(leader, lx, k)
    local v = 1 - leader
    lab.reset()
    lab.kill(v)
    lab.run(119, nil, nil, { log = false })
    lab.place(leader, { x = lx, facing = leader == 0 and 1 or -1 })
    C.setseed(C.mix(k * 13 + lx))
    local i = C.wait_respawn(v, nil, nil, 300)
    if not i then return nil end
    -- watch 90 more ticks for death / where it ends up
    local died, endy, endx
    local solid0 = lab.solid(i.x, i.y - 4) and 1 or 0
    lab.run(90, nil, nil, { log = false, each = function(t)
      if not died and lab.p(v).dead then died = t end
    end, stop = function() return died ~= nil end })
    local p = lab.p(v)
    return i, died, p.x, p.y, solid0
  end
  for _, leader in ipairs({ 0, 1 }) do
    lab.section(("leader P%d env %s"):format(leader, lab.env and lab.env.name or "arena"))
    for lx = R0 + 12, R0 + 516, 8 do
      local hx, hy, hend = {}, {}, {}
      local nd, ns, lyv = 0, 0, nil
      local dt = {}
      for k = 1, 48 do
        local i, died, ex, ey, s0 = trial(leader, lx, k)
        if i then
          C.add(hx, i.x); C.add(hy, ("%.0f"):format(i.y)); lyv = i.ly
          C.add(hend, ("%.0f,%.0f"):format(ex, ey))
          if died then nd = nd + 1; C.add(dt, died) end
          ns = ns + s0
        else C.add(hx, "none") end
      end
      lab.note(("L%d lx=%d ly=%s x={%s} y={%s} died=%d{%s} insolid=%d end={%s}"):format(leader, lx, lyv and ("%.1f"):format(lyv) or "?",
        C.hist_str(hx), C.hist_str(hy), nd, C.hist_str(dt), ns, C.hist_str(hend)))
    end
  end
end
