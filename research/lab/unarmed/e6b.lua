return function(L) lab = L
  lab.reset(); put(0, 760, 1); put(1, 788, 1); lab.run(12, nil, nil, {log=false})
  lab.run(30, {{1,1,"attack"}}, nil, {log=false})            -- P1 -50
  put(0, 760, -1); put(1, 788, -1); lab.run(12, nil, nil, {log=false})
  lab.run(30, nil, {{1,1,"attack"}}, {log=false})            -- P0 -50
  put(0, 760, 1); put(1, 788, 1); lab.run(12, nil, nil, {log=false})
  local dt
  lab.run(60, {{1,1,"attack"}}, nil, {log=false, stop=function(t) if lab.p(1).dead then dt = t; return true end end})
  N("P1 dead at %s, P0 hp %d, leader %s, goal dir P0 %d", tostring(dt), HP(0), tostring(lab.leader()), F(0,0x9c,"i8"))
  local lastr, s = nil, ""
  lab.run(900, function(t) return (t % 20 == 1) and "right+jump" or "right" end, nil, {log=false, each=function(t)
    local p0, p1 = lab.p(0), lab.p(1)
    local k = fmt("rm%d/%d hp0=%d hp1=%d ldr=%s", p0.room, lab.active_room(), HP(0), HP(1), tostring(lab.leader()))
    if k ~= lastr then s = s .. fmt(" | t%d x0=%.0f x1=%.0f %s", t, p0.x, p1.x, k); lastr = k end end})
  N("ROOMRUN%s", s)
end
